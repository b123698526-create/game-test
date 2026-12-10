"""Render a local Hub from a verified build record; never publish unreviewed assets."""
import pathlib,json,hashlib,sys,re,shutil
sys.path.insert(0,str(pathlib.Path(__file__).resolve().parent))
from web_shell import adapt,install
from version_catalog import enrich
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def render(template,record,site,webroot=None):
    site=pathlib.Path(site).resolve()
    data=json.loads(pathlib.Path(record).read_text(encoding="utf-8"))
    assert re.fullmatch(r"[0-9a-f]{40}",data["commit"])
    assert data.get("public_approved") is False
    version="preview-"+data["commit"][:12]
    entries=[]
    webroot=pathlib.Path(webroot) if webroot else pathlib.Path(__file__).resolve().parent.parent/"web"
    versionroot=site/"versions"/version
    web_files=install(webroot,versionroot)
    for e in data["entries"]:
        assert re.fullmatch(r"[a-z][a-z0-9-]*",e["id"])
        if not e.get("browser_pass") or e["status"]!="exported":continue
        dest=site/"versions"/version/e["id"]
        src=pathlib.Path(record).parent/e["artifact_dir"]
        assert src.is_dir()
        for n,h in e["files"].items():
            assert pathlib.Path(n).name==n and sha(src/n)==h
        assert (src/"index.pck").read_bytes()[:4]==b"GDPC"
        assert (src/"index.wasm").read_bytes()[:4]==b"\0asm"
        if not dest.exists():shutil.copytree(src,dest)
        assert all(sha(dest/n)==h for n,h in e["files"].items() if n!="index.html")
        base=(src/"index.html").read_text(encoding="utf-8")
        shell=adapt(base,e["id"])
        current=(dest/"index.html").read_text(encoding="utf-8")
        assert current in (base,shell),"Unrecognized shell"
        (dest/"index.html").write_text(shell,encoding="utf-8")
        e["web_shell_sha256"]=sha(dest/"index.html")
        entries.append({"id":e["id"],"title":e["title"],"scene":e["scene"],"href":dest.relative_to(site).as_posix()+"/index.html","pck":e["files"]["index.pck"],"verification":"Web 匯出及瀏覽器啟動通過","base_shell_sha256":e["files"]["index.html"],"web_shell_sha256":e["web_shell_sha256"]})
    assets=[]
    for p in sorted((site/"assets").rglob("*")):
        if p.is_file() and p.suffix.lower() in (".png",".wav"):
            assets.append({"href":p.relative_to(site).as_posix(),"name":p.name,"type":"audio" if p.suffix.lower()==".wav" else "image"})
    catalog_path=site/"versions.json"
    previous=json.loads(catalog_path.read_text(encoding="utf-8"))["versions"] if catalog_path.exists() else []
    versions=[v for v in previous if v["commit"]!=data["commit"]]
    for v in versions:
        assert re.fullmatch(r"[0-9a-f]{40}",v["commit"])
        for e in v["entries"]:
            path=(site/e["href"]).resolve()
            assert site in path.parents and path.is_file() and sha(path.parent/"index.pck")==e["pck"]
    versions.insert(0,{"version":version,"commit":data["commit"],"entries":entries,"web_files":web_files})
    labels_path=pathlib.Path(template).resolve().parent/"version-labels.json"
    labels=json.loads(labels_path.read_text(encoding="utf-8")) if labels_path.exists() else {}
    # Preserve independently assigned labels on a repeated render of the same source.
    old={e["version_id"]:e for v in previous for e in v["entries"] if "version_id" in e}
    for e in entries:
        key=e["id"]+"@"+data["commit"]
        if key in old:
            for k in ("display_version","related_versions"):
                if k in old[key]:e[k]=old[key][k]
    catalog=enrich({"versions":versions,"assets":assets},labels)
    catalog_path.write_text(json.dumps(catalog,ensure_ascii=False,indent=2),encoding="utf-8")
    raw=json.dumps(catalog,ensure_ascii=False).replace("<","\\u003c")
    html=pathlib.Path(template).read_text(encoding="utf-8").replace("{{CATALOG}}",raw)
    assert "{{CATALOG}}" not in html
    (site/"index.html").write_text(html,encoding="utf-8")
    print("HUB_RENDER_OK version="+version+" entries="+str(len(entries))+" assets="+str(len(assets)))
if __name__=="__main__":render(*sys.argv[1:])
