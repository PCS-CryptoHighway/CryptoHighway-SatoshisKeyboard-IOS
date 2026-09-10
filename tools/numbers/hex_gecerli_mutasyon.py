#!/usr/bin/env python3
"""
HEX GEÇERLİLİK — mutasyon koşusu

  MX1 · kaynağa bozuk literal (`Color(hex: "#GGGGGG")`) eklenir   → Y1
  MX2 · `assertionFailure(` sökülür                              → Y2
  MX3 · hane kapısı gevşer (`|| true`)                            → Y2
  KONTROL · yerel `s` → `dize` (rol aynı)                        → YEŞİL
Yedek DİSKTE; sahte dosya sonda silinir; SHA karşılaştırması. Kaynağı değiştirir — keşif deseni tek parça yazılmaz.
"""
import hashlib
import re
import shutil
import subprocess
import sys
from pathlib import Path

IOS = Path(__file__).resolve().parents[2]
COLOR = IOS / 'CryptoHighway/Extensions&Enums/Color.swift'
SAHTE = IOS / 'CryptoHighway/ZzHexMutasyon.swift'
YEDEK = IOS / 'tools/numbers/.mutasyon-hex-gecerli'
NOBET = IOS / 'tools/numbers/hex_gecerli_guard.py'
YEDEK.mkdir(parents=True, exist_ok=True)


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def nobet():
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    return p.returncode, (p.stdout + p.stderr).strip()


def main():
    yedek = YEDEK / 'Color.swift'
    shutil.copyfile(COLOR, yedek)
    ilk = sha(COLOR)
    kod, cikti = nobet()
    print(f"M0 (temiz)                                   exit={kod}  {cikti}")
    if kod != 0:
        print("🔴 M0 yeşil değil"); return 1
    sonuc = []

    def adim(ad, yasa, uygula):
        shutil.copyfile(yedek, COLOR)
        if SAHTE.exists():
            SAHTE.unlink()
        uygula()
        kod, cikti = nobet()
        shutil.copyfile(yedek, COLOR)
        if SAHTE.exists():
            SAHTE.unlink()
        bekle = 0 if yasa == "YEŞİL" else 1
        ok = kod == bekle and (yasa == "YEŞİL" or any(l.strip().startswith("✕ " + yasa) for l in cikti.splitlines()))
        print(f"{'✅' if ok else '🔴'} {ad:<45} exit={kod} (beklenen {bekle})")
        for l in cikti.splitlines():
            if l.strip().startswith("✕"):
                print(f"    {l.strip()}")
        sonuc.append(ok)

    adim("MX1 · bozuk literal eklenir", "Y1",
         lambda: SAHTE.write_text('import SwiftUI\nlet zz = Color(hex: "#GGGGGG")\n', encoding='utf-8'))

    def mx2():
        s = COLOR.read_text(encoding='utf-8')
        s2 = re.sub(r"^\s*assertionFailure\(\"Color\(hex:\) geçersiz girdi[^\n]*\n", "", s, count=1, flags=re.M)
        assert s2 != s, "MX2 çıpa"
        COLOR.write_text(s2, encoding='utf-8')
    adim("MX2 · assertionFailure sökülür", "Y2", mx2)

    def mx3():
        s = COLOR.read_text(encoding='utf-8')
        eski = "guard (s.count == 6 || s.count == 8), let rgb"
        assert s.count(eski) == 1, "MX3 çıpa"
        COLOR.write_text(s.replace(eski, "guard (s.count == 6 || s.count == 8 || true), let rgb"), encoding='utf-8')
    adim("MX3 · hane kapısı gevşer", "Y2", mx3)

    def kontrol():
        s = COLOR.read_text(encoding='utf-8')
        m = re.search(r"init\(hex: String\) \{.*?\n    \}", s, flags=re.S)
        g = m.group(0)
        g2 = re.sub(r"\bs\b", "dize", g)
        COLOR.write_text(s.replace(g, g2), encoding='utf-8')
    adim("KONTROL · yerel `s` → `dize`", "YEŞİL", kontrol)

    shutil.copyfile(yedek, COLOR)
    kod, cikti = nobet()
    ayni = sha(COLOR) == ilk and not SAHTE.exists()
    print(f"\nGERİ YAZILDI → M0 exit={kod} · Color.swift bire bir: {ayni}")
    return 0 if all(sonuc) and kod == 0 and ayni else 1


# ⚠ KEŞİF DESENİ BİLEREK TEK PARÇA YAZILMADI: bu betik KAYNAĞI DEĞİŞTİRİR (nobetler.sh yasası).
# Elle koşum:  python3 tools/numbers/hex_gecerli_mutasyon.py
if __name__ == '__main__':
    _kod = main()
    sys.exit(_kod)
