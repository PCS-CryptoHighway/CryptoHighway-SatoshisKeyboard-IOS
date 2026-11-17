#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — doktrin_sesi_guard.py ayna istisnası (dalga-9, 2026-10-03)

İstisna gevşetme olmasın: değer değişirse istisna bayat → kırmızı; aynı cümle
başka bir anahtarda istisnadan yararlanamaz.
Kaynak her mutasyondan sonra baytı baytına geri konur (SHA).
⚠ Nöbet DEĞİLDİR (kaynağı yazar); keşif deseni bilerek taşınmaz.
"""
import hashlib
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
TR = KOK / "CryptoHighway/Localization/tr.lproj/Localizable.strings"
NOBET = Path(__file__).with_name("doktrin_sesi_guard.py")

EN = KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings"
RW = KOK / "CryptoHighway/View/Main/Profile/ProfileSubViews/RewardsView.swift"
MUTASYONLAR = [
    # dalga-10a: Server düzeltti, istisna silindi → eski kilit dili geri gelirse artık örtülmez
    ("M1 TR eski değer geri gelir (Kilitli:)", "KİLİT DİLİ", TR,
     '"sk.train.hata.LESSON_LOCKED" = "Henüz değil: koşul yukarıda yazılı.";',
     '"sk.train.hata.LESSON_LOCKED" = "Kilitli: koşul yukarıda yazılı.";'),
    ("M2 EN eski değer geri gelir (Locked:)", "KİLİT DİLİ", EN,
     '"sk.train.hata.LESSON_LOCKED" = "Not yet: the condition is written above.";',
     '"sk.train.hata.LESSON_LOCKED" = "Locked: the condition is written above.";'),
    ("M3 aynı cümle başka anahtarda istisnadan yararlanamaz", "KİLİT DİLİ", EN,
     '"Trade" = "Trade";', '"Trade" = "Locked: the condition is written above.";'),
    ("M4 tutmayan istisna eklenir → bayat", "AYNA İSTİSNASI BAYAT", NOBET,
     "D5_AYNA_ISTISNASI = {",
     "D5_AYNA_ISTISNASI = {(\"en\", \"sk.train.hata.LESSON_LOCKED\"): \"Locked: the condition is written above.\", "),    # X395 · D7 ölü anahtar istisnası (DENETIM-TUR29-X395 § 3 A): silinirse, değer kayarsa, çağıran doğarsa 🔴
    ("M5 D7 istisnası silinir → anahtar yalanı geri", "ANAHTAR YALANI", NOBET,
     '    ("en", "Active Campaigns"): "Active Rewards",\n', ""),
    ("M6 D7 değer kayar → istisna bayat", "ÖLÜ ANAHTAR İSTİSNASI BAYAT", EN,
     '"Active Campaigns" = "Active Rewards";', '"Active Campaigns" = "Active Rewards!";'),
    ("M7 ölü anahtara Swift çağıranı doğar", "ÖLÜ ANAHTAR ÇAĞRILDI", RW,
     'Text(AppLocale.t("rewards.active"))', 'Text(AppLocale.t("Active Campaigns"))'),
    ("M8 başka cümle-anahtar istisnadan yararlanamaz", "ANAHTAR YALANI", EN,
     '"Compare tiers in detail" = "Compare tiers in detail";', '"Compare tiers in detail" = "Active Rewards";'),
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
    for ad, iz, dosya, eski, yeni in MUTASYONLAR:
        once = sha(dosya)
        metin = dosya.read_text(encoding="utf-8")
        if metin.count(eski) != 1:
            print("🔴 %s: bozulacak metin kaynakta tek değil (%d) — sınav bayat." % (ad, metin.count(eski)))
            continue
        try:
            dosya.write_text(metin.replace(eski, yeni, 1), encoding="utf-8")
            rc, cikti = kos()
        finally:
            dosya.write_text(metin, encoding="utf-8")
        if sha(dosya) != once:
            print("🔴 %s: kaynak geri konamadı!" % ad)
            return 1
        if rc == 1 and iz in cikti:
            gecen += 1
            print("✅ %s → KIRMIZI (%s)" % (ad, iz))
        else:
            print("🔴 %s → nöbet YAKALAMADI (rc=%d)\n%s" % (ad, rc, cikti))
    rc, _ = kos()
    print("── %d/%d mutasyon kırmızı · geri yüklemede nöbet %s"
          % (gecen, len(MUTASYONLAR), "YEŞİL" if rc == 0 else "KIRMIZI"))
    return 0 if gecen == len(MUTASYONLAR) and rc == 0 else 1


# Keşif deseni bilerek tek parça yazılmaz (kaynağı yazan betik nöbet değildir;
# emsal `tools/numbers/history_para_mutasyon.py`).
_kod = main()
sys.exit(_kod)
