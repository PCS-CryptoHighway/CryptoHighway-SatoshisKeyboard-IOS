#!/usr/bin/env python3
"""yas_parite_383_guard MUTASYON SINAVI — her bilinçli bozma 🔴, kontroller ✅; dosyalar bayt bayt geri yazılır."""
from __future__ import annotations
import os
import pathlib
import subprocess
import sys

KOK = pathlib.Path(__file__).resolve().parents[2]
NOBET = KOK / "tools" / "i18n" / "yas_parite_383_guard.py"
GS = KOK / "CryptoHighway" / "SK" / "Cekirdek" / "SKGecenSure.swift"
SAAT = '        return tr ? "\\(dk / 60) sa \\(kalan) dk" : "\\(dk / 60)h \\(kalan)m"\n'

# (ad, dosya, eski, yeni, ek ortam, beklenen: True = kırmızı)
MUTASYON = [
    ("M1 gün kademesi geri gelir (P1+P2+P3)", GS, '        let kalan = String(format: "%02d", dk % 60)\n',
     '        if dk / 60 >= 24 { return tr ? "\\(dk / 1440) gün" : "\\(dk / 1440)d" }\n        let kalan = String(format: "%02d", dk % 60)\n', {}, True),
    ("M2 dakika iki haneli değil (P1+P2)", GS, 'String(format: "%02d", dk % 60)', 'String(dk % 60)', {}, True),
    ("M3 TR saat birimi «saat» (P1+P2)", GS, SAAT, SAAT.replace(') sa \\(', ') saat \\('), {}, True),
    ("M4 EN saat ile dakika bitişik (P1+P2)", GS, SAAT, SAAT.replace(')h \\(', ')h\\('), {}, True),
    ("M5 negatif koruması kalkar (P1+P2)", GS, "let s = max(0, Int(sn.isFinite ? sn : 0))", "let s = Int(sn.isFinite ? sn : 0)", {}, True),
    ("M6 saniye sınırı 59 (P1+P2)", GS, "if s < 60 {", "if s < 59 {", {}, True),
    ("M7 saat sınırı 100 sa'te (P1+P2)", GS, SAAT,
     '        if dk / 60 >= 100 { return tr ? "99+ sa" : "99h+" }\n' + SAAT, {}, True),
    ("M8 RN okunamaz → ölçülemedi (P0)", GS, "", "", {"SK_YAS_RN_REF": "origin/yok-383"}, True),
    ("M9 web okunamaz → ölçülemedi (P0)", GS, "", "", {"SK_YAS_WEB_REF": "origin/yok-383"}, True),
    ("M10 iOS derlenmez → ölçülemedi (P0)", GS, "enum SKGecenSure {", "enum SKGecenSure { bozuk", {}, True),
    ("C1 yorumda «gün» geçer (çıktı aynı) yeşil", GS, "import Foundation\n", "import Foundation\n// eski kademe: 1 gün\n", {}, False),
    ("C2 aynı çıktı farklı yazım yeşil", GS, SAAT,
     '        let saat = dk / 60\n        return tr ? "\\(saat) sa \\(kalan) dk" : "\\(saat)h \\(kalan)m"\n', {}, False),
]


def kos(ek: dict[str, str]) -> bool:
    return subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True,
                          env={**os.environ, **ek}).returncode != 0


def main() -> int:
    if kos({}):
        print("🔴 taban kırmızı — mutasyon koşulmaz")
        return 1
    hata, gecen = [], 0
    for ad, dosya, eski, yeni, ek, kirmizi in MUTASYON:
        asil = dosya.read_bytes()
        metin = asil.decode("utf-8")
        if eski and metin.count(eski) != 1:
            hata.append(f"{ad}: çapa {metin.count(eski)} kez (1 olmalı)")
            continue
        try:
            if eski:
                dosya.write_text(metin.replace(eski, yeni), encoding="utf-8")
            sonuc = kos(ek)
        finally:
            dosya.write_bytes(asil)
        if sonuc == kirmizi:
            gecen += 1
            print(f"  ✓ {ad} → {'🔴' if sonuc else '✅'}")
        else:
            hata.append(f"{ad}: beklenen {'🔴' if kirmizi else '✅'}, çıkan {'🔴' if sonuc else '✅'}")
    if kos({}):
        hata.append("geri alma sonrası nöbet kırmızı")
    if hata:
        print(f"🔴 yas_parite_383 mutasyon {gecen}/{len(MUTASYON)}")
        for h in hata:
            print("   ·", h)
        return 1
    print(f"✅ yas_parite_383 mutasyon {gecen}/{len(MUTASYON)} ({sum(1 for m in MUTASYON if m[5])} kırmızı + "
          f"{sum(1 for m in MUTASYON if not m[5])} kontrol yeşil; geri alma sonrası ✅)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
