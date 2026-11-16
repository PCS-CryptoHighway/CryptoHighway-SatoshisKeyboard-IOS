#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — sk_streak_anatomi_guard.py (sk-streak-anatomi, 2026-10-08)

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
GORUNUM = UYG / "SK/Ekranlar/SKStreakKoku.swift"
EN = UYG / "Localization/en.lproj/SKIlerleme.strings"
NOBET = Path(__file__).with_name("sk_streak_anatomi_guard.py")

MUTASYONLAR = [
    ("M1 gold ile 28 gün yer değiştirir", "A1", GORUNUM,
     "                gunlukGold\n                sonYirmiSekizGun\n",
     "                sonYirmiSekizGun\n                gunlukGold\n"),
    ("M2 28 günlük ızgara doğar", "A2", GORUNUM,
     "ForEach(0..<7, id: \\.self)", "ForEach(0..<28, id: \\.self)"),
    ("M3 görev şeridi düşer", "A3", GORUNUM,
     "                QuestStripView()\n", "                EmptyView()\n"),
    ("M4 ⓘ streak.gold kopar", "A4", GORUNUM,
     'bilgi: "streak.gold"', 'bilgi: "streak.golds"'),
    ("M5 gold formülü görünüme yazılır", "A5", GORUNUM,
     "TrueScale.exact(SKSeriGold.gold(gun: gun), dil: AppLocale.paraDili)",
     "TrueScale.exact(min(60, 10 + 2 * (gun - 1)), dil: AppLocale.paraDili)"),
    ("M6 saat kare kadansına döner", "A6", GORUNUM,
     "SKSayacTakvimi(.countdown(deadline: DayClock.nextResetUTC()))", "TimelineView(.animation)"),
    ("M8 ilk hafta görevlerin önüne kayar", "A1", GORUNUM,
     "                QuestStripView()\n                ilkHafta\n",
     "                ilkHafta\n                QuestStripView()\n"),
    ("M9 ilk hafta sunucu alanını bırakır", "A2", GORUNUM,
     "servis.yol.veri?.week.flatMap", "Optional([SKHaftaSatiriDTO]()).flatMap"),
    ("M10 ⓘ week.page kopar", "A4", GORUNUM,
     'bilgi: "week.page"', 'bilgi: "week.pages"'),
    ("M11 LAST 28 DAYS ⓘ kopar", "A4", GORUNUM,
     'baslik: SKIlerlemeMetin.t("ilerleme.takvim.baslik"), bilgi: "streak.page"',
     'baslik: SKIlerlemeMetin.t("ilerleme.takvim.baslik"), bilgi: "streak.pages"'),
    ("M7 EN tablo yedekten ayrışır", "A7", EN,
     '"ilerleme.gold.baslik" = "DAILY GOLD";', '"ilerleme.gold.baslik" = "DAILY GOLDS";'),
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
