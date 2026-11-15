#!/usr/bin/env python3
"""X258 SAYFA SONU KAPSÜLÜN ÜSTÜNDE — mutasyon koşusu (2026-11-14) · tools/numbers/x258_alt_bosluk_guard.py

`CryptoHighway` Swift dosyalarının GEÇİCİ kopyası bozulur; nöbet `SK_X258_KOK=<kopya>` ile koşar ve beklenen yasayla
KIRMIZI (V1 için ÖLÇÜLEMEDİ) olmalı — çıktıda o yasa 🔴/⚪ basılmalı. KONTROL'ler yeşil kalır. Depoya YAZILMAZ.
Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x258_alt_bosluk_guard.py"
KAB = "CryptoHighway/SK/Kabuk/SKKabuk.swift"
SER = "CryptoHighway/Components/Common/AltSeritAcikligi.swift"
LFA = "CryptoHighway/View/Main/Game/LFAPlayView.swift"
KOKF = "CryptoHighway/SK/Kabuk/SKKokKabuk.swift"
AYR = "CryptoHighway/View/Main/Settings/Settings.swift"

KOK_TAK = "            // X258: kapsülün payı içeriğe BURADAN verilir (`SKAltPay` başlığı).\n            .modifier(SKAltPay())\n"
IT_TAK = "            // X258: itilen ekran da kapsülün payını kendi içeriğinde alır.\n            .modifier(SKAltPay())\n"

MUTANTLAR = [
    # B1
    ("M1 pay elle sayı", KAB, ".frame(height: SKAltNavigator.ortuPayi)", ".frame(height: normalize(57))", "B1"),
    ("M2 pay dokunuş yutar", KAB, "                    .allowsHitTesting(false)\n                    .accessibilityHidden(true)",
     "                    .accessibilityHidden(true)", "B1"),
    ("M3 pay üstte", KAB, "            .safeAreaInset(edge: .bottom, spacing: 0) {\n                Color.clear\n                    .frame(height: SKAltNavigator.ortuPayi)",
     "            .safeAreaInset(edge: .top, spacing: 0) {\n                Color.clear\n                    .frame(height: SKAltNavigator.ortuPayi)", "B1"),
    # B2
    ("M4 kök payı takmaz", KAB, KOK_TAK, "", "B2"),
    ("M5 itilen payı takmaz", KAB, IT_TAK, "", "B2"),
    ("M6 yığına üçüncü takılma (çift pay)", KOKF, "        .modifier(SKAltKapsul())\n",
     "        .modifier(SKAltKapsul())\n        .modifier(SKAltPay())\n", "B2"),
    # B3
    ("M7 AltSeritAcikligi SK'de de 96", SER, "SKKabukSecimi.ortak.mod == .sk ? 0 : normalizeHeight(96)", "normalizeHeight(96)", "B3"),
    ("M8 LFA çift pay", LFA, "(skKabukIcinde || skItilenEkran) ? 0 : normalizeHeight(40)",
     "(skKabukIcinde || skItilenEkran) ? SKAltNavigator.ortuPayi : normalizeHeight(40)", "B3"),
    # B4
    ("M9 şerit eski %55", KAB, "                LinearGradient(stops: [.init(color: Color.rdlZemin, location: 0),\n                                       .init(color: Color.rdlZemin, location: Self.dolu),\n                                       .init(color: Color.rdlZemin.opacity(0), location: 1)],",
     "                LinearGradient(colors: [Color.rdlZemin.opacity(0.55), .clear],", "B4"),
    ("M10 saat bandı yarı saydam", KAB, "[.init(color: Color.rdlZemin, location: 0),", "[.init(color: Color.rdlZemin.opacity(0.55), location: 0),", "B4"),
    ("M11 dolu çok kısa", KAB, "static let dolu: Double = 0.8", "static let dolu: Double = 0.3", "B4"),
    ("M12 dolu tam (sert kenar)", KAB, "static let dolu: Double = 0.8", "static let dolu: Double = 1.0", "B4"),
    ("M13 şerit cam", KAB, "            .background {\n                LinearGradient(stops:",
     "            .background {\n                Rectangle().fill(.ultraThinMaterial)\n                LinearGradient(stops:", "B4"),
    # B5
    ("M16 Ayarlar kabı yine padding", AYR, "            .contentMargins(.top, normalizeHeight(20), for: .scrollContent)\n",
     "            .padding(.top, normalizeHeight(20))\n", "B5"),
    ("M17 Ayarlar payı ikisi birden", AYR, "            .contentMargins(.top, normalizeHeight(20), for: .scrollContent)\n",
     "            .contentMargins(.top, normalizeHeight(20), for: .scrollContent)\n            .padding(.top, normalizeHeight(4))\n", "B5"),
    # V1
    ("M14 SKAltPay yok", KAB, "struct SKAltPay: ViewModifier {", "struct SKAltPayEski: ViewModifier {", "V1"),
    ("M15 kabuk dosyası yok", KAB, None, None, "V1"),
]

KONTROLLER = [
    ("K1 yorumda ortuPayi alt payı", LFA, "                    // X258: SK'de kapsülün payını kabuk verir",
     "                    // eski: .padding(.bottom, SKAltNavigator.ortuPayi)\n                    // X258: SK'de kapsülün payını kabuk verir"),
    ("K2 yorumda üçüncü takılma", KOKF, "        .modifier(SKAltKapsul())\n",
     "        .modifier(SKAltKapsul())\n        // .modifier(SKAltPay()) değil — pay kök ve itilen ekranda\n"),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X258_KOK=str(kok))
    r = subprocess.run([sys.executable, str(NOBET)], env=env, capture_output=True, text=True, timeout=300)
    return r.returncode, r.stdout


def kopya(hedef: Path) -> None:
    for p in (KOK / "CryptoHighway").rglob("*.swift"):
        q = hedef / p.relative_to(KOK)
        q.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(p, q)


def bozul(kok: Path, dosya: str, eski, yeni) -> bool:
    p = kok / dosya
    if eski is None:
        p.unlink()
        return True
    s = p.read_text(encoding="utf-8")
    if s.count(eski) != 1:
        return False
    p.write_text(s.replace(eski, yeni), encoding="utf-8")
    return True


def main() -> int:
    ok, toplam = 0, len(MUTANTLAR) + len(KONTROLLER) + 1
    with tempfile.TemporaryDirectory(prefix="x258-mut-") as t:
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
    print(f"X258 mutasyon: {ok}/{toplam}")
    return 0 if ok == toplam else 1


if __name__ == "__main__":
    raise SystemExit(main())
