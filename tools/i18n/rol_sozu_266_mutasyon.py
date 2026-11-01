#!/usr/bin/env python3
"""rol_sozu_266_guard MUTASYON SINAVI — her bilinçli bozma 🔴, kontroller ✅; dosyalar bayt bayt geri yazılır."""
from __future__ import annotations
import pathlib
import subprocess
import sys

KOK = pathlib.Path(__file__).resolve().parents[2]
NOBET = KOK / "tools" / "i18n" / "rol_sozu_266_guard.py"
LOC = KOK / "CryptoHighway" / "Localization"
TR = LOC / "tr.lproj" / "Localizable.strings"
EN = LOC / "en.lproj" / "Localizable.strings"
TR_DICT = LOC / "tr.lproj" / "Localizable.stringsdict"
TR_UY = LOC / "tr.lproj" / "SKUyanis.strings"
TR_PL = LOC / "tr.lproj" / "ParallelLanes.strings"
DEFTER = KOK / "tools" / "i18n" / "rolsozu266_onaysiz_tr.txt"

# (ad, dosya, eski, yeni, beklenen: True = kırmızı)
MUTASYON = [
    ("M1 Forge rehberi yine «butonu»", TR, "Altındaysa Reforge düğmesi ölü kalır", "Altındaysa Reforge butonu ölü kalır", True),
    ("M2 LFA rehberi yine «Sol tuş» (EN button)", TR,
     '"lfa.tut.chain.ulti.d" = "Sol düğme 1,9 sn', '"lfa.tut.chain.ulti.d" = "Sol tuş 1,9 sn', True),
    ("M3 eski-anahtar kopyası «tuşa» döner", TR,
     '"Hit the glowing left button." = "Parlayan sol düğmeye bas.";', '"Hit the glowing left button." = "Parlayan sol tuşa bas.";', True),
    ("M4 «yerleşmedi» döner", TR, '"market.err.list" = "İlan tamamlanmadı";', '"market.err.list" = "İlan yerleşmedi";', True),
    ("M5 «tamamlanamadı» döner", TR, '"trade.fault.acceptBid" = "Satış tamamlanmadı";', '"trade.fault.acceptBid" = "Satış tamamlanamadı";', True),
    # E8 triyajı (2026-11-01): `lfa.rank.above.line` TR stringsdict'te (çoğul); R1 `other` biçimini okur.
    ("M6 birim yine «TIK»", TR_DICT, "<key>other</key>\n\t\t\t<string>ÜSTÜNDEKİ · %1$@ · %2$d VURUŞ ÖNDE",
     "<key>other</key>\n\t\t\t<string>ÜSTÜNDEKİ · %1$@ · %2$d TIK ÖNDE", True),
    ("M7 adlı denetime yine «bas» (R1)", TR, "Reforge\'a dokun\"", "Reforge\'a bas\"", True),
    ("M8 başka tabloda «Buton» (SKUyanis)", TR_UY,
     '"uyanis.strike.hata.ag" = "Oyun sunucusuna ulaşılamadı.";', '"uyanis.strike.hata.ag" = "Oyun sunucusuna ulaşılamadı. Butona dokun.";', True),
    ("M9 stringsdict değerinde «tıkla»", TR_DICT, "<string>%d gün kaldı</string>", "<string>%d gün kaldı, tıkla</string>", True),
    ("M10 hukuki metin değişir (R5)", TR, "Başla tuşuna basarak CryptoHighway", "Başla düğmesine basarak CryptoHighway", True),
    ("M11 istisna sözü kaybeder → bayat", TR_PL, "SATIRA %d TIK", "SATIRA %d VURUŞ", True),
    ("M12 EN anahtar silinir (eksiltme)", EN, '"market.err.delist" = ', '"mut.market.err.delist" = ', True),
    ("M13 Onay 18 onaylı BID/ASK deftere döner (ters kural)", DEFTER, "# Onay 18 (DENETIM-TR-ONAY-18-IOS §B): 4 ONAY — defter boş; rol_sozu_266_guard ONAYLI ters kural (satır dönerse 🔴).\n", "# Onay 18 (DENETIM-TR-ONAY-18-IOS §B): 4 ONAY — defter boş; rol_sozu_266_guard ONAYLI ters kural (satır dönerse 🔴).\nBID/ASK\n", True),
    ("M14 defterde fazla satır", DEFTER, "# Onay 18 (DENETIM-TR-ONAY-18-IOS §B): 4 ONAY — defter boş; rol_sozu_266_guard ONAYLI ters kural (satır dönerse 🔴).\n", "# Onay 18 (DENETIM-TR-ONAY-18-IOS §B): 4 ONAY — defter boş; rol_sozu_266_guard ONAYLI ters kural (satır dönerse 🔴).\nmut.fazla\n", True),
    ("M18 Onay 17 onaylı satır deftere döner (ters kural)", DEFTER, "# Onay 18 (DENETIM-TR-ONAY-18-IOS §B): 4 ONAY — defter boş; rol_sozu_266_guard ONAYLI ters kural (satır dönerse 🔴).\n", "# Onay 18 (DENETIM-TR-ONAY-18-IOS §B): 4 ONAY — defter boş; rol_sozu_266_guard ONAYLI ters kural (satır dönerse 🔴).\nmarket.err.trade\n", True),
    ("M19 eşyaya teklif yine emir defteri sözü «ALIŞ/SATIŞ» (KARAR 104 b)", TR,
     '"BID/ASK" = "TEKLİF VER";', '"BID/ASK" = "ALIŞ/SATIŞ";', True),
    ("M20 realize yine «Realize ediliyor…» (KARAR 104 c)", TR,
     '"market.harvest.cta.busy" = "Hasat ediliyor…";', '"market.harvest.cta.busy" = "Realize ediliyor…";', True),  # birleşim 1022: çapa onay 47 baytı
    ("M15 üç nokta «...» döner", TR, '"etiket.realizing" = "Kapatılıyor…";', '"etiket.realizing" = "Kapatılıyor...";', True),
    ("M16 yetersiz bakiye düğmesi yine «TEKLİF/SOR»", TR,
     '"silkroad.insufficient.bidAsk" = "TEKLİF VER";', '"silkroad.insufficient.bidAsk" = "TEKLİF/SOR";', True),
    ("M17 BEKLENEN dışı satırda «...»", TR,
     '"friends.remove.title" = "Arkadaş kaldırılsın mı?";', '"friends.remove.title" = "Arkadaş kaldırılsın mı?";\n"mut.nokta" = "Bekleniyor...";', True),
    ("M21 Terminal yine «Realize Et» (R1+R8)", TR,
     '"terminal.realizeAll" = "Tüm Pozisyonları Kapat";', '"terminal.realizeAll" = "Tüm Pozisyonları Realize Et";', True),
    ("M22 BEKLENEN dışı EN Realize satırında «Gerçekleştir» (R8)", TR,
     '"wallet.realizeAll" = "Tüm Pozisyonları Kapat";', '"wallet.realizeAll" = "Tüm Pozisyonları Gerçekleştir";', True),
    # birleşim 1022: satır «Tümünü Kapat» ile indi, istisna kapandı → mutasyon ters yönde: «Gerçekleştir» döner → 🔴
    ("M23 realizeAll yine «Tümünü Gerçekleştir»", TR,
     '"sk.pro.tus.realizeAll" = "Tümünü Kapat";', '"sk.pro.tus.realizeAll" = "Tümünü Gerçekleştir";', True),
    ("C4 realize dışı «gerçekleştir» ve «Gerçekleşmiş» serbest", TR,
     '"friends.remove.title" = "Arkadaş kaldırılsın mı?";',
     '"friends.remove.title" = "Arkadaş kaldırılsın mı?";\n"mut.gerc" = "Bakım gerçekleştiriliyor; Gerçekleşmiş PnL sabit.";', False),
    ("C1 yorumda «buton» sayılmaz", TR,
     '"friends.remove.title" = "Arkadaş kaldırılsın mı?";', '// eski: Reforge butonu\n"friends.remove.title" = "Arkadaş kaldırılsın mı?";', False),
    ("C2 klavye tuşu (EN key) «tuş» serbest", TR,
     '"friends.remove.title" = "Arkadaş kaldırılsın mı?";', '"friends.remove.title" = "Arkadaş kaldırılsın mı?";\n"mut.tus" = "Yanan tuşa bas.";', False),
    ("C3 «atık» iç eşleşme sayılmaz", TR,
     '"friends.remove.title" = "Arkadaş kaldırılsın mı?";', '"friends.remove.title" = "Arkadaş kaldırılsın mı?";\n"mut.ic" = "Atık yok.";', False),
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
        print(f"🔴 rol_sozu_266 mutasyon {gecen}/{len(MUTASYON)}")
        for h in hata:
            print("   ·", h)
        return 1
    print(f"✅ rol_sozu_266 mutasyon {gecen}/{len(MUTASYON)} ({sum(1 for m in MUTASYON if m[4])} kırmızı + {sum(1 for m in MUTASYON if not m[4])} kontrol yeşil; geri alma sonrası ✅)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
