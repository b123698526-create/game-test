import pathlib, subprocess, json, re, sys, shutil, html
root=pathlib.Path(__file__).resolve().parents[1]
out=pathlib.Path(sys.argv[1]).resolve()
def git(*args):
    return subprocess.check_output(["git","-C",str(root),*args],encoding="utf-8").strip()
paths=git("-c","core.quotepath=false","ls-files").splitlines()
allowed=[p for p in paths if pathlib.PurePosixPath(p).suffix.lower() in (".gd",".tscn",".tres",".png",".wav",".md") and not p.startswith(".") and not any(part.lower() in ("engineering_audit","private","secrets") for part in pathlib.PurePosixPath(p).parts)]
scenes=[p for p in allowed if p.endswith(".tscn")]
scripts=[p for p in allowed if p.endswith(".gd")]
edges=[]
for p in scenes+scripts:
    for dep in sorted(set(re.findall(r'res://([^"\r\n]+)',(root/p).read_text(encoding="utf-8-sig",errors="replace")))):
        if dep in allowed: edges.append([p,dep])
def listing(items):
    return "<ul>"+ "".join("<li>"+html.escape(x)+"</li>" for x in items)+"</ul>" if items else "<p>目前發布分支無對應資料</p>"
def select(pattern):
    return [p for p in allowed if re.search(pattern,p,re.I)]
def table(rows):
    return "<table>"+ "".join("<tr><td>"+html.escape(str(a))+"</td><td>"+html.escape(str(b))+"</td></tr>" for a,b in rows)+"</table>"
def graph():
    return "<div class=graph>"+"".join("<div class=edge><span>"+html.escape(a)+"</span><b>→</b><span>"+html.escape(b)+"</span></div>" for a,b in edges)+"</div>"
from urllib.parse import quote
assets=[p for p in allowed if p.endswith(('.png','.wav')) and p.startswith(('Player/','Enemies/Slime/','GUI/','Props/','Tile Mape/'))]
def gallery(items):
    cards=[]
    for name in items:
        dest=out/'assets'/name
        dest.parent.mkdir(parents=True,exist_ok=True)
        shutil.copyfile(root/name,dest)
        url=html.escape('assets/'+quote(name))
        media=f'<img loading="lazy" src="{url}" alt="">' if name.endswith('.png') else f'<audio controls preload="none" src="{url}"></audio>'
        cards.append(f'<figure>{media}<figcaption>{html.escape(pathlib.Path(name).stem)}</figcaption></figure>')
    return '<div class="gallery">'+''.join(cards)+'</div>'
groups=[('01 遊戲試玩中心',[('法師／法術測試','Web 試玩','<a class="play" href="play/index.html">開始試玩</a>')]),('02 遊戲內容中心',[(title,'實際素材',gallery(items)) for title,items in [('角色與敵人',[p for p in assets if p.startswith(('Player/','Enemies/')) and p.endswith('.png')]),('地圖與美術',[p for p in assets if p.startswith(('GUI/','Props/','Tile Mape/'))]),('音效',[p for p in assets if p.endswith('.wav')])] if items])]
template=(root/"hub/index.html").read_text(encoding="utf-8")
sections=[]
for title,items in groups:
    sections.append("<section><h2>"+title+"</h2><div class='grid'>"+ "".join("<details><summary>"+name+"<small>"+status+"</small></summary><div class='content'>"+body+"</div></details>" for name,status,body in items)+"</div></section>")
out.mkdir(parents=True,exist_ok=True)
play=out/"play"
play.mkdir(exist_ok=True)
for name in ("index.html","index.js","index.wasm","index.pck"):
    assert (out/name).is_file(),name
for p in list(out.glob("index.*")):
    shutil.move(str(p),str(play/p.name))
(out/"index.html").write_text(template.replace("{{CONTENT}}","".join(sections)).replace("{{VERSION}}",git("rev-parse","--short","HEAD")),encoding="utf-8")
assert len(groups)==2
assert (play/"index.wasm").read_bytes()[:8]==b"\0asm\x01\0\0\0"
assert (play/"index.pck").read_bytes()[:4]==b"GDPC"
subprocess.check_call([sys.executable,str(root/"tools/add_touch_controls.py"),str(play/"index.html")])
print("HUB_OK groups=2 scenes=%d scripts=%d edges=%d"%(len(scenes),len(scripts),len(edges)))
