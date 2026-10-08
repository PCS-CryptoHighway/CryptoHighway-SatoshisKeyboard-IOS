#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — sk_streak_kapisi_guard.py (sk-streak-anatomi, 2026-10-08)

Her mutasyon KENDİ yasasını kırmalıdır; kaynak her mutasyondan sonra baytı
baytına geri konur (SHA). Mutasyon YORUMA yazılmaz.
⚠ Nöbet DEĞİLDİR (kaynağı yazar); keşif deseni bilerek taşınmaz.
"""
import hashlib
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
NOBET = Path(__file__).with_name("sk_streak_kapisi_guard.py")

MUTASYONLAR = [
    ("M1 SKYol.skStreak CH ekranına gider", "K1", UYG / "SK/Kabuk/SKYol.swift",
     "case .skStreak:             router.pushSkStreak()", "case .skStreak:             router.pushStreakHub()"),
    ("M2 SK üst çubuğu 🔥 StreakHub'a döner", "K2", UYG / "SK/Kabuk/SKUstBar.swift",
     "SKYol.skStreak.yurut(router)", "router.pushStreakHub()"),
    ("M3 çekmece STREAK StreakHub'a döner", "K3", UYG / "SK/Kabuk/SKCekmeceIcerigi.swift",
     '.init(ad: "STREAK",          hedef: .yol(.skStreak)),', '.init(ad: "STREAK",          hedef: .yol(.streakHub)),'),
    ("M4 Pro rayı STREAK CH ekranını kaybeder (eksiltme)", "K4", UYG / "SK/Kabuk/SKDunya.swift",
     '.init(ad: "STREAK",          hedef: .yol(.streakHub)),', '.init(ad: "STREAK",          hedef: .yol(.skStreak)),'),
    ("M5 router hedefi CH görünümünü çizer", "K5", UYG / "Routing/MainFlowRouter.swift",
     "case .skStreakKoku: SKStreakKoku()", "case .skStreakKoku: StreakHubView()"),
]


def kos():
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, cwd=KOK)
    return r.returncode, r.stdout


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def main():
    rc, cikti = kos()
    if rc != 0:
        print("🔴 KONTROL: nöbet mutasyonsuz ağaçta yeşil değil —\n" + cikti)
        return 1
    gecen = 0
    for ad, yasa, dosya, eski, yeni in MUTASYONLAR:
        once = sha(dosya)
        metin = dosya.read_text(encoding="utf-8")
        if eski not in metin:
            print("🔴 %s: bozulacak metin kaynakta YOK — sınav bayat." % ad)
            continue
        try:
            dosya.write_text(metin.replace(eski, yeni, 1), encoding="utf-8")
            rc, cikti = kos()
        finally:
            dosya.write_text(metin, encoding="utf-8")
        if sha(dosya) != once:
            print("🔴 %s: kaynak geri konamadı!" % ad)
            return 1
        if rc == 1 and (yasa + " ") in cikti:
            gecen += 1
            print("✅ %s → KIRMIZI (%s)" % (ad, yasa))
        else:
            print("🔴 %s → nöbet %s yasasını YAKALAMADI (rc=%d)\n%s" % (ad, yasa, rc, cikti))
    rc, _ = kos()
    print("── %d/%d mutasyon kırmızı · geri yüklemede nöbet %s"
          % (gecen, len(MUTASYONLAR), "YEŞİL" if rc == 0 else "KIRMIZI"))
    return 0 if gecen == len(MUTASYONLAR) and rc == 0 else 1


_kod = main()
sys.exit(_kod)
