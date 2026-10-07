#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — canli_dil_mutlak_guard.py (dil-rol dilimi, 2026-10-06)

Her mutasyon KENDİ yasasını kırmalıdır; kaynak her mutasyondan sonra baytı
baytına geri konur (SHA). ⚠ Nöbet DEĞİLDİR (kaynağı yazar).
"""
import hashlib
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
TR = UYG / "Localization/tr.lproj/Localizable.strings"
NOBET = Path(__file__).with_name("canli_dil_mutlak_guard.py")

EN = UYG / "Localization/en.lproj/Localizable.strings"
MUTASYONLAR = [
    ("C1 SIM rozeti geri gelir", "M1", UYG / "Components/CryptoMarket/OrdersCard.swift",
     'Text(AppLocale.t("sk.rozet.oyunIci"))', 'Text("SIM")'),
    ("C2 Item Terminal rozeti yine bayat sözü", "M2", TR,
     '"terminal.price.lastKnown" = "SON İŞLEM";', '"terminal.price.lastKnown" = "BAYAT";'),
    ("C3 HUD yine sim", "M2", EN,
     '"pro.hud.upnlSim" = "uPNL · virtual $";', '"pro.hud.upnlSim" = "uPNL · simulated";'),
    ("C4 EN stale erişilebilirlik", "M2", EN,
     '"market.price.stale.a11y" = "Last trade over 24 hours ago";', '"market.price.stale.a11y" = "Stale price";'),
    ("C5 SK ekranında simüle literali", "M1", UYG / "SK/Terminal/SKEmirPaneli.swift",
     'AppLocale.t("sk.terminal.max", value: "MAX")', 'AppLocale.t("sk.terminal.max", value: "MAX · simüle")'),
    ("C6 replayed fiyat sözü", "M2", EN,
     '"sim.notice.trade" = "In-game trade — virtual currency, no real money or exchange.";',
     '"sim.notice.trade" = "In-game trade — replayed prices.";'),
    ("C7 Market rozeti yine YALNIZCA OYUN", "M2", TR,
     '"activity.market.gameplayOnly" = "● CANLI VERİ · SANAL $";', '"activity.market.gameplayOnly" = "YALNIZCA OYUN";'),
    ("C8 EN gameplay only notu", "M2", EN,
     '"activity.market.simNote" = "Real prices. Virtual money. The decisions are yours.";',
     '"activity.market.simNote" = "Live data · virtual $ — gameplay only.";'),
    ("C9 onboarding yine eski slogan", "M4", TR,
     '"onboarding.s1.position" = "Canlı Veri · Sanal Para · Gerçek Disiplin";',
     '"onboarding.s1.position" = "Gerçek fiyatlar. Sanal para. Gerçek disiplin.";'),
    ("C10 EN cüzdan slogan sapar", "M4", EN,
     '"wallet.barbell.positioning" = "Live Data · Virtual Money · Real Discipline";',
     '"wallet.barbell.positioning" = "Live data · virtual money · real discipline";'),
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
        if metin.count(eski) != 1:
            print("🔴 %s: bozulacak metin kaynakta %d kez — sınav bayat." % (ad, metin.count(eski)))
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


# Keşif deseni bilerek tek parça yazılmaz (emsal `sk_pnl_renk_mutasyon.py`).
_kod = main()
sys.exit(_kod)
