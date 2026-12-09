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
groups=[
("遊戲試玩中心",[("完整遊戲","待 Web 驗收",listing(scenes)),("戰鬥測試","待 Web 驗收",listing(select(r"spell_test|hit_box|hurt_box"))),("法術測試","已驗收法師試玩",'<a class="play" href="play/index.html">開始試玩</a>'),("骨架動畫","待 Web 驗收",listing(select("skeleton"))),("Boss 測試","待 Web 驗收",listing(select("boss"))),("地圖測試","待 Web 驗收",listing(select(r"^Leves/|map")))]),
("遊戲內容中心",[("玩家系統","來源清單",listing(select("^Player/"))),("敵人系統","來源清單",listing(select("^Enemies/"))),("技能系統","來源清單",listing(select("spell|mage"))),("地圖場景","來源清單",listing(scenes)),("美術資源","來源清單",listing(select(r"\.png$"))),("世界觀設計","未有核准發布內容","<p>待提供公開設計文件。</p>")]),
("開發架構中心",[("專案總覽","自動掃描",table([("場景",len(scenes)),("腳本",len(scripts)),("資源",len(allowed))])),("系統關聯","靜態引用圖",graph()),("狀態機","來源清單",listing(select("state"))),("資源依賴","靜態引用",table(edges)),("開發流程","既有流程","<p>Web Preview → GitHub Actions → 驗證 → GitHub Pages</p>"),("團隊文件","來源清單",listing(select(r"\.md$")))]),
("最新成果中心",[("最新更新","Git 紀錄",listing(git("log","-8","--format=%h %s").splitlines())),("版本紀錄","Git 版本",listing([git("rev-parse","HEAD")])),("開發進度","驗收狀態","<p>法師試玩已驗收；其餘入口待 Web 驗收。檔案存在不代表功能完成。</p>"),("測試結果","建置驗證","<p>發布前執行既有 Web artifact 驗證；不代表所有玩法通過。</p>"),("已知問題","公開摘要","<p>其他場景尚未完成 Web 驗收。</p>"),("待開發功能","待驗收","<p>完整遊戲、戰鬥、骨架、Boss、地圖。</p>")])]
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
assert len([i for _,items in groups for i in items])==24
assert (play/"index.wasm").read_bytes()[:8]==b"\0asm\x01\0\0\0"
assert (play/"index.pck").read_bytes()[:4]==b"GDPC"
subprocess.check_call([sys.executable,str(root/"tools/add_touch_controls.py"),str(play/"index.html")])
print("HUB_OK entries=24 scenes=%d scripts=%d edges=%d"%(len(scenes),len(scripts),len(edges)))
