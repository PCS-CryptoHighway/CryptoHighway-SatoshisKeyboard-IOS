#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — işaretsiz yüzde tek biçimleyici (P08 KUYRUK #5) nöbeti gerçekten görüyor mu

Her mutant bir yasayı bozar (ikinci kopya · kablo/hane · bayt); `sk_yuzde_tek_guard` onunla ölmek zorundadır
(çıkış 1). Kaynak ağacın GEÇİCİ kopyası bozulur, nöbet `SK_TRAIN_KOK=<kopya>` ile koşar. Depoya YAZILMAZ.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/sk_yuzde_tek_guard.py"
EV = "CryptoHighway/SK/Cekirdek/SKSayi.swift"
KB = "CryptoHighway/SK/Train/SKKalipKarnesi.swift"
P08 = "CryptoHighway/SK/Train/SKP08Karnesi.swift"
P07 = "CryptoHighway/SK/Train/SKP07Karnesi.swift"
KAR = "CryptoHighway/SK/Train/SKKarne.swift"
P03 = "CryptoHighway/SK/Train/SKP03Parcalari.swift"
P05 = "CryptoHighway/SK/Train/SKP05Parcalari.swift"
DEF = "CryptoHighway/SK/Train/SKDefterSunum.swift"
SIN = "CryptoHighway/SK/Train/Kalip/SKKalipSinyal.swift"
TPS = "CryptoHighway/Components/CryptoMarket/TpSlPosition.swift"
PRV = "CryptoHighway/Components/Proving/ProvingLedgerView.swift"
KAN = "CryptoHighway/Extensions&Enums/KanonikYuzde.swift"
TRS = "CryptoHighway/Localization/tr.lproj/Localizable.strings"

MUTANTLAR = [
    # ── A · ikinci kopya ──
    ("M1 KB kopyası geri döner", KB, "    static func yuzde(_ p: Double) -> String { SKSayi.yuzdeIsaretsiz(p, dil: dil, hane: 2) }",
     '    static func yuzde(_ p: Double) -> String {\n        let g = SKSayi.sayi(p, hane: 2, dil: dil)\n        return dil == .tr ? "%" + g : g + "%"\n    }'),
    ("M2 Defter kopyası geri döner", DEF, "        SKSayi.yuzdeYeri(sayiMetni, dil: dil)", '        dil == .tr ? "%" + sayiMetni : sayiMetni + "%"'),
    ("M3 Proving kopyası geri döner", PRV, '        let dil = AppLocale.paraDili\n        return SKSayi.yuzdeYeri(dil == .tr ? s.replacingOccurrences(of: ".", with: ",") : s, dil: dil)',
     '        return AppLocale.paraDili == .tr ? "%" + s.replacingOccurrences(of: ".", with: ",") : s + "%"'),
    ("M4 yeni dosyada beşinci kopya", KAN, "enum KanonikYuzde {",
     'enum YeniYuzde { static func m(_ g: String, _ tr: Bool) -> String { tr ? "%" + g : g + "%" } }\n\nenum KanonikYuzde {'),
    ("M5 Sinyal kopyası geri döner", SIN, "        SKSayi.yuzdeIsaretsiz(r, dil: AppLocale.paraDili, hane: 0...1)   // `ondalik` ile aynı hane",
     '        let dil = AppLocale.paraDili\n        return dil == .tr ? "%" + ondalik(r, dil) : ondalik(r, dil) + "%"'),
    ("M6 ev gövdesi başka kurala döner", EV, "        yuzdeYeri(sayi(p, hane: hane, dil: dil), dil: dil)",
     "        yuzdeYeri(sayi(p, hane: hane, dil: dil, isaretli: true), dil: dil)"),
    # ── B · kablo / hane ──
    ("M7 cümle hanesi sabit 2", KAR, 'case "yuzde": return SKSayi.yuzdeIsaretsiz(n, dil: dil, hane: h)',
     'case "yuzde": return SKSayi.yuzdeIsaretsiz(n, dil: dil, hane: 2)'),
    ("M8 P03 magnitude düşer", P03, "SKSayi.yuzdeIsaretsiz(p.magnitude, dil: dil, hane: hane)", "SKSayi.yuzdeIsaretsiz(p, dil: dil, hane: hane)"),
    ("M9 P03 sonlu guard'ı düşer", P03, '        guard p.isFinite else { return "—" }\n        return SKSayi.yuzdeIsaretsiz(p.magnitude',
     "        return SKSayi.yuzdeIsaretsiz(p.magnitude"),
    ("M10 TP/SL hanesi 2 : 2", TPS, "hane: pct < 0.01 ? 4 : 2)", "hane: 2)"),
    ("M11 sinyal hanesi 0...2", SIN, "hane: 0...1)   // `ondalik`", "hane: 0...2)   // `ondalik`"),
    ("M12 P05 bps'e döner", P05, "Text(verbatim: SKSayi.yuzdeIsaretsiz(p, dil: dil, hane: 0))", "Text(verbatim: SKSayi.bps(p * 100, dil: dil, hane: 0...0))"),
    ("M13 P08 karne hanesi sabit", P08, "        SKSayi.yuzdeIsaretsiz(p, dil: dil, hane: hane)\n    }\n\n    private static func nesne",
     "        SKSayi.yuzdeIsaretsiz(p, dil: dil)\n    }\n\n    private static func nesne"),
    ("M14 P07 karne yuzde işaretli", P07, "        SKSayi.yuzdeIsaretsiz(p, dil: dil, hane: hane)", "        SKSayi.yuzde(p, dil: dil, hane: hane)"),
    # ── C · bayt ──
    ("M15 TR'de % sona", EV, '        return dil == .tr ? "%" + govde : govde + "%"\n    }\n\n    // ═══ KISA ADET',   # X368: çapa X224 (KISA ADET bloğu araya girdi) sonrası bayattı
     '        return dil == .tr ? govde + "%" : govde + "%"\n    }\n\n    // ═══ KISA ADET'),
    ("M16 Int hane aralığı kayar", EV, "        yuzdeIsaretsiz(p, dil: dil, hane: hane...hane)", "        yuzdeIsaretsiz(p, dil: dil, hane: 0...hane)"),
    ("M17 sonlu değilse eski «—%» (X368 öncesi)", EV, "    public static func yuzdeIsaretsiz(_ p: Double, dil: SKParaDili, hane: Int = 2) -> String {\n",
     '    public static func yuzdeIsaretsiz(_ p: Double, dil: SKParaDili, hane: Int = 2) -> String {\n        guard p.isFinite else { return dil == .tr ? "%—" : "—%" }\n'),
    # ── D · TR eksi kanonik `-%` (sk-yuzde-isaret) ──
    ("M18 yuzdeYeri eksi dalı düşer", EV, '        if govde.hasPrefix("-") { return "-" + yuzdeYeri(String(govde.dropFirst()), dil: dil) }\n', ""),
    ("M19 eksi % ardına döner", EV, 'return "-" + yuzdeYeri(String(govde.dropFirst()), dil: dil)', 'return dil == .tr ? "%" + govde : govde + "%"'),
    # ── X368 · bilinmeyen gövde `%` almaz ──
    ("M21 yuzdeYeri «—»ya % ekler (X368 kusuru)", EV, '        if govde == "—" { return govde }\n', ""),
    ("M22 yuzdeYeri «—» dalı yalnız TR", EV, 'if govde == "—" { return govde }', 'if govde == "—" && dil == .tr { return govde }'),
    ("M20 TR katalog değerinde %-", TRS, '"sk.train.p02.seferBitti" = "', '"sk.train.p02.seferBitti" = "%%-1 '),
]


