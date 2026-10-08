#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — ustbar_h2o_guard.py (sk-ustbar-h2o, 2026-10-08)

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
USTBAR = UYG / "SK" / "Kabuk" / "SKUstBar.swift"
PAKET = UYG / "SK" / "Paket" / "SKPaketServisi.swift"
UYANIS = UYG / "SK" / "Uyanis" / "SKUyanisCuzdanServisi.swift"
CEKMECE = UYG / "SK" / "Kabuk" / "SKKokKabuk.swift"
NOBET = Path(__file__).with_name("ustbar_h2o_guard.py")
KAYNAK = "SKPaketServisi.ortak.bakiye?.h2oCenti.map { SKPaketParasi.h2oSayi($0, dil: AppLocale.paraDili) }"

MUTASYONLAR = [
    ("M1 köprü sabit nil'e döner (çip hiç çizilmez)", "H1", USTBAR, KAYNAK, "nil"),
    ("M2 köprü sabit '-' basar", "H1", USTBAR, KAYNAK, "\"-\""),
    ("M3 okunamayan H2O '0' uydurulur", "H1", USTBAR, KAYNAK,
     "SKPaketParasi.h2oSayi(SKPaketServisi.ortak.bakiye?.h2oCenti ?? 0, dil: AppLocale.paraDili)"),
    ("M4 üst çubuk formülü kendi yazar", "H2", USTBAR, KAYNAK,
     "SKPaketServisi.ortak.bakiye?.h2oCenti.map { SKSayi.sayi(Double($0) / 100, hane: 2, dil: AppLocale.paraDili) }"),
    ("M5 paket metni formülü yeniden yazar", "H2", PAKET,
     "return SKPaketParasi.h2oSayi(miktar, dil: dil) + \" H2O\"",
     "return SKSayi.sayi(Double(miktar) / 100, hane: 2, dil: dil) + \" H2O\""),
    ("M6 h2oSayi tam centide kesir basar", "H2", PAKET,
     "SKSayi.sayi(Double(miktar) / 100, hane: miktar % 100 == 0 ? 0 : 2, dil: dil)",
     "SKSayi.sayi(Double(miktar) / 100, hane: 2, dil: dil)"),
    ("M7 açılış H2O'yu okumaz", "H3", USTBAR,
     "                    Task { await SKPaketServisi.ortak.cuzdaniYukle() }\n", ""),
    ("M8 tekrar basış H2O'yu tazelemez", "H3", USTBAR,
     "                Task { await SKPaketServisi.ortak.cuzdaniYukle() }\n", ""),
    ("M9 şerit okunamayan H2O'yu da çizer", "H4", USTBAR,
     "            if ozet.h2o != nil {\n", "            if true {\n"),
    ("M10 üst çubuk kendi /sk/wallet istemcisini açar", "H5", CEKMECE,
     "import SwiftUI\n",
     "import SwiftUI\nprivate let _h2oIstegi = Endpoint(path: \"/sk/wallet\", method: .GET)\n"),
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
