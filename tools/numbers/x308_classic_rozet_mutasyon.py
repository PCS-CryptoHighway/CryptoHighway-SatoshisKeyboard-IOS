#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — x308_classic_rozet_guard.py (X308, 2026-11-15)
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
POZ = SK / "Terminal/SKPozisyonPaneli.swift"
GECMIS = SK / "Terminal/SKIslemGecmisi.swift"
MERDIVEN = SK / "Cekirdek/SKKlavyeMerdiveni.swift"
EN = KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings"
TR = KOK / "CryptoHighway/Localization/tr.lproj/Localizable.strings"
NOBET = Path(__file__).with_name("x308_classic_rozet_guard.py")

MUTASYONLAR = [
    ("eski düşüş (.fun)", "M ·", POZ,
     '        return "—"\n    }\n}',
     '        return (SKMod(rawValue: ham) ?? .fun).tusAdi.buyukHarf(.kod)\n    }\n}'),
    ("classic dalı silindi", "M ·", POZ,
     '        if ham == "classic" { return AppLocale.t("sk.kabuk.classic") }\n', ''),
    ("tanınmayan → FUN sözü", "M ·", POZ,
     '        return "—"\n    }\n}', '        return "FUN"\n    }\n}'),
    ("classic elle yazıldı", "M ·", POZ,
     'return AppLocale.t("sk.kabuk.classic")', 'return "CLASSIC"'),
    ("R5 büyütme kaldırıldı", "M ·", POZ,
     'return m.tusAdi.buyukHarf(.kod)', 'return m.tusAdi.uppercased()'),
    ("kayıt çağrısı varsayılanlı", "C ·", GECMIS,
     'SKModRozeti.ad(kayit.mode)', 'SKModRozeti.ad(kayit.mode, varsayilan: .fun)'),
    ("kart çağrısı başka alan", "C ·", POZ,
     'SKModRozeti.ad(pozisyon.mode)', 'SKModRozeti.ad(pozisyon.marketId)'),
    ("EN söz değişti", "S ·", EN,
     '"sk.kabuk.classic" = "CLASSIC";', '"sk.kabuk.classic" = "Classic";'),
    ("TR söz değişti", "S ·", TR,
     '"sk.kabuk.classic" = "CLASSIC";', '"sk.kabuk.classic" = "KLASİK";'),
    ("SKMod'a classic vakası", "K ·", MERDIVEN,
     '    case ranked\n', '    case ranked\n    case classic\n'),
]


def kos():
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, cwd=KOK, timeout=600)
    return r.returncode, r.stdout


def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()


def main():
    rc, cikti = kos()
    if rc != 0:
        print("🔴 KONTROL: nöbet mutasyonsuz ağaçta yeşil değil —\n" + cikti)
        return 1
    tutulan = 0
    for ad, yasa, dosya, eski, yeni in MUTASYONLAR:
        once = dosya.read_bytes()
        ozet = sha(dosya)
        metin = once.decode("utf-8")
        if metin.count(eski) != 1:
            print("🔴 %s → çapa %d kez (tek olmalı)" % (ad, metin.count(eski)))
            continue
        dosya.write_text(metin.replace(eski, yeni), encoding="utf-8")
        try:
            rc, cikti = kos()
        finally:
            dosya.write_bytes(once)
        if sha(dosya) != ozet:
            print("🔴 %s → geri yükleme baytı tutmadı" % ad)
            return 1
        if rc == 1 and yasa in cikti:
            tutulan += 1
            print("✅ %s → KIRMIZI (%s)" % (ad, yasa))
        else:
            print("🔴 %s → nöbet «%s»i YAKALAMADI (rc=%d)\n%s" % (ad, yasa, rc, cikti))
    rc, _ = kos()
    print("── %d/%d mutasyon kırmızı · geri yüklemede nöbet %s" % (tutulan, len(MUTASYONLAR), "YEŞİL" if rc == 0 else "KIRMIZI"))
    return 0 if tutulan == len(MUTASYONLAR) and rc == 0 else 1


# Keşif deseni bilerek tek parça yazılmaz (kaynağı yazan betik nöbet değildir;
# emsal `tools/numbers/x286_terminal_form_mutasyon.py`). Elle koşum: python3 tools/numbers/x308_classic_rozet_mutasyon.py
if __name__ == "__main__":
    _kod = main()
    sys.exit(_kod)
