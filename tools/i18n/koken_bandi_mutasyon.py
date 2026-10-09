#!/usr/bin/env python3
"""
MUTASYON SINAVI — koken_bandi_guard.py (iOS Blok 139, 2026-10-09)

Her mutasyon KENDİ yasasını kırmalıdır; kaynak her mutasyondan sonra baytı
baytına geri konur (SHA). Yeşil kalması gerekenler (`yasa=None`) nöbetin
yoruma ve önizlemeye takılmadığını ölçer.

⚠ Nöbet DEĞİLDİR (kaynağı yazar); keşif deseni bilerek taşınmaz.
⚠ Koşarken aynı ağaçta düzenleme ya da derleme yapma: mutant okunur.
"""
from __future__ import annotations

import hashlib
import os
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
NOBET = Path(__file__).with_name("koken_bandi_guard.py")
DEFTER = Path(__file__).with_name("koken_bandi_onaysiz_tr.txt")
EN = UYG / "Localization" / "en.lproj" / "Localizable.strings"
TR = UYG / "Localization" / "tr.lproj" / "Localizable.strings"
SICIL_TR = UYG / "Localization" / "tr.lproj" / "Sicil.strings"
KOKEN = UYG / "Components" / "Inventory" / "KokenKapisi.swift"
SAHNE = UYG / "View" / "Main" / "Profile" / "ProfileSubViews" / "ItemStageView.swift"
ZAMAN = UYG / "Components" / "Inventory" / "RelicLore.swift"

MUTASYONLAR = [
    ("M1 kanal adı sabit İngilizceye döner", "B1", KOKEN,
     "var ad: String { SicilMetin.t(adKey) }", 'var ad: String { "LFA DROP" }'),
    ("M2 ORIGIN etiketi sabit dizeye döner", "B1", KOKEN,
     'static var HUCRE_ETIKETI: String { AppLocale.t("koken.band.origin") }',
     'static let HUCRE_ETIKETI = "ORIGIN"'),
    ("M3 OWNED hücresi sabit dizeye döner", "B1", SAHNE,
     'statCell(AppLocale.t("item.band.owned"), ', 'statCell("OWNED", '),
    ("M4 GILDED ★ yedeği sabit EARNED", "B1", SAHNE,
     '?? AppLocale.t("koken.band.earned"), accent: .brandGold)', '?? "EARNED", accent: .brandGold)'),
    ("M5 FIRST 10,000 sabit dizeye döner", "B1", KOKEN,
     'return AppLocale.t("koken.band.first10k")', 'return "FIRST 10,000"'),
    ("M6 EN kanonik değişir", "B2", EN,
     '"koken.band.origin" = "ORIGIN";', '"koken.band.origin" = "ORIGINS";'),
    ("M7 TR satırı düşer", "B2", TR,
     '"item.band.level" = "SEVİYE";\n', ""),
    ("M8 TR = EN (çevrilmemiş)", "B3", TR,
     '"item.band.forged" = "REFORGE EDİLDİ";', '"item.band.forged" = "REFORGED";'),
    ("M9 LFA çevrilir (KARAR 57/58)", "B3", SICIL_TR,
     '"sicil.line.drop" = "LFA DÜŞÜŞÜ";', '"sicil.line.drop" = "ODAK DÜŞÜŞÜ";'),
    ("M10 mono bantta küçük harf", "B3", TR,
     '"item.band.owned" = "ELİNDE";', '"item.band.owned" = "Elinde";'),
    ("M11 onaysız satır defterden düşer", "B4", DEFTER,
     "item.band.owned       # Blok 139 · ELİNDE\n", ""),
    ("M12 defterde yinelenen satır", "B4", DEFTER,
     "koken.band.origin     # Blok 139 · KÖKEN\n",
     "koken.band.origin     # Blok 139 · KÖKEN\nkoken.band.origin\n"),
    ("M13 istisnanın dizesi değişir (bayat istisna)", "B5", SAHNE,
     'if info.isPrimalAncient { return "MAX" }', 'if info.isPrimalAncient { return "+MAX" }'),
    ("M14 tarih damgası kod kipinde büyür", "B6", ZAMAN,
     "return display.string(from: d).buyukHarf(.dil)", "return display.string(from: d).buyukHarf(.kod)"),
    ("M15 tarih biçimcisi en_US_POSIX'e döner", "B6", ZAMAN,
     "f.locale = UygulamaDili.yerel", 'f.locale = Locale(identifier: "en_US_POSIX")'),
    ("M16 statCell deseni bozulur (vakum)", "B7", NOBET,
     r'(SAHNE, "statCell", re.compile(r"\bstatCell\s*', r'(SAHNE, "statCell", re.compile(r"\bstatCellX\s*'),
    ("M17 VoiceOver etiketi kendi sabitini kurar (vakum)", "B7", KOKEN,
     '.accessibilityLabel(Text("\\(KokenSozlugu.HUCRE_ETIKETI), \\(govde)"))\n                .accessibilityHint',
     '.accessibilityLabel(Text("ORIGIN, \\(govde)"))\n                .accessibilityHint'),
    ("M18 eylem bandı durum satırı sabit dizeye döner", "B1", SAHNE,
     'bandStatus(AppLocale.t("item.band.consumed"))', 'bandStatus("CONSUMED IN THE FORGE — CARRIES NO SLOT")'),
    ("M19 slotlu durum satırı ara değerli sabit dizeye döner", "B1", SAHNE,
     'bandStatus(AppLocale.t("item.band.equippedDojo", slot), color: accent)',
     'bandStatus("EQUIPPED · DOJO SLOT \\(slot)", color: accent)'),
    ("M20 bandStatus deseni bozulur (vakum)", "B7", NOBET,
     r'(SAHNE, "bandStatus", re.compile(r"\bbandStatus\s*', r'(SAHNE, "bandStatus", re.compile(r"\bbandStatusX\s*'),
    ("K3 biçim belirteci küçük harf sayılmaz (yeşil kalmalı)", None, TR,
     '"item.band.equippedMarket" = "KUŞANILI · MARKET YUVASI %d";', '"item.band.equippedMarket" = "KUŞANILI · MARKET YUVASI %1$d";'),
    ("K1 yorumdaki eski ad sayılmaz (yeşil kalmalı)", None, KOKEN,
     "var ad: String { SicilMetin.t(adKey) }", 'var ad: String { SicilMetin.t(adKey) } // eski: "LFA DROP"'),
    ("K2 önizleme dizesi sayılmaz (yeşil kalmalı)", None, KOKEN,
     'sourceLabel: "Sıralama · Primal",', 'sourceLabel: "LEADERBOARD · PRIMAL",'),
]


