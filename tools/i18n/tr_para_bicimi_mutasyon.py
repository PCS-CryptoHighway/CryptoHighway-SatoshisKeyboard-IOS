#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — tr_para_bicimi_guard.py (dalga-9, 2026-10-03)

Her mutasyon KENDİ yasasını kırmalıdır; kaynak her mutasyondan sonra baytı
baytına geri konur (SHA). Mutasyon YORUMA yazılmaz.
⚠ Nöbet DEĞİLDİR (kaynağı yazar); keşif deseni bilerek taşınmaz.
"""
import hashlib
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
TR = KOK / "CryptoHighway/Localization/tr.lproj/Localizable.strings"
TR_ARENA = KOK / "CryptoHighway/Localization/tr.lproj/SKArena.strings"
EN = KOK / "CryptoHighway/Localization/en.lproj/Localizable.strings"
TR_UYANIS = KOK / "CryptoHighway/Localization/tr.lproj/SKUyanis.strings"
EN_UYANIS = KOK / "CryptoHighway/Localization/en.lproj/SKUyanis.strings"
TR_LFK = KOK / "CryptoHighway/Localization/tr.lproj/SKLfk.strings"
NOBET = Path(__file__).with_name("tr_para_bicimi_guard.py")

MUTASYONLAR = [
    ("M1 TR başarım en-US gruba döner", "B1", TR, '"$10.000.000 biriktir."', '"$10,000,000 biriktir."'),
    ("M2 TR forge bedeli en-US", "B1", TR, "Hedef seviye × $10.000.000.", "Hedef seviye × $10,000,000."),
    ("M3 TR arena sonda dolar", "B1", TR_ARENA, "Maç için $1.000 yatırmak gerekir", "Maç için 1.000 $ yatırmak gerekir"),  # çapa KARAR 57 e (yatırılan) ile bayatlamıştı
    ("M4 TR seri ödülü en-US", "B1", TR, "günde +$1.000", "günde +$1,000"),
    ("M5 EN dizeye TR grup", "B2", EN, '"sk.terminal.sebep.trail" = "trailing stop";',
     '"sk.terminal.sebep.trail" = "trailing stop $10.000";'),
    ("M6 TR enGrup deseni körleşir", "B3", NOBET, '"enGrup": r"\\$\\d{1,3}(?:,\\d{3})+",', '"enGrup": r"\\$\\d{1,3}(?:;\\d{3})+",'),
    ("M7 EN sondaDolar deseni körleşir", "B3", NOBET, '    "sondaDolar": r"\\d \\$(?![\\w{])",\n    "trGrupBirim"',
     '    "sondaDolar": r"\\d \\#(?![\\w{])",\n    "trGrupBirim"'),
    # KARAR 62 (B4, K6 · I-K6-7)
    ("M8 TR kaldıraç noktaya döner", "B4", TR_UYANIS, '"1,0x · 10 seviye', '"1.0x · 10 seviye'),
    ("M9 TR kombo önde ×", "B4", TR_LFK, '"%@ · kombo %dx"', '"%@ · kombo ×%d"'),
    ("M10 EN tavan önde x", "B4", EN, '"highway.earn.cap" = "%dx/day";', '"highway.earn.cap" = "x%d/day";'),
    ("M11 EN kaldıraç virgül", "B4", EN_UYANIS, '"1.0x · 10 levels', '"1,0x · 10 levels'),
    # Borç listesi aae55fdf'ten beri boş: bayat girdi boş kümeye eklenir.
    ("M12 ayna borcuna bayat girdi", "B4", NOBET, 'KARAR62_AYNA_BORCU: set[tuple[str, str]] = set()',
     'KARAR62_AYNA_BORCU: set[tuple[str, str]] = {("sk.yok.boyle", "carpanOnde")}'),
    ("M13 K62 carpanCarpi deseni körleşir", "B3", NOBET, '"carpanCarpi": r"(?:\\d|" + PLC + r")×|×(?:\\d|" + PLC + r")",',
     '"carpanCarpi": r"(?:\\d|" + PLC + r")÷|÷(?:\\d|" + PLC + r")",'),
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
        if metin.count(eski) != 1:
            print("🔴 %s: bozulacak metin kaynakta tek değil (%d) — sınav bayat." % (ad, metin.count(eski)))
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
