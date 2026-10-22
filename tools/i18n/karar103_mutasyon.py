#!/usr/bin/env python3
"""karar103_guard MUTASYON SINAVI — her bilinçli bozma 🔴, kontroller ✅; dosyalar bayt bayt geri yazılır."""
from __future__ import annotations
import pathlib
import subprocess
import sys

KOK = pathlib.Path(__file__).resolve().parents[2]
NOBET = KOK / "tools" / "i18n" / "karar103_guard.py"
LOC = KOK / "CryptoHighway" / "Localization"
TR = LOC / "tr.lproj" / "Localizable.strings"
EN = LOC / "en.lproj" / "Localizable.strings"
TR_DICT = LOC / "tr.lproj" / "Localizable.stringsdict"
TR_UY = LOC / "tr.lproj" / "SKUyanis.strings"
TR_WORN = LOC / "tr.lproj" / "Worn.strings"
DEFTER = KOK / "tools" / "i18n" / "karar103_onaysiz_tr.txt"
TRADE_SWIFT = KOK / "CryptoHighway" / "View" / "Main" / "Profile" / "ProfileSubViews" / "Trade.swift"
SATIR = '"friends.remove.title" = "Arkadaş kaldırılsın mı?";'

# (ad, dosya, eski, yeni, beklenen: True = kırmızı)
MUTASYON = [
    ("M1 sayfa adı yine «Trade» (K1+K2)", TR, '"page.trade" = "İşlem";', '"page.trade" = "Trade";', True),
    ("M2 ek takılı «trade'ler» döner", TR, "tamamladığın işlemler burada", "tamamladığın trade'ler burada", True),
    ("M3 «Pro Trading» döner", TR, '"Pro İşlem · Blockchain"', '"Pro Trading · Blockchain"', True),
    ("M4 BEKLENEN dışı satırda «trader» (K2)", TR, SATIR, SATIR + '\n"mut.trader" = "Traderlar seni izliyor.";', True),
    ("M5 küçük harf «trading» başka tabloda (SKUyanis)", TR_UY,
     '"uyanis.strike.hata.ag" = "Oyun sunucusuna ulaşılamadı.";',
     '"uyanis.strike.hata.ag" = "Oyun sunucusuna ulaşılamadı. trading kapalı.";', True),
    ("M6 stringsdict değerinde «trade et»", TR_DICT, "<string>%d gün kaldı</string>", "<string>%d gün kaldı, trade et</string>", True),
    ("M7 «alım-satıma başla» döner (K3)", TR, "Marketi keşfet, işlem yapmaya başla.", "Marketi keşfet, alım-satıma başla.", True),
    ("M8 tiresiz «alım satım» döner", TR, "oyun içi işlem, gerçek işlem yok", "oyun içi işlem, gerçek alım satım yok", True),  # birleşim 1022: çapa onay 52 baytı
    ("M9 «Al-Sat» üçüncü yazım (K3)", TR, SATIR, SATIR + '\n"mut.alsat" = "Terminal Al-Sat";', True),
    ("M10 mecaz «takas» döner (K4)", TR, "okunurluktan ödün verilmez", "okunurluk takas edilmez", True),
    ("M11 yuva değişimi «takas» döner", TR, "Dolu — değiştirmek için", "Dolu — takas için", True),
    ("M12 takas istisnası sözü kaybeder → bayat", TR_WORN, "hediye edilemez, takas edilemez,", "hediye edilemez, devredilemez,", True),
    # Blok 390 (bakım): Server aynası indi, `sk.cekmece.trade` «İŞLEM» oldu, TRADE_ISTISNA boş →
    # mutasyon ters yönde: «TRADE» geri dönerse K2 (İngilizce trade) 🔴.
    ("M13 çekmece TRADE satırı yeniden trade taşır", TR,
     '"sk.cekmece.trade" = "İŞLEM";', '"sk.cekmece.trade" = "TRADE";', True),
    # birleşim 1022: 317 «İŞLEM REFORGE» ile istisna kapandı → mutasyon ters yönde: trade geri döner → K2 🔴
    ("M14 TRADE REFORGE yeniden trade taşır", TR,
     '"TRADE REFORGE" = "İŞLEM REFORGE";', '"TRADE REFORGE" = "TRADE REFORGE";', True),
    ("M15 EN anahtar silinir (eksiltme)", EN, '"activity.market.subtitle" = ', '"mut.activity.market.subtitle" = ', True),
    ("M16 Onay 26 onaylı «Trade / Ask» deftere döner (ters kural)", DEFTER, "# Onay 26 (DENETIM-TR-ONAY-26-IOS): 6/6 ONAY — defter boş; karar103_guard ONAYLI ters kural (satır dönerse 🔴).\n", "# Onay 26 (DENETIM-TR-ONAY-26-IOS): 6/6 ONAY — defter boş; karar103_guard ONAYLI ters kural (satır dönerse 🔴).\nTrade / Ask\n", True),
    ("M17 defterde fazla satır", DEFTER, "# Onay 26 (DENETIM-TR-ONAY-26-IOS): 6/6 ONAY — defter boş; karar103_guard ONAYLI ters kural (satır dönerse 🔴).\n", "# Onay 26 (DENETIM-TR-ONAY-26-IOS): 6/6 ONAY — defter boş; karar103_guard ONAYLI ters kural (satır dönerse 🔴).\nmut.fazla\n", True),
    ("M20 Onay 18 onaylı satır deftere döner (ters kural)", DEFTER, "# Onay 26 (DENETIM-TR-ONAY-26-IOS): 6/6 ONAY — defter boş; karar103_guard ONAYLI ters kural (satır dönerse 🔴).\n", "# Onay 26 (DENETIM-TR-ONAY-26-IOS): 6/6 ONAY — defter boş; karar103_guard ONAYLI ters kural (satır dönerse 🔴).\npage.trade\n", True),
    ("M21 ölü başlık yine emir defteri sözü «İşlem / Satış» (KARAR 104 b)", TR, '"Trade / Ask" = "İşlem / Teklif";', '"Trade / Ask" = "İşlem / Satış";', True),
    ("M18 «Pair Seç» döner (K1+K6)", TR, '"terminal.selectPair" = "Çift Seç";', '"terminal.selectPair" = "Pair Seç";', True),
    ("M19 BEKLENEN dışı satırda «pair seç» (K6)", TR, SATIR, SATIR + '\n"mut.pair" = "Önce pair seç.";', True),
    ("M22 teklif başlığı yine «İstekler» (K1+K7)", TR, '"Sales / Bid" = "Satışlar / Teklifler";', '"Sales / Bid" = "Satışlar / İstekler";', True),
    ("M23 boş hâl yine «talepler» (K7)", TR, "teklif verdiğinde teklifler burada", "teklif verdiğinde talepler burada", True),
    ("M24 paylaşımlı arkadaşlık «İstekler» değişir (K7)", TR, '"Requests" = "İstekler";', '"Requests" = "Teklifler";', True),
    ("M25 Onay 26 onaylı Trade pili deftere döner (ters kural)", DEFTER, "# Onay 26 (DENETIM-TR-ONAY-26-IOS): 6/6 ONAY — defter boş; karar103_guard ONAYLI ters kural (satır dönerse 🔴).\n", "# Onay 26 (DENETIM-TR-ONAY-26-IOS): 6/6 ONAY — defter boş; karar103_guard ONAYLI ters kural (satır dönerse 🔴).\ntrade.pill.requests\n", True),
    ("M26 Trade pili yine paylaşımlı «Requests» anahtarını okur (K7)", TRADE_SWIFT, '["Trades", "trade.pill.requests", "Your Requests"]', '["Trades", "Requests", "Your Requests"]', True),
    ("M27 Trade pili TR yine «İstekler» (K1+K7)", TR, '"trade.pill.requests" = "Teklifler";', '"trade.pill.requests" = "İstekler";', True),
    ("M28 yeni pil anahtarı EN'den silinir (eksiltme)", EN, '"trade.pill.requests" = "Requests";', '"mut.trade.pill.requests" = "Requests";', True),
    ("M29 ölü teklif boş hâli yine «Henüz İstek Yok!» (K1+K7)", TR, '"No Requests Yet!" = "Henüz Teklif Yok!";', '"No Requests Yet!" = "Henüz İstek Yok!";', True),
    ("M31 boş hâl başlığı küçük harfe kayar (komşu «Henüz İşlem Yok!» görünümü)", TR, '"No Requests Yet!" = "Henüz Teklif Yok!";', '"No Requests Yet!" = "Henüz teklif yok!";', True),
    ("M30 Onay 34 onaylı «No Requests Yet!» deftere döner (ters kural)", DEFTER, "# Onay 34 (DENETIM-TR-ONAY-34-IOS §L): «Henüz Teklif Yok!» ONAY — defter boş; ters kural (satır dönerse 🔴).\n", "# Onay 34 (DENETIM-TR-ONAY-34-IOS §L): «Henüz Teklif Yok!» ONAY — defter boş; ters kural (satır dönerse 🔴).\nNo Requests Yet!\n", True),
    ("C1 yorumda «trade» sayılmaz", TR, SATIR, "// eski: Henüz Trade Yok\n" + SATIR, False),
    ("C2 yer tutucu adı %#@trades@ sayılmaz", TR, SATIR, SATIR + '\n"mut.yt" = "%#@trades@ işlem";', False),
    ("C3 barter önekinde «takas» serbest", TR, SATIR, SATIR + '\n"barter.mut.extra" = "Takas teklifi gönderildi.";', False),
    ("C4 «satım» tek başına serbest (alım-satım ailesi değil)", TR, SATIR, SATIR + '\n"mut.satim" = "Satım emri bekliyor.";', False),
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
        print(f"🔴 karar103 mutasyon {gecen}/{len(MUTASYON)}")
        for h in hata:
            print("   ·", h)
        return 1
    print(f"✅ karar103 mutasyon {gecen}/{len(MUTASYON)} ({sum(1 for m in MUTASYON if m[4])} kırmızı + {sum(1 for m in MUTASYON if not m[4])} kontrol yeşil; geri alma sonrası ✅)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
