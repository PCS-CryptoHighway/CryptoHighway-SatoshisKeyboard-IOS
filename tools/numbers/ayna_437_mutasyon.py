#!/usr/bin/env python3
"""ayna_437_guard MUTASYON KARNESİ — iOS Blok 437-I.

Her mutasyon bir dosyada tek değişiklik yapar, nöbeti koşar, nöbetin KIRMIZI ve
beklenen yasayla düşmesini ister; dosya her koşudan sonra okunduğu hâline döner
(try/finally). Alarm yok: kesilen koşu artık bırakır. Son satır `git diff` artığını sayar.
"""
from __future__ import annotations

import os
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools" / "numbers" / "ayna_437_guard.py"
CEK = "CryptoHighway/Components/LFAGame/Sefer/SeferCekirdegi.swift"
VM = "CryptoHighway/ViewModel/SeferViewModel.swift"
SEN = "CryptoHighway/Localization/en.lproj/Sefer.strings"
STR = "CryptoHighway/Localization/tr.lproj/Sefer.strings"
SBT = "ContentPacks/sefer/Sefer.tr.strings.pending"
MET = "CryptoHighway/Components/Sefer/SeferMetin.swift"
ONAYLI = "tools/i18n/ayna437_onayli.txt"
ONAYSIZ = "tools/i18n/ayna437_onaysiz_tr.txt"

# (ad, dosya, eski, yeni, beklenen yasa öneki)
MUTASYONLAR: list[tuple[str, str, str, str, str]] = [
    ("M1 para birimi listesinden H2O düşer", CEK, '["GOLD", "H2O"]', '["GOLD"]', "S1"),
    ("M2 consumable kolu teçhizat sözüne döner", CEK,
     'if consumable { return "sefer.reject.spent" }', 'if consumable { return "sefer.reject.notGear" }', "S1"),
    ("M3 oyunsuz kol silinir", CEK, 'if gameId == nil { return "sefer.reject.notGear" }', "", "S1"),
    ("M4 aday listesi süzmez", CEK, "gameId: gameId) == nil }", "gameId: gameId) == nil || true }", "S1"),
    ("M5 VM SEFER_TUKETILIR eşlemesi düşer", VM, 'case (422, "SEFER_TUKETILIR")', 'case (422, "SEFER_TUKETILIR_X")', "S2"),
    ("M6 gonder hatası ErrorMapper'a döner", VM,
     "self.hataMesaji = Self.gonderHatasi(error)", "self.hataMesaji = ErrorMapper.toAppError(error).localizedMessage", "S2"),
    ("M7 TR bayt yeniden yazılır", STR, '"Yol yalnız teçhizat alır.";', '"Yol yalnızca teçhizat alır.";', "S3"),
    ("M8 .pending ikizi sapar", SBT, '"Harcanan eşya sefere girmez.', '"Tüketilen eşya sefere girmez.', "S3"),
    ("M9 EN yedek eski «Consumables» baytına döner", MET,
     '"sefer.reject.spent": "Spent items do not go out.', '"sefer.reject.spent": "Consumables do not go out.', "S3"),
    ("M10 onaylı satır onaysız deftere taşınır", ONAYSIZ, "# Sütunlar: tablo · anahtar · dil · sha256[:12].",
     "# Sütunlar: tablo · anahtar · dil · sha256[:12].\n"
     "CryptoHighway/Localization/tr.lproj/Sefer.strings\tsefer.reject.notGear\ttr\t6a32465ed1a5", "D1"),
    ("M11 onaylı satır düşer", ONAYLI, "CryptoHighway/Localization/tr.lproj/Sefer.strings\tsefer.reject.spent\t",
     "#CryptoHighway/Localization/tr.lproj/Sefer.strings\tsefer.reject.spent\t", "D1"),
    ("M12 defter sha'sı bozulur", ONAYLI, "\t6a32465ed1a5\t", "\t6a32465ed1a6\t", "D1"),
    ("M13 EN canlı bayt sapar (D1 EN sha)", SEN, '"The road takes only gear.";', '"The road only takes gear.";', "D1"),
    ("M14 ⓘ TR alanı eski bayta döner (onay 94-S DÜZELT)", "CryptoHighway/SK/Bilgi/icerik-tr/vote.icerik.tr.json",
     "Reforge işlemlerine", "reforge'una", "D1"),
    ("M15 ors kapalı sözü eski bayta döner", "CryptoHighway/Localization/tr.lproj/Localizable.strings",
     '"Klavye Reforge işlemi bu hesapta', '"Klavye reforge\'u bu hesapta', "D1"),
    ("M17 TR pazar sözü yeniden yazılır", "CryptoHighway/Localization/tr.lproj/Localizable.strings",
     '"Pazarda yalnız Standard +0', '"Pazarda sadece Standard +0', "P1"),
    ("M18 seviyeli kural +0'ı da kapsar", "CryptoHighway/Model/UserItem.swift",
     "level > 0 && availableQuantity > 0", "level >= 0 && availableQuantity > 0", "P2"),
    ("M19 eşya sahnesi sözü susturur", "CryptoHighway/View/Main/Profile/ProfileSubViews/ItemStageView.swift",
     "} else if item.seviyeliIlanRedi {", "} else if item.seviyeliIlanRedi && false {", "P2"),
    ("M20 Caravan boş durumu eski sebebe döner", "CryptoHighway/Components/Silkroad/CreateStoreItem.swift",
     '? "market.leveled.reject" : "createstore.empty.listable.body"', '? "createstore.empty.listable.body" : "createstore.empty.listable.body"', "P2"),
    ("M21 Terminal SELL sunucu sözünü atlar", "CryptoHighway/ViewModel/MarketPlaceViewModel.swift",
     "self.isSellAnItemError = appError.localizedMessage", "self.isSellAnItemError = appError.message", "P3"),
    ("M22 L-1 EN eski «CONSUMED» baytına döner", SEN.replace("Sefer", "Localizable"),
     '"SPENT IN THE REFORGE — CARRIES NO SLOT"', '"CONSUMED IN THE REFORGE — CARRIES NO SLOT"', "H1"),
    ("M23 L-1 TR değişir", STR.replace("Sefer", "Localizable"),
     '"REFORGE\'DA HARCANIR — YUVA TAŞIMAZ"', '"REFORGE\'DA TÜKETİLİR — YUVA TAŞIMAZ"', "H1"),
    ("M24 L-5 TR tek fiile döner", STR.replace("Sefer", "Localizable"),
     "yüklediğin her Boost Scroll harcanır.", "yüklediğin her Boost Scroll tükenir.", "H1"),
    ("M25 L-5 EN «consumed»a döner", SEN.replace("Sefer", "Localizable"),
     "every Boost Scroll you loaded is spent.", "every Boost Scroll you loaded is consumed.", "H1"),
    ("M26 onay 105 satırı onaysız deftere döner", ONAYSIZ, "→ defter 0.",
     "→ defter 0.\nCryptoHighway/Localization/tr.lproj/Localizable.strings\tforge.tut.fail.burned.desc\ttr\tc735ca91dd5b", "H2"),
    ("M27 onay 105 sha'sı bozulur", ONAYLI, "\tc735ca91dd5b\t718d3fca3527", "\tc735ca91dd5c\t718d3fca3527", "H2"),
    ("M28 onay 105 atfı düşer", ONAYLI, "\titem.band.consumed\tonay 105\t", "\titem.band.consumed\tonay 131\t", "H2"),
    ("M16 ⓘ defter vakumu (94-S satırı düşer)", ONAYLI, "\tsayfalar/vote.weight/nasil[0]\t", "\tsayfalar/vote.weight/nasil[0]-\t", "D1"),
    ("M29 ek onaylı satırın ilk onayı değişir (94-S + 257 sayımı)", ONAYLI, "\tsayfalar/vote.weight/nasil[0]\tonay 94-S + 257\t", "\tsayfalar/vote.weight/nasil[0]\tonay 95-S + 257\t", "D1"),
]


