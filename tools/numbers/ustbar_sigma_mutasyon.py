#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — ustbar_sigma_guard.py (sk-ustbar-sigma, 2026-10-08)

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
KATMAN = UYG / "SK" / "Bilgi" / "SKIkiKatman.swift"
YAZI = UYG / "Extensions&Enums" / "RDLYazi.swift"
NOBET = Path(__file__).with_name("ustbar_sigma_guard.py")

MUTASYONLAR = [
    ("M1 ≡ tuşu 44'lük ayak iziyle satıra döner", "S1", USTBAR,
     "                    .skAyakIzi(20)", "                    .padding(0)"),
    ("M2 avatar ayak izi 44 olur (S3 bütçesi de düşer)", "S1", USTBAR,
     "                    .skAyakIzi(24)   // M0 avatar h-6 w-6", "                    .skAyakIzi(44)"),
    ("M3 ayak izi formülü payı iki kez öder", "S1", USTBAR,
     "padding(.horizontal, -(RDLOlcu.dokunmaTabani - normalize(genislik)) / 2)", "padding(.horizontal, -(RDLOlcu.dokunmaTabani - normalize(genislik)))"),
    ("M4 dış pay 16'ya çıkar", "S1", USTBAR,
     "        .padding(.leading, normalizeWidth(12))\n        .padding(.trailing, normalizeWidth(12))",
     "        .padding(.leading, normalizeWidth(16))\n        .padding(.trailing, normalizeWidth(16))"),
    ("M5 şerit iç aralığı 8 olur", "S1", USTBAR,
     "    private var veriSeridi: some View {\n        HStack(spacing: normalizeWidth(4)) {",
     "    private var veriSeridi: some View {\n        HStack(spacing: normalizeWidth(8)) {"),
    ("M6 merdiven `layoutPriority` kaybeder", "S2", USTBAR,
     "            .layoutPriority(1)\n", ""),
    ("M7 merdivenin ilk dalı da kayar (sözleşme yine ulaşmaz)", "S2", USTBAR,
     "            SKSigmaMerdiveni {\n                veriSeridi\n            } tasarsa: {",
     "            SKSigmaMerdiveni {\n                ScrollView(.horizontal) { veriSeridi }\n            } tasarsa: {"),
    ("M8 çekmece şeridi merdivensiz", "S2", USTBAR,
     "        SKSigmaMerdiveni { satir } tasarsa: { satir }", "        satir"),
    ("M9 basamak tabanı sözleşmenin altına iner", "S2", KATMAN,
     "static let seritBasamaklari: [CGFloat] = [1, 0.92, 0.84, asgariOlcek]",
     "static let seritBasamaklari: [CGFloat] = [1, 0.92, 0.84, 0.5]"),
    ("M10 `ViewThatFits` bir basamağı atlar", "S2", KATMAN,
     "            icerik().environment(\\.skYaziOlcegi, b[2])\n", ""),
    ("M11 `rdlYazi` puntoyu ölçeklemez (merdiven boşa döner)", "S2", YAZI,
     "normalize(rol.punto) * olcek", "normalize(rol.punto)"),
    ("M12 `rdlYazi` aralığı ölçeklemez", "S2", YAZI,
     ".tracking(rol.araliki * olcek * aralikCarpani)", ".tracking(rol.araliki * aralikCarpani)"),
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
