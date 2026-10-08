#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — sk_paket_oran_guard.py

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
NOBET = Path(__file__).with_name("sk_paket_oran_guard.py")

MUTASYONLAR = [
    ("M1 yüzde sabit metne döndü", "O2", TABLO,
     "Text(SKOranBicimi.yuzde(satir.weightBps, dil: AppLocale.paraDili))", 'Text(satir.id == "copy-1" ? "55%" : "")'),
    ("M2 yüzde DTO'dan değil", "O3", TABLO,
     "Text(SKOranBicimi.yuzde(satir.weightBps, dil: AppLocale.paraDili))", "Text(SKOranBicimi.yuzde(0, dil: AppLocale.paraDili))"),
    ("M3 elle kurulmuş oran satırı", "O1", KARTI,
     "    let ac: () -> Void\n",
     "    let ac: () -> Void\n    let ornek = SKPaketOranDTO(id: \"x\", label: \"x\", weightBps: 5500, rarity: \"common\")\n"),
    ("M4 prototip tablosu gömüldü (küçük değerler, tablo deseni)", "O2", KARTI,
     "    let ac: () -> Void\n",
     "    let ac: () -> Void\n    let yedek = [50, 450]\n"),
    ("M5 satırlar DTO dizisinden gelmiyor", "O3", TABLO,
     "ForEach(oranlar) { satir in", "ForEach(Array(oranlar.prefix(0))) { satir in"),
    ("M6 odds alanı DTO'dan çıktı", "O4", SERVIS,
     "    let odds: [SKPaketOranDTO]\n", "    var odds: [SKPaketOranDTO] { [] }\n"),
    ("M7 oran DTO'su Decodable değil", "O4", SERVIS,
     "struct SKPaketOranDTO: Decodable, Equatable, Hashable, Identifiable {",
     "struct SKPaketOranDTO: Equatable, Hashable, Identifiable {"),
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
