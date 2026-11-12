#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""MUTASYON SINAVI — perde_metni_guard.py. Kaynağı geçici değiştirir, bayt bayt geri yazar.
⚠ Nöbet değildir, süite paralel girmez; aynı anda kaynak düzenleme.
"""
from __future__ import annotations

import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = Path(__file__).with_name("perde_metni_guard.py")
C = KOK / "CryptoHighway"
RENK = C / "Extensions&Enums/Color.swift"
PERDE = C / "NewComponents/Common/ReaderLoadingView.swift"
YAGMUR = C / "View/Main/Pro/MatrixRainView.swift"
BRAND = KOK / "CryptoHighway/Assets.xcassets/Colors/brand.colorset/Contents.json"

M = [
    ("M1 başlık rdlMetin'e döner", "P2", PERDE, ".foregroundStyle(Color.rdlPerdeMetni.opacity(0.92))", ".foregroundStyle(Color.rdlMetin.opacity(0.92))"),
    ("M2 not brandCyan'a döner", "P2", PERDE, ".foregroundStyle(Color.rdlPerdeVurgu.opacity(0.7))", ".foregroundStyle(Color.brandCyan.opacity(0.7))"),
    ("M3 figür varsayılanı brandCyan", "P2", PERDE, "worn?.accent ?? Color.rdlPerdeVurgu", "worn?.accent ?? .brandCyan"),
    ("M4 yağmurun baş harfi rdlMetin", "P2", YAGMUR, ".foregroundColor(Color.rdlPerdeMetni)", ".foregroundColor(Color.rdlMetin)"),
    ("M5 perde temaya göçer", "P2", PERDE, "            Color.black\n                .ignoresSafeArea()", "            Color.rdlZemin\n                .ignoresSafeArea()"),
    ("M6 perde metni temaya bağlanır", "P1", RENK, "static var rdlPerdeMetni: Color { .colorTextDark }",
     "static var rdlPerdeMetni: Color { TemaYonetici.ortak.etkinTema == .pro ? .colorTextDark : Color(hex: TemaYonetici.palet.metin) }"),
    ("M7 perde vurgusu başka asset'e döner", "P1", RENK, "static var rdlPerdeVurgu: Color { .brand }", "static var rdlPerdeVurgu: Color { .brandTunes950 }"),
    ("M8 vurgu asset'i koyulaşır (AA)", "P3", BRAND, '"green" : "0xD4"', '"green" : "0x14"'),
]
KONTROL = [
    ("C1 yorumda rdlMetin sayılmaz", PERDE, ".foregroundStyle(Color.rdlPerdeMetni.opacity(0.92))",
     ".foregroundStyle(Color.rdlPerdeMetni.opacity(0.92)) // eskiden Color.rdlMetin"),
    ("C2 kimlik vurgusu serbest", PERDE, ".foregroundStyle(accent.opacity(0.85))", ".foregroundStyle(accent.opacity(0.85)).tint(Color.readerInk)"),
]


def kos() -> tuple[int, str]:
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    return p.returncode, p.stdout


def main() -> int:
    tutan = 0
    for ad, yasa, dosya, eski, yeni in M + [(a, None, d, e, y) for a, d, e, y in KONTROL]:
        ham = dosya.read_bytes()
        metin = ham.decode("utf-8")
        if metin.count(eski) < 1:
            print(f"🔴 {ad}: çapa yok")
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


# Elle koşum:  python3 tools/numbers/perde_metni_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
