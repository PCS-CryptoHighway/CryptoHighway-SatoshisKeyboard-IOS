#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""MUTASYON SINAVI — vurgu_ustu_metin_guard.py. Kaynağı geçici değiştirir, bayt bayt geri yazar.
⚠ Nöbet değildir, süite paralel girmez; aynı anda kaynak düzenleme.
"""
from __future__ import annotations

import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = Path(__file__).with_name("vurgu_ustu_metin_guard.py")
C = KOK / "CryptoHighway"
RENK = C / "Extensions&Enums/Color.swift"
TEMA = C / "Extensions&Enums/SKTema.swift"
COIN = C / "View/Main/Pro/CoinDetailView.swift"
TRUE = C / "Components/Signal/TruePositionCard.swift"
GRAF = C / "Components/Settings/GraphicsSettingsView.swift"
VITR = C / "SK/Bilesen/SKTusVitrini.swift"

M = [
    ("M1 Pro dalı inkOnAccent", "V1", RENK, "etkinTema == .pro ? .colorBlack : inkOnAccent", "etkinTema == .pro ? inkOnAccent : inkOnAccent"),
    ("M2 açık temada siyah", "V1", RENK, "etkinTema == .pro ? .colorBlack : inkOnAccent", "etkinTema == .pro ? .colorBlack : .colorBlack"),
    ("M3 CTA siyah yazı geri", "V2", COIN, "textColor: Color.rdlVurguUstuMetin,", "textColor: .colorBlack,"),
    ("M4 gövde kurucuyu atlar", "V2", COIN, "Self.tradeDugmesi {", "CoinDetailView.tradeDugmesiEski {"),
    ("M5 Execute yazısı siyah", "V2", TRUE, "isExecuteBlocked ? Color.rdlVurguUstuMetin.opacity(0.5) : Color.rdlVurguUstuMetin)", "isExecuteBlocked ? Color.rdlVurguUstuMetin.opacity(0.5) : .colorBlack)"),
    ("M6 ▶ şablonsuz", "V2", TRUE, "                                .renderingMode(.template)\n", ""),
    ("M7 Grafik hap yazısı siyah", "V2", GRAF, "on ? Color.rdlVurguUstuMetin", "on ? Color.black"),
    ("M8 Execute zemini brand", "V3", TRUE, "isExecuteBlocked ? Color.rdlVurgu.opacity(0.4) : Color.rdlVurgu)", "isExecuteBlocked ? .brand.opacity(0.4) : .brand)"),
    ("M9 hap dolgusu brand", "V3", GRAF, ".fill(on ? Color.rdlVurgu :", ".fill(on ? Color.brand :"),
    ("M10 Simple vurgu üstü siyah", "V4", TEMA, 'kazanc: "0F9D6E", veri: "0F9D6E", zarar: "C23A33",\n                           amber: "4A4A4A", kor: "1F1F1F", menekse: "3A3A3A",\n                           vurguUstu: "FFFFFF")',
     'kazanc: "0F9D6E", veri: "0F9D6E", zarar: "C23A33",\n                           amber: "4A4A4A", kor: "1F1F1F", menekse: "3A3A3A",\n                           vurguUstu: "000000")'),
    ("M11 vitrin elle CTA", "V5", VITR, "CoinDetailView.tradeDugmesi {}", "CustomButton(title: \"Trade\", bgColor: Color.rdlVurgu, textColor: Color.rdlVurguUstuMetin) {}"),
]
KONTROL = [
    ("C1 yorumda siyah sayılmaz", TRUE, "struct TruePositionCard: View {", "struct TruePositionCard: View {\n    // eskiden .foregroundStyle(.colorBlack) idi"),
    # C2 çapası ed0069c76 (X95 T3) tint `.brand` → `Color.rdlVurgu` olunca taşındı; kontrol aynı: Grafik dosyasında hap dışı rolde `.brand` serbest (#516).
    ("C2 başka rolde brand serbest", GRAF, "                .tint(Color.rdlVurgu)\n", "                .tint(Color.rdlVurgu)\n                .foregroundStyle(.brand)\n"),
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


# Elle koşum:  python3 tools/numbers/vurgu_ustu_metin_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
