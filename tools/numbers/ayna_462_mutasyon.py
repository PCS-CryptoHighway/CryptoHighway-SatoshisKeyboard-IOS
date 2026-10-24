#!/usr/bin/env python3
"""ayna_462_guard MUTASYON KARNESİ — iOS Blok 462.

Her mutasyon bir dosyada tek değişiklik yapar, nöbeti koşar, nöbetin KIRMIZI ve
beklenen yasayla düşmesini ister; K satırları kontrol (yeşil kalmalı). Dosya her
koşudan sonra okunduğu hâline döner (try/finally). Alarm yok: kesilen koşu artık
bırakır. Son satır `git diff` artığını sayar. M17 aynı dalın `ek_391` Y7d ardıl
kuralını ölçer (onay 94 baytı ardıl defter satırı olmadan devredilmez).
"""
from __future__ import annotations

import os
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools" / "numbers" / "ayna_462_guard.py"
EK391 = KOK / "tools" / "i18n" / "ek_391_guard.py"
LZ_TR = "CryptoHighway/Localization/tr.lproj/Localizable.strings"
LZ_EN = "CryptoHighway/Localization/en.lproj/Localizable.strings"
KU_EN = "CryptoHighway/Localization/en.lproj/Kunye.strings"
AR_TR = "CryptoHighway/Localization/tr.lproj/SKArena.strings"
UY_TR = "CryptoHighway/Localization/tr.lproj/SKUyanis.strings"
BI_TR = "CryptoHighway/SK/Bilgi/icerik-tr/arena.icerik.tr.json"
SAHNE = "CryptoHighway/View/Main/Profile/ProfileSubViews/ItemStageView.swift"
DEFTER = "tools/i18n/ayna462_onayli.txt"
ONAYSIZ = "tools/i18n/ayna462_onaysiz_tr.txt"

# (ad, dosya, eski, yeni, beklenen yasa öneki | None = kontrol yeşil, nöbet)
MUTASYONLAR: list[tuple[str, str, str, str, str | None, Path]] = [
    ("M1 SKArena royale eksiz geri", AR_TR, '"Henüz Royale maçı yok."', '"Henüz royale yok."', "D1", NOBET),
    ("M2 SKArena «royale'in» değil eksiz royale", AR_TR, "· %@ Royale maçı, %@ UTC", "· %@ royale, %@ UTC", "Y1", NOBET),
    ("M3 SKUyanis strike eksiz geri", UY_TR, '"İlk vuruş henüz açık değil."', '"İlk strike henüz açık değil."', "Y1", NOBET),
    ("M4 ⓘ aynası 438 öncesi bayta döner", BI_TR, "Royale maçı", "royale", "Y1", NOBET),
    ("M5 133 L-5 maliyet geri", LZ_TR, '"forge.fullPathCost" = "Tüm yol bedeli";', '"forge.fullPathCost" = "Tüm yol maliyeti";', "K3", NOBET),
    ("M6 133 L-10 başlık yanar geri", LZ_TR, '"Feda tüketilir, Boost Scroll harcanır";', '"Feda ve Boost Scroll yanar";', "K3", NOBET),
    ("M7 133 L-14 EN burns geri", KU_EN, '"kunye.ladder.copy.tier" = "Uses up', '"kunye.ladder.copy.tier" = "Burns', "K3", NOBET),
    ("M8 Copy Scroll dalı söner", SAHNE, 'if item.itemCode == "REFINEMENT_COPY_SCROLL" {', 'if item.itemCode == "REFINEMENT_COPY_SCROLL_X" {', "B1", NOBET),
    ("M9 Copy Scroll yine SPENT anahtarı", SAHNE, 'bandStatus(AppLocale.t("item.band.consumed.material"))', 'bandStatus(AppLocale.t("item.band.consumed"))', "B1", NOBET),
    ("M11 134 (e) rütben geri", LZ_TR, '"VIP merdivenini tırmandın. Kademen kalıcı."', '"VIP merdivenini tırmandın. Rütben kalıcı."', "K4", NOBET),
    ("M12 134 (g) YÜKSELT geri", LZ_TR, '"clash.match.raise" = "ARTIR";', '"clash.match.raise" = "YÜKSELT";', "K4", NOBET),
    ("M13 134 (h) ikiz sapar", LZ_TR, '"Subs grant monthly Gold + Boost Scrolls + equipment. Every upgrade is reachable via gameplay alone — subs only accelerate the climb." = "Abonelik her ay Gold',
     '"Subs grant monthly Gold + Boost Scrolls + equipment. Every upgrade is reachable via gameplay alone — subs only accelerate the climb." = "Abonelikler her ay Gold', "K4", NOBET),
    ("M14 defter sha'sı bozulur", DEFTER, "\tdee62c8c3d25\t", "\tdee62c8c3d26\t", "D1", NOBET),
    ("M15 defter satırı düşer (yazan çıkarır)", DEFTER, "CryptoHighway/Localization/tr.lproj/Localizable.strings\tclash.match.raise\t",
     "#CryptoHighway/Localization/tr.lproj/Localizable.strings\tclash.match.raise\t", "D1", NOBET),
    ("M16 L-12 EN burn geri", LZ_EN, "the sacrifice is used up and the Boost Scrolls are spent", "the sacrifice and the Boost Scrolls burn", "K3", NOBET),
    ("M17 ek391 Y7d: ardıl defter satırı yokken onay 94 devredilmez", DEFTER,
     "CryptoHighway/Localization/tr.lproj/Localizable.strings\tforge.need.twoOptions\ttr\t",
     "#CryptoHighway/Localization/tr.lproj/Localizable.strings\tforge.need.twoOptions\ttr\t", "Y7c", EK391),
    ("M18 onaylı satır onaysız deftere döner (ters kural)", ONAYSIZ, "→ defter 0.",
     "→ defter 0.\nCryptoHighway/Localization/tr.lproj/Localizable.strings\tclash.match.raise\ttr\tc9012938763f\t5", "D1", NOBET),
    ("M19 onay 113 atfı düşer", DEFTER, "onay 113 (DENETIM", "onay 131 (DENETIM", "D1", NOBET),
    ("K1 kontrol: SKArena yorumu değişir", AR_TR, "/* I5-d · düello + royale ekranları */", "/* I5-d · düello + royale ekranları (462) */", None, NOBET),
    ("K2 kontrol: First Strike özel adı küçük harf değil", UY_TR, '"uyanis.strike.long" = "Long";', '"uyanis.strike.long" = "Long";\n"uyanis.k2.kontrol" = "First Strike";', None, NOBET),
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
    artik = subprocess.run(["git", "diff", "--stat"], cwd=KOK, capture_output=True, text=True).stdout.strip()
    print(f"\nKARNE {tutan}/{len(MUTASYONLAR)} · artık: {'0' if not artik else artik}")
    return 0 if tutan == len(MUTASYONLAR) and not artik else 1


if __name__ == "__main__":
    raise SystemExit(calistir())
