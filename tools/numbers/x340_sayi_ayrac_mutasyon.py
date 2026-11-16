"""X340 SAYI AYRACI — mutasyon koşusu (2026-11-16) · tools/numbers/x340_sayi_ayrac_guard.py

`CryptoHighway`nin GEÇİCİ kopyası bozulur; nöbet `SK_X340_KOK=<kopya>` ile koşar ve beklenen yasayla KIRMIZI olmalı.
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
NOBET = KOK / "tools/numbers/x340_sayi_ayrac_guard.py"
CUZDAN = "CryptoHighway/View/Main/Profile/ProfileSubViews/Wallet.swift"
PASS = "CryptoHighway/View/Main/HighwayPassView.swift"
KARAVAN = "CryptoHighway/View/Main/Terminal/TerminalCaravanView.swift"
ENVANTER = "CryptoHighway/View/Main/Profile/ProfileSubViews/Inventory.swift"
LFA = "CryptoHighway/View/Main/Game/LFAPlayView.swift"
YENI = "CryptoHighway/View/Main/Forge/FullPathCostView.swift"

MUTANTLAR = [
    ("M1 Cüzdan Eşya sayısı yine sabit en_US (kök)", CUZDAN,
     "        let n = formattedQuantity(totalItemCount, dil: AppLocale.paraDili)",
     "        let nf = NumberFormatter()\n        nf.locale = Locale(identifier: \"en_US\")\n        nf.numberStyle = .decimal\n"
     "        let n = nf.string(from: NSNumber(value: totalItemCount)) ?? \"\"", "A"),
    ("M2 Cüzdan çivisi söküldü (ayraçsız)", CUZDAN,
     "let n = formattedQuantity(totalItemCount, dil: AppLocale.paraDili)", "let n = \"\\(totalItemCount)\"", "Ç"),
    ("M3 HXP en_US_POSIX", PASS, "        formattedQuantity(n, dil: AppLocale.paraDili)\n",
     "        let nf = NumberFormatter()\n        nf.numberStyle = .decimal\n        nf.locale = Locale(identifier: \"en_US_POSIX\")\n"
     "        return nf.string(from: NSNumber(value: n)) ?? \"\"\n", "A"),
    ("M4 yeni yerelsiz .decimal biçimleyici (cihaz yereli)", YENI, "    private func exactNumber(_ v: Int) -> String {",
     "    private func x340Mutant(_ v: Int) -> String {\n        let f = NumberFormatter()\n        f.numberStyle = .decimal\n"
     "        return f.string(from: NSNumber(value: v)) ?? \"\"\n    }\n\n    private func exactNumber(_ v: Int) -> String {", "A"),
    ("M5 karavan zirvesi cihaz yereli (localizedString)", KARAVAN,
     "let peakStr = formattedQuantity(peakCombo, dil: AppLocale.paraDili)",
     "let peakStr = NumberFormatter.localizedString(\n            from: NSNumber(value: peakCombo), number: .decimal)", "A"),
    ("M6 LFA ritüel zirvesi yine cihaz yereli (localizedString, eski izin geri)", LFA,
     "        let peakStr = formattedQuantity(newPeak, dil: AppLocale.paraDili)",
     "        let peakStr = NumberFormatter.localizedString(\n            from: NSNumber(value: newPeak), number: .decimal)", "A"),
    ("M7 LFA önceki zirve çivisi söküldü (ayraçsız)", LFA,
     "let prevStr = formattedQuantity(senseiRememberedPeak, dil: AppLocale.paraDili)",
     "let prevStr = \"\\(senseiRememberedPeak)\"", "Ç"),
    ("M8 LFA koç satırı yerelsiz .decimal biçimleyici", LFA,
     "                let peakStr = formattedQuantity(senseiRememberedPeak, dil: AppLocale.paraDili)\n",
     "                let nf = NumberFormatter()\n                nf.numberStyle = .decimal\n"
     "                let peakStr = nf.string(from: NSNumber(value: senseiRememberedPeak)) ?? \"\"\n", "A"),
    ("KONTROL uygulama dilli biçimleyici serbest", ENVANTER,
     "    private func groupedCount(_ n: Int) -> String {",
     "    private func x340Kontrol(_ n: Int) -> String {\n        let nf = NumberFormatter()\n        nf.numberStyle = .decimal\n"
     "        nf.locale = LanguageManager.shared.locale\n        return nf.string(from: NSNumber(value: n)) ?? \"\"\n    }\n\n"
     "    private func groupedCount(_ n: Int) -> String {", None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X340_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=300)
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-x340-mut-") as d:
        kopya = Path(d)
        shutil.copytree(KOK / "CryptoHighway", kopya / "CryptoHighway",
                        ignore=shutil.ignore_patterns("*.xcassets", "*.png", "*.json", "*.ttf", "*.otf", "*.mp3", "*.wav", "*.m4a", "*.mp4", "*.strings", "*.stringsdict"))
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


raise SystemExit(main())
