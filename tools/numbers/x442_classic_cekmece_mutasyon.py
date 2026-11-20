#!/usr/bin/env python3
"""X442 CLASSIC ÇEKMECE GİRİŞİ — mutasyon koşusu (2026-11-20) · tools/numbers/x442_classic_cekmece_guard.py

Nöbetin okuduğu beş Swift dosyasının GEÇİCİ kopyası bozulur; nöbet `SK_X442_KOK=<kopya>` ile koşar ve beklenen
yasayla KIRMIZI (V1 için ÖLÇÜLEMEDİ) olmalı. KONTROL'ler yeşil kalır. Depoya YAZILMAZ. Bu dosya nöbet değildir.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x442_classic_cekmece_guard.py"
TNB = "CryptoHighway/NewComponents/Common/TopNavigatorBar.swift"
HDR = "CryptoHighway/NewComponents/Activity/HeaderView.swift"
ACT = "CryptoHighway/View/Main/Activity/ActivityView.swift"
MTV = "CryptoHighway/View/MainTabView.swift"
SMV = "CryptoHighway/Components/MainTab/SideMenuView.swift"
DOSYALAR = [TNB, HDR, ACT, MTV, SMV]

MUTANTLAR = [
    ("M1 şerit düğmesi boş eylem", TNB, "Button(action: handleTap)", "Button(action: {})", "C1"),
    ("M2 dokunuş çekmeceyi açmaz", TNB, "        openSidebar()\n    }\n\n    // MARK: - Sync helpers",
     "        _ = openSidebar\n    }\n\n    // MARK: - Sync helpers", "C1"),
    ("M3 dokunuş leaderboard'a gider (N-09 öncesi)", TNB, "        openSidebar()\n    }\n\n    // MARK: - Sync helpers",
     "        router.pushLeaderboard()\n    }\n\n    // MARK: - Sync helpers", "C1"),
    ("M4 koşullu erken çıkış", TNB, "        SFXManager.shared.haptic(.light)\n",
     "        SFXManager.shared.haptic(.light)\n        if router.pageTitle.isEmpty { return }\n", "C1"),
    ("M5 şerit düğme değil", TNB, "            Button(action: handleTap) {\n                content\n            }\n",
     "            content\n", "C1"),
    ("M6 tam başlık şerit çizmez", HDR, "TopNavigatorBar()", "EmptyView()", "C2"),
    ("M7 Activity kompakt başlık", ACT, "        compact: false", "        compact: true", "C2"),
    ("M8 kök çekmeceyi açmaz", MTV, ".environment(\\.openSidebar, { showSidebar = true })", ".environment(\\.openSidebar, { })", "C3"),
    ("M9 çekmece kökte yok", MTV, "SideMenuView(isShowing: $showSidebar)", "EmptyView()", "C3"),
    ("M10 MOD anahtarı çekmecede yok", SMV, "SKKabukAnahtari(kapanis", "SKKabukAnahtariEski(kapanis", "C4"),
    ("M11 gövde okunamaz", TNB, "    var body: some View {\n        // ══ PARA", "    var govde: some View {\n        // ══ PARA", "V1"),
]

KONTROLLER = [
    ("K1 dokunuşta yorum serbest", TNB, "        SFXManager.shared.haptic(.light)\n",
     "        SFXManager.shared.haptic(.light)\n        // not: dokunuş çekmeceyi açar\n"),
    ("K2 kökte ek boşluk serbest", MTV, "SideMenuView(isShowing: $showSidebar)", "SideMenuView(isShowing: $showSidebar)  "),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X442_KOK=str(kok))
    r = subprocess.run([sys.executable, str(NOBET)], env=env, capture_output=True, text=True, timeout=120)
    return r.returncode, r.stdout


def kopya(hedef: Path) -> None:
    for d in DOSYALAR:
        q = hedef / d
        q.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(KOK / d, q)


def bozul(kok: Path, dosya: str, eski: str, yeni: str) -> bool:
    p = kok / dosya
    s = p.read_text(encoding="utf-8")
    if s.count(eski) != 1:
        return False
    p.write_text(s.replace(eski, yeni), encoding="utf-8")
    return True


def main() -> int:
    ok, toplam = 0, len(MUTANTLAR) + len(KONTROLLER) + 1
    with tempfile.TemporaryDirectory(prefix="x442-mut-") as t:
        temiz = Path(t) / "temiz"
        kopya(temiz)
        rc, _ = kos(temiz)
        print(f"  {'✓' if rc == 0 else '✕'} K0 temiz kopya yeşil (rc={rc})", flush=True)
        ok += rc == 0
        for ad, dosya, eski, yeni, beklenen in MUTANTLAR:
            d = Path(t) / ad.split()[0]
            shutil.copytree(temiz, d)
            if not bozul(d, dosya, eski, yeni):
                print(f"  ✕ {ad}: çapa bulunamadı", flush=True)
                continue
            rc, out = kos(d)
            istenen = 2 if beklenen == "V1" else 1
            isaret = ("⚪ " if beklenen == "V1" else "🔴 ") + beklenen
            tuttu = rc == istenen and isaret in out
            print(f"  {'✓' if tuttu else '✕'} {ad} → {beklenen} (rc={rc}, beklenen {istenen})", flush=True)
            ok += tuttu
            shutil.rmtree(d, ignore_errors=True)
        for ad, dosya, eski, yeni in KONTROLLER:
            d = Path(t) / ad.split()[0]
            shutil.copytree(temiz, d)
            if not bozul(d, dosya, eski, yeni):
                print(f"  ✕ {ad}: çapa bulunamadı", flush=True)
                continue
            rc, _ = kos(d)
            print(f"  {'✓' if rc == 0 else '✕'} {ad} yeşil kalır (rc={rc})", flush=True)
            ok += rc == 0
            shutil.rmtree(d, ignore_errors=True)
    print(f"X442 mutasyon: {ok}/{toplam}")
    return 0 if ok == toplam else 1


if __name__ == "__main__":
    raise SystemExit(main())
