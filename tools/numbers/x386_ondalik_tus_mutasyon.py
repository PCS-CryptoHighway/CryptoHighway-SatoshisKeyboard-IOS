#!/usr/bin/env python3
"""
MUTASYON SINAVI — `x386_ondalik_tus_guard.py` (X386, 2026-11-17)

  M1 · tuş takımı eski sabit virgüle döner (`.text(",")`)                   → O1
  M2 · etiket sabit nokta (`return "."`) — TR'de yanlış                       → O1
  M3 · etiket cihaz yerelinden (`Locale.current.decimalSeparator`)            → O1
  M4 · handleTextTap eski `case ",":` (kimlik dalı ölür)                      → O2
  M5 · paraDili cihaz yerelinden (`Locale.current.identifier`)               → O3
  M6 · başka dosyaya sabit ayraç tuşu girer                                  → O4
  M7 · çekirdekte TR ayracı noktaya döner (`SKParaDili.ondalik`)              → P

Her mutasyon dosyayı GERÇEKTEN değiştirmeli; her koşudan sonra bayt bayt geri konur.
"""
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
U = KOK / "CryptoHighway"
NOBET = KOK / "tools/numbers/x386_ondalik_tus_guard.py"
NUMPAD = U / "NewComponents/Terminal/TerminalNumpad.swift"
LOCALE = U / "Utils/AppLocale.swift"
DOLAR = U / "SK/Cekirdek/SKSanalDolar.swift"
BASKA = U / "NewComponents/Sheets/PriceSheet.swift"
KORUNAN = [NOBET, NUMPAD, LOCALE, DOLAR, BASKA]

MUT = [
    ("M1 sabit virgül", NUMPAD, ".text(Self.ondalikKimlik), .text(\"0\")", ".text(\",\"), .text(\"0\")", "O1"),
    ("M2 sabit nokta", NUMPAD, "if str == Self.ondalikKimlik { return AppLocale.paraDili.ondalik }",
     "if str == Self.ondalikKimlik { return \".\" }", "O1"),
    ("M3 cihaz yereli", NUMPAD, "if str == Self.ondalikKimlik { return AppLocale.paraDili.ondalik }",
     "if str == Self.ondalikKimlik { return Locale.current.decimalSeparator ?? \",\" }", "O1"),
    ("M4 ölü kimlik dalı", NUMPAD, "case Self.ondalikKimlik:", "case \",\":", "O2"),
    ("M5 paraDili cihazdan", LOCALE, "static var paraDili: SKParaDili { SKParaDili(kod: code) }",
     "static var paraDili: SKParaDili { SKParaDili(kod: Locale.current.identifier) }", "O3"),
    ("M6 başka tuş takımı", BASKA, "    private func applyPercent(_ percent: Double) {",
     "    private var tus: KeypadItem { .text(\".\") }\n    private func applyPercent(_ percent: Double) {", "O4"),
    ("M7 TR ayracı nokta", DOLAR, 'var ondalik: String { self == .tr ? "," : "." }',
     'var ondalik: String { self == .tr ? "." : "." }', "P"),
]


def kos():
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, cwd=str(KOK), timeout=900)
    return r.returncode, r.stdout + r.stderr


def main():
    yedek = {p: p.read_bytes() for p in KORUNAN}

    def geri():
        for p, b in yedek.items():
            p.write_bytes(b)

    sonuc = []
    try:
        rc, cikti = kos()
        print(f"TABAN rc={rc} {'🟢' if rc == 0 else '🔴 taban kırmızı — mutasyon anlamsız'}")
        if rc != 0:
            print(cikti)
            return 1
        for ad, p, eski, yeni, iz in MUT:
            t = p.read_text(encoding="utf-8")
            if t.count(eski) != 1:
                print(f"✕ {ad}: çıpa tek değil ({t.count(eski)}) — sınav bayat")
                sonuc.append(False)
                continue
            p.write_text(t.replace(eski, yeni, 1), encoding="utf-8")
            rc, cikti = kos()
            geri()
            yakaladi = rc != 0 and f"{iz} ·" in cikti
            print(f"{'✓' if yakaladi else '✕'} {ad}: rc={rc} iz={iz} {'yakalandı' if yakaladi else 'KAÇTI'}")
            sonuc.append(yakaladi)
    finally:
        geri()
    rc, _ = kos()
    print(f"{'✅' if all(sonuc) and rc == 0 else '🔴'} X386 ONDALIK TUŞ MUTASYON {sum(sonuc)}/{len(sonuc)} · geri yüklemede nöbet "
          f"{'YEŞİL' if rc == 0 else 'KIRMIZI'}")
    return 0 if all(sonuc) and rc == 0 else 1


if __name__ == "__main__":
    raise SystemExit(main())
