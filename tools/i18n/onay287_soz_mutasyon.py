#!/usr/bin/env python3
"""ONAY 287 SÖZ DİLİMİ — mutasyon koşusu (2026-11-16) · tools/i18n/onay287_soz_guard.py

Nöbetin okuduğu dosyaların GEÇİCİ kopyası bozulur; nöbet `SK_ONAY287_KOK=<kopya>` ile koşar ve beklenen yasayla
KIRMIZI olmalı. KONTROL yeşil kalır. Depoya YAZILMAZ. Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/i18n/onay287_soz_guard.py"
TRL = "CryptoHighway/Localization/tr.lproj/Localizable.strings"
ENL = "CryptoHighway/Localization/en.lproj/Localizable.strings"
LB = "CryptoHighway/Components/Signal/SignalLeaderboardSheet.swift"
HS = "CryptoHighway/Components/Signal/SignalHistorySection.swift"

KOPYALANAN = [
    "CryptoHighway/Localization",
    "CryptoHighway/Components/Signal",
    "CryptoHighway/Components/LFAGame/LFAItemEquipSection.swift",
    "CryptoHighway/Components/LFAGame/CryptoMarketEquipSection.swift",
    "CryptoHighway/View/Main/Game/CryptoEquipmentView.swift",
    "tools/i18n/kanonik_ad_guard.py",
    "CryptoHighway/View/Main/Profile/ProfileSubViews/Inventory.swift",
    "CryptoHighway/Components/Inventory/InventoryPageItem.swift",
    "CryptoHighway/SK/Bilgi/icerik-tr/terminal.icerik.tr.json",
    "CryptoHighway/Components/LFAGame/LFAPairSelectCard.swift",
]
INFO = "CryptoHighway/SK/Bilgi/icerik-tr/terminal.icerik.tr.json"
INV = "CryptoHighway/View/Main/Profile/ProfileSubViews/Inventory.swift"
IPI = "CryptoHighway/Components/Inventory/InventoryPageItem.swift"
EQ = "CryptoHighway/Components/LFAGame/LFAItemEquipSection.swift"
CEV = "CryptoHighway/View/Main/Game/CryptoEquipmentView.swift"

MUTANTLAR = [
    ("M1 Rank eski «Derece»", TRL, '"Rank" = "Sıralama";', '"Rank" = "Derece";', "B"),
    ("M2 Count yaklaşık «Sayı»", TRL, '"signal.leaderboard.col.count" = "Adet";', '"signal.leaderboard.col.count" = "Sayı";', "B"),
    ("M3 UYGULANAN yerine UYGULAMALAR", TRL, '"signal.leaderboard.tab.executions" = "UYGULANAN";',
     '"signal.leaderboard.tab.executions" = "UYGULAMALAR";', "B"),
    ("M4 EN Exit büyük harfe", ENL, '"signal.history.exit" = "Exit";', '"signal.history.exit" = "EXIT";', "B"),
    ("M5 TR Days kaydı silinir", TRL, '"signal.leaderboard.col.days" = "Gün";\n', "", "V1"),
    ("M6 sütun eski verbatim üçlüye döner", LB,
     'Text(AppLocale.t(selectedTab == .streak ? "signal.leaderboard.col.days" : "signal.leaderboard.col.count"))',
     'Text(selectedTab == .streak ? "Days" : "Count")', "K"),
    ("M7 sekme rawValue'ya döner", LB, "Text(tab.baslik)", "Text(tab.rawValue)", "K"),
    ("M8 EXECUTIONS tablodan okunmaz", LB, 'case .execute: return AppLocale.t("signal.leaderboard.tab.executions")',
     "case .execute: return rawValue", "K"),
    ("M9 EXIT literali geri gelir", HS, 'dateLabel(title: AppLocale.t("signal.history.exit")', 'dateLabel(title: "EXIT"', "K"),
    ("M10 yuva satırı eski literal", EQ, 'Text(AppLocale.t("equip.slot.label", slot))', 'Text("Slot \\(slot)")', "K"),
    ("M11 diyalog başlığı eski literal", CEV, 'AppLocale.t("equip.slot.label", selectedSlot ?? 1),', '"Slot \\(selectedSlot ?? 1)",', "K"),
    ("M12 TR yuva «Slot»", TRL, '"equip.slot.label" = "Yuva %lld";', '"equip.slot.label" = "Slot %lld";', "B"),
    ("M13 başlık LFA OYNA (yazanın RET baytı)", "CryptoHighway/Localization/tr.lproj/Loadout.strings",
     '"loadout.title" = "OYNA NE YÜKLÜYOR";', '"loadout.title" = "LFA OYNA NE YÜKLÜYOR";', "B"),
    ("M14 page.store EN kopyası", TRL, '"page.store" = "Mağaza";', '"page.store" = "Store";', "B"),
    ("M15 Store kanonik listeye döner", "tools/i18n/kanonik_ad_guard.py", "    'Streak', 'Core', 'Quantum', 'LFA',\n",
     "    'Streak', 'Core', 'Store', 'Quantum', 'LFA',\n", "K"),
    ("M16 süzgeç rawValue'ya döner", INV, 'Text(filter == .all ? AppLocale.t("All") : filter.rawValue)', "Text(filter.rawValue)", "K"),
    ("M17 künye eski EN literali", IPI, ': AppLocale.t("item.unforged") + " · " + AppLocale.t("item.level.base")', ': "NOT REFORGED · BASE"', "K"),
    ("M18 reforge dalı eski literal", IPI, 'String(format: AppLocale.t("item.reforged.count"), info.displayLevel ?? 0)',
     'String(format: "REFORGED %dx", info.displayLevel ?? 0)', "K"),
    ("M19 TR büyük X (KARAR 62 c)", TRL, '"item.reforged.count" = "REFORGE EDİLDİ %dx";', '"item.reforged.count" = "REFORGE EDİLDİ %dX";', "B"),
    ("M20 TABAN parçası kayar", TRL, '"item.level.base" = "TABAN";', '"item.level.base" = "BAZ";', "B"),
    ("M21 Streak Geçmişi kart başlığına döner", HS, 'Text(AppLocale.t("signal.streakHistory"))\n                .rdlYazi(.bolum)',
     'Text(AppLocale.t("signal.streakHistory"))\n                .rdlYazi(.kartBasligi)', "K"),
    ("M22 sütun başlığı yazanın RET baytı «MALİYET»", TRL, "· MALİYETLER · PNL", "· MALİYET · PNL", "B"),
    ("M23 Borrow eski «Ödünç»", TRL, '"sk.terminal.k.borrow" = "Borçlanma";', '"sk.terminal.k.borrow" = "Ödünç";', "B"),
    ("M24 EN çekmece «SICIL»a döner", ENL, '"sk.cekmece.sicil" = "PROOF SHELF";', '"sk.cekmece.sicil" = "SICIL";', "B"),
    ("M25 ⓘ eski «Ücretler satırı»", INFO, "kayma Maliyetler satırındadır", "kayma Ücretler satırındadır", "B"),
    ("M26 G6 çıplak literale döner", "CryptoHighway/Components/LFAGame/LFAPairSelectCard.swift",
     'case .information: return AppLocale.t("lfa.mode.title.information")', 'case .information: return "LFA Information"', "K"),
    ("M27 G6 TR EN kopyası", TRL, '"lfa.mode.title.information" = "LFA Bilgileri";', '"lfa.mode.title.information" = "LFA Information";', "B"),
    ("M28 G6 TR «LFA Bilgisi»", TRL, '"lfa.mode.title.information" = "LFA Bilgileri";', '"lfa.mode.title.information" = "LFA Bilgisi";', "B"),
    ("M29 G6 EN kayar", ENL, '"lfa.mode.title.information" = "LFA Information";', '"lfa.mode.title.information" = "LFA Info";', "B"),
    ("M30 G6 TR kaydı silinir", TRL, '"lfa.mode.title.information" = "LFA Bilgileri";\n', "", "V1"),
    ("KONTROL yorum satırı", LB, "    // MARK: - Column Headers\n", "    // MARK: - Column Headers · kontrol\n", None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_ONAY287_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=300)
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-onay287-mut-") as d:
        kopya = Path(d)
        for g in KOPYALANAN:
            k, h = KOK / g, kopya / g
            h.parent.mkdir(parents=True, exist_ok=True)
            if k.is_dir():
                shutil.copytree(k, h)
            else:
                shutil.copy2(k, h)
        k, c = kos(kopya)
        print(f"M0 temiz kopya exit={k}  {c.splitlines()[-1][:110] if c else ''}")
        if k != 0:
            print(c)
            return 1
        for ad, dosya, eski, yeni, beklenen in MUTANTLAR:
            p = kopya / dosya
            t = p.read_text(encoding="utf-8")
            if eski not in t:
                print(f"🔴 {ad}: çapa yok ({dosya})")
                continue
            p.write_text(t.replace(eski, yeni, 1), encoding="utf-8")
            k, c = kos(kopya)
            p.write_text(t, encoding="utf-8")
            son = c.splitlines()[-1][:100] if c else ""
            ok = (k == 0) if beklenen is None else (k != 0 and any(l.strip().startswith(beklenen + " ") for l in c.splitlines()))
            tamam += ok
            print(f"{'✅' if ok else '🔴'} {ad} → exit={k} {('(' + beklenen + ')') if beklenen else '(kontrol)'} {son}")
    print(f"TOPLAM {tamam}/{len(MUTANTLAR)}")
    return 0 if tamam == len(MUTANTLAR) else 1


if __name__ == "__main__":
    raise SystemExit(main())
