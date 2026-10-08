#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
SK STREAK KAPISI — iki streak ekranı, iki kapı (sk-streak-anatomi, 2026-10-08)

═══ NEDEN DOĞDU ═════════════════════════════════════════════════════════════
iOS-k6-birlesim-6 kare turu (10-08): SK kabuğunda üst çubuk 🔥 ve çekmece
STREAK satırı `pushStreakHub()` çağırıyordu — CH'nin Streak Protocol ekranı
(M0 `ch-streak`: Pro rayı STREAK çipi + Classic 🔥). M0'ın SK dünyasındaki
🔥 ve çekmecesi ise `streak` rotasına gider: SK › Streak (DAILY STREAK · Day N ·
tutma cümlesi · ilk adımlar · günlük gold · taşlar · görevler). O ekran iOS'ta
hiç yazılmamıştı; SK girişleri CH ekranına bağlanmıştı. Karar K1
(`PLAN-STREAK-ANATOMI-2026-10-08.md`): StreakHub KALIR (Pro rayı), SK Streak
sayfası DOĞAR, 🔥 ve çekmece ona gider. Eksiltme yok: iki ekran, iki kapı.

═══ YASALAR ═════════════════════════════════════════════════════════════════
  K1 · YOL      — `SKYol` `case skStreak` taşır ve `yurut` onu `pushSkStreak()`e götürür.
  K2 · 🔥       — `SKUstBar.seriDugmesi` `SKYol.skStreak.yurut(router)` çağırır;
                  SK üst çubuğunda `pushStreakHub` YOK.
  K3 · ÇEKMECE  — `SKCekmeceIcerigi.skFazlasi` STREAK satırı `.yol(.skStreak)`.
  K4 · PRO RAYI — `SKDunya.rayPro` STREAK çipi `.yol(.streakHub)` KALIR (CH ekranı
                  M0 `ch-streak` ile uyumlu; eksiltme yasak).
  K5 · ROUTER   — `MainFlowRouter` `case skStreakKoku` · `func pushSkStreak()`
                  (`.skStreakKoku` iter) · hedef `case .skStreakKoku: SKStreakKoku()`.
  VAKUM: beş dosyadan biri yoksa çıkış 2.

Kullanım:  python3 tools/numbers/sk_streak_kapisi_guard.py
Çıkış   :  0 yeşil · 1 ihlal · 2 vakum
Mutasyon:  python3 tools/numbers/sk_streak_kapisi_mutasyon.py
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
YOL = UYG / "SK/Kabuk/SKYol.swift"
USTBAR = UYG / "SK/Kabuk/SKUstBar.swift"
CEKMECE = UYG / "SK/Kabuk/SKCekmeceIcerigi.swift"
DUNYA = UYG / "SK/Kabuk/SKDunya.swift"
ROUTER = UYG / "Routing/MainFlowRouter.swift"


def yorumsuz(t: str) -> str:
    t = re.sub(r"/\*.*?\*/", "", t, flags=re.S)
    return re.sub(r"//[^\n]*", "", t)


def govde(t: str, imza: str, ac: str = "{", kapa: str = "}") -> str:
    """`imza`dan sonraki ilk `ac`…`kapa` bloğunun içi (dengeli)."""
    i = t.find(imza)
    if i < 0:
        return ""
    # Dizi/sözlük literali tür notundan sonra `= [` ile başlar (`: [X] = [`);
    # kıvrımlı blok ilk `{`dir.
    j = t.find("= " + ac, i) if ac == "[" else t.find(ac, i)
    if j < 0:
        return ""
    if ac == "[":
        j += 2
    d = 0
    for k in range(j, len(t)):
        d += t[k] == ac
        d -= t[k] == kapa
        if d == 0:
            return t[j + 1:k]
    return ""


def main() -> int:
    for p in (YOL, USTBAR, CEKMECE, DUNYA, ROUTER):
        if not p.is_file():
            print(f"⚪ VAKUM: dosya yok — {p.relative_to(KOK)}")
            return 2
    yol, ustbar, cekmece, dunya, router = (yorumsuz(p.read_text(encoding="utf-8"))
                                           for p in (YOL, USTBAR, CEKMECE, DUNYA, ROUTER))
    ihlal: list[str] = []

    # K1
    if not re.search(r"^\s*case skStreak\b", yol, re.M):
        ihlal.append("K1 SKYol: `case skStreak` yok")
    yurut = govde(yol, "func yurut(")
    if "case .skStreak:" not in yurut or "pushSkStreak()" not in yurut:
        ihlal.append("K1 SKYol.yurut: `.skStreak → router.pushSkStreak()` yok")

    # K2
    seri = govde(ustbar, "var seriDugmesi")
    if not seri:
        ihlal.append("K2 SKUstBar: `seriDugmesi` bulunamadı")
    else:
        if "SKYol.skStreak.yurut(router)" not in seri:
            ihlal.append("K2 SKUstBar.seriDugmesi: `SKYol.skStreak.yurut(router)` yok")
    if "pushStreakHub" in ustbar:
        ihlal.append("K2 SKUstBar: SK üst çubuğu `pushStreakHub` çağırıyor (CH ekranı)")

    # K3
    fazla = govde(cekmece, "static let skFazlasi", "[", "]")
    if not re.search(r'\.init\(ad:\s*"STREAK",\s*hedef:\s*\.yol\(\.skStreak\)\)', fazla):
        ihlal.append("K3 SKCekmeceIcerigi.skFazlasi: STREAK → `.yol(.skStreak)` değil")

    # K4
    pro = govde(dunya, "static let rayPro", "[", "]")
    if not re.search(r'\.init\(ad:\s*"STREAK",\s*hedef:\s*\.yol\(\.streakHub\)\)', pro):
        ihlal.append("K4 SKDunya.rayPro: STREAK çipi `.yol(.streakHub)` olmalı (CH Streak Protocol kalır)")

    # K5
    if not re.search(r"^\s*case skStreakKoku\b", router, re.M):
        ihlal.append("K5 MainFlowRouter: `case skStreakKoku` yok")
    push = govde(router, "func pushSkStreak()")
    if "activePath.append(.skStreakKoku)" not in push:
        ihlal.append("K5 MainFlowRouter.pushSkStreak: `.skStreakKoku` itilmiyor")
    if not re.search(r"case \.skStreakKoku:\s*SKStreakKoku\(\)", router):
        ihlal.append("K5 MainFlowRouter: hedef `case .skStreakKoku: SKStreakKoku()` yok")

    if ihlal:
        print("🔴 SK STREAK KAPISI — %d ihlal" % len(ihlal))
        for s in ihlal:
            print("   ✗ " + s)
        return 1
    print(f"✅ SK STREAK KAPISI — iki ekran, iki kapı: 🔥 + çekmece → SKStreakKoku · Pro STREAK → StreakHub · {len(pro.split(chr(10)))} Pro çipi sayıldı (K1–K5)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
