"""Check the standalone case study without network or third-party dependencies."""
from html.parser import HTMLParser
from pathlib import Path
from urllib.parse import urlsplit
class Page(HTMLParser):
    def __init__(self):
        super().__init__(); self.ids=set();self.links=[];self.images=[];self.h1=0
    def handle_starttag(self,tag,attrs):
        a=dict(attrs)
        if "id" in a: self.ids.add(a["id"])
        if tag=="h1": self.h1+=1
        if tag in ("script","form"): raise AssertionError("no active scripts/forms")
        if tag=="a": self.links.append(a["href"])
        if tag=="link": self.links.append(a["href"])
        if tag=="img":
            assert a.get("alt") and a.get("width") and a.get("height")
            self.images.append(a["src"])
root=Path(__file__).resolve().parents[2]/"docs"/"portfolio"/"site"
p=Page();p.feed((root/"index.html").read_text(encoding="utf-8"))
assert p.h1==1 and len(p.images)==4
for href in p.links+p.images:
    if href.startswith("#"): assert href[1:] in p.ids,href
    elif urlsplit(href).scheme:
        assert href.startswith("https://github.com/"),href
    else: assert (root/href).is_file(),href
assert "@media(max-width:760px)" in (root/"styles.css").read_text()
for name in p.images:
    assert (root/name).read_bytes()[:2]==b"\xff\xd8",name
print("F7_STATIC_PORTFOLIO=PASS")
