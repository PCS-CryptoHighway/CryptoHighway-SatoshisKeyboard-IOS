#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — #401 (TF 2017): fiyat grafiğinin yumuşak eğrisi gerçek fiyatın dışına sahte çukur / tepe çizmez («her şey gerçek»).

Kök: `PriceLineChart` (Piyasa · CryptoMarket · Pro aynı bileşen) çizgiyi ve altındaki alanı `.catmullRom` ile çiziyordu.
Ölçüm (gerçek Binance kapanışları, 2026-11-20): BTCUSDT 1m 120 mumda 119 aralığın 44'ü iki uç noktanın dışına taştı,
22 örnek mumların [en düşük, en yüksek] aralığının da dışındaydı; SOLUSDT 15m 96 mumda 95 aralığın 36'sı taştı.

  E1 EĞRİ TEK KAYNAK — `CandleStickGraph.swift` içinde `static let egri: InterpolationMethod = .monotone` (ya da
     `.linear`); `.catmullRom` / `.cardinal` yok.
  E2 ÇİZGİ = ALAN — dosyadaki her `.interpolationMethod(` `PriceLineChart.egri` okur; `LineMark` ve `AreaMark` ikisi de
     (alan çizgiden ayrışırsa çizginin altına taşar).
  E3 AYNI ROL — uygulamanın hiçbir Swift dosyasında taşan eğri (`.catmullRom`, `.cardinal`) yok (Train, Pro, Piyasa).
  D  swiftc `x401_egri_gercek_probe.swift` 9 vaka: tekdüze eğri gerçek seride ve seyrek canlı kuyrukta taşmaz; aynı
     seride Catmull-Rom taşar (vaka ayırt edici).
  V  VAKUM — dosyalar okunur, swiftc koşar; okunamayan = 🔴.

Koşum: python3 tools/numbers/x401_egri_gercek_guard.py · Mutasyon: `x401_egri_gercek_mutasyon.py`.
"""
from __future__ import annotations

import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(os.environ.get("SK_X401_KOK") or Path(__file__).resolve().parents[2])
U = KOK / "CryptoHighway"
GRAFIK = U / "Components/CryptoMarket/CandleStickGraph.swift"
PROBE = KOK / "tools/numbers/x401_egri_gercek_probe.swift"
TASAN = re.compile(r"\.(catmullRom|cardinal)\b")


def main() -> int:
    hata: list[str] = []
    try:
        g = GRAFIK.read_text(encoding="utf-8")
    except OSError as e:
        print(f"🔴 V okunamadı: {e}")
        return 1

    if not re.search(r"static let egri: InterpolationMethod = \.(monotone|linear)\b", g):
        hata.append("E1 `PriceLineChart.egri` tekdüze (.monotone) ya da doğrusal değil")
    if TASAN.search(g):
        hata.append("E1 CandleStickGraph taşan eğri taşıyor (.catmullRom / .cardinal)")

    yontemler = re.findall(r"\.interpolationMethod\(([^)]*)\)", g)
    if len(yontemler) < 2 or any(y.strip() != "PriceLineChart.egri" for y in yontemler):
        hata.append(f"E2 çizgi ve alan aynı eğriyi okumuyor: {yontemler}")
    for isaret in ("LineMark(", "AreaMark("):
        i = g.find(isaret)
        blok = g[i:i + 600] if i >= 0 else ""
        if "PriceLineChart.egri" not in blok:
            hata.append(f"E2 {isaret[:-1]} `PriceLineChart.egri` okumuyor")

    dosyalar = list(U.rglob("*.swift"))
    if len(dosyalar) < 100:
        hata.append(f"V Swift dosyası az okundu ({len(dosyalar)})")
    for f in dosyalar:
        try:
            m = TASAN.search(f.read_text(encoding="utf-8", errors="replace"))
        except OSError:
            continue
        if m and ".interpolationMethod(" in f.read_text(encoding="utf-8", errors="replace"):
            hata.append(f"E3 {f.relative_to(KOK)} taşan eğri: {m.group(0)}")

    vaka = "?"
    env = dict(os.environ, DEVELOPER_DIR=os.environ.get("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer"))
    with tempfile.TemporaryDirectory() as d:
        ikili = Path(d) / "x401p"
        try:
            c = subprocess.run(["xcrun", "swiftc", "-O", str(PROBE), "-o", str(ikili)], env=env,
                               capture_output=True, text=True, timeout=240)
            if c.returncode != 0:
                hata.append("D swiftc derlemedi: " + c.stderr.strip()[-300:])
            else:
                k = subprocess.run([str(ikili)], capture_output=True, text=True, timeout=60)
                m = re.search(r"vakalari (\d+)/(\d+)", k.stdout)
                vaka = m.group(0).split()[-1] if m else "?"
                if k.returncode != 0 or not m or m.group(1) != m.group(2) or int(m.group(2)) < 9:
                    hata.append("D vaka: " + k.stdout.strip()[-400:])
        except (OSError, subprocess.TimeoutExpired) as e:
            hata.append(f"D swiftc koşmadı: {e}")

    if hata:
        print("🔴 x401_egri_gercek_guard")
        for h in hata:
            print("   " + h)
        return 1
    print(f"✅ x401_egri_gercek_guard — E1 eğri tekdüze, tek kaynak · E2 {len(yontemler)} çizim çizgi = alan · "
          f"E3 {len(dosyalar)} Swift dosyasında taşan eğri yok · D swiftc {vaka}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
