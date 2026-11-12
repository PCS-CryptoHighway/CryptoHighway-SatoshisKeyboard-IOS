#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""MUTASYON SINAVI — giris_temasi_guard.py. Kaynağı geçici değiştirir, bayt bayt geri yazar.
⚠ Nöbet değildir, süite paralel girmez; aynı anda kaynak düzenleme ve build yapılmaz.
"""
from __future__ import annotations

import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = Path(__file__).with_name("giris_temasi_guard.py")
C = KOK / "CryptoHighway"
YON = C / "Extensions&Enums/TemaYonetici.swift"
KOOR = C / "Coordinators/AppCoordinator.swift"
SECIM = C / "SK/Kabuk/SKKabukSecimi.swift"
ETKIN = "var etkinTema: SKTema { !girisAkisi && kapsam == .classic ? Self.classicTema : tema }"
AC = "        TemaYonetici.ortak.girisAkisiSec(true)"
KAPA = "        TemaYonetici.ortak.girisAkisiSec(false)"

M = [
    ("M1 etkinTema bayrağı okumaz", "G1", YON, ETKIN, "var etkinTema: SKTema { kapsam == .classic ? Self.classicTema : tema }"),
    ("M2 giriş akışında Pro'ya kilitlenir", "G1", YON, ETKIN, "var etkinTema: SKTema { girisAkisi || kapsam == .classic ? Self.classicTema : tema }"),
    ("M3 startAuthFlow bayrağı açmaz", "G2", KOOR, AC, "        _ = 0"),
    ("M4 startMainFlow bayrağı kapatmaz", "G2", KOOR, KAPA, "        _ = 0"),
    ("M5 Classic teması değişir", "G4", YON, "static let classicTema: SKTema = .pro", "static let classicTema: SKTema = .varsayilan"),
    ("M6 bayrak dışarıdan yazılabilir", "G3", YON, "@Published private(set) var girisAkisi", "@Published var girisAkisi"),
    ("M7 başka dosya bayrağı yazar", "G3", SECIM, "        TemaYonetici.ortak.kapsamSec(yeni)", "        TemaYonetici.ortak.kapsamSec(yeni)\n        TemaYonetici.ortak.girisAkisiSec(false)"),
]
KONTROL = [
    ("C1 yorumdaki çağrı sayılmaz", SECIM, "        TemaYonetici.ortak.kapsamSec(yeni)", "        TemaYonetici.ortak.kapsamSec(yeni)   // girisAkisiSec(false) burada değil"),
    ("C2 startAuthFlow'da ek satır serbest", KOOR, AC, AC + "\n        _ = 0"),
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


# Elle koşum:  python3 tools/numbers/giris_temasi_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
