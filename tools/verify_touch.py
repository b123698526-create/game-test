import pathlib, sys
from html.parser import HTMLParser
class Panel(HTMLParser):
    def __init__(self):
        super().__init__(); self.panels=0; self.keys=[]; self.home=0
    def handle_starttag(self, tag, attrs):
        a=dict(attrs)
        if a.get('id')=='touch-controls': self.panels+=1
        if tag=='button' and 'data-key' in a: self.keys.append(a['data-key'])
        if tag=='a' and a.get('href')=='../index.html': self.home+=1
root=pathlib.Path(sys.argv[1]); p=Panel(); p.feed((root/'play/index.html').read_text(encoding='utf-8'))
assert p.panels==1, p.panels
assert sorted(p.keys)==sorted(['KeyW','KeyA','KeyS','KeyD','KeyZ','F7']),p.keys
assert p.home==1
assert (root/'index.html').is_file()
print('TOUCH_STATIC_GATE_OK')