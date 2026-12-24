"""Tạo dữ liệu nét. Nhật lấy từ KanjiVG (kanjivg-js 1.1.5), Trung lấy từ hanzi-writer-data 2.0.1.
Dùng: python3 build-data.py <kanjivg-js.tgz> <hanzi-writer-data.tgz> <gốc kho mã>
Ghi trial.json để thử bộ chấm, và strokes.json là bộ chữ Nhật mà máy chủ phát cho Web và app."""
import json, re, sys, tarfile

JA = "あきさぬねわれはほるシツソナネ日本人山学" + "めろンノちら未末"
KANA = "あいうえおかきくけこさしすせそたちつてとなにぬねのはひふへほまみむめもやゆよらりるれろわをん" + "がぎぐげござじずぜぞだぢづでどばびぶべぼぱぴぷぺぽ"
KANA += "".join(chr(ord(c) + 0x60) for c in KANA) + "ヴ"
# Kanji hay gặp ở đầu lộ trình. LangLoop tự chọn, JLPT không công bố danh sách chữ.
KANJI = ("一二三四五六七八九十百千万円日月火水木金土曜年時分半今先後前午毎週間何人男女子父母友名私学生校語本文字国外中上下左右東西南北"
         "大小高長安新古多少白黒赤青山川田天気雨空花車電駅道店会社員行来出入休見聞読書話言食飲買立手足目耳口好早夜朝昼")
# Các cặp dễ nhầm, hiện ở trang chữ và dùng khi chấm.
PAIRS = ("あお いり うら きさ さち ぬめ ねれ ねわ れわ はほ ほま るろ がか たに けは "
         "アマ ウワ クケ クタ コユ シツ ソン チテ ナメ スヌ フワ ラヲ ルレ ソリ "
         "日目 目見 人入 人八 入八 大犬 大太 木本 本未 未末 土士 千干 千午 午牛 右石 左右 学字 小少 白百 月目 語話 聞間 先生 休体 今会").split()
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
kvg, hz, root = sys.argv[1:4]
out = f"{root}/web/packages"
def read_ja(t, ch):
    svg = t.extractfile(f"package/kanji/{ord(ch):05x}.svg").read().decode()
    return [[[r(x / 109), r(y / 109)] for x, y in flatten(d)] for d in re.findall(r'<path [^>]*? d="([^"]+)"', svg)]
with tarfile.open(kvg) as t:
    ja = {ch: read_ja(t, ch) for ch in JA}
    served = {ch: read_ja(t, ch) for ch in dict.fromkeys(KANA + KANJI + "".join(PAIRS))}
rivals = {}
for a, b in PAIRS:
    rivals.setdefault(a, []).append(b)
    rivals.setdefault(b, []).append(a)
with tarfile.open(hz) as t:
    zh = {}
    for ch in ZH:
        m = json.load(t.extractfile(f"package/{ch}.json"))["medians"]
        zh[ch] = [[[r(x / 1024), r((900 - y) / 1024)] for x, y in s] for s in m]
for lang, data, src, lic in (("ja", ja, "KanjiVG", "CC BY-SA 3.0"), ("zh", zh, "hanzi-writer-data 2.0.1 (Make Me a Hanzi)", "Arphic Public License")):
    with open(f"{out}/stroke-{lang}/data/trial.json", "w") as f:
        json.dump({"version": "trial-1", "source": src, "license": lic, "chars": data}, f, ensure_ascii=False, separators=(",", ":"))
    print(lang, {c: len(s) for c, s in data.items()})
with open(f"{root}/backend/internal/modules/langja/strokes/strokes.json", "w") as f:
    json.dump({"version": "ja-1", "source": "KanjiVG", "license": "CC BY-SA 3.0", "rivals": rivals, "chars": served}, f, ensure_ascii=False, separators=(",", ":"))
print("strokes.json", len(served), "chữ")
