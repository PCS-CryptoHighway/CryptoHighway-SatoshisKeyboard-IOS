#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — sk_seri_cumlesi_guard.py (sk-streak-anatomi, 2026-10-08)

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
CEKIRDEK = UYG / "SK/Cekirdek/SKSeriCumlesi.swift"
GORUNUM = UYG / "SK/Ekranlar/SKStreakKoku.swift"
NOBET = Path(__file__).with_name("sk_seri_cumlesi_guard.py")

MUTASYONLAR = [
    ("M1 çekirdek SwiftUI taşır", "C1", CEKIRDEK,
     "import Foundation\n\npublic enum SKSeriCumlesi", "import Foundation\nimport SwiftUI\n\npublic enum SKSeriCumlesi"),
    ("M2 koru/başla yer değiştirir", "C2", CEKIRDEK,
     "return seri > 0 ? .koru : .basla", "return seri > 0 ? .basla : .koru"),
    ("M3 okunmayan seri 'başla' der", "C2", CEKIRDEK,
     "else { return .okunmadi }", "else { return .basla }"),
    ("M4 yarının gold'u bugünün günüyle", "C2", CEKIRDEK,
     "SKSeriGold.gold(gun: seri + 1)", "SKSeriGold.gold(gun: seri)"),
    ("M5 görünüm okunmayanı sıfıra çevirir", "C3", GORUNUM,
     "let okunan = seri?.currentStreak\n", "let okunan = seri?.currentStreak ?? 0\n"),
    ("M6 cümle çekirdekten kurulmaz", "C4", GORUNUM,
     "SKSeriCumlesi.hal(currentStreak:", "SKSeriCumlesi .hal(currentStreak:"),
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
