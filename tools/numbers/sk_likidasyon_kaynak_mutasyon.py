#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — sk_likidasyon_kaynak_guard.py (TF 2009 K2, 2026-10-03)

Her mutasyon KENDİ yasasını kırmalıdır; kaynak her mutasyondan sonra baytı
baytına geri konur (SHA). Mutasyon YORUMA yazılmaz.
⚠ Nöbet DEĞİLDİR (kaynağı yazar); keşif deseni bilerek taşınmaz.
"""
import hashlib
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
SK = KOK / "CryptoHighway/SK"
FORM = SK / "Terminal/SKEmirPaneli.swift"
KART = SK / "Terminal/SKPozisyonPaneli.swift"
LSA = SK / "Lsa/SKLsaEkrani.swift"
DOLAR = SK / "Cekirdek/SKSanalDolar.swift"
NOBET = Path(__file__).with_name("sk_likidasyon_kaynak_guard.py")

MUTASYONLAR = [
    ("M1 form iki haneli piyasa biçimine döner", "L1", FORM,
     # K6 · I-K6-2: form kapanışı dilli.
     "v.map { SKSanalDolar.fiyat($0, dil: AppLocale.paraDili) }", "v.map { SKSanalDolar.piyasa($0) }"),
    ("M2 piyasa biçimleyicisi geri doğar", "L1", DOLAR,
     "    public static func fiyatBasamagi(",
     "    public static func piyasa(_ fiyat: Double) -> String { fiyat(fiyat) }\n    public static func fiyatBasamagi("),
    ("M3 kart yerel likidasyona döner", "L2", KART,
     "deger: p(pozisyon.liqPrice),", "deger: p(m?.likidasyonFiyati ?? pozisyon.liqPrice),"),
    ("M4 yakınlık uyarısı yerel likidasyon", "L2", KART,
     "likidasyon: pozisyon.liqPrice),", "likidasyon: m.likidasyonFiyati),"),
    ("M5 LSA yerel likidasyon", "L2", LSA,
     # K6 · I-K6-4: LSA kapanışı dilli.
     "SKSanalDolar.fiyat(p.liqPrice, dil: AppLocale.paraDili))",
     "SKSanalDolar.fiyat(m?.likidasyonFiyati ?? p.liqPrice, dil: AppLocale.paraDili))"),
    ("M6 form likidasyonu para biçimiyle", "L3", FORM,
     "deger: f(k?.liqPrice),", "deger: d(k?.liqPrice),"),
    ("M7 kart kapanışı başka biçimleyici", "L3", KART,
     'let p = { (v: Double?) -> String in v.map { SKSanalDolar.fiyat($0, dil: AppLocale.paraDili) } ?? "—" }',
     'let p = { (v: Double?) -> String in v.map { SKSanalDolar.metin($0, dil: AppLocale.paraDili) } ?? "—" }'),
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
# emsal `tools/numbers/history_para_mutasyon.py`).
_kod = main()
sys.exit(_kod)
