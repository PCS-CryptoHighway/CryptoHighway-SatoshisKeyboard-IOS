#!/usr/bin/env python3
"""ayna_470_guard MUTASYON KARNESİ — iOS Blok 470.

Her mutasyon bir dosyada tek değişiklik yapar, nöbeti koşar, nöbetin KIRMIZI ve
beklenen yasayla düşmesini ister; K satırları kontrol (yeşil kalmalı). Dosya her
koşudan sonra okunduğu hâline döner (try/finally). Alarm yok: kesilen koşu artık
bırakır. Son satır `git diff` artığını sayar. M9 aynı dalın `ek_391` Y4 ardıl
kuralını ölçer (ardıl söner → çapa eski baytı ister).
"""
from __future__ import annotations

import os
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools" / "numbers" / "ayna_470_guard.py"
EK391 = KOK / "tools" / "i18n" / "ek_391_guard.py"
FORGE_TR = "CryptoHighway/SK/Bilgi/icerik-tr/forge.icerik.tr.json"
LFA_TR = "CryptoHighway/SK/Bilgi/icerik-tr/lfa.icerik.tr.json"
LFA_EN = "CryptoHighway/SK/Bilgi/icerik/lfa.icerik.json"
OV_TR = "CryptoHighway/SK/Bilgi/icerik-tr/overlay.icerik.tr.json"
OV_EN = "CryptoHighway/SK/Bilgi/icerik/overlay.icerik.json"
BAR_TR = "CryptoHighway/SK/Bilgi/icerik-tr/bar.icerik.tr.json"
DEFTER = "tools/i18n/ayna470_onayli.txt"
CAPA = "tools/i18n/ek391_capa.json"

# (ad, dosya, eski, yeni, beklenen yasa öneki | None = kontrol yeşil, nöbet)
MUTASYONLAR: list[tuple[str, str, str, str, str | None, Path]] = [
    ("M1 forge «bedeller» → «maliyetler» geri (133 S1)", FORGE_TR, "malzemeler tüketilir, bedeller harcanır",
     "malzemeler tüketilir, maliyetler harcanır", "Y1", NOBET),
    ("M2 bar reforge «bedelidir» → «maliyetidir»", BAR_TR, "Reforge bedelidir", "Reforge maliyetidir", "Y1", NOBET),
    ("M3 lfa.focus TR «LSA:» düşer (134 d)", LFA_TR, '"LSA: tek bir coin için kilitli süreli seans."',
     '"Tek bir coin için kilitli süreli seans."', "D1", NOBET),
    ("M4 lfa EN tuş cümlesi geri (134 j)", LFA_EN, '"The slot buttons."', '"Keys 1, 2 and 3, or the slot buttons."',
     "Y1", NOBET),
    ("M5 overlay TR «kademenin» → «rütbenin» (134 e)", OV_TR, "girdiğin kademenin", "girdiğin rütbenin", "Y1", NOBET),
    ("M6 overlay EN «tiers» → «ranks» (134 e)", OV_EN, "Four tiers: Basic", "Four ranks: Basic", "Y1", NOBET),
    ("M7 defter sha'sı bozulur", DEFTER, "\t7918553bf540\t", "\t7918553bf541\t", "D1", NOBET),
    ("M8 defter satırı düşer", DEFTER, "CryptoHighway/SK/Bilgi/icerik/overlay.icerik.json\tsayfalar/overlay.purchase/nedir\t",
     "#CryptoHighway/SK/Bilgi/icerik/overlay.icerik.json\tsayfalar/overlay.purchase/nedir\t", "D1", NOBET),
    ("M9 ek391 ardılı söner → çapa eski baytı ister", CAPA, '"defter": "ayna470",', '"defter": "ayna470x",', "A1", NOBET),
    ("M10 ek391 Y4: ardıl baytı sapar", CAPA, '"yeni": "LSA: tek bir coin için kilitli süreli seans."',
     '"yeni": "LSA: tek coin\'e kilitli, süreli seans."', "Y4", EK391),
    ("M11 onay 116 atfı düşer", DEFTER, "onay 116 (DENETIM", "onay 161 (DENETIM", "D1", NOBET),
    ("M12x ek onaylı satırın ilk onayı değişir (116 + 259)", DEFTER, "\tonay 116 + 259\tbf82a7176d73", "\tonay 161 + 259\tbf82a7176d73", "D1", NOBET),
    ("M12 S1: iOS ⓘ Server ikizinden sapar (defter de güncellenmiş gibi)", LFA_EN,
     '"LSA: a timed session locked onto one coin."', '"LSA: a timed session locked to one coin."', "S1", NOBET),
    ("K1 kontrol: defter yorum satırı değişir", DEFTER, "# Sütunlar:", "# Sütunlar (470):", None, NOBET),
    ("K2 kontrol: overlay dışında «rütbe» · T rolü «maliyet» serbest", BAR_TR, '"baslik": "H2O · Su",',
     '"baslik": "H2O · Su (rütbe · işlem maliyeti)",', None, NOBET),
]


def kos(nobet: Path) -> tuple[int, str]:
    r = subprocess.run([sys.executable, str(nobet)], cwd=KOK, capture_output=True, text=True, env=os.environ.copy())
    return r.returncode, r.stdout + r.stderr


def calistir() -> int:
    for n in (NOBET, EK391):
        kod, cikti = kos(n)
        if kod != 0:
            print(f"🔴 TABAN KIRMIZI ({n.name}) — mutasyon koşulmaz\n" + cikti)
            return 1
    tutan = 0
    for ad, dosya, eski, yeni, yasa, nobet in MUTASYONLAR:
        p = KOK / dosya
        asil = p.read_text(encoding="utf-8")
        # Y1 eski sözü her yerde arar; çapa birden çok yerde olabilir (ikiz bayt), ilki bozulur.
        if asil.count(eski) < 1 or (yasa != "Y1" and asil.count(eski) != 1):
            print(f"⚠ {ad}: çapa {asil.count(eski)} kez — ÖLÇÜLEMEDİ")
            continue
        try:
            p.write_text(asil.replace(eski, yeni, 1), encoding="utf-8")
            kod, cikti = kos(nobet)
        finally:
            p.write_text(asil, encoding="utf-8")
        if yasa is None:
            yakaladi = kod == 0
        else:
            yakaladi = kod == 1 and (f"🔴 {yasa} ·" in cikti or f"🔴 {yasa} " in cikti)
        tutan += yakaladi
        print(f"{'✓' if yakaladi else '✗'} {ad} → kod {kod}, beklenen {yasa or 'yeşil'}")
    artik = subprocess.run(["git", "diff", "--stat", "--", "CryptoHighway", "tools/i18n"], cwd=KOK,
                           capture_output=True, text=True).stdout.strip()
    print(f"\nKARNE {tutan}/{len(MUTASYONLAR)} · artık: {'0' if not artik else artik}")
    return 0 if tutan == len(MUTASYONLAR) and not artik else 1


if __name__ == "__main__":
    raise SystemExit(calistir())
