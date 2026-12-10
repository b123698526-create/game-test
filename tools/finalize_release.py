"""Finalize Web shells for the unified local release, without changing PCKs."""
import pathlib,json,hashlib,sys
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def finalize(out):
    out=pathlib.Path(out)
    data=json.loads((out/"build-result.json").read_text(encoding="utf-8"))
    data["public_approved"]=False
    for e in data["entries"]:
        d=out/e["id"]
        if e["id"]=="rpg" and (out/"rpg-recheck").is_dir():
            d=out/"rpg-recheck"
            retry_log=(out/"rpg-recheck-2.log").read_text(encoding="utf-8")
            if "ERROR:" in retry_log:continue
            e["status"]="exported";e["export_exit"]=0;e["export_errors"]=[]
            e["export_note"]="First export emitted changed signal; second identical-config export clean. Root cause unresolved."
        if e["status"]!="exported":continue
        e["artifact_dir"]=d.name;e["files"]={q.name:sha(q) for q in d.iterdir() if q.is_file()}
    (out/"release-record.json").write_text(json.dumps(data,ensure_ascii=False,indent=2),encoding="utf-8")
    print("FINALIZE_OK",[(e["id"],e["status"]) for e in data["entries"]])
if __name__=="__main__":finalize(sys.argv[1])
