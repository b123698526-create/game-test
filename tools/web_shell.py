"""Version-scoped Web shell adapter; never modifies the Godot payload."""
import pathlib,re,hashlib,shutil
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def adapt(html,entry):
    assert entry in ("rpg","mage","spell","skeleton")
    html=re.sub(r'<!-- touch-v2 -->.*?<!-- /touch-v2 -->','',html,flags=re.S)
    html=re.sub(r'<script id="unified-touch-default">.*?</script>','',html,flags=re.S)
    html=re.sub(r'<a id="hub-home"[^>]*>.*?</a>','',html,flags=re.S)
    html=re.sub(r'<!-- web-input -->.*?<!-- /web-input -->','',html,flags=re.S)
    assert html.count("</head>")==1 and html.count("</body>")==1
    markup='<!-- web-input --><link rel="stylesheet" href="../web/shared/touch-controls.css"><script src="../web/shared/input-adapter.js"></script><script defer src="../web/shared/touch-controls.js" data-profile="../web/profiles/'+entry+'.json" data-home="../../../index.html"></script><!-- /web-input -->'
    return html.replace("</head>",markup+"</head>")
def install(webroot,versionroot):
    dest=versionroot/"web"
    for p in sorted(webroot.rglob("*")):
        if p.is_file() and p.relative_to(webroot).parts[0] in ("shared","profiles"):
            q=dest/p.relative_to(webroot);q.parent.mkdir(parents=True,exist_ok=True)
            if q.exists() and sha(q)!=sha(p):raise RuntimeError("Existing version input assets differ; explicit migration required")
            if not q.exists():shutil.copyfile(p,q)
    return {p.relative_to(versionroot).as_posix():sha(p) for p in dest.rglob("*") if p.is_file()}
