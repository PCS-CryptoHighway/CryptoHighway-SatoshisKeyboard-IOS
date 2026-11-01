#!/usr/bin/env python3
"""
MUTASYON SINAVI — `sayi_isim_ham_guard` (2026-11-01, DÜZELT-dar d1 · orkestra 938ef051)

Deponun GEÇİCİ kopyasında (CryptoHighway + tools) her mutant tek tek kurulur, nöbet koşar, kopya geri yazılır.
M0 temiz kopya yeşil olmalı; her mutant kırmızı (çıkış 1) olmalı.

⚠ Nöbet DEĞİLDİR; kuyruğu `raise SystemExit`. Depoya YAZILMAZ.
"""
from __future__ import annotations

import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = "tools/i18n/sayi_isim_ham_guard.py"
TABAN = "tools/i18n/sayi_isim_ham_taban.txt"
DIH = "CryptoHighway/Components/Identity/DoctrineInvestitureHost.swift"
FPC = "CryptoHighway/Components/FounderPeak/FounderPeakCardHost.swift"

# (ad, dosya, çapa, mutant) — çapa dosyada TEK kez geçmeli
MUTANTLAR = [
    ("M1 S1 · denetimin bulduğu ham yolculuk satırı geri gelir (days of watch)", DIH,
     'parts.append(AppLocale.plural("identity.investiture.journey.watch", "\\(streak)", streak))',
     'parts.append("\\(streak) days of watch")'),
    ("M2 S1 · «a chain of \\(peak)» geri gelir", DIH,
     'parts.append(String(format: AppLocale.t("identity.investiture.journey.chain"), "\\(peak)"))',
     'parts.append("a chain of \\(peak)")'),
    ("M3 S1 · c64566a9 FounderPeak «\\(c) CHAINS» geri gelir", FPC,
     'AppLocale.plural("founder.stat.chains", "\\(c)", c)', '"\\(c) CHAINS"'),
    ("M4 S1 · taban satırı silinir (Classic «open» borcu tabansız)", TABAN,
     "CryptoView.swift|\\(positionsVM.openPositions.count) open|", "#CryptoView.swift|\\(positionsVM.openPositions.count) open|"),
    ("M5 S2 · ağaçta olmayan bayat taban satırı", TABAN,
     "StreakBadge.swift|", "Yok.swift|\\(n) ghosts|birim|bayat sınav satırı\nStreakBadge.swift|"),
    ("M6 S3 · izinsiz sınıf", TABAN, "StreakBadge.swift|\\(days) days|onizleme|", "StreakBadge.swift|\\(days) days|uydurma|"),
    ("M7 S3 · boş gerekçe", TABAN, "StreakBadge.swift|\\(days) days|onizleme|#Preview içi", "StreakBadge.swift|\\(days) days|onizleme| "),
    ("M8 S1 · günlük değil, ekrana giden Text içinde yeni ham çoğul", DIH,
     "Text(AppLocale.t(\"identity.investiture.title\"))", "Text(\"\\(3) chains\")"),
]


def kos(td: Path) -> tuple[int, str]:
    r = subprocess.run([sys.executable, str(td / NOBET)], capture_output=True, text=True, cwd=td, timeout=600)
    return r.returncode, (r.stdout + r.stderr).strip().splitlines()[-1] if (r.stdout + r.stderr).strip() else ""


def main() -> int:
    kotu = 0
    with tempfile.TemporaryDirectory(prefix="sayi-isim-ham-") as t:
        td = Path(t)
        yok = shutil.ignore_patterns(".kaynak-onbellek", "__pycache__", "*.xcassets")
        for d in ("CryptoHighway", "tools"):
            shutil.copytree(KOK / d, td / d, ignore=yok, symlinks=True)
        rc, son = kos(td)
        print(f"{'✅' if rc == 0 else '🔴'} M0 temiz kopya → çıkış {rc} · {son}")
        kotu += rc != 0
        for ad, dosya, capa, mutant in MUTANTLAR:
            p = td / dosya
            asil = p.read_text(encoding="utf-8")
            if asil.count(capa) != 1:
                print(f"⚪ {ad}: çapa {asil.count(capa)} kez (1 olmalı) — sınav kör")
                kotu += 1
                continue
            p.write_text(asil.replace(capa, mutant), encoding="utf-8")
            rc, son = kos(td)
            p.write_text(asil, encoding="utf-8")
            print(f"{'✅' if rc == 1 else '🔴'} {ad} → çıkış {rc} · {son[:120]}")
            kotu += rc != 1
    n = len(MUTANTLAR) + 1
    print(f"{'✅' if kotu == 0 else '🔴'} SAYI+İSİM HAM MUTASYON {n - kotu}/{n}")
    return 1 if kotu else 0


if __name__ == "__main__":
    raise SystemExit(main())
