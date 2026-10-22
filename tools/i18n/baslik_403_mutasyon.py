#!/usr/bin/env python3
"""baslik_403_guard MUTASYON SINAVI — her bilinçli bozma 🔴, kontroller ✅; dosyalar bayt bayt geri yazılır."""
from __future__ import annotations
import pathlib
import subprocess
import sys

KOK = pathlib.Path(__file__).resolve().parents[2]
NOBET = KOK / "tools" / "i18n" / "baslik_403_guard.py"
CH = KOK / "CryptoHighway"
HEADER = CH / "NewComponents" / "Activity" / "HeaderView.swift"
LFAGAME = CH / "View" / "Main" / "Game" / "LFAGame.swift"
LFAPLAY = CH / "View" / "Main" / "Game" / "LFAPlayView.swift"
DELTA = CH / "Components" / "Animations" / "BalanceDeltaWatcher.swift"
MOD = CH / "Components" / "LFAGame" / "LFAPairSelectCard.swift"
TR = CH / "Localization" / "tr.lproj" / "Localizable.strings"
EN = CH / "Localization" / "en.lproj" / "Localizable.strings"

# (ad, dosya, eski, yeni, beklenen: True = kırmızı)
MUTASYON = [
    ("M1 anahtar yeniden çevrilmiş başlıktan üretilir (Z1: TR'de 6 ekran zincirsiz)", HEADER,
     '"TERMINAL" : ChainNesting.kod(for: router.pageTitle)', '"TERMINAL" : router.pageTitle.buyukHarf(.kod)', True),
    ("M2 EQUIPMENT yaprağı düz String'e döner (Z2 + Z1 TR)", HEADER,
     'return (.hand, AppLocale.t("activity.section.equipment").buyukHarf(.dil))', 'return (.hand, "EQUIPMENT")', True),
    ("M3 KEYBOARD yaprağı dünya adı anahtarına kayar (Z2 izinli ikiz değil)", HEADER,
     'AppLocale.t("item.cins.keyboard")', 'AppLocale.t("sk.sekme.keyboard")', True),
    ("M14 yaprak büyütmesi düşer → EN VoiceOver «Keyboard»a kayar (Z2)", HEADER,
     'AppLocale.t("terminal.tab.item").buyukHarf(.dil)', 'AppLocale.t("terminal.tab.item")', True),
    ("M4 coin detayı eşlemesinden sembol düşer (Z1 TR BTC)", HEADER,
     'detaySembolleri = ["BTC", "ETH", "SOL"]', 'detaySembolleri = ["ETH", "SOL"]', True),
    ("M5 yerel başlık tablosundan Crypto Equipment düşer (Z1 TR)", HEADER,
     '("page.cryptoEquipment", "CRYPTO EQUIPMENT"),\n', '', True),
    ("M6 yeni literal yaprak eklenir (Z2)", HEADER,
     'case "ETH DETAIL":           return (.deep, "ETH")', 'case "ETH DETAIL":           return (.deep, "WIDGET")', True),
    ("M7 FORGE kırpığı geri döner (Z2 literal + Z1 iki dil; Ö-5 ters kural)", HEADER,
     'return (.ledger, AppLocale.t("page.quantumForge").buyukHarf(.dil))', 'return (.ledger, "FORGE")', True),
    ("M15 mod kartı «LFA Equipment» literaline döner (B3)", MOD,
     'case .equipment:   return AppLocale.t("lfa.equipment.name")', 'case .equipment:   return "LFA Equipment"', True),
    ("M16 ikiz «LFA Teçhizatı» TR baytı kayar (Z4)", TR,
     '"lfa.equipment.name" = "LFA Teçhizatı";', '"lfa.equipment.name" = "LFA Ekipmanı";', True),
    ("M8 ikiz TR baytı kayar (Z4 + Z1 TR)", TR,
     '"terminal.tab.item" = "Eşya";', '"terminal.tab.item" = "Öğe";', True),
    ("M9 EN ikizi kayar → EN zinciri değişir (Z4 + Z1 EN)", EN,
     '"activity.section.equipment" = "EQUIPMENT";', '"activity.section.equipment" = "GEAR";', True),
    ("M10 COMBO literali döner (B1)", LFAGAME,
     'title: AppLocale.t("clash.card.combo")', 'title: "COMBO"', True),
    ("M11 59 d′ merdiven basamağı anahtara çekilir (B1 ters kural)", LFAPLAY,
     'return "◇  COMBO  ◇"', 'return AppLocale.t("clash.card.combo")', True),
    ("M12 EARNED literali döner (B2)", DELTA,
     'subtitle: AppLocale.t("koken.band.earned"),\n                    amount: amount,\n                    tone: .gain,',
     'subtitle: "EARNED",\n                    amount: amount,\n                    tone: .gain,', True),
    ("M13 Z3 başlık kaynağı literale döner", LFAGAME,
     '.pageTitle(AppLocale.t("page.lfaEquipment"))', '.pageTitle("LFA Equipment")', True),
    ("K1 kontrol: zincir dışı bir sayfa başlığının TR'si değişir → yeşil", TR,
     '"page.games" = "Oyunlar";', '"page.games" = "Oyun Salonu";', False),
]


def kos() -> bool:
    return subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True).returncode != 0


def main() -> int:
    if kos():
        print("🔴 taban kırmızı — mutasyon koşulmaz")
        return 1
    hata, gecen = [], 0
    for ad, dosya, eski, yeni, kirmizi in MUTASYON:
        asil = dosya.read_bytes()
        metin = asil.decode("utf-8")
        if metin.count(eski) != 1:
            hata.append(f"{ad}: çapa {metin.count(eski)} kez (1 olmalı)")
            continue
        try:
            dosya.write_text(metin.replace(eski, yeni), encoding="utf-8")
            sonuc = kos()
        finally:
            dosya.write_bytes(asil)
        if sonuc == kirmizi:
            gecen += 1
            print(f"  ✓ {ad} → {'🔴' if sonuc else '✅'}")
        else:
            hata.append(f"{ad}: beklenen {'🔴' if kirmizi else '✅'}, çıkan {'🔴' if sonuc else '✅'}")
    if kos():
        hata.append("geri alma sonrası nöbet kırmızı")
    if hata:
        print(f"🔴 baslik_403 mutasyon {gecen}/{len(MUTASYON)}")
        for h in hata:
            print("   ·", h)
        return 1
    print(f"✅ baslik_403 mutasyon {gecen}/{len(MUTASYON)} ({sum(1 for m in MUTASYON if m[4])} kırmızı + "
          f"{sum(1 for m in MUTASYON if not m[4])} kontrol yeşil; geri alma sonrası ✅)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
