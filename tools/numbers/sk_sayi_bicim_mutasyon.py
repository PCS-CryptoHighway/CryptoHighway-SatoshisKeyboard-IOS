#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — sk_sayi_bicim_guard.py (K6 · I-K6-1, dal sk-k6-cekirdek, 2026-10-08)

Her mutasyon KENDİ yasasını kırmalıdır; kaynak her mutasyondan sonra baytı
baytına geri konur (SHA). Nöbet kaynağı derlemez (regex); Swift çapaları yine
de derlenebilir Swift olarak yazılır (`let _ = …`). Mutasyon YORUMA yazılmaz.
⚠ Nöbet DEĞİLDİR (kaynağı yazar); keşif deseni bilerek taşınmaz.
"""
import hashlib
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
TAHTA = UYG / "SK/Terminal/SKTahtaPaneli.swift"
SAYI = UYG / "SK/Cekirdek/SKSayi.swift"
KUNYE = UYG / "Localization/tr.lproj/Kunye.strings"
IZIN = Path(__file__).with_name("sk_sayi_bicim_izin.json")
NOBET = Path(__file__).with_name("sk_sayi_bicim_guard.py")

MUTASYONLAR = [
    ("M1 yeni String(format: %.2f) SKSayi dışında", "N3", TAHTA,
     "struct SKTahtaPaneli: View {", 'private let _k6 = String(format: "%.2f", 1.0)\n\nstruct SKTahtaPaneli: View {'),
    ("M2 yeni en_US_POSIX NumberFormatter", "N3", TAHTA,
     "struct SKTahtaPaneli: View {",
     'private let _k6: NumberFormatter = {\n    let f = NumberFormatter()\n    f.locale = Locale(identifier: "en_US_POSIX")\n    return f\n}()\n\nstruct SKTahtaPaneli: View {'),
    ("M3 SKSayi fiyatında U+2212 eksi", "N4", SAYI,
     'return s.hasPrefix("-") ? "-$" + s.dropFirst() : "$" + s', 'return s.hasPrefix("-") ? "\\u{2212}$" + s.dropFirst() : "$" + s'),
    ("M4 TR dizeye %.1f girer", "N5", KUNYE,
     '"kunye.ladder.cost" = "%@ · %@ GOLD · TABAN %%%@";', '"kunye.ladder.cost" = "%@ · %@ GOLD · TABAN %%%.1f";'),
    ("M5 TR dizede en-US kaldıraç 2.5x", "N5", KUNYE,
     '"kunye.effect.ULTIMATE_MASTER" = "Her Ultimate ödemesinde Sanal $ +%%%@.";',
     '"kunye.effect.ULTIMATE_MASTER" = "Her Ultimate ödemesinde 2.5x Sanal $ +%%%@.";'),
    ("M6 izin listesi büyür", "M", IZIN,
     '"SK/Uyanis/SKStrikeBicim.swift": 1', '"SK/Uyanis/SKStrikeBicim.swift": 2'),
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
        if metin.count(eski) < 1:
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


# Keşif deseni bilerek tek parça yazılmaz (kaynağı yazan betik nöbet değildir).
_kod = main()
sys.exit(_kod)
