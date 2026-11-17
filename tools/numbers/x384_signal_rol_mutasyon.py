#!/usr/bin/env python3
"""X384 SIGNAL ROL — mutasyon koşusu (2026-11-17) · tools/numbers/x384_signal_rol_guard.py

İlgili dosyaların GEÇİCİ kopyası bozulur; nöbet `SK_X384_KOK=<kopya>` ile koşar ve beklenen yasayla
KIRMIZI (V1 için ÖLÇÜLEMEDİ) olmalı — çıktıda o yasa 🔴/⚪ basılmalı. KONTROL'ler yeşil kalır. Depoya
YAZILMAZ. Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x384_signal_rol_guard.py"
TR = "CryptoHighway/Components/Signal/TrendChart.swift"
OL = "CryptoHighway/Components/Signal/Probabilities.swift"
SVG = "CryptoHighway/Assets.xcassets/Images/signal/signalArrow.imageset/signalArrow.svg"
DOSYALAR = [TR, OL, SVG]

MUTANTLAR = [
    # E1 · kendi başına küçülme
    ("M1 kaba skTekSatir geri döner", TR, "            .rdlYazi(.satirMetni)\n            .foregroundStyle(",
     "            .rdlYazi(.satirMetni)\n            .skTekSatir()\n            .foregroundStyle(", "E1"),
    ("M2 tek sayıya minimumScaleFactor", TR, "                    .fixedSize().offset(x: 1 * Self.eksenAdimi)",
     "                    .fixedSize().offset(x: 1 * Self.eksenAdimi).minimumScaleFactor(0.76)", "E1"),
    # E2 · beş sayı çentikte
    ("M3 -1,0 fixedSize'sız", TR, "                    .fixedSize().offset(x: -2 * Self.eksenAdimi)",
     "                    .offset(x: -2 * Self.eksenAdimi)", "E2"),
    ("M4 -1,0 yanlış çentikte", TR, "                    .fixedSize().offset(x: -2 * Self.eksenAdimi)",
     "                    .fixedSize().offset(x: -1 * Self.eksenAdimi)", "E2"),
    ("M5 boşluk dolgulu sıfır", TR, 'Text(verbatim: "0")', 'Text(verbatim: "0    ")', "E2"),
    ("M6 eski 64 pt satır", TR, "            ZStack {\n                // Eksen sayıları",
     "            HStack(spacing: normalizeWidth(64)) {\n                // Eksen sayıları", "E2"),
    # E3 · adım = çentik
    ("M7 adım normalize aralığa döner", TR, "static let eksenAdimi: CGFloat = 80", "static let eksenAdimi: CGFloat = 64", "E3"),
    # E4 · aynı rol
    ("M8 eksen etiket rolüne", TR, "            .rdlYazi(.satirMetni)\n            .foregroundStyle(",
     "            .rdlYazi(.etiket)\n            .foregroundStyle(", "E4"),
    ("M9 onaylı dikey eksen başka rol", OL,
     "Text(verbatim: SKSayi.sayi(0.5, hane: 1, dil: AppLocale.paraDili))\n                                .rdlYazi(.satirMetni)",
     "Text(verbatim: SKSayi.sayi(0.5, hane: 1, dil: AppLocale.paraDili))\n                                .rdlYazi(.rozet)", "E4"),
    # E5 · tek bileşen
    ("M10 ikinci signalArrow kopyası", OL, "    var body: some View {\n        HStack {",
     "    private var ok2: some View { Image(\"signalArrow\") }\n    var body: some View {\n        HStack {", "E5"),
    # V1
    ("M11 svg yok", SVG, None, None, "V1"),
    ("M12 TrendChart yok", TR, None, None, "V1"),
]

KONTROLLER = [
    ("K1 yorumda eski skTekSatir", TR, "            // X384: tek satır `fixedSize` ile; kendi başına küçülen sayı yok.\n",
     "            // X384: tek satır `fixedSize` ile; eski `.skTekSatir()` / `.minimumScaleFactor(` kalktı.\n"),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X384_KOK=str(kok))
    r = subprocess.run([sys.executable, str(NOBET)], env=env, capture_output=True, text=True, timeout=120)
    return r.returncode, r.stdout


def kopya(hedef: Path) -> None:
    for d in DOSYALAR:
        q = hedef / d
        q.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(KOK / d, q)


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
    with tempfile.TemporaryDirectory(prefix="x384-mut-") as t:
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
    print(f"X384 mutasyon: {ok}/{toplam}")
    return 0 if ok == toplam else 1


if __name__ == "__main__":
    raise SystemExit(main())
