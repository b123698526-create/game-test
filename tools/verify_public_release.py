"""Verify the exact reviewed Pages artifact and its source provenance."""
import hashlib,json,pathlib,re,subprocess
root=pathlib.Path(__file__).resolve().parent.parent
site=root/"pages"
m=json.loads((root/"hub/public-release.json").read_text(encoding="utf-8"))
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def git(*args):return subprocess.check_output(["git","-C",str(root),*args])
assert m["public_approved"] is True
for key in ("source_commit","website_commit"):
    assert re.fullmatch(r"[0-9a-f]{40}",m[key])
    git("merge-base","--is-ancestor",m[key],"HEAD")
files={p.relative_to(site).as_posix():sha(p) for p in site.rglob("*") if p.is_file()}
assert not any(p.is_symlink() for p in site.rglob("*"))
assert files==m["files"],"Pages artifact differs from reviewed manifest"
cat=json.loads((site/"versions.json").read_text(encoding="utf-8"))
from version_catalog import validate,enrich
import copy
assert len(validate(cat))==4
labels=json.loads((root/"hub/version-labels.json").read_text(encoding="utf-8"))
assert enrich(copy.deepcopy(cat),labels)==cat
v=cat["versions"][0]
assert v["commit"]==m["source_commit"] and v["version"]=="preview-"+v["commit"][:12]
assert {e["id"] for e in v["entries"]}=={"rpg","mage","spell","skeleton"}
template=git("show",m["website_commit"]+":hub/index.html").decode().replace("\r\n","\n")
assert (site/"index.html").read_text(encoding="utf-8")==template.replace("{{CATALOG}}",json.dumps(cat,ensure_ascii=False).replace("<","\\u003c"))
for e in v["entries"]:
    git("cat-file","-e",e["source_commit"]+":"+e["scene"].removeprefix("res://"))
    p=site/e["href"]
    assert site in p.resolve().parents and sha(p)==e["web_shell_sha256"]
    assert sha(p.parent/"index.pck")==e["pck"]
    assert (p.parent/"index.pck").read_bytes()[:4]==b"GDPC"
    assert (p.parent/"index.wasm").read_bytes()[:4]==b"\0asm"
for n,h in v["web_files"].items():
    assert sha(site/"versions"/v["version"]/n)==h
for a in cat["assets"]:
    assert a["href"] in files
print("PUBLIC_RELEASE_VERIFIED",v["version"],len(files),"files",len(v["entries"]),"entries")
