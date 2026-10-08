#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — history_para_guard.py (dalga-7, 2026-10-02)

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
MODEL = UYG / "Model/TradeHistoryData.swift"
KART = UYG / "NewComponents/History/HistoryCard.swift"
AYRINTI = UYG / "View/Main/History/HistoryDetailView.swift"
NOBET = Path(__file__).with_name("history_para_guard.py")

MUTASYONLAR = [
    ("M1 ad yeniden ham kodu döner", "P1", MODEL,
     'P1XSymbol.isSoftCurrency(ham) ? "$" : ham', 'ham'),
    ("M2 kart başlığı ham kota adı", "P2", KART,
     'Text("\\(HistoryPara.ad(quoteItemName)) → ', 'Text("\\(quoteItemName) → '),
    ("M3 ayrıntı başlığı ham taban adı", "P2", AYRINTI,
     ' → \\(HistoryPara.ad(params.baseName))")', ' → \\(params.baseName)")'),
    ("M4 kart toplamı ham P1X", "P3", KART,
     'Text("-\\(HistoryPara.tutar(totalAmount, dolarli: dolarli))")', 'Text("-\\(totalAmount)")'),
    ("M5 kart fiyatı formattedPrice'a döner", "P3", KART,
     '\\(HistoryPara.fiyat(price, dolarli: dolarli))', '\\(formattedPrice(price))'),
    ("M6 ayrıntı oran satırı eski biçim", "P3", AYRINTI,
     'HistoryPara.oranSatiri(quoteName: params.quoteName, baseName: params.baseName, price: params.price),',
     '"1 \\(params.quoteName) = \\(formattedPrice(params.price)) \\(params.baseName)",'),
    ("M7 tutar ÷100 yapmaz", "P4", MODEL,
     'guard dolarli, let d = SKCoinPara.dolarMetni(p1xMetni: totalAmount, dil: AppLocale.paraDili) else { return totalAmount }',
     'guard dolarli, let d = Optional(totalAmount) else { return totalAmount }'),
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


# Keşif deseni bilerek tek parça yazılmaz (kaynağı yazan betik nöbet değildir;
# emsal `tools/i18n/odul_sefer_dil_mutasyon.py`).
_kod = main()
sys.exit(_kod)
