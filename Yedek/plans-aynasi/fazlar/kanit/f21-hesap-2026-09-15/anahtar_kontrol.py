#!/usr/bin/env python3
# Bekleyen (.pending) dize anahtarları: canlı .strings'te yoksa ve kod onları
# KULLANIYORSA oyuncu ekranda ham anahtar ya da yedek metin görür. SALT OKUR.
import re
from pathlib import Path

IOS = Path.home() / "Documents/CryptoHighwayIOS"
APP = IOS / "CryptoHighway"
CP = IOS / "ContentPacks"
ANAHTAR = re.compile(r'^\s*"((?:\\.|[^"\\])+)"\s*=', re.M)

canli = set()
for p in APP.rglob("*.strings"):
    canli |= set(ANAHTAR.findall(p.read_text(encoding="utf-8", errors="replace")))
kod = "\n".join(p.read_text(encoding="utf-8", errors="replace") for p in APP.rglob("*.swift"))
print(f"canlı anahtar {len(canli)} · Swift metni {len(kod) // 1024} KB")
toplam_kullanilan = 0
for pd in sorted(CP.rglob("*.strings.pending")):
    anahtarlar = set(ANAHTAR.findall(pd.read_text(encoding="utf-8", errors="replace")))
    eksik = sorted(anahtarlar - canli)
    birebir = [k for k in eksik if f'"{k}"' in kod]
    onekli = [k for k in eksik if k not in birebir and "." in k and f'"{k.rsplit(".", 1)[0]}.' in kod]
    toplam_kullanilan += len(birebir)
    print(f"{str(pd.relative_to(CP)):<58} anahtar {len(anahtarlar):>3} · canlıda yok {len(eksik):>3} · "
          f"kodda birebir {len(birebir):>3} · önekle {len(onekli):>3}  {birebir[:2]}")
print(f"HUKUM: kodda kullanılıp canlıda olmayan anahtar {toplam_kullanilan}")
