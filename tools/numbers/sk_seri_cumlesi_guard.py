#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
SK SERİ CÜMLESİ — tutma cümlesi tek satır, üç hâl, sunucudan türer (sk-streak-anatomi, 2026-10-08)

═══ NEDEN DOĞDU ═════════════════════════════════════════════════════════════
M0 SK streak sayfası (`m0/sk.js` `streak`, prototip `Streak.tsx:47-52`) seriyi
TEK cümleyle konuşur: tutuldu → "Kept today. Tomorrow's first position pays N
gold." · yaşıyor → "Open one position before HH:MM to keep it: H:MM:SS left." ·
yok → "Open one position today to start a streak." iOS'ta bu bilgi üç ayrı
parçaya dağılmıştı (nokta, saat satırı, ödül satırı) ve cümle yoktu. Karar K2
(`PLAN-STREAK-ANATOMI-2026-10-08.md`, LESSON #15 §2.5 + L01-CTA Slayt 4): tek
CTA, açık, engelsiz; hâl yalnız sunucunun alanlarından (`todayCounted` ·
`currentStreak`), istemci sayaç yazmaz; okunmadıysa cümle YOK ("—").

═══ YASALAR ═════════════════════════════════════════════════════════════════
  C1 · SAF   — `SK/Cekirdek/SKSeriCumlesi.swift` yalnız Foundation; `enum Hal`
               dört vaka: `tutuldu` · `koru` · `basla` · `okunmadi`.
  C2 · SAYI  — derlenip koşturulur (swiftc): nil → okunmadi · (5,true) →
               tutuldu(yarinGold: gold(6)) · (5,false) → koru · (0,false) →
               basla · (0,true) → tutuldu(gold(1)) · (3,false) → koru.
  C3 · GÖRÜNÜM — `SKStreakKoku.swift` seri alanlarını `?? 0` ile sıfıra
               çevirmez (okunamaz rolü, `okunamaz_sifir_guard` O1 kalıbı).
  C4 · TEK YER — görünüm cümleyi yalnız `SKSeriCumlesi.hal(` üzerinden kurar.
  VAKUM: çekirdek dosyası ya da görünüm yoksa çıkış 2; swiftc yoksa "ölçülemedi" (1).

Kullanım:  python3 tools/numbers/sk_seri_cumlesi_guard.py
Çıkış   :  0 yeşil · 1 ihlal · 2 vakum
Mutasyon:  python3 tools/numbers/sk_seri_cumlesi_mutasyon.py
"""
from __future__ import annotations

import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
CEKIRDEK = UYG / "SK/Cekirdek/SKSeriCumlesi.swift"
GOLD = UYG / "SK/Cekirdek/SKSeriGold.swift"
GORUNUM = UYG / "SK/Ekranlar/SKStreakKoku.swift"
DEVELOPER_DIR = "/Applications/Xcode.app/Contents/Developer"

HARNESS = r'''
import Foundation
func s(_ h: SKSeriCumlesi.Hal) -> String {
    switch h {
    case .okunmadi: return "okunmadi"
    case .basla: return "basla"
    case .koru: return "koru"
    case .tutuldu(let g): return "tutuldu:\(g)"
    }
}
var out: [String] = []
out.append(s(SKSeriCumlesi.hal(currentStreak: nil, todayCounted: nil)))
out.append(s(SKSeriCumlesi.hal(currentStreak: 5, todayCounted: true)))
out.append(s(SKSeriCumlesi.hal(currentStreak: 5, todayCounted: false)))
out.append(s(SKSeriCumlesi.hal(currentStreak: 0, todayCounted: false)))
out.append(s(SKSeriCumlesi.hal(currentStreak: 0, todayCounted: true)))
out.append(s(SKSeriCumlesi.hal(currentStreak: 3, todayCounted: false)))
out.append(s(SKSeriCumlesi.hal(currentStreak: 5, todayCounted: nil)))
print(out.joined(separator: "|"))
'''
BEKLENEN = "okunmadi|tutuldu:%d|koru|basla|tutuldu:%d|koru|okunmadi"


def yorumsuz(t: str) -> str:
    t = re.sub(r"/\*.*?\*/", "", t, flags=re.S)
    return re.sub(r"//[^\n]*", "", t)


def gold(gun: int) -> int:
    return 0 if gun <= 0 else min(60, 10 + 2 * (gun - 1))


def swiftc_yolu() -> str | None:
    s = shutil.which("swiftc")
    if s:
        return s
    p = subprocess.run(["xcrun", "-f", "swiftc"], capture_output=True, text=True,
                       env={**os.environ, "DEVELOPER_DIR": DEVELOPER_DIR})
    return p.stdout.strip() if p.returncode == 0 else None


def main() -> int:
    if not CEKIRDEK.is_file() or not GORUNUM.is_file():
        print(f"⚪ VAKUM: {CEKIRDEK.relative_to(KOK)} ya da {GORUNUM.relative_to(KOK)} yok")
        return 2
    cek = yorumsuz(CEKIRDEK.read_text(encoding="utf-8"))
    gor = yorumsuz(GORUNUM.read_text(encoding="utf-8"))
    ihlal: list[str] = []

    # C1
    if re.search(r"^\s*import (SwiftUI|UIKit|Combine)", cek, re.M):
        ihlal.append("C1 SKSeriCumlesi: çekirdek yalnız Foundation taşır")
    for vaka in ("tutuldu", "koru", "basla", "okunmadi"):
        if not re.search(r"\bcase " + vaka + r"\b", cek):
            ihlal.append(f"C1 SKSeriCumlesi.Hal: `case {vaka}` yok")

    # C2
    swiftc = swiftc_yolu()
    if not swiftc:
        ihlal.append("C2 ÖLÇÜLEMEDİ: swiftc bulunamadı (DEVELOPER_DIR?)")
    else:
        with tempfile.TemporaryDirectory(prefix="sk-seri-cumlesi-") as td:
            main_swift = Path(td) / "main.swift"
            main_swift.write_text(HARNESS, encoding="utf-8")
            ikili = Path(td) / "sinav"
            d = subprocess.run([swiftc, str(CEKIRDEK), str(GOLD), str(main_swift), "-o", str(ikili)],
                               capture_output=True, text=True,
                               env={**os.environ, "DEVELOPER_DIR": DEVELOPER_DIR})
            if d.returncode != 0:
                ihlal.append("C2 derlenmedi: " + (d.stderr.strip().splitlines() or [""])[-1])
            else:
                r = subprocess.run([str(ikili)], capture_output=True, text=True)
                beklenen = BEKLENEN % (gold(6), gold(1))
                if r.stdout.strip() != beklenen:
                    ihlal.append(f"C2 sayı: beklenen `{beklenen}` · ölçülen `{r.stdout.strip()}`")

    # C3
    for m in re.finditer(r"(currentStreak|todayCounted|goldToday|claimedToday)\s*\?\?\s*(0|false|true)\b", gor):
        ihlal.append(f"C3 SKStreakKoku: `{m.group(0)}` — okunmayan alan sıfıra/sabite çevrilmez")

    # C4
    if "SKSeriCumlesi.hal(" not in gor:
        ihlal.append("C4 SKStreakKoku: cümle `SKSeriCumlesi.hal(` ile kurulmuyor")

    if ihlal:
        print("🔴 SK SERİ CÜMLESİ — %d ihlal" % len(ihlal))
        for s in ihlal:
            print("   ✗ " + s)
        return 1
    print(f"✅ SK SERİ CÜMLESİ — saf çekirdek, {len(BEKLENEN.split(chr(124)))} vektör aynı, görünümde `?? 0` yok (C1–C4)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
