#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""MUTASYON SINAVI — cukur_rol_guard.py. Kaynağı geçici değiştirir, bayt bayt geri yazar.
⚠ Nöbet değildir, süite paralel girmez; aynı anda kaynak düzenleme.
"""
from __future__ import annotations

import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = Path(__file__).with_name("cukur_rol_guard.py")
C = KOK / "CryptoHighway"
RENK = C / "Extensions&Enums/Color.swift"
TEMA = C / "Extensions&Enums/SKTema.swift"
QUANTUM = C / "View/Main/Forge/QuantumForgeView.swift"
LS = C / "NewComponents/Terminal/LongShortSheet/LongShortSheet.swift"
COIN = C / "View/Main/Terminal/CryptoView.swift"
LFA = C / "Components/LFAGame/LFAPairSelectCard.swift"
ACH = C / "View/Main/Achievements/AchievementsView.swift"

ACIK = "? Color(hex: TemaYonetici.palet.girdi)"
M = [
    ("M1 açıkta siyah α", "Ç1", RENK, ACIK, "? Color.colorBlack.opacity(alfa)"),
    ("M2 Pro dalı paletten", "Ç1", RENK, "TemaYonetici.ortak.etkinTema != .pro && TemaYonetici.palet.cukurOpak",
     "TemaYonetici.palet.cukurOpak"),
    ("M3 Simple çukuru α'lı", "Ç2", TEMA, 'ortu: "FFFFFF", cukurOpak: true,', 'ortu: "FFFFFF", cukurOpak: false,'),
    ("M4 Default çukuru opak", "Ç2", TEMA, 'kart: "0A2230", kartOpaklik: 1, ortu: "000000", cukurOpak: false,',
     'kart: "0A2230", kartOpaklik: 1, ortu: "000000", cukurOpak: true,'),
    ("M5 Simple girdi = kart", "Ç2", TEMA, 'girdi: "EBEBED", cizgi: "000000", cizgiOpaklik: 0.14,\n                           metin: "111111"',
     'girdi: "F4F4F5", cizgi: "000000", cizgiOpaklik: 0.14,\n                           metin: "111111"'),
    ("M6 beyan kutusu siyaha döner", "Ç3", QUANTUM, ".fill(Color.rdlCukur(0.15))", ".fill(.colorBlack.opacity(0.15))"),
    ("M7 LongShort siyaha döner", "Ç3", LS, ".foregroundStyle(Color.rdlCukur(0.2))", ".foregroundStyle(.colorBlack.opacity(0.2))"),
    ("M8 ekran paleti doğrudan okur", "Ç4", ACH, ".fill(Color.rdlCukur(0.25))",
     ".fill(TemaYonetici.palet.cukurOpak ? Color.rdlCukur(0.25) : Color.rdlCukur(0.25))"),
    ("M9 coin seçimi ✓'sız", "Ç5", COIN, 'Image(systemName: "checkmark")\n                                    .font(.system(size: normalize(14), weight: .semibold))\n                                    .foregroundStyle(Color.brandCyan)',
     'Image(systemName: "circle")\n                                    .font(.system(size: normalize(14), weight: .semibold))\n                                    .foregroundStyle(Color.brandCyan)'),
    ("M10 LFA seçimi kenarsız", "Ç5", LFA, "strokeBorder(accent.opacity(currentMode == mode ? 0.4 : 0)",
     "strokeBorder(accent.opacity(0)"),
    ("M11 yeni α-yalnız seçim", "Ç5", ACH, ".fill(Color.rdlCukur(0.25))", ".fill(Color.rdlCukur(isOn ? 0.4 : 0.25))"),
    ("M12 Simple soluk açılır", "Ç6", TEMA, 'girdi: "EBEBED", cizgi: "000000", cizgiOpaklik: 0.14,\n                           metin: "111111", soluk: "', None),
    ("M13 Simple kart koyulur", "Ç6", TEMA, 'return SKPalet(zemin: "FFFFFF", kart: "F4F4F5", kartOpaklik: 1, ortu: "FFFFFF", cukurOpak: true,',
     'return SKPalet(zemin: "FFFFFF", kart: "D0D0D0", kartOpaklik: 1, ortu: "FFFFFF", cukurOpak: true,'),
]
KONTROL = [
    ("C1 yorumda siyah çukur sayılmaz", ACH, ".fill(Color.rdlCukur(0.25))", ".fill(Color.rdlCukur(0.25)) // eskiden .colorBlack.opacity(0.25)"),
    ("C2 bilinen seçimde α koşulu serbest", COIN, ".fill(Color.rdlCukur(0.2))", ".fill(Color.rdlCukur(selectedCoin == coin.symbol ? 0.3 : 0.2))"),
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
        if yeni is None:  # M12: Simple'ın soluk değerini açık griye çevir (çapa değerden bağımsız)
            i = metin.index(eski) + len(eski)
            yeni_metin = metin[:i] + "9A9A9A" + metin[i + 6:]
        else:
            yeni_metin = metin.replace(eski, yeni, 1)
        try:
            dosya.write_text(yeni_metin, encoding="utf-8")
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


# Elle koşum:  python3 tools/numbers/cukur_rol_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
