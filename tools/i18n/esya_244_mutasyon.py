#!/usr/bin/env python3
"""esya_244_guard MUTASYON SINAVI — her bilinçli bozma 🔴, kontroller ✅; dosyalar bayt bayt geri yazılır."""
from __future__ import annotations
import pathlib
import subprocess
import sys

KOK = pathlib.Path(__file__).resolve().parents[2]
NOBET = KOK / "tools" / "i18n" / "esya_244_guard.py"
LOC = KOK / "CryptoHighway" / "Localization"
TR = LOC / "tr.lproj" / "Localizable.strings"
EN = LOC / "en.lproj" / "Localizable.strings"
TR_DICT = LOC / "tr.lproj" / "Localizable.stringsdict"
TR_UY = LOC / "tr.lproj" / "SKUyanis.strings"
TR_LFK = LOC / "tr.lproj" / "SKLfk.strings"
DEFTER = KOK / "tools" / "i18n" / "esya244_onaysiz_tr.txt"

# (ad, dosya, eski, yeni, beklenen: True = kırmızı)
MUTASYON = [
    ("M1 Wallet boş hâli «item»e döner", TR,
     '"empty.wallet.items.title" = "Henüz eşya yok";', '"empty.wallet.items.title" = "Henüz item yok";', True),
    ("M2 büyük harf «ITEM'I» döner", TR,
     '"pair.owned.buyFirst" = "İLK EŞYAYI AL";', '"pair.owned.buyFirst" = "İLK ITEM\'I AL";', True),
    ("M3 «Ürün» geri gelir", TR,
     '"No Items Yet" = "Henüz Eşya Yok";', '"No Items Yet" = "Henüz Ürün Yok";', True),
    ("M4 «nesne» geri gelir", TR,
     '"barter.sheet.empty" = "Henüz takas edecek bir şey yok. Kazanılan eşyalar burada görünür.";',
     '"barter.sheet.empty" = "Henüz takas edecek bir şey yok. Kazanılan nesneler burada görünür.";', True),
    ("M5 BEKLENEN dışı satıra «item'lar»", TR,
     '"friends.remove.title" = "Arkadaş kaldırılsın mı?";',
     '"friends.remove.title" = "Arkadaş kaldırılsın mı?";\n"mut.yeni" = "Item\'ların burada.";', True),
    ("M6 başka tabloda «item» (SKUyanis)", TR_UY,
     '"uyanis.strike.hata.ag" = "Oyun sunucusuna ulaşılamadı.";',
     '"uyanis.strike.hata.ag" = "Oyun sunucusuna ulaşılamadı, item yok.";', True),
    ("M7 stringsdict değerinde «item»", TR_DICT,
     "<string>%d gün kaldı</string>", "<string>%d gün kaldı, item yok</string>", True),
    ("M8 LFK boş hâli Wallet'tan ayrışır (E3)", TR_LFK,
     '"lfk.items.empty.title" = "Henüz eşya yok";', '"lfk.items.empty.title" = "Henüz eşyan yok";', True),
    ("M9 tier adı çevrilir (E4)", TR,
     '"lfa.tut.rates.paragon.t" = "Paragon drop — Paragon eşya";',
     '"lfa.tut.rates.paragon.t" = "Paragon drop — Efsane eşya";', True),
    ("M10 EN anahtar silinir (eksiltme)", EN, '"pair.owned.buyFirst" = ', '"mut.pair.owned.buyFirst" = ', True),
    ("M11 defterden satır düşer", DEFTER, "\nempty.wallet.items.title\n", "\n#empty.wallet.items.title\n", True),
    ("M12 defterde fazla satır", DEFTER, "\nempty.wallet.items.title\n", "\nmut.fazla\nempty.wallet.items.title\n", True),
    ("M13 istisna sözü kaybeder → bayat (Item Terminal)", TR,
     '"sk.cip.item.terminal" = "ITEM TERMINAL";', '"sk.cip.item.terminal" = "EŞYA TERMINAL";', True),
    ("M14 bekleyen «nesne» düzelir → bayat (sil, deftere al)", TR,
     '"gift.sheet.pick" = "Göndermek için bir nesne seç.";', '"gift.sheet.pick" = "Göndermek için bir eşya seç.";', True),
    ("C1 yorumda «item» sayılmaz", TR,
     '"friends.remove.title" = "Arkadaş kaldırılsın mı?";',
     '// eski: Henüz item yok\n"friends.remove.title" = "Arkadaş kaldırılsın mı?";', False),
    ("C2 «yürünmez · ürünlü» gibi iç eşleşme sayılmaz", TR,
     '"friends.remove.title" = "Arkadaş kaldırılsın mı?";',
     '"friends.remove.title" = "Arkadaş kaldırılsın mı?";\n"mut.ic" = "Yol yürünmez, sitemli.";', False),
    ("C3 mağaza «ürün» istisnası yerinde", TR,
     '"errors.http.gone" = "Bu ürün artık satışta değil.', '"errors.http.gone" = "Bu ürün şu an satışta değil.', False),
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
        print(f"🔴 esya_244 mutasyon {gecen}/{len(MUTASYON)}")
        for h in hata:
            print("   ·", h)
        return 1
    print(f"✅ esya_244 mutasyon {gecen}/{len(MUTASYON)} ({sum(1 for m in MUTASYON if m[4])} kırmızı + {sum(1 for m in MUTASYON if not m[4])} kontrol yeşil; geri alma sonrası ✅)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
