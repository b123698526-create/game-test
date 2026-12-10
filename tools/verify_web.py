import pathlib, sys, re
root = pathlib.Path(sys.argv[1])
log = re.sub(r"\x1b\[[0-9;]*m", "", pathlib.Path(sys.argv[2]).read_text(encoding="utf-8-sig"))
for name in ("index.html", "index.js", "index.wasm", "index.pck"):
    assert (root / name).stat().st_size > 0, name
assert (root / "index.wasm").read_bytes()[:8] == b"\0asm\x01\0\0\0"
assert (root / "index.pck").read_bytes()[:4] == b"GDPC"
assert "const GODOT_THREADS_ENABLED = false;" in (root / "index.html").read_text()
for name in ("fireball.tscn.remap", "fireball.gd.remap", "hurt_box.gd.remap", "hit_box.gd.remap", "mage_test.tscn.remap"):
    assert name in log, name
assert not re.search(r"Storing File:.*(?:cdp-|chrome-probe-|web-build/)", log)
assert not re.search(r"(?m)^\s*(?:ERROR|SCRIPT ERROR):", log)
print("Web artifact validation passed")
