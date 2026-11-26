#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""MUTASYON SINAVI — sk_ray_37_guard.py. Kaynağı geçici değiştirir, bayt bayt geri yazar.
⚠ Nöbet değildir, süite paralel girmez; aynı anda kaynak düzenleme.
"""
from __future__ import annotations

import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = Path(__file__).with_name("sk_ray_37_guard.py")
OLCU = KOK / "CryptoHighway/Extensions&Enums/RDLOlcu.swift"
RAY = KOK / "CryptoHighway/SK/Kabuk/SKRaySatiri.swift"
BAR = KOK / "CryptoHighway/SK/Kabuk/SKUstBar.swift"
PRO = KOK / "CryptoHighway/View/Main/Terminal/CryptoView.swift"

M = [
    ("M1 37 değil 36", "Y1", OLCU, "static let rayYuksekligi: CGFloat = 37", "static let rayYuksekligi: CGFloat = 36"),
    ("M2 sabit hesaplanır oldu", "Y1", OLCU, "static let rayYuksekligi: CGFloat = 37", "static var rayYuksekligi: CGFloat { 37 }"),
    ("M3 satır boyu ölçekli", "Y2", RAY, "satirBoyu: CGFloat { RDLOlcu.rayYuksekligi }", "satirBoyu: CGFloat { normalize(37) }"),
    ("M4 satır çerçevesiz", "Y2", RAY, "                .frame(height: Self.satirBoyu)\n", ""),
    ("M4b pil bloğu çerçevesiz (X321)", "Y2", RAY, ".padding(.leading, normalizeWidth(12))\n            .frame(height: Self.satirBoyu)\n", ".padding(.leading, normalizeWidth(12))\n"),
    ("M5 ölçekli dikey dolgu geri", "Y3", RAY, "                .frame(height: Self.satirBoyu)\n", "                .frame(height: Self.satirBoyu)\n                .padding(.vertical, normalize(4))\n"),
    # #518: 697c977e3 (#482) çipin `hedefSekli` satırının ardına `.transaction` (seçim animasyonsuz) geldi → çapa çipin
    # kendi satırı + #482 yorumu (pilin `hedefSekli`si 24 boşlukta, bu 16 boşlukta: tekil).
    ("M6 çip şekli söküldü", "Y4", RAY, "                .contentShape(Self.hedefSekli)\n                // #482 aynı rol", "                // #482 aynı rol"),
    ("M7 hedef ölçekli", "Y4", RAY, "{ RDLOlcu.dokunmaTabani + cubukTasmasi }", "{ normalize(44) + cubukTasmasi }"),
    ("M8 çubuk boyu raya sayı", "Y5", RAY, "SKUstBar.cubukBoyu", "CGFloat(48)"),
    ("M9 çubuk boyu adsız", "Y5", BAR, "static var cubukBoyu: CGFloat", "static var cubukYuksekligi: CGFloat"),
    ("M10 SK yeniden dışlandı", "Y6", PRO, "guard x60EkranAlt > 0, x60GrafikAlt", "guard !skKabukIcinde, x60EkranAlt > 0, x60GrafikAlt"),
    ("M11 SK sınırı Classic payı", "Y6", PRO, "? x60EkranAlt - SKAltNavigator.altGuvenliAlan - SKAltNavigator.ortuPayi", "? x60EkranAlt - RDLOlcu.altBarPayi"),
    ("M12 SK hedefi sekme şeridi", "Y6", PRO, "skKabukIcinde ? x60AksiyonAlt : x60SeritAlt", "x60SeritAlt"),
    ("M13 ACTION ölçülmüyor", "Y6", PRO, "                            x60AksiyonAlt = y\n", ""),
]
KONTROL = [
    ("C1 yorumdaki normalize sayılmaz", RAY, "struct SKRaySatiri: View {", "struct SKRaySatiri: View {\n    // normalize(4) eski dolguydu"),
]


def kos() -> tuple[int, str]:
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    return p.returncode, p.stdout


def main() -> int:
    tutan = 0
    for ad, yasa, dosya, eski, yeni in M + [(a, None, d, e, y) for a, d, e, y in KONTROL]:
        ham = dosya.read_bytes()
        metin = ham.decode("utf-8")
        if metin.count(eski) != 1:
            print(f"🔴 {ad}: çapa {metin.count(eski)} kez (1 bekleniyor)")
            return 1
        try:
            dosya.write_text(metin.replace(eski, yeni, 1), encoding="utf-8")
            kod, cikti = kos()
        finally:
            dosya.write_bytes(ham)
        if yasa is None:
            ok = kod == 0
            print(f"{'✅' if ok else '🔴'} {ad} → {'YEŞİL kaldı' if ok else 'KIRMIZI (yanlış alarm)'}")
        else:
            ok = kod == 1 and yasa in cikti
            print(f"{'✅' if ok else '🔴'} {ad} → {'KIRMIZI (' + yasa + ')' if ok else 'YEŞİL kaldı'}")
        tutan += ok
    kod, _ = kos()
    toplam = len(M) + len(KONTROL)
    print(f"── {tutan}/{toplam} tuttu · geri yüklemede nöbet {'YEŞİL' if kod == 0 else 'KIRMIZI'}")
    return 0 if tutan == toplam and kod == 0 else 1


# Elle koşum:  python3 tools/numbers/sk_ray_37_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
