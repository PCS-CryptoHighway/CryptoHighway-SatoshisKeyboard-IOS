# -*- coding: utf-8 -*-
"""13.3 · dört yeşil, beş kırmızı — ham hex literalleri ton ailesine göre sınıflandır; sistem .green/.red kullanımını say."""
import colorsys
import io
import os
import re
from collections import defaultdict

IOS = str(Path.home() / "Documents/CryptoHighwayIOS/CryptoHighway")
COLOR = IOS + "/Extensions&Enums/Color.swift"
HEX = re.compile(r'Color\(hex:\s*"#?([0-9A-Fa-f]{6})"\)')
SIS = re.compile(r'(?<![A-Za-z0-9_.])\.(green|red)\b(?!\w)')  # SwiftUI sistem rengi
PNL = re.compile(r"pnl|PnL|PNL|profit|loss|kar|zarar", re.I)


def aile(hx):
    r, g, b = (int(hx[i:i + 2], 16) / 255 for i in (0, 2, 4))
    h, s, v = colorsys.rgb_to_hsv(r, g, b)
    h *= 360
    if s < 0.25 or v < 0.2:
        return "nötr"
    if 75 <= h <= 175:
        return "YEŞİL"
    if h <= 15 or h >= 340:
        return "KIRMIZI"
    if 15 < h < 45:
        return "turuncu"
    return "diğer"


ham = defaultdict(lambda: {"n": 0, "dosya": set()})
sistem = defaultdict(int)
pnl_dosya = defaultdict(lambda: defaultdict(int))
for kok, _, fs in os.walk(IOS):
    for f in fs:
        if not f.endswith(".swift"):
            continue
        p = os.path.join(kok, f)
        rel = os.path.relpath(p, IOS)
        s = io.open(p, encoding="utf-8", errors="replace").read()
        s = re.sub(r"/\*.*?\*/", "", s, flags=re.S)
        s = re.sub(r"^[^\S\n]*//.*$", "", s, flags=re.M)
        if p != COLOR:
            for m in HEX.finditer(s):
                hx = m.group(1).upper()
                ham[hx]["n"] += 1; ham[hx]["dosya"].add(rel)
        for m in SIS.finditer(s):
            sistem[(rel, m.group(1))] += 1
        if PNL.search(rel) or PNL.search(s[:400]):
            for m in HEX.finditer(s):
                pnl_dosya[rel]["hex:" + m.group(1).upper()] += 1
            for tok in ("brandGreen", "brandRed", "statusOk", "statusAlarm", "colorError", "brandCyan"):
                k = len(re.findall(r"\." + tok + r"\b", s))
                if k:
                    pnl_dosya[rel][tok] += k
            for m in SIS.finditer(s):
                pnl_dosya[rel]["sistem." + m.group(1)] += 1

print("ham hex literali (Color.swift dışı): benzersiz", len(ham), "· toplam", sum(v["n"] for v in ham.values()))
for a in ("YEŞİL", "KIRMIZI"):
    grup = [(hx, v) for hx, v in ham.items() if aile(hx) == a]
    print("\n%s ailesi — %d benzersiz, %d kullanım" % (a, len(grup), sum(v["n"] for _, v in grup)))
    for hx, v in sorted(grup, key=lambda x: -x[1]["n"]):
        print("  %s ×%-3d %s" % (hx, v["n"], ", ".join(sorted(v["dosya"]))[:110]))
print("\nSistem .green/.red kullanımı:", sum(sistem.values()), "yer,", len({k[0] for k in sistem}), "dosya")
for (rel, c), n in sorted(sistem.items(), key=lambda x: -x[1])[:10]:
    print("  %-3d .%s  %s" % (n, c, rel))
print("\nPnL bağlamlı dosyalarda renk mekanizmaları:")
for rel, m in sorted(pnl_dosya.items(), key=lambda x: -sum(x[1].values()))[:12]:
    print("  %s → %s" % (rel, dict(m)))
