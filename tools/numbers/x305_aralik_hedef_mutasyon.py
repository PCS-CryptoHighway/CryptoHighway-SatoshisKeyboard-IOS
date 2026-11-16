#!/usr/bin/env python3
"""X305 ARALIK ÇİPİ DOKUNMA ALANI — mutasyon koşusu (2026-11-15) · tools/numbers/x305_aralik_hedef_guard.py

`CryptoHighway`nin GEÇİCİ kopyası bozulur; nöbet `SK_X305_KOK=<kopya>` ile koşar ve beklenen yasayla KIRMIZI olmalı.
KONTROL yeşil kalır. Depoya YAZILMAZ. Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x305_aralik_hedef_guard.py"
TUS = "CryptoHighway/Components/CryptoMarket/TimeButtons.swift"
SAYFA = "CryptoHighway/Components/CryptoMarket/IntervalsSheet.swift"
SEKIL6 = "                                .contentShape(RoundedRectangle(cornerRadius: normalize(6)))\n"

MUTANTLAR = [
    ("M1 eski hâl: TimeButtons dokunma şekli yok", TUS, SEKIL6, "", "R1"),
    ("M2 dokunma şekli yalnız yazıya (kenar boşluğundan önce)", TUS,
     "                                    Self.cipYazisi(Text(displayLabel(for: time)), secili: selectedTime == time)\n",
     "                                    Self.cipYazisi(Text(displayLabel(for: time)), secili: selectedTime == time)\n" + SEKIL6, "R1"),
    ("M3 şekil yorumda kalır", TUS, SEKIL6, "                                // .contentShape(RoundedRectangle(cornerRadius: normalize(6)))\n", "R1"),
    ("M4 zemin köşesi şekilden ayrılır", TUS, "                                            RoundedRectangle(cornerRadius: normalize(6))\n                                                .foregroundStyle(selectedTime",
     "                                            RoundedRectangle(cornerRadius: normalize(10))\n                                                .foregroundStyle(selectedTime", "R1"),
    ("M5 eski hâl: IntervalsSheet içi dokunulmaz", SAYFA, "                            .contentShape(RoundedRectangle(cornerRadius: normalize(8)))\n", "", "R2"),
    ("M6 IntervalsSheet şekli dokunuştan sonra", SAYFA,
     "                            .contentShape(RoundedRectangle(cornerRadius: normalize(8)))\n                            // K163 (a)",
     "                            // K163 (a)", "R2"),
    ("M7 başka dosyada aralık çipi doğar", "CryptoHighway/NewComponents/Crypto/CoinIconView.swift",
     "    var body: some View {\n", "    var body: some View {\n        let _ = MarketIntervals.bilinen\n", "R3"),
    # K163 (a)+(b)
    ("M8 hücre yok (eski 24 × 16)", TUS, "                                        .frame(minWidth: RDLOlcu.dokunmaTabani, minHeight: RDLOlcu.dokunmaTabani)\n", "", "R4"),
    ("M9 hücre ölçekli", TUS, ".frame(minWidth: RDLOlcu.dokunmaTabani, minHeight: RDLOlcu.dokunmaTabani)",
     ".frame(minWidth: normalize(RDLOlcu.dokunmaTabani), minHeight: normalize(RDLOlcu.dokunmaTabani))", "R4"),
    ("M10 hücre dokunulmaz (şekil yok)", TUS,
     "                                        .contentShape(Rectangle())\n                                }", "                                }", "R4"),
    ("M11 kaydırma çip boyunda kalır", TUS, "                    .frame(height: RDLOlcu.dokunmaTabani)\n", "", "R4"),
    ("M12 çip hücrede ortalanmaz", TUS, "                                        .offset(y: -kayma)\n", "", "R4"),
    ("M13 satır yükselmez", TUS, "{ max(cipBoyu, hucre - komsuPayi.ust - komsuPayi.alt) }", "{ cipBoyu }", "R5"),
    ("M14 kayma sınırsız", TUS, "return min(max(0, enAz), enCok)", "return max(0, enAz)", "R5"),
    ("M15 ilk çip kayar", TUS, "                    .padding(.leading, -ilkTasma)\n", "", "R5"),
    ("M16 Market boşluğu yazmaz", "CryptoHighway/View/Main/Market/Market.swift",
     ",\n                    komsuPayi: AralikKomsuPayi(ust: normalizeHeight(32), alt: normalizeHeight(6))\n", "\n", "R5"),
    ("M17 Pro (CryptoView) boşluğu yazmaz", "CryptoHighway/View/Main/Terminal/CryptoView.swift",
     "komsuPayi: AralikKomsuPayi(ust: normalizeHeight(8), alt: normalizeHeight(8))", "komsuPayi: .yok", "R5"),
    ("M18 TimeSelect geçirmez", "CryptoHighway/NewComponents/Crypto/TimeSelect.swift", ", komsuPayi: komsuPayi)", ")", "R5"),
    ("M19 IntervalsSheet hücresi yok", SAYFA, "                            .padding(.vertical, -Self.hucreTasmasi)\n", "", "R6"),
    ("M20 IntervalsSheet taşma bayat", SAYFA, "(RDLOlcu.dokunmaTabani - normalizeWidth(40)) / 2", "(RDLOlcu.dokunmaTabani - normalizeWidth(36)) / 2", "R6"),
    ("KONTROL yorum satırı", TUS, "struct TimeButtons: View {\n", "struct TimeButtons: View {\n    // kontrol\n", None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X305_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=600)
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-x305-mut-") as d:
        kopya = Path(d)
        shutil.copytree(KOK / "CryptoHighway", kopya / "CryptoHighway",
                        ignore=shutil.ignore_patterns("*.xcassets", "*.png", "*.json", "*.ttf", "*.otf", "*.strings"))
        k, c = kos(kopya)
        print(f"M0 temiz kopya exit={k}  {c.splitlines()[-1][:110] if c else ''}")
        if k != 0:
            print(c)
            return 1
        for ad, dosya, eski, yeni, beklenen in MUTANTLAR:
            p = kopya / dosya
            t = p.read_text(encoding="utf-8")
            if eski not in t:
                print(f"🔴 {ad}: çapa yok ({dosya})")
                continue
            p.write_text(t.replace(eski, yeni, 1), encoding="utf-8")
            k, c = kos(kopya)
            p.write_text(t, encoding="utf-8")
            son = c.splitlines()[-1][:100] if c else ""
            if beklenen is None:
                ok = k == 0
            else:
                ok = k != 0 and any(l.strip().startswith(beklenen + " ") for l in c.splitlines())
            tamam += ok
            print(f"{'✅' if ok else '🔴'} {ad} → exit={k} {('(' + beklenen + ')') if beklenen else '(kontrol)'} {son}")
    print(f"TOPLAM {tamam}/{len(MUTANTLAR)}")
    return 0 if tamam == len(MUTANTLAR) else 1


if __name__ == "__main__":
    raise SystemExit(main())
