"""X362 ACTIVITY İLK AÇILIŞ — mutasyon koşusu (2026-11-17) · tools/numbers/x362_activity_acilis_guard.py

`CryptoHighway`nin GEÇİCİ kopyası bozulur; nöbet `SK_X362_KOK=<kopya>` ile koşar ve beklenen yasayla KIRMIZI olmalı.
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
NOBET = KOK / "tools/numbers/x362_activity_acilis_guard.py"
ACT = "CryptoHighway/View/Main/Activity/ActivityView.swift"

MUTANTLAR = [
    ("M1 kademe atlaması async (turlar ardışık, tek takılma)", ACT, "        SKBosta.calistir {\n            kademe += 1", "        DispatchQueue.main.async {\n            kademe += 1", "K"),
    ("M2 kuruluş hiç başlamaz", ACT, "            if !kademeBasladi { kademeBasladi = true; kademeIlerlet() }\n", "", "K"),
    ("M3 sayaç başka yerde de yazılır (dönüşte sıfırlanır)", ACT, "            turuBaslat()\n        }\n        .onChange(of: disclaimerVM",
     "            turuBaslat()\n            kademe = 0\n        }\n        .onChange(of: disclaimerVM", "K"),
    ("M4 son kademe 4 (alt bölüm hiç gelmez)", ACT, "private static let sonKademe = 5", "private static let sonKademe = 4", "K"),
    ("M5 Signal kapısız (tek tur geri)", ACT, "                    if kademe >= 1 {   // X362 kademe 1 — gömülü Signal (ekranın görünen ilk bloğu)\n",
     "                    if true {   // X362 kademe 1 — gömülü Signal (ekranın görünen ilk bloğu)\n", "B"),
    ("M6 nav bölümü kapısız", ACT, "if showExtraModules && !sadeClassic && kademe >= 5 {", "if showExtraModules && !sadeClassic {", "B"),
    ("M7 beyan kapısız", ACT, "                    if kademe >= 5 {   // X362 kademe 5 — beyan (sayfanın sonu)\n", "                    if true {   // X362 kademe 5 — beyan (sayfanın sonu)\n", "B"),
    ("M15 LFA kalbi kıvrım altı ilk dilime döner (510 ms geri)", ACT, "                    if kademe >= 4 {   // X362 kademe 4 — LFA kalbi (Instant Combo)\n", "                    if kademe >= 2 {   // X362 kademe 4 — LFA kalbi (Instant Combo)\n", "B"),
    ("M16 teçhizat hero ile aynı tura döner (445 ms geri)", ACT, "                    if kademe >= 3 {   // X362 kademe 3 — teçhizat · rozetler · anahtar şeridi · PnL kartı\n", "                    if kademe >= 2 {   // X362 kademe 3 — teçhizat · rozetler · anahtar şeridi · PnL kartı\n", "B"),
    ("M8 chrome (başlık) kademeye girer", ACT, "                    HeaderView(\n", "                    if kademe >= 1 { EmptyView() }\n                    if kademe >= 2 { Color.clear }\n                    if kademe >= 1 {\n                    HeaderView(\n", "C"),
    ("M9 kart düşer (TRUE MIND)", ACT, "                    TrueMindCard()\n", "                    EmptyView()\n", "E"),
    ("M10 çıpaya kayma kademe beklemez", ACT, "                    if kademe >= Self.sonKademe { trueMindCipasinaKay(proxy) }\n", "                    trueMindCipasinaKay(proxy)\n", "Ç"),
    ("M11 tur kademe beklemez", ACT, "        guard kademe >= Self.sonKademe, !disclaimerVM.showFirstLaunchModal else { return }\n",
     "        guard !disclaimerVM.showFirstLaunchModal else { return }\n", "Ç"),
    ("M12 tur doğrudan onAppear'da", ACT, "            turuBaslat()\n        }\n        .onChange(of: disclaimerVM",
     "            coachmark.startIfNeeded(.activity)\n        }\n        .onChange(of: disclaimerVM", "Ç"),
    ("M13 bekleme göstergesi geri gelir", ACT, "            LFASlashOverlay()\n", "            LFASlashOverlay()\n            if kademe < 2 { ProgressView() }\n", "P"),
    ("M14 perde kurulur", ACT, "            router.pageTitle = \"ACTIVITY\"\n", "            router.pageTitle = \"ACTIVITY\"\n            router.triggerNavLoading()\n", "P"),
    ("KONTROL yorum satırı", ACT, "struct ActivityView: View {", "// kontrol\nstruct ActivityView: View {", None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X362_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=300)
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-x362-mut-") as d:
        kopya = Path(d)
        for dz in ("CryptoHighway/View/Main/Activity", "CryptoHighway/Components/Common"):
            shutil.copytree(KOK / dz, kopya / dz, ignore=shutil.ignore_patterns("*.png", "*.json"))
        k, c = kos(kopya)
        print(f"M0 temiz kopya exit={k}  {c.splitlines()[-1][:110] if c else ''}")
        if k != 0:
            print(c)
            return 1
        for ad, dosya, eski, yeni, beklenen in MUTANTLAR:
            p = kopya / dosya
            t = p.read_text(encoding="utf-8")
            if t.count(eski) != 1:
                print(f"🔴 {ad}: çapa {t.count(eski)} kez ({dosya})")
                continue
            p.write_text(t.replace(eski, yeni, 1), encoding="utf-8")
            k, c = kos(kopya)
            p.write_text(t, encoding="utf-8")
            if beklenen is None:
                ok = k == 0
                son = c.splitlines()[-1][:100] if c else ""
            else:
                isabet = [l for l in c.splitlines() if l.strip().startswith(beklenen + " ")]
                ok = k != 0 and bool(isabet)
                son = (isabet[0] if isabet else (c.splitlines()[-1] if c else ""))[:120]
            tamam += ok
            print(f"{'✅' if ok else '🔴'} {ad} → exit={k} {('(' + beklenen + ')') if beklenen else '(kontrol)'} {son}")
    print(f"TOPLAM {tamam}/{len(MUTANTLAR)}")
    return 0 if tamam == len(MUTANTLAR) else 1


raise SystemExit(main())
