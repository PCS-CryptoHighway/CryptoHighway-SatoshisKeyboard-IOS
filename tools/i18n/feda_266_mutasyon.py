#!/usr/bin/env python3
"""feda_266_guard MUTASYON SINAVI — her bilinçli bozma 🔴, kontroller ✅; dosyalar bayt bayt geri yazılır."""
from __future__ import annotations
import pathlib
import subprocess
import sys

KOK = pathlib.Path(__file__).resolve().parents[2]
NOBET = KOK / "tools" / "i18n" / "feda_266_guard.py"
LOC = KOK / "CryptoHighway" / "Localization"
TR = LOC / "tr.lproj" / "Localizable.strings"
EN = LOC / "en.lproj" / "Localizable.strings"
TR_DICT = LOC / "tr.lproj" / "Localizable.stringsdict"
TR_PROV = LOC / "tr.lproj" / "Proving.stringsdict"
TR_UY = LOC / "tr.lproj" / "SKUyanis.strings"
PEND = KOK / "ContentPacks" / "deneme-ve-dusus-defteri" / "Proving.tr.strings.pending"
DUSUS = KOK / "ContentPacks" / "dusus-defteri" / "dusus-defteri-icerik.json"
HUK = KOK / "CryptoHighway" / "ViewModel" / "DisclaimerViewModel.swift"
DEFTER = KOK / "tools" / "i18n" / "feda266_onaysiz_tr.txt"

