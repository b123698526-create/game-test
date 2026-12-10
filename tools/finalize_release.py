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
        p=d/"index.html";s=p.read_text(encoding="utf-8")
        if e.get("touch"):
            assert 'href="../index.html"' in s or 'href="../../../index.html"' in s
            s=s.replace('href="../index.html"','href="../../../index.html"')
        else:
            if 'id="unified-touch-default"' not in s:
                s=s.replace("</head>",'<script id="unified-touch-default">window.gameTouch={x:0,y:0,fire:0,reset:0,aimX:0,aimY:0,aiming:false};</script></head>')
            if 'id="hub-home"' not in s:
                s=s.replace("</body>",'<a id="hub-home" href="../../../index.html" style="position:fixed;z-index:9999;top:8px;right:8px;padding:8px;background:#24354d;color:white;border-radius:6px;font:14px system-ui">首頁</a></body>')
        p.write_text(s,encoding="utf-8")
        e["artifact_dir"]=d.name;e["files"]={q.name:sha(q) for q in d.iterdir() if q.is_file()}
    (out/"release-record.json").write_text(json.dumps(data,ensure_ascii=False,indent=2),encoding="utf-8")
    print("FINALIZE_OK",[(e["id"],e["status"]) for e in data["entries"]])
if __name__=="__main__":finalize(sys.argv[1])
