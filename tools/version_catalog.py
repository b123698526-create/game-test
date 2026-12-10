"""Independent display labels and explicit cross-version relations for verified exports."""
import re
def identity(e,commit):
    return e["id"]+"@"+commit
def enrich(catalog,labels):
    catalog["schema_version"]=2
    for v in catalog["versions"]:
        for e in v["entries"]:
            commit=e.get("source_commit",v["commit"])
            key=identity(e,commit)
            meta=labels.get(key,{})
            e["source_commit"]=commit
            e["version_id"]=key
            e["display_version"]=meta.get("display_version",e.get("display_version",v["version"]))
            e["related_versions"]=meta.get("related_versions",e.get("related_versions",[]))
        main=next((e for e in v["entries"] if e["id"]=="rpg"),None)
        v["display_version"]=main["display_version"] if main else v.get("display_version",v["version"])
    validate(catalog)
    return catalog
def validate(catalog):
    assert catalog["schema_version"]==2
    entries={}
    for v in catalog["versions"]:
        assert re.fullmatch(r"[0-9a-f]{40}",v["commit"])
        assert isinstance(v["display_version"],str) and v["display_version"].strip()
        for e in v["entries"]:
            assert re.fullmatch(r"[a-z][a-z0-9-]*",e["id"])
            assert e["source_commit"]==v["commit"]
            assert e["version_id"]==identity(e,e["source_commit"])
            assert e["version_id"] not in entries
            assert isinstance(e["display_version"],str) and e["display_version"].strip()
            assert e["href"] and re.fullmatch(r"[0-9a-f]{64}",e["pck"])
            entries[e["version_id"]]=e
    for key,e in entries.items():
        seen=set()
        for rel in e["related_versions"]:
            target=rel["version_id"]
            assert target in entries and target!=key and target not in seen
            assert rel["relation"] in ("same-source","integrated")
            if rel["relation"]=="same-source":
                assert e["source_commit"]==entries[target]["source_commit"]
            seen.add(target)
    return entries
