#!/usr/bin/env python3
"""soz_382_guard MUTASYON SINAVI — her bilinçli bozma 🔴, kontroller ✅; dosyalar bayt bayt geri yazılır."""
from __future__ import annotations
import pathlib
import subprocess
import sys

KOK = pathlib.Path(__file__).resolve().parents[2]
NOBET = KOK / "tools" / "i18n" / "soz_382_guard.py"
TR = KOK / "CryptoHighway" / "Localization" / "tr.lproj" / "Localizable.strings"
EN = KOK / "CryptoHighway" / "Localization" / "en.lproj" / "Localizable.strings"
LFK = KOK / "CryptoHighway" / "Localization" / "tr.lproj" / "SKLfk.strings"
HUNT = KOK / "CryptoHighway" / "Localization" / "tr.lproj" / "Hunt.strings"
COACH = KOK / "CryptoHighway" / "Components" / "Tutorial" / "CoachmarkEngine.swift"
DEFTER = KOK / "tools" / "i18n" / "soz382_onaysiz_tr.txt"

# (ad, dosya, eski, yeni, beklenen: True = kırmızı)
MUTASYON = [
    ("M1 TEÇHİZAT başlığı «EKİPMAN»a döner (H1+H2)", TR,
     '"activity.section.equipment" = "TEÇHİZAT";', '"activity.section.equipment" = "EKİPMAN";', True),
    ("M2 çapasız satıra «ekipman» (yalnız H2 rol taraması)", TR,
     '"lfa.equipment.hero" = "Kazanılmış teçhizat.', '"lfa.equipment.hero" = "Kazanılmış ekipman.', True),
    ("M3 «CRYPTO» → «KRİPTO» teçhizat rolünde (H1+H2 kripto)", TR,
     '"lfa.equipment.cryptoTitle" = "CRYPTO TEÇHİZATI";', '"lfa.equipment.cryptoTitle" = "KRİPTO TEÇHİZATI";', True),
    ("M4 abonelikte «temel» döner (H1+H2 abonelik)", TR,
     '"subsTut.pro.m4" = "Tüm taban teçhizat (Standard)";', '"subsTut.pro.m4" = "Tüm temel teçhizat (Standard)";', True),
    ("M5 «fonksiyon» döner (H1+H2)", TR, "iki işlev Master'ı", "iki fonksiyon Master'ı", True),
    ("M6 LFK «düşüş şansı»na döner (H1+H2)", LFK,
     '"lfk.affix.drop" = "düşüş oranı";', '"lfk.affix.drop" = "düşüş şansı";', True),
    ("M7 EN odds satırı «olasılık»a döner (H1+H2 odds)", TR,
     '"empty.inventory.body" = "İlk düşüşün için LFA\'da bir Omegatsu tamamla. Yüksek kombo = daha iyi düşüş oranı.";',
     '"empty.inventory.body" = "İlk düşüşün için LFA\'da bir Omegatsu tamamla. Yüksek kombo = daha iyi olasılık.";', True),
    ("M8 çapasız EN odds satırı «şans» (yalnız H2 odds)", HUNT,
     "Sıra, kademe ve oran kımıldamaz.", "Sıra, kademe ve şans kımıldamaz.", True),
    ("M9 « » tırnak geri döner (H1+H2)", TR, "aşağıdaki “Satın alımları geri yükle”ye", "aşağıdaki «Satın alımları geri yükle»ye", True),
    ("M10 «parşömen» geri döner (H1+H2)", TR,
     '"forge.boost.rule" = "Her Boost Scroll = +%5 oran";', '"forge.boost.rule" = "Her parşömen = +%5 oran";', True),
    ("M11 koçmark «butona» döner (H1+H3)", COACH, "↕ düğmeye dokun.", "↕ butona dokun.", True),
    ("M12 koçmark «Düşüş Bonusu» döner (H1+H3)", COACH, '("Düşüş Artışı",', '("Düşüş Bonusu",', True),
    ("M13 koçmark «“How it works”e» döner (H1+H3)", COACH, "“Nasıl çalışır”a dokun", "“How it works”e dokun", True),
    ("M14 Copy Scroll EN kapsamı düşer (H1 EN)", EN,
     "Copy Scrolls replace the sacrifice item: on keyboards and Quantum Reforge Masters at every step; on equipment only on Standard, up to +9 — the Paragon step and above need a real sacrifice.",
     "Copy Scrolls replace sacrifice items (sacrifice replacement)", True),  # Blok 395: KARAR 120 a baytı
    ("M15 EN «Item-Terminal» tiresi döner (H4)", EN,
     '"menu.row.itemTerminal" = "Item Terminal";', '"menu.row.itemTerminal" = "Item-Terminal";', True),
    ("M16 onaylı tablo satırı deftere döner (H5 ters kural, onay 82)", DEFTER, "dönerse 🔴.\n",
     "dönerse 🔴.\nLocalizable.strings EQUIPMENT\n", True),
    ("M17 defterde fazla satır (H5)", DEFTER, "dönerse 🔴.\n", "dönerse 🔴.\nmut.fazla\n", True),
    ("M19 onaylı koçmark satırı deftere döner (H5 ters kural)", DEFTER, "dönerse 🔴.\n",
     "dönerse 🔴.\nCoachmarkEngine.swift CoachmarkText.tr[streak.drop].title\n", True),
    ("C4 defterde yorum satırı serbest", DEFTER, "dönerse 🔴.\n", "dönerse 🔴.\n# not: Localizable.strings EQUIPMENT\n", False),
    ("M18 +9 sınırı «+8»e döner (H1)", TR, "teçhizatta +9'a kadar)", "teçhizatta +8'e kadar)", True),  # Blok 395: KARAR 120 a baytı
    ("C1 aynalı sk.* satırında «ekipman» (Server aynası, kapsam dışı)", TR,
     "Kaldıraç kaydırıcı değil ekipmandır", "Kaldıraç kaydırıcı değil ekipmandır ", False),
    ("C2 reforge başarı «şans»ı (EN chance, odds değil) serbest", TR,
     '"sk.ors.tarif.sans" = "Başarı şansı";', '"sk.ors.tarif.sans" = "Başarı şansı";\n"mut.sans" = "Başarı şansı";', False),
    ("C3 abonelik dışında «temel» serbest (Temel şans)", TR, "Temel şans %100.", "Temel şans hep %100.", False),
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
        print(f"🔴 soz_382 mutasyon {gecen}/{len(MUTASYON)}")
        for h in hata:
            print("   ·", h)
        return 1
    print(f"✅ soz_382 mutasyon {gecen}/{len(MUTASYON)} ({sum(1 for m in MUTASYON if m[4])} kırmızı + "
          f"{sum(1 for m in MUTASYON if not m[4])} kontrol yeşil; geri alma sonrası ✅)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