def kopya(td: Path) -> None:
    shutil.copytree(KOK / "CryptoHighway/SK", td / "CryptoHighway/SK")
    for rel in ("Components/CryptoMarket/TpSlPosition.swift", "Components/Proving/ProvingLedgerView.swift",
                "Extensions&Enums/SymbolFormatting.swift", "Extensions&Enums/KanonikYuzde.swift", "Utils/BuyukHarf.swift",
                "Localization/tr.lproj/Localizable.strings"):
        (td / "CryptoHighway" / rel).parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(KOK / "CryptoHighway" / rel, td / "CryptoHighway" / rel)


def kos(td: Path) -> int:
    env = {**os.environ, "SK_TRAIN_KOK": str(td)}
    return subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env).returncode


def main() -> int:
    kotu = 0
    with tempfile.TemporaryDirectory() as t:
        td = Path(t)
        kopya(td)
        r = kos(td)
        print(f"{'✅' if r == 0 else '🔴'} kontrol (bozulmamış kopya) → çıkış {r}")
        kotu += r != 0
        for ad, dosya, eski, yeni in MUTANTLAR:
            p = td / dosya
            asil = p.read_text(encoding="utf-8")
            if asil.count(eski) != 1:
                print(f"🔴 {ad}: ÇAPA {asil.count(eski)} (1 olmalı)")
                kotu += 1
                continue
            try:
                p.write_text(asil.replace(eski, yeni, 1), encoding="utf-8")
                r = kos(td)
            finally:
                p.write_text(asil, encoding="utf-8")
            print(f"{'✅' if r == 1 else '🔴'} {ad} → çıkış {r}")
            kotu += r != 1
    print(f"{'✅' if kotu == 0 else '🔴'} MUTASYON {len(MUTANTLAR) + 1 - kotu}/{len(MUTANTLAR) + 1}")
    return 1 if kotu else 0


# Mutasyon betiği nöbet DEĞİL (süit keşif desenini taşımaz). Elle koşum: python3 tools/numbers/sk_yuzde_tek_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
