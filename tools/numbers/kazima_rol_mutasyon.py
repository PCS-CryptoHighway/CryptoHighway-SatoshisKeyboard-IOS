#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""MUTASYON SINAVI — kazima_rol_guard.py. Kaynağı geçici değiştirir, bayt bayt geri yazar.
⚠ Nöbet değildir, süite paralel girmez; aynı anda kaynak düzenleme.
"""
from __future__ import annotations

import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = Path(__file__).with_name("kazima_rol_guard.py")
C = KOK / "CryptoHighway"
RENK = C / "Extensions&Enums/Color.swift"
TEMA = C / "Extensions&Enums/SKTema.swift"
VIP = C / "View/Main/VIP/VIPStatusView.swift"
HERO = C / "NewComponents/Activity/CharacterHeroCard.swift"
YILDIZ = C / "Components/Common/ItemIcon.swift"
LFA = C / "View/Main/Game/LFAPlayView.swift"
TUS = C / "Components/Signal/LFAButton.swift"
OKUR = C / "NewComponents/Common/ReaderLoadingView.swift"

TOKEN = "? Color.colorBlack.opacity(alfa)\n            : Color(hex: TemaYonetici.palet.kazima).opacity(alfa)"
M = [
    ("M1 Pro dalı paletten", "K1", RENK, TOKEN, "? Color(hex: TemaYonetici.palet.kazima).opacity(alfa)\n            : Color(hex: TemaYonetici.palet.kazima).opacity(alfa)"),
    ("M2 açıkta siyah", "K1", RENK, TOKEN, "? Color.colorBlack.opacity(alfa)\n            : Color.colorBlack.opacity(alfa)"),
    ("M3 Simple kazıması siyah", "K2", TEMA, 'golgeOrani: 0.27, kazima: "FFFFFF",', 'golgeOrani: 0.27, kazima: "000000",'),
    ("M4 Default kazıması beyaz", "K2", TEMA, 'kart: "0A2230", kartOpaklik: 1, ortu: "000000", cukurOpak: false, golgeOrani: 1, kazima: "000000",',
     'kart: "0A2230", kartOpaklik: 1, ortu: "000000", cukurOpak: false, golgeOrani: 1, kazima: "FFFFFF",'),
    ("M5 VIP oyması siyaha döner", "K3", VIP, ".foregroundStyle(Color.rdlKazima(0.55))", ".foregroundStyle(Color.black.opacity(0.55))"),
    ("M6 yıldız halesi siyaha döner", "K3", YILDIZ, ".shadow(color: Color.rdlKazima(0.9), radius: 1)", ".shadow(color: .black.opacity(0.9), radius: 1)"),
    ("M7 ekran paleti doğrudan okur", "K4", HERO, "Text(deed.value).foregroundStyle(Color.rdlKazima(0.5))",
     "Text(deed.value).foregroundStyle(Color(hex: TemaYonetici.palet.kazima).opacity(0.5))"),
    ("M8 LFA rakam konturu kazımaya göçer", "K5", LFA, ".shadow(color: .black, radius: 0, x: 1, y: 0)", ".shadow(color: Color.rdlKazima(1), radius: 0, x: 1, y: 0)"),
    ("M9 kombo konturu kazımaya göçer", "K5", TUS, ".shadow(color: .black.opacity(0.5), radius: 1)", ".shadow(color: Color.rdlKazima(0.5), radius: 1)"),
    ("M10 perde sahnesi kazımaya göçer", "K5", OKUR, ".shadow(color: .black.opacity(0.9), radius: 4)", ".shadow(color: Color.rdlKazima(0.9), radius: 4)"),
    ("M11 oymanın üstü sabit renk", "K6", VIP, "Text(text)\n                .foregroundStyle(Color.rdlMetin)", "Text(text)\n                .foregroundStyle(Color.white)"),
    ("M12 yıldız sabit altın", "K6", YILDIZ, ".foregroundStyle(Color.rdlAltinMetin)", ".foregroundStyle(Color.brandGold)"),
]
KONTROL = [
    ("C1 yorumda siyah oyma sayılmaz", VIP, ".foregroundStyle(Color.rdlKazima(0.55))", ".foregroundStyle(Color.rdlKazima(0.55)) // eskiden Color.black.opacity(0.55)"),
    ("C2 kontur dosyasında başka gölge serbest", LFA, ".shadow(color: .black, radius: 0, x: 0, y: -1)", ".shadow(color: .black, radius: 0, x: 0, y: -1)\n                .shadow(color: .clear, radius: 0)"),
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


# Elle koşum:  python3 tools/numbers/kazima_rol_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
