import argparse, hashlib, json, os, pathlib, re, subprocess, tempfile, zipfile, io, sys
def run(args, cwd=None):
    p=subprocess.run([str(x) for x in args],cwd=cwd,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,encoding="utf-8",errors="replace",timeout=180)
    return p.returncode,p.stdout
def digest(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def build(repo,commit,godot,out):
    out=pathlib.Path(out).resolve()
    if out.exists():raise RuntimeError("Output already exists; recover existing build")
    out.mkdir(parents=True)
    commit=subprocess.check_output(["git","-C",str(repo),"rev-parse",commit],text=True).strip()
    archive=subprocess.check_output(["git","-C",str(repo),"archive","--format=zip",commit])
    result={"commit":commit,"entries":[]}
    with tempfile.TemporaryDirectory(prefix="unified-godot-") as td:
        p=pathlib.Path(td)
        with zipfile.ZipFile(io.BytesIO(archive)) as z:
            for n in z.namelist():
                q=pathlib.PurePosixPath(n)
                if q.is_absolute() or ".." in q.parts:raise RuntimeError("Unsafe archive")
                if n.endswith("/") or ".tmp" in q.suffix or q.parts[0] not in ("00_Globals","Enemies","GUI","GeneralNods","Leves","Player","Props","Tile Mape","tests","hub","tools","Playground.tscn","boss2.tscn","project.godot","export_presets.cfg","default_bus_layout.tres","icon.svg","icon.svg.import"):continue
                z.extract(n,p)
        catalog=json.loads((p/"hub/release.json").read_text(encoding="utf-8"))
        result["version"]=catalog["version"]
        config=p/"project.godot";original=config.read_text(encoding="utf-8-sig")
        config.write_text(re.sub(r'(?m)^run/main_scene=.*$', 'run/main_scene="res://Playground.tscn"',original),encoding="utf-8")
        # Compatibility is a Web export adaptation only, not a change to native game source.
        text=config.read_text(encoding="utf-8").replace('"Forward Plus"','"GL Compatibility"')
        text=re.sub(r'(?m)^renderer/rendering_method(?:\.mobile)?=.*\n','',text)
        text=text.rstrip()+'\nrenderer/rendering_method="gl_compatibility"\nrenderer/rendering_method.mobile="gl_compatibility"\n'
        config.write_text(text,encoding="utf-8")
        preset=p/"export_presets.cfg";base=preset.read_text(encoding="utf-8")
        base=re.sub(r'(?m)^export_filter=.*$','export_filter="all_resources"',base)
        base=re.sub(r'(?m)^export_files=.*\n','',base)
        base=re.sub(r'(?m)^exclude_filter=.*$','exclude_filter="*.tmp,*.md,tools/*,hub/*"',base)
        preset.write_text(base,encoding="utf-8")
        code,log=run([godot,"--headless","--path",p,"--editor","--import","--quit"])
        (out/"import.log").write_text(log,encoding="utf-8")
        print("IMPORT",code, "errors",sum("ERROR:" in x for x in log.splitlines()),flush=True)
        result["import_exit"]=code
        result["import_errors"]=[x.strip() for x in log.splitlines() if "ERROR:" in x][:20]
        for e in catalog["entries"]:
            dest=out/e["id"];dest.mkdir()
            item={**e,"status":"failed"}
            config.write_text(re.sub(r'(?m)^run/main_scene=.*$', 'run/main_scene="'+e["scene"]+'"',text),encoding="utf-8")
            code,log=run([godot,"--headless","--path",p,"--quit-after","120",e["scene"]])
            (out/(e["id"]+"-native.log")).write_text(log,encoding="utf-8")
            item["native_exit"]=code
            item["native_errors"]=[x.strip() for x in log.splitlines() if "ERROR:" in x][:20]
            print("NATIVE",e["id"],code,item["native_errors"],flush=True)
            if code==0 and not item["native_errors"]:
                code,log=run([godot,"--headless","--path",p,"--export-release","Web",dest/"index.html"])
                (out/(e["id"]+"-export.log")).write_text(log,encoding="utf-8")
                item["export_exit"]=code;item["export_errors"]=[x.strip() for x in log.splitlines() if "ERROR:" in x][:20]
                if e["id"]=="rpg" and code==0 and item["export_errors"] and all("Can't emit non-existing signal" in x for x in item["export_errors"]):
                    item["first_export_errors"]=item["export_errors"]
                    retry=out/"rpg-recheck";retry.mkdir()
                    code,log=run([godot,"--headless","--path",p,"--export-release","Web",retry/"index.html"])
                    (out/"rpg-recheck-2.log").write_text(log,encoding="utf-8")
                    item["export_exit"]=code;item["export_errors"]=[x.strip() for x in log.splitlines() if "ERROR:" in x][:20]
                    if code==0 and not item["export_errors"]:dest=retry

                required=[dest/("index."+x) for x in ("html","js","wasm","pck")]
                if code==0 and not item["export_errors"] and all(q.is_file() and q.stat().st_size for q in required):
                    if e.get("touch"):
                        subprocess.check_call([sys.executable,"-B",str(p/"tools/add_touch_controls.py"),str(dest/"index.html")])
                    item["status"]="exported";item["files"]={q.name:digest(q) for q in dest.iterdir() if q.is_file()}
            print("EXPORT",e["id"],item.get("export_exit"),item.get("export_errors"),item["status"],flush=True)
            result["entries"].append(item)
            (out/"build-result.json").write_text(json.dumps(result,ensure_ascii=False,indent=2),encoding="utf-8")
    return result
if __name__=="__main__":
    ap=argparse.ArgumentParser();ap.add_argument("--repo",required=True);ap.add_argument("--commit",required=True);ap.add_argument("--godot",required=True);ap.add_argument("--out",required=True);a=ap.parse_args()
    build(a.repo,a.commit,a.godot,a.out)
