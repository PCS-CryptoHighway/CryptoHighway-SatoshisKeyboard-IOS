#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — sanal_dolar_vektor_guard.py (KARAR 52 · I1, dal sk-dalga8, 2026-10-03)

Her mutasyon KENDİ yasasını kırmalıdır; kaynak her mutasyondan sonra baytı
baytına geri konur (SHA). Mutasyon YORUMA yazılmaz.
⚠ Nöbet DEĞİLDİR (kaynağı yazar); keşif deseni bilerek taşınmaz.
Ortak tablo tam P1X girdisiyle kurulu (yarım cent ve -0 satırı yok); o
satırlar nöbetin V4 ek iddialarındadır (M4, M10).
"""
import hashlib
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
SD = UYG / "SK/Cekirdek/SKSanalDolar.swift"
SF = UYG / "Extensions&Enums/SymbolFormatting.swift"
AYNA = KOK / "tools/numbers/sanal-dolar-vektorleri.json"
NOBET = Path(__file__).with_name("sanal_dolar_vektor_guard.py")

MUTASYONLAR = [
    ("M1 TR binlik ayracı virgül", "V1", SD,
     'var binlik: String { self == .tr ? "." : "," }', 'var binlik: String { self == .tr ? "," : "," }'),
    ("M2 TR ondalık ayracı nokta", "V1", SD,
     'var ondalik: String { self == .tr ? "," : "." }', 'var ondalik: String { self == .tr ? "." : "." }'),
    ("M3 işaretli sıfırda işaretsiz", "V2", SD,
     'return (usd < 0 && sent != 0 ? "-" : "+") + "$"', 'return (usd < 0 && sent != 0 ? "-" : "") + "$"'),
    ("M4 metin -0 işareti taşır", "V4", SD,
     'return (usd < 0 && sent != 0 ? "-" : "") + "$" + govde(sent, dil)', 'return (usd < 0 ? "-" : "") + "$" + govde(sent, dil)'),
    ("M5 TR kısa harf bölünmez boşluksuz", "V3", SD,
     '"\\u{00A0}Mn"', '" Mn"'),
    ("M6 sanal $ geçidi kademe atlamaz", "V3", SF,
     'if onda.magnitude >= 10_000 && kademe < harfler.count - 1 {', 'if false && kademe < harfler.count - 1 {'),
    ("M7 $1000 altı sıfıra doğru keser", "V3", SF,
     'return (a % b != 0 && (a < 0) != (b < 0)) ? q - 1 : q', 'return q'),
    ("M8 paylaşılan geçit negatifi kırpar", "V4", SF,
     """        if tier + 1 < suffixes.count {
            tier += 1
            rounded = -1
        } else {""", """        if false {
            tier += 1
            rounded = -1
        } else {"""),
    ("M10 cent yuvarlaması sıfıra doğru", "V4", SD,
     'let c = (usd.magnitude * 100).rounded(.toNearestOrAwayFromZero)', 'let c = (usd.magnitude * 100).rounded(.down)'),
    # v2 · #506: Server `isaretli` + `pnl` tabloları (V5, V6).
    ("M11 pnl'de sıfıra + (cent'e sıfır işaret taşır)", "V6", SD,
     'yon(usd) == 0 ? metin(usd, dil: dil) : isaretli(usd, dil: dil)', 'isaretli(usd, dil: dil)'),
    ("M12 isaretli tablosu: sıfırda + kalkar", "V5", SD,
     'return (usd < 0 && sent != 0 ? "-" : "+") + "$"', 'return (usd < 0 && sent != 0 ? "-" : "") + "$"'),
    ("M9 yerel ayna Server'dan sapar", "A", AYNA,
     '"tr": "$10.000,00"', '"tr": "$10,000.00"'),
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
