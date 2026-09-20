# -*- coding: utf-8 -*-
"""13.5 · 27 colorset ↔ kod hizası  ·  PK-gorsel-20 · ham emoji ölçümü"""
import io
import os
import re

IOS = str(Path.home() / "Documents/CryptoHighwayIOS/CryptoHighway")
# colorset'ler
colorsets = []
for kok, ds, fs in os.walk(IOS):
    for d in ds:
        if d.endswith(".colorset"):
            colorsets.append(d[:-9])
colorsets = sorted(set(colorsets))
# kod: Color("ad") · Color(.ad)? · .colorAd token'ları (Color.swift)
kod = ""
dosyalar = []
for kok, _, fs in os.walk(IOS):
    for f in fs:
        if f.endswith(".swift"):
            p = os.path.join(kok, f); dosyalar.append(p)
            kod += io.open(p, encoding="utf-8", errors="replace").read() + "\n"
kod = re.sub(r"/\*.*?\*/", "", kod, flags=re.S)
kod = re.sub(r"^[^\S\n]*//.*$", "", kod, flags=re.M)
kullanilan = {}
for c in colorsets:
    n = len(re.findall(r'Color\(\s*"%s"\s*\)' % re.escape(c), kod)) + len(re.findall(r'\.%s\b' % re.escape(c), kod))
    kullanilan[c] = n
print("colorset:", len(colorsets))
print("kodda 0 kez anılan colorset:", [c for c, n in kullanilan.items() if n == 0])
print("en çok anılan 5:", sorted(kullanilan.items(), key=lambda x: -x[1])[:5])
# Color.swift'te tanımlı token adları — colorset'e karşılık geliyor mu?
cs = io.open(IOS + "/Extensions&Enums/Color.swift", encoding="utf-8").read()
tokenlar = re.findall(r"static (?:let|var) (\w+)", cs)
print("Color.swift token:", len(tokenlar), "· colorset adıyla çakışan:", len(set(tokenlar) & set(colorsets)))
# ham emoji
EMOJI = re.compile("[\U0001F300-\U0001FAFF☀-➿⭐⬆↔-↪⏩-⏺]")
sayim = {}
for p in dosyalar:
    s = io.open(p, encoding="utf-8", errors="replace").read()
    s = re.sub(r"/\*.*?\*/", "", s, flags=re.S)
    s = re.sub(r"^[^\S\n]*//.*$", "", s, flags=re.M)
    n = len(EMOJI.findall(s))
    if n:
        sayim[os.path.relpath(p, IOS)] = n
print("ham emoji taşıyan dosya:", len(sayim), "· toplam:", sum(sayim.values()))
for k, v in sorted(sayim.items(), key=lambda x: -x[1])[:12]:
    print("  %3d  %s" % (v, k))
