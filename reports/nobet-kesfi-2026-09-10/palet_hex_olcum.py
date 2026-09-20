# -*- coding: utf-8 -*-
"""13.1/13.3 · palet token'larının hex değerleri Color.swift DIŞINDA ham olarak kaç kez yaşıyor?"""
import io
import os
import re

IOS = str(Path.home() / "Documents/CryptoHighwayIOS/CryptoHighway/")
COLOR = IOS + "Extensions&Enums/Color.swift"
cs = io.open(COLOR, encoding="utf-8").read()
tokenlar = re.findall(r'static let (\w+)\s*=\s*Color\(hex: "([0-9A-Fa-f]{6})"\)', cs)
tokenlar += [(a, b) for a, b in re.findall(r'static let (\w+Hex)\s*=\s*"([0-9A-Fa-f]{6})"', cs)]
hex2token = {}
for ad, hx in tokenlar:
    hex2token.setdefault(hx.upper(), []).append(ad)
sayim = {h: 0 for h in hex2token}
yerler = {h: set() for h in hex2token}
for kok, _, fs in os.walk(IOS):
    for f in fs:
        if not f.endswith(".swift"):
            continue
        p = os.path.join(kok, f)
        if p == COLOR:
            continue
        for l in io.open(p, encoding="utf-8", errors="replace").read().split("\n"):
            if l.strip().startswith("//"):
                continue
            for h in hex2token:
                if re.search(r'"#?%s"' % h, l, flags=re.I):
                    sayim[h] += 1; yerler[h].add(os.path.relpath(p, IOS))
print("token sayısı:", len(tokenlar), "· benzersiz hex:", len(hex2token))
for h, n in sorted(sayim.items(), key=lambda x: -x[1]):
    if n:
        print("  %-6s %-28s ham=%3d dosya=%d" % (h, "/".join(hex2token[h]), n, len(yerler[h])))
# yeşil/kırmızı aileleri: Color.swift tanımları
print("\nYEŞİL/KIRMIZI aile (Color.swift):")
for ad, hx in tokenlar:
    if re.search(r"green|ok\b|Ok\b|red|alarm|Alarm|primal|ultimate", ad):
        print("  ", ad, hx)
