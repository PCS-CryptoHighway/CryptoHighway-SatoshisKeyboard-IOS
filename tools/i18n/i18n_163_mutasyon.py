#!/usr/bin/env python3
"""
MUTASYON SINAVI — i18n_163_guard.py (iOS Blok 163, 2026-10-09)

Her mutasyon KENDİ yasasını kırmalıdır; kontrol mutasyonu (yasa None) nöbeti
yeşil bırakmalıdır. Kaynak her mutasyondan sonra baytı baytına geri konur (SHA).
⚠ Nöbet DEĞİLDİR (kaynağı yazar); keşif deseni bilerek taşınmaz.
"""
import hashlib
import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
UYG = KOK / "CryptoHighway"
EN_UY = UYG / "Localization" / "en.lproj" / "SKUyanis.strings"
TR_UY = UYG / "Localization" / "tr.lproj" / "SKUyanis.strings"
TR = UYG / "Localization" / "tr.lproj" / "Localizable.strings"
UY_METIN = UYG / "SK" / "Uyanis" / "SKUyanisMetin.swift"
KART = UYG / "NewComponents" / "Activity" / "OrderPresenceCard.swift"
OYUN = UYG / "NewComponents" / "Activity" / "GameModulesCard.swift"
HUB = UYG / "View" / "Main" / "Games" / "GamesHubView.swift"
GUNLUK = UYG / "NewComponents" / "Activity" / "DailyChallengeActivityCard.swift"
VM = UYG / "ViewModel" / "OrdersViewModel.swift"
WR = UYG / "Components" / "WhatRemains" / "WhatRemainsSerit.swift"
HUNT = UYG / "Components" / "Hunt" / "HuntLedgerView.swift"
TR_RH = UYG / "Localization" / "tr.lproj" / "RecordHall.stringsdict"
DEFTER = Path(__file__).with_name("i18n163_onaysiz_tr.txt")
NOBET = Path(__file__).with_name("i18n_163_guard.py")

MUTASYONLAR = [
    ("M1 EN bağlama düğmesi geri: Connect", "B1", EN_UY,
     '"uyanis.baglanti.bagla" = "Connect account";', '"uyanis.baglanti.bagla" = "Connect";'),
    ("M2 TR bağlama düğmesi geri: Bağla", "B1", TR_UY,
     '"uyanis.baglanti.bagla" = "Hesabı bağla";', '"uyanis.baglanti.bagla" = "Bağla";'),
    ("M3 Swift EN yedeği tablodan ayrışır", "B1", UY_METIN,
     '"uyanis.baglanti.bagla": "Connect account",', '"uyanis.baglanti.bagla": "Connect",'),
    ("M4 başka satırda çıplak TR Bağla", "B2", TR_UY,
     '"uyanis.baglanti.alt" = "3 saniyede bağla";', '"uyanis.baglanti.alt" = "Bağla";'),
    ("M5 Order kartı katkı 0 sabit EN'e döner", "O1", KART,
     ': AppLocale.t("orders.presence.mine.zero")', ': "your first mark awaits"'),
    ("M6 Order kartı halk adı sabit EN'e döner", "O1", KART,
     'case .bushido: p = AppLocale.t("purchase.orders.people.bushido")', 'case .bushido: p = "The Still Hand"'),
    ("M7 DŌJŌ çipi sabit EN'e döner", "O2", OYUN,
     'BrandChip(AppLocale.t("activity.gameModules.live"), accent: Color.brandCyan)',
     'BrandChip("DŌJŌ LIVE", accent: Color.brandCyan)'),
    ("M8 hub LIVE çipi sabit EN'e döner (bir tanesi)", "O2", HUB,
     '                    BrandChip(AppLocale.t("LIVE"), accent: Color.brandCyan)\n                }\n                Text(AppLocale.t("etiket.minerift"))',
     '                    BrandChip("LIVE", accent: Color.brandCyan)\n                }\n                Text(AppLocale.t("etiket.minerift"))'),
    ("M9 Daily sayacı SYNCING sabitine döner", "O3", GUNLUK,
     'Text(vm.resetCountdown ?? AppLocale.t("daily.card.syncing"))', 'Text(vm.resetCountdown ?? "SYNCING")'),
    ("M10 Convergence hatırlatması halk adı sabiti", "O4", VM,
     'case .tetsu: return AppLocale.t("purchase.orders.people.tetsu")', 'case .tetsu: return "the Unbroken"'),
    ("M11 onaylı satır deftere geri döner (Blok 212)", "D1", DEFTER,
     "\n# Blok 212 (", "\ndaily.card.syncing\n# Blok 212 ("),
    ("M12 TR satırı beklenenden kaydı", "D1", TR,
     '"orders.presence.mine" = "katkın %@";', '"orders.presence.mine" = "senin %@";'),
    ("M13 basamak a11y çağrısı kalktı", "C1", WR,
     'WhatRemainsMetin.cogul("whatRemains.a11y.rung", k.adEn, "\\(k.esik)", k.esik)',
     'WhatRemainsMetin.t("whatRemains.section.rungs")'),
    ("M14 ölü anahtar bir görünüme bağlandı (defter bayat)", "C2", HUNT,
     'satir("hunt.distance.header", P1XSymbol.dolar(Double(sayi), dil: AppLocale.paraDili))',
     'satir("hunt.distance.header", P1XSymbol.dolar(Double(sayi), dil: AppLocale.paraDili)); _ = "hunt.distance.places"'),
    ("M15 ölü anahtar TR stringsdict'ten silindi (eksiltme)", "C2", TR_RH,
     "<key>recordhall.a11y.day</key>", "<key>recordhall.a11y.dayX</key>"),
    ("C1 KONTROL yorumda halk adı (yorum taranmaz)", None, KART,
     "    /// Halk adı TABLODAN (iOS Blok 163)",
     '    // eski: "The Still Hand"\n    /// Halk adı TABLODAN (iOS Blok 163)'),
    ("C2 KONTROL SF Symbol adı değişir (metin değil)", None, KART,
     '"sparkles"', '"star.fill"'),
    ("C3 KONTROL ölü anahtar yalnız yorumda anılır", None, HUNT,
     "    /// DOLU SLOT — işaret ve o işarete olan mesafe.",
     "    /// DOLU SLOT — işaret ve o işarete olan mesafe. (\"hunt.distance.places\" henüz yok)"),
]


def sha(p: Path) -> str:
    return hashlib.sha256(p.read_bytes()).hexdigest()


def kos() -> tuple[int, str]:
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True)
    return r.returncode, r.stdout


def calis() -> int:
    rc, _ = kos()
    if rc != 0:
        print("🔴 taban kırmızı — mutasyon anlamsız")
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
            ok = rc == 0
            print(f"{'✅ yeşil kaldı' if ok else '🔴 YANLIŞ KIRMIZI'} · {ad}")
        else:
            ok = rc != 0 and f"   {yasa} " in cikti
            print(f"{'🔴 yakalandı' if ok else '🟢 KAÇTI'} · {ad} ({yasa})")
        kotu += 0 if ok else 1
    rc, _ = kos()
    print(f"{len(MUTASYONLAR) - kotu}/{len(MUTASYONLAR)} · geri alma sonrası nöbet {'✅' if rc == 0 else '🔴'}")
    return 1 if kotu or rc else 0


if __name__ == "__main__":
    sys.exit(calis())
