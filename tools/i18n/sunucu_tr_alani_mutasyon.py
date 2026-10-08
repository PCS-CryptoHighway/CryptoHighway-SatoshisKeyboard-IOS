#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — sunucu_tr_alani_guard.py (sk-tr-istemci, 2026-10-08)

Her mutasyon KENDİ yasasını kırmalıdır; kaynak her mutasyondan sonra baytı
baytına geri konur (SHA). Mutasyon YORUMA yazılmaz.
⚠ Nöbet DEĞİLDİR (kaynağı yazar); keşif deseni bilerek taşınmaz.
Sunucu kökü ortamdan gelir (`SK_SUNUCU_WORKTREE`), nöbete aynen geçer.
"""
import hashlib
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
MODEL = UYG / "Service" / "BackendService" / "DailyChallengeService.swift"
GORUNUM = UYG / "View" / "Main" / "DailyChallenge" / "DailyChallengeView.swift"
KART = UYG / "NewComponents" / "Activity" / "DailyChallengeActivityCard.swift"
SIGNAL = UYG / "View" / "Main" / "Signal" / "Signal.swift"
TR = UYG / "Localization" / "tr.lproj" / "Localizable.strings"
EN = UYG / "Localization" / "en.lproj" / "Localizable.strings"
TREND = UYG / "Components" / "Signal" / "TrendChart.swift"
NOBET = Path(__file__).with_name("sunucu_tr_alani_guard.py")

MUTASYONLAR = [
    ("M1 model `tr` alanını çözmez", "D1", MODEL, "    let tr: Ceviri?\n", ""),
    ("M2 TR'de `tr` yoksa İngilizce gövdeye düşer", "D2", MODEL,
     'tr?.description ?? "—"', "tr?.description ?? description"),
    ("M3 ad TR'de `tr`yi okumaz", "D2", MODEL,
     'AppLocale.code == "tr" ? (tr?.title ?? title) : title', "title"),
    ("M4 Günlük Operasyon ekranı adı ham basar", "D3", GORUNUM,
     "Text(verbatim: modifier.gosterilenAd)", "Text(modifier.title)"),
    ("M5 Günlük Operasyon ekranı gövdeyi ham basar", "D3", GORUNUM,
     "Text(verbatim: modifier.gosterilenAciklama)", "Text(modifier.description)"),
    ("M6 Activity kartı gövdeyi ham basar", "D3", KART,
     "vm.challenge?.modifier.gosterilenAciklama", "vm.challenge?.modifier.description"),
    ("M7 Signal eğilimi ham basar", "S1", SIGNAL,
     "signalVM.signalData.map { SignalEgilim.etiket($0.marketTrend) }", "signalVM.signalData?.marketTrend"),
    ("M8 Signal piyasası ham basar", "S1", SIGNAL,
     "signalVM.signalData.map { SignalEgilim.etiket($0.currentMarket) }", "signalVM.signalData?.currentMarket"),
    ("M9 TR söz Server'dan ayrılır", "S2", TR,
     '"signal.egilim.UPTREND" = "YÜKSELİŞ";', '"signal.egilim.UPTREND" = "YUKARI";'),
    ("M10 EN yokluk sözü Server'dan ayrılır", "S2", EN,
     '"signal.egilim.yok" = "N/A";', '"signal.egilim.yok" = "NONE";'),
    ("M11 iOS Server'da olmayan söz uydurur", "S2", TR,
     '"signal.egilim.yok" = "YOK";', '"signal.egilim.yok" = "YOK";\n"signal.egilim.FLAT" = "DÜZ";'),
    ("M12 Signal ekseni sabit TR ondalığa döner", "S3", TREND,
     "Text(verbatim: SKSayi.sayi(0.5, hane: 1, dil: AppLocale.paraDili))", 'Text("0,5")'),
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
