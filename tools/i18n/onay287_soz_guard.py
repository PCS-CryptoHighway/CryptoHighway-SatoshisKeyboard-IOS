#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — Onay 287 · iOS söz dilimi (X298 Signal alt sayfaları · G11 yuva / başlık · G13 Mağaza · G15 envanter
süzgeci ve künyesi · G4 rol · G6 «LFA Bilgileri»), 2026-11-16

Kaynak: `DENETIM-TR-ONAY-287.md` «Kesin baytlar» + «Uygulama». Baytları bağımsız okur yazdı; bu nöbet onları
sha256[:12] ile çiviler ve çizim yerinin o anahtarı okuduğunu sınar.

  B  BAYT — her anahtarın TR ve EN değeri okurun kesin baytı; TR sha256(UTF-8)[:12] tabloyla aynı.
  K  KOD — çizim satırı tabloyu okuyor (eski çıplak literal / eski çözüm yolu geri gelmedi).
  V1 VAKUM — kaynaklar okunur; okunamayan dosya / bulunamayan anahtar = 🔴.

Koşum: python3 tools/i18n/onay287_soz_guard.py · Mutasyon: `onay287_soz_mutasyon.py` (SK_ONAY287_KOK=<kopya>).
"""
from __future__ import annotations

import hashlib
import os
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from kaynak import strings_kayitlari  # noqa: E402

KOK = Path(os.environ.get("SK_ONAY287_KOK") or Path(__file__).resolve().parents[2])
LOC = KOK / "CryptoHighway" / "Localization"
UYG = KOK / "CryptoHighway"

# (kalem, tablo, anahtar, EN kesin, TR kesin, TR sha256[:12]) — DENETIM-TR-ONAY-287 «Kesin baytlar»
BAYTLAR = [
    ("X298 3a", "Localizable", "signal.leaderboard.col.days", "Days", "Gün", "35784c3627d6"),
    ("X298 3b", "Localizable", "signal.leaderboard.col.count", "Count", "Adet", "fb2a010eeea2"),
    ("X298 3c", "Localizable", "signal.leaderboard.tab.executions", "EXECUTIONS", "UYGULANAN", "e09a723fe0d4"),
    ("X298 3d", "Localizable", "signal.history.exit", "Exit", "Çıkış", "246e2d6478ed"),
    ("X298 3f", "Localizable", "Rank", "Rank", "Sıralama", "544ecff7c397"),
    ("G11 6a", "Localizable", "equip.slot.label", "Slot %lld", "Yuva %lld", "6664779a4487"),
    ("G11 6b", "Loadout", "loadout.title", "WHAT PLAY LOADS", "OYNA NE YÜKLÜYOR", "3faa6e86501f"),
    ("G13 7b", "Localizable", "page.store", "Store", "Mağaza", "df1dd45cbb81"),
    ("G15 8a", "Localizable", "All", "All", "Tümü", "f43a65ad8268"),
    ("G15 8b", "Localizable", "item.unforged", "NOT REFORGED", "REFORGE EDİLMEMİŞ", "8b426af8145f"),
    ("G15 8b", "Localizable", "item.level.base", "BASE", "TABAN", "de26497298ef"),
    ("G15 8c", "Localizable", "item.reforged.count", "REFORGED %dx", "REFORGE EDİLDİ %dx", "8a937883df2b"),
    ("G6 4", "Localizable", "lfa.mode.title.information", "LFA Information", "LFA Bilgileri", "242d5a92af86"),
    # Ayna satırları — evi Server `src/content/sk/i18n/{en,tr}/<grup>.json`; iOS `ayna.py --i18n` ile çeker
    ("X295 1a", "Localizable", "sk.terminal.karne.ucret", "Costs", "Maliyetler", "5f1b714a4b43"),
    # KARAR 172 · Onay 430 (DENETIM-TR-ONAY-430.md, bağımsız okur, KARAR 81 c): etiket rolü baş harfi büyük — yeni okuma.
    ("X295 1b", "Localizable", "sk.terminal.poz.odenen", "Costs paid", "Ödenen maliyet", "bf4d2b9a2c3a"),
    ("X295 1c", "Localizable", "sk.terminal.kayit.ayMaliyeti", "This month you paid %@ in costs.", "Bu ay %@ maliyet ödedin.", "ad93ab8a2454"),
    ("X295 1d", "Localizable", "sk.terminal.kayit.sutunlar", "TRADE · ENTRY → EXIT · COSTS · PNL · SIGNATURE",
     "İŞLEM · GİRİŞ → ÇIKIŞ · MALİYETLER · PNL · İMZA", "7fd4e3e296d3"),
    ("X295 1e", "Localizable", "sk.terminal.kayit.maliyet", "costs %@", "maliyet %@", "47050c46918a"),
    ("X295 2a", "Localizable", "sk.terminal.k.borrow", "Borrow", "Borçlanma", "0f4b4f6b5ce7"),
    ("X295 2b", "Localizable", "sk.terminal.poz.odunc", "Borrow so far", "Borçlanma", "0f4b4f6b5ce7"),  # Onay 430
    ("X295 2c", "Localizable", "sk.terminal.k.toplamDipnot",
     "On an on-chain perps exchange this position would cost about %@ to open and close, plus borrow. In-game parameters.",
     "Zincir üstü kaldıraçlı borsada bu pozisyonu açıp kapatmak yaklaşık %@ tutardı, artı borçlanma. Oyun içi parametreler.",
     "bf8501c45da6"),
    ("G13 7a", "Localizable", "sk.paket.magaza", "Store bundles", "Mağaza paketleri", "fe0b13e11916"),
    ("G29 9", "Localizable", "sk.cekmece.sicil", "PROOF SHELF", "SİCİL", "7b3e9b46f322"),
]
# (1f) ⓘ cümlesi — iOS aynası `SK/Bilgi/icerik-tr/terminal.icerik.tr.json` › terminal.position › nasil[3]
INFO_TR = UYG / "SK" / "Bilgi" / "icerik-tr" / "terminal.icerik.tr.json"
INFO_SHA = "0f5c5e8edf96"

SIG = UYG / "Components" / "Signal"
# (kalem, dosya, bulunmalı, bulunmamalı) — yorum satırları sökülerek bakılır
KOD = [
    ("X298 3a-3b", SIG / "SignalLeaderboardSheet.swift",
     'Text(AppLocale.t(selectedTab == .streak ? "signal.leaderboard.col.days" : "signal.leaderboard.col.count"))',
     '? "Days" : "Count")'),
    ("X298 3c", SIG / "SignalLeaderboardSheet.swift", 'case .execute: return AppLocale.t("signal.leaderboard.tab.executions")',
     "Text(tab.rawValue)"),
    ("X298 3c", SIG / "SignalLeaderboardSheet.swift", "Text(tab.baslik)", None),
    ("X298 3d", SIG / "SignalHistorySection.swift", 'dateLabel(title: AppLocale.t("signal.history.exit")',
     'dateLabel(title: "EXIT"'),
    ("G4 10", SIG / "SignalHistorySection.swift", 'Text(AppLocale.t("signal.streakHistory"))\n                .rdlYazi(.bolum)',
     'Text(AppLocale.t("signal.streakHistory"))\n                .rdlYazi(.kartBasligi)'),
    ("G15 8a", UYG / "View/Main/Profile/ProfileSubViews/Inventory.swift",
     'Text(filter == .all ? AppLocale.t("All") : filter.rawValue)', None),
    ("G15 8b-8c", UYG / "Components/Inventory/InventoryPageItem.swift",
     '? String(format: AppLocale.t("item.reforged.count"), info.displayLevel ?? 0)', '"REFORGED %dx"'),
    ("G15 8b-8c", UYG / "Components/Inventory/InventoryPageItem.swift",
     ': AppLocale.t("item.unforged") + " · " + AppLocale.t("item.level.base")', '"NOT REFORGED · BASE"'),
    # G6: mod adı (Rehberler yapışkan çubuğu + Mod Seç) tablodan; eski çıplak literal geri gelmez
    ("G6 4", UYG / "Components/LFAGame/LFAPairSelectCard.swift",
     'case .information: return AppLocale.t("lfa.mode.title.information")', 'case .information: return "LFA Information"'),
] + [
    (f"G11 6a", UYG / yol, 'Text(AppLocale.t("equip.slot.label", slot))', '"Slot \\(')
    for yol in ("Components/LFAGame/LFAItemEquipSection.swift", "Components/LFAGame/CryptoMarketEquipSection.swift",
                "View/Main/Game/CryptoEquipmentView.swift")
] + [
    (f"G11 6a", UYG / yol, 'AppLocale.t("equip.slot.label", selectedSlot ?? 1),', None)
    for yol in ("Components/LFAGame/LFAItemEquipSection.swift", "Components/LFAGame/CryptoMarketEquipSection.swift",
                "View/Main/Game/CryptoEquipmentView.swift")
]


def sha(s: str) -> str:
    return hashlib.sha256(s.encode("utf-8")).hexdigest()[:12]


def kodsuz(s: str) -> str:
    return "\n".join(l for l in s.split("\n") if not l.strip().startswith("//"))


def main() -> int:
    yasa: dict[str, list[str]] = {"B": [], "K": [], "V1": []}
    tablolar: dict[tuple[str, str], dict] = {}

    def tablo(dil: str, ad: str) -> dict:
        if (dil, ad) not in tablolar:
            p = LOC / f"{dil}.lproj" / f"{ad}.strings"
            try:
                tablolar[(dil, ad)] = strings_kayitlari(p.read_text(encoding="utf-8"))
            except OSError as e:
                yasa["V1"].append(f"okunamadı: {dil}.lproj/{ad}.strings ({e})")
                tablolar[(dil, ad)] = {}
        return tablolar[(dil, ad)]

    for kalem, ad, anahtar, en_k, tr_k, tr_sha in BAYTLAR:
        if sha(tr_k) != tr_sha:
            yasa["B"].append(f"{kalem} {anahtar}: nöbetin TR sabiti tablo sha'sını tutmuyor ({sha(tr_k)} ≠ {tr_sha})")
        en, tr = tablo("en", ad), tablo("tr", ad)
        if anahtar not in en or anahtar not in tr:
            yasa["V1"].append(f"{kalem} {ad}.strings: `{anahtar}` EN/TR tablosunda yok")
            continue
        if en[anahtar] != en_k:
            yasa["B"].append(f"{kalem} {ad}/{anahtar}: EN «{en[anahtar]}» ≠ kesin «{en_k}»")
        if tr[anahtar] != tr_k:
            yasa["B"].append(f"{kalem} {ad}/{anahtar}: TR «{tr[anahtar]}» ({sha(tr[anahtar])}) ≠ kesin «{tr_k}» ({tr_sha})")

    okunan: dict[Path, str] = {}
    for kalem, p, var, yok in KOD:
        if p not in okunan:
            try:
                okunan[p] = kodsuz(p.read_text(encoding="utf-8"))
            except OSError as e:
                yasa["V1"].append(f"okunamadı: {p.name} ({e})")
                okunan[p] = ""
        t = okunan[p]
        if not t:
            continue
        if var not in t:
            yasa["K"].append(f"{kalem} {p.name}: `{var}` yok")
        if yok and yok in t:
            yasa["K"].append(f"{kalem} {p.name}: eski yol `{yok}` duruyor")

    # G13 şartı (NOT-9): «Store» rol sözü — kanonik ad listesinde kalırsa «Mağaza» ihlal sayılır
    import re
    try:
        kanon = (KOK / "tools" / "i18n" / "kanonik_ad_guard.py").read_text(encoding="utf-8")
        m = re.search(r"^KANONIK = \[(.*?)^\]", kanon, flags=re.S | re.M)
        if not m:
            yasa["V1"].append("kanonik_ad_guard: `KANONIK = [` listesi bulunamadı")
        elif re.search(r"'Store'", m.group(1)):
            yasa["K"].append("G13 kanonik_ad_guard KANONIK hâlâ 'Store' taşıyor (Onay 287 NOT-9: rol sözü)")
    except OSError as e:
        yasa["V1"].append(f"okunamadı: kanonik_ad_guard.py ({e})")

    # G15 (8b): iki parçanın birleşimi okurun bütün baytı «REFORGE EDİLMEMİŞ · TABAN» (121a318cdf50)
    tr = tablo("tr", "Localizable")
    birlesik = tr.get("item.unforged", "") + " · " + tr.get("item.level.base", "")
    if sha(birlesik) != "121a318cdf50":
        yasa["B"].append(f"G15 8b künye birleşimi «{birlesik}» ({sha(birlesik)}) ≠ 121a318cdf50")

    # X295 (1f): ⓘ «Maliyetler satırı» cümlesi karne satırıyla aynı sözü anar (KARAR 58 b)
    import json
    try:
        bilgi = json.loads(INFO_TR.read_text(encoding="utf-8"))
        nasil = bilgi.get("sayfalar", {}).get("terminal.position", {}).get("nasil", [])
        if len(nasil) != 4:
            yasa["V1"].append(f"X295 1f terminal.position.nasil {len(nasil)} öğe (4 beklenir)")
        elif sha(nasil[3]) != INFO_SHA:
            yasa["B"].append(f"X295 1f terminal.position.nasil[3] sha {sha(nasil[3])} ≠ {INFO_SHA}")
    except (OSError, ValueError) as e:
        yasa["V1"].append(f"okunamadı: {INFO_TR.name} ({e})")

    kirmizi = {k: v for k, v in yasa.items() if v}
    if kirmizi:
        print("🔴 onay287_soz:")
        for k, v in kirmizi.items():
            for s in v:
                print(f"   {k}  {s}")
        return 1
    print(f"✅ onay287_soz: B {len(BAYTLAR)} anahtar kesin baytta (EN + TR, TR sha tabloyla aynı) · "
          f"K {len(KOD)} çizim yeri tabloyu okuyor · {len(okunan)} kaynak dosya okundu")
    return 0


if __name__ == "__main__":
    sys.exit(main())
