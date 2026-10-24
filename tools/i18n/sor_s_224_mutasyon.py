#!/usr/bin/env python3
"""sor_s_224_guard MUTASYON SINAVI — her bilinçli bozma 🔴, kontroller ✅; dosyalar bayt bayt geri yazılır."""
from __future__ import annotations
import pathlib
import subprocess
import sys

KOK = pathlib.Path(__file__).resolve().parents[2]
NOBET = KOK / "tools" / "i18n" / "sor_s_224_guard.py"
LOC = KOK / "CryptoHighway" / "Localization"
TR = LOC / "tr.lproj" / "Localizable.strings"
EN = LOC / "en.lproj" / "Localizable.strings"
TR_DICT = LOC / "tr.lproj" / "Localizable.stringsdict"
TR_UY = LOC / "tr.lproj" / "SKUyanis.strings"
DEFTER = KOK / "tools" / "i18n" / "sors224_onaysiz_tr.txt"
EMIR = KOK / "CryptoHighway" / "View" / "Main" / "Terminal" / "CryptoView.swift"

# (ad, dosya, eski, yeni, beklenen: True = kırmızı)
MUTASYON = [
    ("M1 karşılama eski «Hoşgeldiniz»e döner (S04)", TR,
     '"welcome_message" = "**CryptoHighway**\'e\\nHoş geldin";',
     '"welcome_message" = "**CryptoHighway**\'e\\nHoşgeldiniz";', True),
    ("M2 bitişik «Hoşgeldin» (sen ama yazım yanlış, S08)", TR,
     '"welcome_user" = "**CryptoHighway\'e hoş geldin**\\n%@";',
     '"welcome_user" = "**CryptoHighway\'e hoşgeldin**\\n%@";', True),
    ("M3 BEKLENEN dışı satıra siz eki", TR,
     '"friends.remove.title" = "Arkadaş kaldırılsın mı?";',
     '"friends.remove.title" = "Arkadaşınız kaldırılsın mı?";', True),
    ("M4 BEKLENEN dışı satıra 2. çoğul emir", TR,
     '"friends.remove.title" = "Arkadaş kaldırılsın mı?";',
     '"friends.remove.title" = "Arkadaşı kaldırmak için dokunun";', True),
    ("M5 başka tabloda siz (SKUyanis)", TR_UY,
     '"uyanis.strike.hata.ag" = "Oyun sunucusuna ulaşılamadı.";',
     '"uyanis.strike.hata.ag" = "Oyun sunucusuna ulaşamadınız.";', True),
    ("M6 stringsdict değerinde siz", TR_DICT,
     "<string>%d gün kaldı</string>", "<string>%d gününüz kaldı</string>", True),
    ("M7 «opsiyonel» geri gelir (S42)", TR,
     '"silkroad.merchant.note" = "Alıcı için not ekle (isteğe bağlı)";',
     '"silkroad.merchant.note" = "Alıcı için not ekle (opsiyonel)";', True),
    ("M8 emir onayı yine «Sipariş» (S34)", TR,
     '"terminal.order.placed" = "Emir Verildi!\\nAçık Emirler\'de görebilirsin.";',
     '"terminal.order.placed" = "Sipariş Verildi!\\nAçık Emirler\'de görebilirsin.";', True),
    ("M9 emir onayı literal'e döner (N1)", EMIR,
     'text: AppLocale.t("terminal.order.placed")',
     'text: "Order Placed!\\nYou can view it in Open Orders."', True),
    ("M10 EN terminal.order.placed silinir", EN,
     '"terminal.order.placed" = ', '"mut.order.placed" = ', True),
    ("M11 onaylı DÜZELT satırı deftere geri döner (Blok 248 §A)", DEFTER,
     "kalan 5 DÜZELT de ONAY → defter boş.\n", "kalan 5 DÜZELT de ONAY → defter boş.\nwelcome_user\n", True),
    ("M12 defterde fazla satır", DEFTER,
     "kalan 5 DÜZELT de ONAY → defter boş.\n", "kalan 5 DÜZELT de ONAY → defter boş.\nmut.fazla\n", True),
    ("M16 onaylı satır deftere geri döner (Blok 244, TR onay 8 §A)", DEFTER,
     "kalan 5 DÜZELT de ONAY → defter boş.\n", "kalan 5 DÜZELT de ONAY → defter boş.\nwelcome_message\n", True),
    ("M17 S08 eski düzene döner (Blok 244)", TR,
     '"welcome_user" = "**CryptoHighway\'e hoş geldin**\\n%@";',
     '"welcome_user" = "CryptoHighway\'e\\n**Hoş geldin %@**";', True),
    ("M18 S33 yine «takas» (Blok 244, KARAR 57)", TR,
     'İşlem yapmak ve varlıklarını', 'Takas etmek ve varlıklarını', True),
    ("M19 S35 yine çoğul «analizler» (Blok 244)", TR,
     'Streak sayfasındaki analizin dışında', 'Streak sayfasındaki analizler dışında', True),
    ("M13 S41 hukuki satır «siz»e döner (Blok 448: istisna yok)", TR,
     "kullanmak için en az 17 yaşında olmalısın.", "kullanmak için en az 17 yaşında olmalısınız.", True),
    ("M14 çoğul özne istisnası değişir → bayat", TR,
     '"errors.social.friendAlready" = "Zaten arkadaşsınız.";',
     '"errors.social.friendAlready" = "Zaten arkadaşsın.";', True),
    ("M15 eşya rolü eski «item'iniz»e döner (S43)", TR,
     '"No items yet" = "Henüz eşya yok";', '"No items yet" = "Henüz item\'iniz yok";', True),
    ("C1 yorumda «siz» sayılmaz", TR,
     '"friends.remove.title" = "Arkadaş kaldırılsın mı?";',
     '// Hesabınızı oluşturun (eski metin)\n"friends.remove.title" = "Arkadaş kaldırılsın mı?";', False),
    ("C2 «henüz · yalnız · önizleme» siz sayılmaz", TR,
     '"friends.remove.title" = "Arkadaş kaldırılsın mı?";',
     '"friends.remove.title" = "Arkadaş kaldırılsın mı?";\n"mut.izinli" = "Henüz yalnız önizleme.";', False),
    ("C3 Swift yorumunda «Order Placed!» sayılmaz", EMIR,
     'text: AppLocale.t("terminal.order.placed")',
     'text: AppLocale.t("terminal.order.placed") // eski: "Order Placed!"', False),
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
        print(f"🔴 sor_s_224 mutasyon {gecen}/{len(MUTASYON)}")
        for h in hata:
            print("   ·", h)
        return 1
    print(f"✅ sor_s_224 mutasyon {gecen}/{len(MUTASYON)} ({sum(1 for m in MUTASYON if m[4])} kırmızı + {sum(1 for m in MUTASYON if not m[4])} kontrol yeşil; geri alma sonrası ✅)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
