# -*- coding: utf-8 -*-
"""13.5 · colorset ↔ kod — asset sembolleri camelCase (color-background-dark → .colorBackgroundDark)."""
import io
import os
import re

IOS = str(Path.home() / "Documents/CryptoHighwayIOS/CryptoHighway")
def camel(ad):
    p = re.split(r"[-_ ]", ad)
    return p[0] + "".join(x[:1].upper() + x[1:] for x in p[1:])
colorsets = sorted({d[:-9] for k, ds, _ in os.walk(IOS) for d in ds if d.endswith(".colorset")})
kod = ""
for k, _, fs in os.walk(IOS):
    for f in fs:
        if f.endswith(".swift"):
            kod += io.open(os.path.join(k, f), encoding="utf-8", errors="replace").read() + "\n"
kod = re.sub(r"/\*.*?\*/", "", kod, flags=re.S)
kod = re.sub(r"^[^\S\n]*//.*$", "", kod, flags=re.M)
sonuc = {}
for c in colorsets:
    cc = camel(c)
    n = len(re.findall(r'Color\(\s*"%s"\s*\)' % re.escape(c), kod))
    n += len(re.findall(r'(?<![A-Za-z0-9_])\.%s\b' % re.escape(cc), kod))
    n += len(re.findall(r'\bColor\.%s\b' % re.escape(cc), kod))
    sonuc[c] = n
sifir = [c for c, n in sonuc.items() if n == 0]
print("colorset:", len(colorsets), "· kodda anılan:", len(colorsets) - len(sifir), "· anılmayan:", sifir)
print("kullanım (ad→sayı):", {c: n for c, n in sorted(sonuc.items(), key=lambda x: -x[1]) if n})
