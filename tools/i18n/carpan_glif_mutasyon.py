#!/usr/bin/env python3
"""
MUTASYON SINAVI — carpan_glif_guard.py (sk-train-p07-glif, 2026-10-08)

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
KERVAN = UYG / "SK" / "Ekranlar" / "SKCaravanOfficial.swift"
ORS = UYG / "SK" / "Ors" / "SKOrsTarif.swift"
SINYAL = UYG / "SK" / "Train" / "Kalip" / "SKKalipSinyal.swift"
FORGE = UYG / "Components" / "Animations" / "ForgeAnimationOverlay.swift"
LIKIDITE = UYG / "SK" / "Train" / "Kalip" / "SKKalipLikidite.swift"
EN = UYG / "Localization" / "en.lproj" / "Localizable.strings"
TR = UYG / "Localization" / "tr.lproj" / "Localizable.strings"
NOBET = Path(__file__).with_name("carpan_glif_guard.py")
P07_GOVDE = "    let baglam: SKKalipBaglami\n"

MUTASYONLAR = [
    ("M1 Kervan adedi önde × basar", "G1", KERVAN,
     'Text(verbatim: "\\(adet)x")', 'Text(verbatim: "×\\(adet)")'),
    ("M2 Örs tarifi yedeği ×%d", "G1", ORS,
     'value: "Copy Scroll %dx"', 'value: "Copy Scroll ×%d"'),
    ("M3 Train ATR katı birleştirmeyle × kurar", "G1", SINYAL,
     "metin: SKSayi.carpan(k.carpan, dil: dil, hane: 0...1) + \" · \"",
     "metin: \"×\" + Self.ondalik(k.carpan, dil) + \" · \""),
    ("M4 Forge özeti sonda × basar", "G1", FORGE,
     '"\\(result.boostItemsUsed)x BOOST SCROLL"', '"\\(result.boostItemsUsed)× BOOST SCROLL"'),
    ("M5 EN tablo değeri 60×", "G2", EN,
     "60 days = 60x rare drops.\";", "60 days = 60× rare drops.\";"),
    ("M6 TR tablo değeri 60×", "G2", TR,
     "60 gün = 60x nadir düşüş.\";", "60 gün = 60× nadir düşüş.\";"),  # çapa Blok 319 (drop → düşüş) ile bayatlamıştı
    ("M7 P07 doldurucusu SKSayi.carpan'sız doğar", "G3", LIKIDITE, P07_GOVDE,
     P07_GOVDE + "    private static let sablon = \"{{kat}}\"\n"),
    ("M8 P07 doldurucusu × glifini taşır", "G3", LIKIDITE, P07_GOVDE,
     P07_GOVDE + "    private static let sablon = (\"{{oran}}\", \"×\", SKSayi.carpan(2, dil: .en))\n"),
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
