#!/usr/bin/env python3
"""tr_onay4_guard MUTASYON SINAVI — her bilinçli bozma 🔴, kontroller ✅; dosyalar bayt bayt geri yazılır."""
from __future__ import annotations
import pathlib
import subprocess
import sys

KOK = pathlib.Path(__file__).resolve().parents[2]
NOBET = KOK / "tools" / "i18n" / "tr_onay4_guard.py"
LOC = KOK / "CryptoHighway" / "Localization"
TR = LOC / "tr.lproj" / "Localizable.strings"
EN_PAKET = LOC / "en.lproj" / "SKPaket.strings"
TR_DICT = LOC / "tr.lproj" / "Localizable.stringsdict"
DEFTER = KOK / "tools" / "i18n" / "tr_onay4_onaysiz_tr.txt"
BILGI_EN = KOK / "CryptoHighway" / "SK" / "Bilgi" / "icerik" / "vote.icerik.json"
BILGI_TR = KOK / "CryptoHighway" / "SK" / "Bilgi" / "icerik-tr" / "arcade.icerik.tr.json"
EN = LOC / "en.lproj" / "Localizable.strings"
SAYFA = KOK / "CryptoHighway" / "View" / "Main"
FRIENDS = SAYFA / "Profile" / "ProfileSubViews" / "Friends.swift"
TRADE = SAYFA / "Profile" / "ProfileSubViews" / "Trade.swift"
PROARAMA = SAYFA / "Pro" / "ProSearchView.swift"

# (ad, dosya, eski, yeni, beklenen: True = kırmızı)
MUTASYON = [
    ("M1 ağ hatası eski siz cümlesine döner", TR,
     '"errors.auth.network" = "Ağ hatası. Bağlantını kontrol edip tekrar dene";',
     '"errors.auth.network" = "Ağ hatası. Bağlantınızı kontrol edip tekrar deneyin";', True),
    ("M2 BEKLENEN dışı errors.* satırına siz eki", TR,
     '"errors.backend.keyboardRequired" = "Bu özellik için klavye kuşanmalısın";',
     '"errors.backend.keyboardRequired" = "Bu özellik için klavye kuşanmalısınız";', True),
    ("M2b BEKLENEN dışı errors.* satırına siz emri", TR,
     '"errors.backend.keyboardRequired" = "Bu özellik için klavye kuşanmalısın";',
     '"errors.backend.keyboardRequired" = "Bu özellik için klavye kuşanmalısın. Lütfen tekrar deneyin";', True),
    ("M3 başka satırda «kar al»", TR,
     '"Today\'s Modifier" = "Bugünün Değiştiricisi";',
     '"Today\'s Modifier" = "Bugünün Değiştiricisi";\n"mut.kar" = "Kar al seviyesi";', True),
    ("M4 kapı yeniden STANCE CHAMBER", TR,
     '"fight.gate.stanceChamber" = "DURUŞ ODASI";', '"fight.gate.stanceChamber" = "STANCE CHAMBER";', True),
    ("M5 çip yeniden MODİFİYE", TR, '"MODIFIER" = "DEĞİŞTİRİCİ";', '"MODIFIER" = "MODİFİYE";', True),
    ("M6 onaylı satır deftere geri döner (Blok 229)", DEFTER, "\n# Blok 229 (", "\nerrors.auth.network\n# Blok 229 (", True),
    ("M7 defterde fazla satır", DEFTER, "\n# Blok 229 (", "\nmut.fazla\n# Blok 229 (", True),
    ("M8 EN tablo değerinde kıvrık kesme", EN_PAKET, "KEYS can't open packs yet.", "KEYS can’t open packs yet.", True),
    ("M9 ⓘ TR JSON'da kıvrık kesme", BILGI_TR, "bu oyun almaz", "bu oyun’u almaz", True),
    ("M10 ⓘ EN JSON'a Pyth döner", BILGI_EN, "A price from an on-chain price oracle", "A Pyth price", True),
    # Blok 391: hukuki cümle düz ' ile indi, K1 istisnası silindi → M11 ters yönü sınar.
    ("M11 hukuki cümle kıvrık ’'ye döner → K1 (istisna yok)", TR, "CryptoHighway'in **Kullanım", "CryptoHighway’in **Kullanım", True),
    ("M12 H1 istisnası değişir → bayat", TR, '"Zaten arkadaşsınız."', '"Zaten arkadaşsın."', True),
    ("M13 stringsdict değerinde kıvrık kesme", TR_DICT, "<string>%d gün kaldı</string>", "<string>%d gün’ü kaldı</string>", True),
    # iOS Blok 218 · K3 (silme sayfaları nokta anahtardan) + K1 istisnasız.
    ("M14 Friends gövdesi kıvrık cümle-anahtara döner", FRIENDS,
     'description: AppLocale.t("friends.remove.body"),',
     'description: "You’ll no longer see this player in your friends list.",', True),
    ("M15 Trade gövdesi ham düz literal", TRADE,
     'description: AppLocale.t("market.delete.body"),',
     'description: "This will remove your listing from the market.\\n You can\'t undo this action.",', True),
    ("M16 Pro arama ikinci bir anahtara (rol iki anahtar)", PROARAMA,
     'description: AppLocale.t("market.delete.body"),', 'description: AppLocale.t("market.delete.title"),', True),
    ("M17 EN friends.remove.body kıvrık kesme", EN,
     '"friends.remove.body" = "You\'ll no longer', '"friends.remove.body" = "You’ll no longer', True),
    ("M18 TR friends.remove.body eski «siz» çeviriye döner (S37)", TR,
     '"friends.remove.body" = "Artık bu oyuncuyu arkadaş listende görmeyeceksin.";',
     '"friends.remove.body" = "Artık bu oyuncuyu arkadaş listenizde görmeyeceksiniz.";', True),
    ("M19 eski cümle-anahtar tabloya döner (yetim)", EN,
     '"friends.remove.title" = "Remove friend?";',
     '"friends.remove.title" = "Remove friend?";\n"You\'ll no longer see this player in your friends list." = "You\'ll no longer see this player in your friends list.";', True),
    ("C3 Friends dosyasında yorum", FRIENDS,
     'description: AppLocale.t("friends.remove.body"),',
     'description: AppLocale.t("friends.remove.body"), // mutasyon kontrol', False),
    ("C1 anahtar metninde kıvrık kesme sayılmaz", TR,
     '"MODIFIER" = "DEĞİŞTİRİCİ";', '"MODIFIER" = "DEĞİŞTİRİCİ";\n"mut’key" = "x";', False),
    ("C2 yorumda STANCE CHAMBER sayılmaz", TR,
     '"MODIFIER" = "DEĞİŞTİRİCİ";', '// STANCE CHAMBER kar al modifiye\n"MODIFIER" = "DEĞİŞTİRİCİ";', False),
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
        print(f"🔴 tr_onay4 mutasyon {gecen}/{len(MUTASYON)}")
        for h in hata:
            print("   ·", h)
        return 1
    print(f"✅ tr_onay4 mutasyon {gecen}/{len(MUTASYON)} (20 kırmızı + 3 kontrol yeşil; geri alma sonrası ✅)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