# (ad, dosya, eski, yeni, beklenen: True = kırmızı)
MUTASYON = [
    ("M1 boş hâl yine «Kurban adayı yok»", TR,
     '"No sacrifice candidates" = "Feda adayı yok";', '"No sacrifice candidates" = "Kurban adayı yok";', True),
    ("M2 aynı kart iki söz (burned.title «Kurban»)", TR,
     '"forge.tut.fail.burned.title" = "Feda tüketilir, Boost Scroll harcanır";', '"forge.tut.fail.burned.title" = "Kurban tüketilir, Boost Scroll harcanır";', True),
    ("M3 «kurbanı» ekli hâl döner", TR,
     'Aynı seviye feda +50, beş Boost Scroll +25 ekler.', 'Aynı seviye kurbanı +50, beş Boost Scroll +25 ekler.', True),
    ("M4 tamlama sıfata döner (feda eşya)", TR,
     '"guide.forge.i2" = "Gold + Sanal $ + feda eşyası +', '"guide.forge.i2" = "Gold + Sanal $ + feda eşya +', True),
    ("M5 BEKLENEN dışı satırda «kurban»", TR,
     '"friends.remove.title" = "Arkadaş kaldırılsın mı?";',
     '"friends.remove.title" = "Arkadaş kaldırılsın mı?";\n"mut.yeni" = "Kurban seç.";', True),
    ("M6 başka tabloda «KURBAN» (SKUyanis)", TR_UY,
     '"uyanis.strike.hata.ag" = "Oyun sunucusuna ulaşılamadı.";',
     '"uyanis.strike.hata.ag" = "Oyun sunucusuna ulaşılamadı. KURBAN";', True),
    ("M7 stringsdict değerinde «kurban»", TR_DICT,
     "<string>%d gün kaldı</string>", "<string>%d gün kaldı, kurban yok</string>", True),
    ("M8 proving stringsdict .pending'den ayrışır", TR_PROV,
     "aynı seviye bir feda ve", "aynı seviye bir fedayla ve", True),
    ("M9 .pending yine «kurban»", PEND,
     "aynı seviye bir feda ve", "aynı seviye bir kurban ve", True),
    ("M10 içerik JSON TR alanında «kurban»", DUSUS,
     "yolu aynı seviye feda artı", "yolu aynı seviye kurban artı", True),
    ("M11 EN anahtar silinir (eksiltme)", EN, '"forge.tut.rate.sacrifice.title" = ', '"mut.forge.tut.rate.sacrifice.title" = ', True),
    ("M12 Onay 18 onaylı Proving satırı deftere döner (ters kural)", DEFTER, "# Onay 18 (DENETIM-TR-ONAY-18-IOS §A): 15 ONAY — defter boş; feda_266_guard ONAYLI ters kural (satır dönerse 🔴).\n", "# Onay 18 (DENETIM-TR-ONAY-18-IOS §A): 15 ONAY — defter boş; feda_266_guard ONAYLI ters kural (satır dönerse 🔴).\nProving.stringsdict proving.correction.rate\n", True),
    ("M13 defterde fazla satır", DEFTER, "# Onay 18 (DENETIM-TR-ONAY-18-IOS §A): 15 ONAY — defter boş; feda_266_guard ONAYLI ters kural (satır dönerse 🔴).\n", "# Onay 18 (DENETIM-TR-ONAY-18-IOS §A): 15 ONAY — defter boş; feda_266_guard ONAYLI ters kural (satır dönerse 🔴).\nmut.fazla\n", True),
    ("M15 Onay 17 onaylı satır deftere döner (ters kural)", DEFTER, "# Onay 18 (DENETIM-TR-ONAY-18-IOS §A): 15 ONAY — defter boş; feda_266_guard ONAYLI ters kural (satır dönerse 🔴).\n", "# Onay 18 (DENETIM-TR-ONAY-18-IOS §A): 15 ONAY — defter boş; feda_266_guard ONAYLI ters kural (satır dönerse 🔴).\nguide.forge.i4\n", True),
    ("M16 DÜZELT eski «Eş seviye» biçime döner (F1)", TR, '"lfa.tut.forge.path.d" = "Aynı seviye feda + 5 Boost Scroll = %100.";', '"lfa.tut.forge.path.d" = "Eş seviye feda + 5 Boost Scroll = %100.";', True),
    ("M14 feragat yine «eşit seviye kurban» (F7, Blok 377)", HUK, "(aynı seviye feda + 5", "(eşit seviye kurban + 5", True),
    ("M24 feragat «eşit seviye feda» (F7 nitelik)", HUK, "(aynı seviye feda + 5", "(eşit seviye feda + 5", True),
    ("M17 hata satırı yine İngilizce «Sacrifice» (F5)", TR,
     '"errors.refinement.sacrificeTypeMismatch" = "Feda, hedefle', '"errors.refinement.sacrificeTypeMismatch" = "Sacrifice, hedefle', True),
    ("M18 Reforge çipi yine «Eş Seviye» (F5)", TR, '"forge.chip.equal" = "%@ Aynı Seviye";', '"forge.chip.equal" = "%@ Eş Seviye";', True),
    ("M19 BEKLENEN dışı satırda «eşit-seviye» (F5)", TR,
     '"friends.remove.title" = "Arkadaş kaldırılsın mı?";',
     '"friends.remove.title" = "Arkadaş kaldırılsın mı?";\n"mut.esit" = "Eşit-seviye eşya seç.";', True),
    ("M20 içerik JSON TR alanında «eşit seviye» (F5)", DUSUS, "yolu aynı seviye feda artı", "yolu eşit seviye feda artı", True),
    ("C4 «eşsiz» / «eşitlik» F5'e takılmaz", TR,
     '"friends.remove.title" = "Arkadaş kaldırılsın mı?";',
     '"friends.remove.title" = "Arkadaş kaldırılsın mı?";\n"mut.essiz" = "Eşsiz seviye, eşitlik yok.";', False),
    ("M21 eşya adı yine «Boost Parşömenleri» (F1+F6)", TR, "feda tüketilir, yüklediğin her Boost Scroll harcanır", "feda tüketilir, Boost Parşömenleri harcanır", True),
    ("M22 BEKLENEN dışı satırda «Boost Parşömeni» (F6)", TR,
     '"friends.remove.title" = "Arkadaş kaldırılsın mı?";',
     '"friends.remove.title" = "Arkadaş kaldırılsın mı?";\n"mut.parsomen" = "5 Boost Parşömeni yükle.";', True),
    ("M23 Onay 21 onaylı D-4 satırı deftere döner (ters kural)", DEFTER, "# Onay 21 (DENETIM-TR-ONAY-21 §A): forge.chance.miss.cost ONAY — defter boş; ters kural.\n", "# Onay 21 (DENETIM-TR-ONAY-21 §A): forge.chance.miss.cost ONAY — defter boş; ters kural.\nforge.chance.miss.cost\n", True),
    ("C5 genel ad «parşömen» serbest (F6)", TR,
     '"friends.remove.title" = "Arkadaş kaldırılsın mı?";',
     '"friends.remove.title" = "Arkadaş kaldırılsın mı?";\n"mut.genel" = "Her parşömen yanar.";', False),
    ("C1 yorumda «kurban» sayılmaz", TR,
     '"friends.remove.title" = "Arkadaş kaldırılsın mı?";',
     '// eski: Kurban adayı yok\n"friends.remove.title" = "Arkadaş kaldırılsın mı?";', False),
    ("C2 JSON tasarım notu («kapsam») oyuncu metni değil", DUSUS,
     "yakılan kaynak (P1X · Gold · kurban · Boost Scroll)", "yakılan kaynak (P1X · Gold · kurban eşya · Boost Scroll)", False),
    ("C3 «kurbağa» gibi başka sözcük sayılmaz", TR,
     '"friends.remove.title" = "Arkadaş kaldırılsın mı?";',
     '"friends.remove.title" = "Arkadaş kaldırılsın mı?";\n"mut.ic" = "Kurbağa zıpladı.";', False),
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
        print(f"🔴 feda_266 mutasyon {gecen}/{len(MUTASYON)}")
        for h in hata:
            print("   ·", h)
        return 1
    print(f"✅ feda_266 mutasyon {gecen}/{len(MUTASYON)} ({sum(1 for m in MUTASYON if m[4])} kırmızı + {sum(1 for m in MUTASYON if not m[4])} kontrol yeşil; geri alma sonrası ✅)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
