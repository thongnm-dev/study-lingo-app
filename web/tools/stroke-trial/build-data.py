"""Tạo dữ liệu nét thử nghiệm. Nhật lấy từ KanjiVG, Trung lấy từ hanzi-writer-data.
Dùng: python3 build-data.py <kanjivg-js.tgz> <hanzi-writer-data.tgz> <thư mục packages>"""
import json, re, sys, tarfile

JA = "あきさぬねわれはほるシツソナネ日本人山学" + "めろンノちら未末"
ZH = "你好我是叫名字学习人" + "日本山入八大天夫"

def flatten(d):
    tok = re.findall(r"[MmCcSsLlZz]|-?\d*\.?\d+(?:e-?\d+)?", d)
    i = 0; cmd = ""; x = y = 0.0; ctrl = None; pts = []
    def num():
        nonlocal i
        v = float(tok[i]); i += 1; return v
    while i < len(tok):
        if tok[i].isalpha(): cmd = tok[i]; i += 1
        rel = cmd.islower(); c = cmd.upper(); ox, oy = (x, y) if rel else (0, 0)
        if c == "M": x, y = ox + num(), oy + num(); pts.append((x, y)); ctrl = None; cmd = "l" if rel else "L"
        elif c == "L": x, y = ox + num(), oy + num(); pts.append((x, y)); ctrl = None
        elif c in "CS":
            if c == "C": x1, y1 = ox + num(), oy + num()
            else: x1, y1 = (2 * x - ctrl[0], 2 * y - ctrl[1]) if ctrl else (x, y)
            x2, y2 = ox + num(), oy + num(); x3, y3 = ox + num(), oy + num()
            for k in range(1, 9):
                t = k / 8; u = 1 - t
                pts.append((u**3*x + 3*u*u*t*x1 + 3*u*t*t*x2 + t**3*x3, u**3*y + 3*u*u*t*y1 + 3*u*t*t*y2 + t**3*y3))
            ctrl = (x2, y2); x, y = x3, y3
        else: raise ValueError(cmd)
    return pts

def r(v): return round(v, 4)
kvg, hz, out = sys.argv[1:4]
with tarfile.open(kvg) as t:
    ja = {}
    for ch in JA:
        svg = t.extractfile(f"package/kanji/{ord(ch):05x}.svg").read().decode()
        ja[ch] = [[[r(x / 109), r(y / 109)] for x, y in flatten(d)] for d in re.findall(r'<path [^>]*? d="([^"]+)"', svg)]
with tarfile.open(hz) as t:
    zh = {}
    for ch in ZH:
        m = json.load(t.extractfile(f"package/{ch}.json"))["medians"]
        zh[ch] = [[[r(x / 1024), r((900 - y) / 1024)] for x, y in s] for s in m]
for lang, data, src, lic in (("ja", ja, "KanjiVG", "CC BY-SA 3.0"), ("zh", zh, "hanzi-writer-data 2.0.1 (Make Me a Hanzi)", "Arphic Public License")):
    with open(f"{out}/stroke-{lang}/data/trial.json", "w") as f:
        json.dump({"version": "trial-1", "source": src, "license": lic, "chars": data}, f, ensure_ascii=False, separators=(",", ":"))
    print(lang, {c: len(s) for c, s in data.items()})
