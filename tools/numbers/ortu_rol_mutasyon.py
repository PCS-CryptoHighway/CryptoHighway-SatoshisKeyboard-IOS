#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""MUTASYON SINAVI — ortu_rol_guard.py. Kaynağı geçici değiştirir, bayt bayt geri yazar.
⚠ Nöbet değildir, süite paralel girmez; aynı anda kaynak düzenleme.
"""
from __future__ import annotations

import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = Path(__file__).with_name("ortu_rol_guard.py")
C = KOK / "CryptoHighway"
RENK = C / "Extensions&Enums/Color.swift"
TEMA = C / "Extensions&Enums/SKTema.swift"
CEK = C / "SK/Kabuk/SKCekmece.swift"
BILGI = C / "SK/Bilgi/SKBilgiSayfasi.swift"
BILDIRIM = C / "Components/Settings/NotificationsSettingsView.swift"
SANDIK = C / "SK/Paket/SKSandik.swift"
DROP = C / "Components/Animations/ItemDropPopup.swift"
DENEME = C / "SK/Rehber/SKDenemeToreni.swift"

TOKEN = "etkinTema == .pro ? .colorBlack : Color(hex: TemaYonetici.palet.ortu)"
M = [
    ("M1 Pro dalı paletten", "O1", RENK, TOKEN, "etkinTema == .pro ? Color(hex: TemaYonetici.palet.ortu) : Color(hex: TemaYonetici.palet.ortu)"),
    ("M2 açık temada siyah", "O1", RENK, TOKEN, "etkinTema == .pro ? .colorBlack : .colorBlack"),
    ("M3 Simple örtüsü siyah", "O2", TEMA, 'kartOpaklik: 1, ortu: "FFFFFF",', 'kartOpaklik: 1, ortu: "000000",'),
    ("M4 Pro örtüsü beyaz", "O2", TEMA, 'kartOpaklik: 0.2, ortu: "000000",', 'kartOpaklik: 0.2, ortu: "FFFFFF",'),
    ("M5 Default örtüsü renkli", "O2", TEMA, 'kart: "0A2230", kartOpaklik: 1, ortu: "000000",', 'kart: "0A2230", kartOpaklik: 1, ortu: "020F16",'),
    ("M6 çekmece siyaha döner", "O3", CEK, "Color.rdlOrtu.opacity(0.4)", "Color.black.opacity(0.4)"),
    ("M7 ⓘ sayfası asset siyahı", "O3", BILGI, "Color.rdlOrtu.opacity(0.4)", "Color.colorBlack.opacity(0.4)"),
    ("M8 Bildirimler siyaha döner", "O3", BILDIRIM, "Color.rdlOrtu.opacity(0.55)", "Color.colorBlack.opacity(0.55)"),
    ("M9 ekran paleti doğrudan okur", "O4", CEK, "Color.rdlOrtu.opacity(0.4)", "Color.rdlOrtu.opacity(0.4).overlay(Color(hex: TemaYonetici.palet.ortu))"),
    ("M10 perde örtüye göçer", "O5", SANDIK, "Color.black.opacity(0.90)", "Color.rdlOrtu.opacity(0.90)"),
    ("M11 bitiş sineması siyaha döner", "O3", DENEME, "[Color.rdlOrtu.opacity(0.4), Color.rdlOrtu.opacity(0.92), Color.rdlOrtu]",
     "[Color.black.opacity(0.4), Color.black.opacity(0.92), Color.black]"),
    ("M12 tören perdesi örtüye göçer", "O5", DENEME, "Color.black.opacity(0.92).ignoresSafeArea()", "Color.rdlOrtu.opacity(0.92).ignoresSafeArea()"),
    ("M13 bilinmeyen dosyada örtü", "O3", DROP, ".shadow(color: Color.rdlGolge(0.3), radius: 8, y: 2)", ".shadow(color: Color.rdlOrtu.opacity(0.3), radius: 8, y: 2)"),
]
KONTROL = [
    ("C1 yorumda siyah örtü sayılmaz", CEK, "Color.rdlOrtu.opacity(0.4)", "Color.rdlOrtu.opacity(0.4) // eskiden Color.black.opacity(0.4)"),
    ("C2 yorumda palet okuması sayılmaz", CEK, "Color.rdlOrtu.opacity(0.4)", "Color.rdlOrtu.opacity(0.4) // TemaYonetici.palet.ortu"),
    ("C3 gölge siyahı başka rol", DROP, ".shadow(color: Color.rdlGolge(0.3), radius: 8, y: 2)", ".shadow(color: Color.rdlGolge(0.3), radius: 8, y: 2)\n                .shadow(color: .black.opacity(0.2), radius: 4, y: 1)"),
    ("C4 örtü paneli örtü sayılmaz", CEK, "Color.rdlOrtuPaneli.ignoresSafeArea()", "Color.rdlOrtuPaneli.ignoresSafeArea().overlay(Color.rdlOrtuPaneli)"),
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


# Elle koşum:  python3 tools/numbers/ortu_rol_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
