#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — gold_harcama_onayi_guard.py

Her mutasyon KENDİ yasasını kırmalıdır; yeşil kalan mutasyon nöbetin o
yasayı aramadığını söyler. Kaynak dosya her mutasyondan sonra baytı baytına
geri konur (SHA karşılaştırılır).

⚠ Mutasyon YORUMA yazılmaz — nöbet yorumları ayıklar.
⚠ Bu dosya nöbet DEĞİLDİR: koşucunun keşif deseni bilerek taşınmaz, çünkü
  kaynağı YAZAN bir betik süite paralel giremez.
"""
import hashlib
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
PAKET = KOK / "CryptoHighway" / "SK" / "Paket"
TABLO = PAKET / "SKOranTablosu.swift"
SERVIS = PAKET / "SKPaketServisi.swift"
KARTI = PAKET / "SKPaketKarti.swift"
NOBET = Path(__file__).with_name("gold_harcama_onayi_guard.py")

KOKU = PAKET / "SKPaketlerKoku.swift"
SONUC = PAKET / "SKPaketSonucu.swift"
EN = KOK / "CryptoHighway" / "Localization" / "en.lproj" / "Localizable.strings"

MUTASYONLAR = [
    ("M1 paket tek dokunuşta açılır (onay atlandı)", "Y6", KOKU,
     "                        hatalar[paket.id] = nil\n",
     "                        hatalar[paket.id] = nil\n"
     "                        Task { _ = await SKPaketServisi.ortak.paketAc(paket, para: secilenPara(paket)) }\n"),
    ("M2 ekran bakiyeyi okumuyor", "Y6", KOKU,
     "        case .gold: return userVM.goldBakiyesi ?? servis.bakiye?.deger(.gold)\n",
     "        case .gold: return servis.bakiye?.deger(.gold)\n"),
    ("M3 onay dizesine baskı dili", "Y6", EN,
     '"sk.paket.onay.baslik" = "Open this pack?";',
     '"sk.paket.onay.baslik" = "Open this pack? Last chance!";'),
    ("M4 makbuz yüzeyden düştü", "Y6", SONUC,
     'AppLocale.t("sk.paket.makbuz", value: "Paid")', '"Paid"'),
]


def koş():
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, cwd=KOK)
    return r.returncode, r.stdout


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def main():
    rc, cikti = koş()
    if rc != 0:
        print("🔴 KONTROL: nöbet mutasyonsuz ağaçta yeşil değil —\n" + cikti)
        return 1
    geçen = 0
    for ad, yasa, dosya, eski, yeni in MUTASYONLAR:
        once = sha(dosya)
        metin = dosya.read_text(encoding="utf-8")
        if eski not in metin:
            print("🔴 %s: bozulacak metin kaynakta YOK — sınav bayat." % ad)
            continue
        try:
            dosya.write_text(metin.replace(eski, yeni, 1), encoding="utf-8")
            rc, cikti = koş()
        finally:
            dosya.write_text(metin, encoding="utf-8")
        if sha(dosya) != once:
            print("🔴 %s: kaynak geri konamadı!" % ad)
            return 1
        if rc == 1 and yasa in cikti:
            geçen += 1
            print("✅ %s → KIRMIZI (%s)" % (ad, yasa))
        else:
            print("🔴 %s → nöbet %s yasasını YAKALAMADI (rc=%d)\n%s" % (ad, yasa, rc, cikti))
    rc, _ = koş()
    print("── %d/%d mutasyon kırmızı · geri yüklemede nöbet %s"
          % (geçen, len(MUTASYONLAR), "YEŞİL" if rc == 0 else "KIRMIZI"))
    return 0 if geçen == len(MUTASYONLAR) and rc == 0 else 1


_kod = main()
sys.exit(_kod)