def kos() -> tuple[int, str]:
    r = subprocess.run([sys.executable, str(NOBET)], cwd=KOK, capture_output=True, text=True, env=os.environ.copy())
    return r.returncode, r.stdout + r.stderr


def calistir() -> int:
    kod, cikti = kos()
    if kod != 0:
        print("🔴 TABAN KIRMIZI — mutasyon koşulmaz\n" + cikti)
        return 1
    tutan = 0
    for ad, dosya, eski, yeni, yasa in MUTASYONLAR:
        p = KOK / dosya
        asil = p.read_text(encoding="utf-8")
        if asil.count(eski) != 1:
            print(f"⚠ {ad}: çapa {asil.count(eski)} kez — ÖLÇÜLEMEDİ")
            continue
        try:
            p.write_text(asil.replace(eski, yeni), encoding="utf-8")
            kod, cikti = kos()
        finally:
            p.write_text(asil, encoding="utf-8")
        yakaladi = kod == 1 and f"🔴 {yasa} ·" in cikti
        tutan += yakaladi
        print(f"{'✓' if yakaladi else '✗'} {ad} → kod {kod}, beklenen {yasa}")
    artik = subprocess.run(["git", "diff", "--stat"], cwd=KOK, capture_output=True, text=True).stdout.strip()
    print(f"\nKARNE {tutan}/{len(MUTASYONLAR)} · artık: {'0' if not artik else artik}")
    return 0 if tutan == len(MUTASYONLAR) and not artik else 1


if __name__ == "__main__":
    raise SystemExit(calistir())
