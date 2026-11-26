#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""MUTASYON SINAVI — golge_rol_guard.py. Kaynağı geçici değiştirir, bayt bayt geri yazar.
⚠ Nöbet değildir, süite paralel girmez; aynı anda kaynak düzenleme.
"""
from __future__ import annotations

import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = Path(__file__).with_name("golge_rol_guard.py")
C = KOK / "CryptoHighway"
RENK = C / "Extensions&Enums/Color.swift"
TEMA = C / "Extensions&Enums/SKTema.swift"
TOST = C / "NewComponents/Common/ToastMessageView.swift"
PULSE = C / "NewComponents/Pulse/PulseKit.swift"
ODAK = C / "Components/LFAGame/FocusChamberEnvironment.swift"
CEK = C / "SK/Kabuk/SKCekmece.swift"
TIER = C / "Components/Common/TierFrameView.swift"

M = [
    ("M1 Pro dalı oranlı", "G1", RENK, "? Color.colorBlack.opacity(alfa)\n            : Color.colorBlack.opacity(alfa * TemaYonetici.palet.golgeOrani)",
     "? Color.colorBlack.opacity(alfa * TemaYonetici.palet.golgeOrani)\n            : Color.colorBlack.opacity(alfa * TemaYonetici.palet.golgeOrani)"),
    ("M2 açıkta oran yok", "G1", RENK, "opacity(alfa * TemaYonetici.palet.golgeOrani)", "opacity(alfa)"),
    ("M3 Simple oranı 1", "G2", TEMA, 'ortu: "FFFFFF", cukurOpak: true, golgeOrani: 0.27,', 'ortu: "FFFFFF", cukurOpak: true, golgeOrani: 1,'),
    ("M4 Default oranı açık", "G2", TEMA, 'kart: "0A2230", kartOpaklik: 1, ortu: "000000", cukurOpak: false, golgeOrani: 1,',
     'kart: "0A2230", kartOpaklik: 1, ortu: "000000", cukurOpak: false, golgeOrani: 0.27,'),
    ("M5 tost gölgesi siyaha döner", "G3", TOST, ".shadow(color: Color.rdlGolge(0.30)", ".shadow(color: .black.opacity(0.30)"),
    ("M6 kabuk kenarı siyaha döner", "G3", RENK, "                                    Color.rdlGolge(0.35),", "                                    .black.opacity(0.35),"),
    ("M7 ateş parçacığı siyaha karışır", "G3", PULSE, ".mixCompat(with: Color.rdlGolge(1),", ".mixCompat(with: .black,"),
    ("M8 ekran paleti doğrudan okur", "G4", TOST, ".shadow(color: Color.rdlGolge(0.30)", ".shadow(color: Color.rdlGolge(0.30 * TemaYonetici.palet.golgeOrani)"),
    ("M9 odak vinyeti açıkta koyulur", "G5", ODAK, "Color.rdlGolge(acik ? 0.22 : 0.42)", "Color.rdlGolge(acik ? 0.42 : 0.42)"),
    ("M10 çekmece paneli zemine döner", "G6", CEK, "Color.rdlOrtuPaneli.ignoresSafeArea()", "Color.rdlZemin.ignoresSafeArea()"),
    ("M11 örtü paneli açıkta zemin", "G6", RENK, "TemaYonetici.ortak.etkinTema.acik ? Color(hex: TemaYonetici.palet.kart) : rdlZemin",
     "TemaYonetici.ortak.etkinTema.acik ? rdlZemin : rdlZemin"),
    # M12 çapası 302daaa87 (X127-5) `kazima` alanı eklenince taşındı (#516).
    ("M12 Focus kartı örtüyle aynı", "G6", TEMA, 'return SKPalet(zemin: "FFFFFF", kart: "F4F4F5", kartOpaklik: 1, ortu: "FFFFFF", cukurOpak: true, golgeOrani: 0.27, kazima: "FFFFFF",\n                           girdi: "EBEBED", cizgi: "000000", cizgiOpaklik: 0.14,\n                           metin: "111111", soluk: "6A6A6A", vurgu: "111111",\n                           kazanc: "2B2B2B"',
     'return SKPalet(zemin: "FFFFFF", kart: "FFFFFF", kartOpaklik: 1, ortu: "FFFFFF", cukurOpak: true, golgeOrani: 0.27, kazima: "FFFFFF",\n                           girdi: "EBEBED", cizgi: "000000", cizgiOpaklik: 0.14,\n                           metin: "111111", soluk: "6A6A6A", vurgu: "111111",\n                           kazanc: "2B2B2B"'),
]
KONTROL = [
    ("C1 yorumda siyah gölge sayılmaz", TOST, ".shadow(color: Color.rdlGolge(0.30)", "// eskiden .shadow(color: .black.opacity(0.30))\n            .shadow(color: Color.rdlGolge(0.30)"),
    ("C2 beyaz parıltı başka rol", TIER, "colors: [.white.opacity(0.35), .clear, Color.rdlGolge(0.45)]", "colors: [.white.opacity(0.4), .clear, Color.rdlGolge(0.45)]"),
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


# Elle koşum:  python3 tools/numbers/golge_rol_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