def sha(p: Path) -> str:
    return hashlib.sha256(p.read_bytes()).hexdigest()


def kos() -> tuple[int, str]:
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=os.environ.copy())
    return r.returncode, r.stdout


def calis() -> int:
    rc, cikti = kos()
    if rc != 0:
        print("🔴 taban kırmızı — mutasyon anlamsız\n" + cikti)
        return 1
    kotu = 0
    for ad, yasa, yol, eski, yeni in MUTASYONLAR:
        once = sha(yol)
        ham = yol.read_text(encoding="utf-8")
        if ham.count(eski) != 1:
            print(f"⚪ {ad}: çapa bulunamadı ({ham.count(eski)}) — mutasyon kurulamadı")
            kotu += 1
            continue
        try:
            yol.write_text(ham.replace(eski, yeni), encoding="utf-8")
            rc, cikti = kos()
        finally:
            yol.write_text(ham, encoding="utf-8")
        assert sha(yol) == once, f"geri konmadı: {yol}"
        if yasa is None:
            tamam = rc == 0
            print(f"{'✅ yeşil kaldı' if tamam else '🔴 YANLIŞ KIRMIZI'} · {ad}")
        else:
            tamam = rc == 1 and f"🔴 {yasa} " in cikti
            print(f"{'🔴 yakalandı' if tamam else '🟢 KAÇTI'} · {ad} ({yasa})")
        if not tamam:
            print("   " + cikti.strip().replace("\n", "\n   ")[:600])
        kotu += 0 if tamam else 1
    rc, _ = kos()
    if rc != 0:
        print("🔴 son ağaç yeşil değil")
        kotu += 1
    print(f"{len(MUTASYONLAR) - kotu}/{len(MUTASYONLAR)} mutasyon tuttu")
    return 1 if kotu else 0


if __name__ == "__main__":
    raise SystemExit(calis())
