#!/usr/bin/env python3
"""
KARAR 103 NÖBETİ — TR oyuncu metninde trade/trading/trader 0 · «alım-satım» 0 ·
barter dışı «takas» 0 (DENETIM-KARAR95-SAYIM-2026-10-15.md §A iOS · §B (a)–(f) · §L L1)
(iOS Blok 266 eki 3 `sk-ios-feda-266`; KARAR 57 · 81 c · 94 · 95)

═══ NEDEN ═════════════════════════════════════════════════════════════════
 KARAR 95 «trade = işlem» dedi ama tr.lproj'da İngilizce kelime kaldı: sayfa
 adı «Trade», bildirim konusu «Trade», ek takılı «trade'ler», «trade et»,
 «Pro Trading». Fiil üç biçimdeydi («işlem yap» · «alım-satıma» · «alım
 satım») ve «takas» iki yerde barter değil mecaz/yuva değişimi taşıyordu.
 KARAR 103: (a) trade/trading/trader 0 · (b) Trade(s) adı = İşlem(ler) ·
 (d) nesnesiz fiil «işlem yap», «alım-satım» 0 · (e) barter dışı «takas» 0 ·
 (f) «Pro İşlem · Blockchain». EN değişmez; anahtar silinmez.

═══ YASALAR ═══════════════════════════════════════════════════════════════
  K1 BEKLENEN — 20 Localizable satırı denetim metninde bayt bayt; EN anahtar var.
  K2 TRADE — tr.lproj (.strings + .stringsdict) değerlerinde `\\btrad(e|ing|er)`
     0 (büyük/küçük, ek takılı biçimler dahil). Yer tutucu adı (`%#@trades@`)
     ve yorum satırı sayılmaz. İstisna yalnız ADIYLA (TRADE_ISTISNA): ölü
     `TRADE REFORGE` (rol ölçülemedi, KARAR 103) + Server aynası bekleyen
     `sk.*` satırları (`ayna.py --i18n` dışında iOS'ta değişemez; Server L3
     inince düzelir). İstisna sözü kaybederse BAYAT 🔴 (listeden sil).
  K3 ALIM-SATIM — «alım-satım» · «alım satım» · «al-sat» 0.
  K4 TAKAS — «takas» yalnız barter rolünde: `barter.*` · `friends.barter*` ·
     `errors.social.barter*` önekleri + devredilemez üçlüsü («takas edilemez»)
     + Server aynası bekleyen `sk.ajan.oyunMuGercekMi`. Stringsdict «takas» 0.
     İstisna sözü kaybederse BAYAT 🔴.
  K6 PAIR — «Pair Seç» 0 (EN Select Pair = «Çift Seç»; RN 272 ile aynı söz, iOS
     `terminal.err.pair.title` «Önce bir çift seç» ile aynı aile — orkestra ek satırı).
  K7 TEKLİF AİLESİ (KARAR 104 b) — Trade.swift teklif anahtarlarının TR'sinde «istek/talep» 0;
     paylaşımlı `"Requests"` «İstekler» (arkadaşlık isteği) sabit; Trade.swift orta pili
     `trade.pill.requests` okur (TR «Teklifler»).
  K5 DEFTER — `karar103_onaysiz_tr.txt` boş (Onay 18: 19 · Onay 26: 6 ONAY; KARAR 81 c).
     Ters kural: onaylı satır deftere dönerse 🔴; yeni satır yazan ekler.
  V1 VAKUM — TR değer ≥ 5000 · tablo ≥ 20 · barter «takas» ≥ 15 · BEKLENEN 20.
"""
from __future__ import annotations
import pathlib
import re
import sys

KOK = pathlib.Path(__file__).resolve().parents[2]
LOC = KOK / "CryptoHighway" / "Localization"
DEFTER = KOK / "tools" / "i18n" / "karar103_onaysiz_tr.txt"

# DENETIM-KARAR95-SAYIM-2026-10-15.md §A iOS I1–I12 · I14 (3) · I15 · I16 (B) · I17 · I18 (tr.lproj/Localizable.strings).
BEKLENEN: dict[str, str] = {
    "Trade": "İşlem",
    "settings.notif.topic.trade": "İşlem",
    "notifications.primer.body": "Beş konu, her birinin kendi anahtarı var: Sistem, Pazar, İşlem, Pazarlama, Sosyal — ayrıca yerel Streak ve Günlük Dönüş hatırlatmaları. Kapalı bıraktığın konu hiçbir şey göndermez, anahtarların hepsi bu ekranda kalır. Sırada iOS soracak ve iOS bir kez sorar.",
    "page.trade": "İşlem",
    "page.tradeDetail": "İşlem Detayı",
    "market.positions.emptyCta": "Hemen bir işlem pozisyonu aç!",
    "history.market.emptyBody": "Terminal pazarında tamamladığın işlemler burada görünür.",
    "equip.empty.reason.keyboard": "Klavyeyi LFA drop'larından ya da pazardan kazan, sonra burada kuşanıp işlem yap.",
    "orderhub.feeds.line": "Her zincir, her işlem %@ saflarını besler. Yalnız değilsin.",
    "orderhub.feeds.quiet": "Her zincir, her işlem %@ saflarını besler. Bu hafta salon sessiz — onu dolduran zincir seninki.",
    "lfa.tutorial.hurts.i1.d": "Canlı grafikler senden izin almadan hareket eder. İşlem kızardığındaki o batma — antrenman tam olarak o.",
    "activity.market.subtitle": "Pro İşlem · Blockchain",
    # I14 ölü anahtarlar (Swift'te 0 kullanım; RN aynı metni çiziyor) — eksiltme yok, metin düzelir.
    # Onay 18 §C #13 DÜZELT → Onay 21 orkestra KARARI (KARAR 104 b · 57): «istek» TR'de arkadaşlık isteği rolü
    # (`"Requests"` Friends.swift ile paylaşımlı) → eşyaya teklif ailesi «Teklif».
    "Trade / Ask": "İşlem / Teklif",
    "No Trade Yet!": "Henüz İşlem Yok!",
    "Activate Barbell in Wallet to start trading.": "İşlem yapmaya başlamak için Cüzdan'dan Barbell'i aktif et.",
    # I15 · I16 (KARAR 103 (d) B) · I17 · I18 (KARAR 103 (e)).
    "a11y.simulated": "Sanal dolar — oyun içi işlem, gerçek para yok",
    "No items yet.\\n Explore the market to start trading.": "Henüz eşya yok.\\n Marketi keşfet, işlem yapmaya başla.",
    "settings.graphics.preset.d.performance.4": "Pop, flash ve slash kalır — okunurluktan ödün verilmez",
    "showcase.limit.full": "Dolu — değiştirmek için bir yuvayı boşalt.",
    # Orkestra ek satırı (aynı zincir): EN Select Pair → «Çift Seç» (RN 272 sözü; iOS «Önce bir çift seç»).
    "terminal.selectPair": "Çift Seç",
    # Onay 21 §E-1 + orkestra KARARI (KARAR 104 b): Trade.swift eşyaya teklif ailesi «teklif» (istek/talep 0).
    # `"Requests"` «İstekler» Friends.swift ile paylaşımlı (arkadaşlık isteği) — DOKUNULMAZ.
    "Sales / Bid": "Satışlar / Teklifler",
    "trade.empty.bids.title": "Alıcı teklifi yok",
    "trade.empty.bids.body": "Diğer Operator'lar ilanlarına teklif verdiğinde teklifler burada görünür.",
    "Your Requests": "Tekliflerin",
    # Orkestra KARARI (KARAR 57 · 104 b): Trade orta pili kendi anahtarı; EN "Requests" değişmez.
    "trade.pill.requests": "Teklifler",
    # Orkestra KARARI (KARAR 104 b): ölü "No Requests Yet!" — çağıranı (git log -S, 64de0dcc → 055ce1d2)
    # Trade.swift teklif boş hâli (userStoreItemsBids / userStoreBids) = teklif rolü, Friends değil.
    # Plan §0.3 rol kuralı (aynı rol aynı görünüm): komşu «Henüz İşlem Yok!» gibi her kelime büyük.
    "No Requests Yet!": "Henüz Teklif Yok!",
}
# Onay 18 §C: 19 ONAY — ters kural (metin BEKLENEN'de sabit, satır deftere dönerse 🔴); 1 DÜZELT onay bekliyor.
# Onay 26: kalan 6 satır da ONAY → defter boş, 25 satırın hepsi ters kuralda.
# Onay 34: "No Requests Yet!" de ONAY → defter boş, 26 satırın hepsi ters kuralda.
ONAY_BEKLEYEN: set[str] = set()
# K7 teklif ailesi (KARAR 104 b): bu anahtarların TR'sinde «istek» / «talep» 0.
TEKLIF_AILESI = ("Trade / Ask", "Sales / Bid", "trade.empty.bids.title", "trade.empty.bids.body", "Your Requests",
                 "trade.pill.requests", "No Requests Yet!")
# K7 Trade pili: Trade.swift pil dizisi paylaşımlı "Requests"i değil kendi anahtarını okur.
TRADE_SWIFT = KOK / "CryptoHighway" / "View" / "Main" / "Profile" / "ProfileSubViews" / "Trade.swift"
TRADE_PIL = 'let items = ["Trades", "trade.pill.requests", "Your Requests"]'
# Arkadaşlık isteği rolü — «İstekler» kalır (paylaşımlı anahtar; değeri sabit).
ISTEK_ARKADAS = ("Requests", "İstekler")
ONAYLI = set(BEKLENEN) - ONAY_BEKLEYEN
# K2 dar istisna: (tablo, anahtar) → neden. Boşaltmak serbest; eklemek karar.
TRADE_ISTISNA = {
    ("Localizable.strings", "TRADE REFORGE"): "ölü anahtar, rol ölçülemedi (çizim 0, kare yok) — KARAR 103 dokunulmaz",
    ("Localizable.strings", "sk.cekmece.trade"): "Server aynası bekliyor (§A I13 → S1 «İŞLEM»; ayna.py --i18n, Server L3)",
    ("Localizable.strings", "sk.bolum.market.trade"): "Server aynası bekliyor (§A I13 → S2 «PİYASA · İŞLEM»; ayna.py --i18n, Server L3)",
}
TAKAS_ONEK = ("barter.", "friends.barter", "errors.social.barter")
TAKAS_ISTISNA = {
    ("Localizable.strings", "errors.sk.notTransferable"): "devredilemez üçlüsü «hediye edilemez, takas edilemez, satılamaz» (barter rolü)",
    ("Localizable.strings", "lfa.tut.virtual.p1x.d"): "devredilemez «takas edilemez, bozdurulamaz» (barter rolü)",
    ("Worn.strings", "worn.rule"): "devredilemez «hediye edilemez, takas edilemez» (barter rolü)",
    ("Localizable.strings", "sk.ajan.oyunMuGercekMi"): "Server aynası bekliyor (§A I19 → S9 «Gerçek swap»; ayna.py --i18n, Server L3)",
}

STRINGS_SATIR = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;')
DICT_DEGER = re.compile(r"<string>(.*?)</string>", re.S)
YER_TUTUCU = re.compile(r"%#@\w+@|%\d+\$[@dfs]|%l?[@dfs]")
TRADE = re.compile(r"\btrad(e|ing|er)", re.I)
ALIM_SATIM = re.compile(r"alım[\s\-‐–]?satım|(?<![\wçğıöşü])al[\-‐–]sat")


def tr_kucuk(s: str) -> str:
    return s.replace("İ", "i").replace("I", "ı").lower()


def tablo(yol: pathlib.Path) -> dict[str, str]:
    d: dict[str, str] = {}
    if not yol.exists():
        return d
    for s in yol.read_text(encoding="utf-8").splitlines():
        m = STRINGS_SATIR.match(s)
        if m:
            d.setdefault(m.group(1), m.group(2))
    return d


def main() -> int:
    bulgu: list[str] = []
    tr_dir = LOC / "tr.lproj"
    tablolar = {p: tablo(p) for p in sorted(tr_dir.glob("*.strings"))}
    sozluk = {p: DICT_DEGER.findall(p.read_text(encoding="utf-8")) for p in sorted(tr_dir.glob("*.stringsdict"))}
    tr_loc = tablolar.get(tr_dir / "Localizable.strings", {})
    en_loc = tablo(LOC / "en.lproj" / "Localizable.strings")

    # K1
    for a, t in BEKLENEN.items():
        if tr_loc.get(a) != t:
            bulgu.append(f"K1 TR {a[:50]} «{tr_loc.get(a)}» ≠ «{t}»")
        if a not in en_loc:
            bulgu.append(f"K1 EN {a[:50]} tabloda yok (anahtar silinmez — eksiltme yasak)")

    # K2 · K3 · K4
    taranan = barter = 0
    trade_goruldu: set[tuple[str, str]] = set()
    takas_goruldu: set[tuple[str, str]] = set()
    degerler = [(p.name, a, v) for p, t in tablolar.items() for a, v in t.items()]
    degerler += [(p.name, "<stringsdict>", v) for p, l in sozluk.items() for v in l]
    for ad, a, v in degerler:
        taranan += 1
        duz = YER_TUTUCU.sub("", v)
        k = tr_kucuk(duz)
        if TRADE.search(duz):
            if (ad, a) in TRADE_ISTISNA:
                trade_goruldu.add((ad, a))
            else:
                bulgu.append(f"K2 {ad} {a[:50]} «{v[:70]}» İngilizce trade/trading/trader (KARAR 103 (a): işlem)")
        if ALIM_SATIM.search(k):
            bulgu.append(f"K3 {ad} {a[:50]} «{v[:70]}» «alım-satım» ailesi (KARAR 103 (d): işlem yap)")
        if ad == "Localizable.strings" and a in TEKLIF_AILESI and ("istek" in k or "talep" in k):
            bulgu.append(f"K7 {a[:50]} «{v[:70]}» «istek/talep» (KARAR 104 b: eşyaya teklif = «teklif»)")
        if "pair seç" in k:
            bulgu.append(f"K6 {ad} {a[:50]} «{v[:70]}» «Pair Seç» (Select Pair = «Çift Seç»)")
        if "takas" in k:
            if a != "<stringsdict>" and a.startswith(TAKAS_ONEK):
                barter += 1
            elif (ad, a) in TAKAS_ISTISNA:
                takas_goruldu.add((ad, a))
            else:
                bulgu.append(f"K4 {ad} {a[:50]} «{v[:70]}» barter dışı «takas» (KARAR 103 (e))")
    for (ad, a), neden in TRADE_ISTISNA.items():
        if (ad, a) not in trade_goruldu:
            bulgu.append(f"K2 İSTİSNA BAYAT: {ad} {a[:50]} artık trade taşımıyor — sil ({neden[:40]}…)")
    for (ad, a), neden in TAKAS_ISTISNA.items():
        if (ad, a) not in takas_goruldu:
            bulgu.append(f"K4 İSTİSNA BAYAT: {ad} {a[:50]} artık «takas» taşımıyor — sil ({neden[:40]}…)")

    if not TRADE_SWIFT.exists() or TRADE_SWIFT.read_text(encoding="utf-8").count(TRADE_PIL) != 1:
        bulgu.append("K7 Trade.swift pil dizisi `trade.pill.requests` okumuyor (paylaşımlı \"Requests\" = arkadaşlık isteği)")
    if tr_loc.get(ISTEK_ARKADAS[0]) != ISTEK_ARKADAS[1]:
        bulgu.append(f"K7 `Requests` «{tr_loc.get(ISTEK_ARKADAS[0])}» ≠ «İstekler» (Friends.swift ile paylaşımlı arkadaşlık isteği — dokunulmaz)")

    # K5
    defter: set[str] = set()
    if DEFTER.exists():
        for s in DEFTER.read_text(encoding="utf-8").splitlines():
            if s.startswith("#"):
                continue
            s = s.strip()
            if s:
                defter.add(s)
    for a in sorted(ONAY_BEKLEYEN - defter):
        bulgu.append(f"K5 {a[:50]} {DEFTER.name}'de yok (yazan çıkaramaz — KARAR 81 c)")
    for a in sorted(defter & ONAYLI):
        bulgu.append(f"K5 onaylı satır deftere döndü {a[:50]} (Onay 18 ONAY — ters kural)")
    for a in sorted(defter - set(BEKLENEN)):
        bulgu.append(f"K5 defterde beklenmeyen satır {a[:50]}")

    # V1
    for ad, sayi, alt in (("TR değer", taranan, 5000), ("TR tablo", len(tablolar), 20),
                          ("barter takas", barter, 15), ("BEKLENEN", len(BEKLENEN), 26)):
        if sayi < alt:
            bulgu.append(f"V1 VAKUM {ad} {sayi} < {alt}")

    ozet = (f"değer {taranan} · tablo {len(tablolar)} · barter takas {barter} · BEKLENEN {len(BEKLENEN)} · "
            f"defter {len(defter)} · istisna trade {len(TRADE_ISTISNA)} + takas {len(TAKAS_ISTISNA)}")
    if bulgu:
        print(f"🔴 karar103_guard: {len(bulgu)} bulgu [{ozet}]")
        for b in bulgu:
            print("   ·", b)
        return 1
    print(f"✅ karar103_guard: trade/trading/trader 0 (istisna adıyla) · alım-satım 0 · takas yalnız barter · Pair Seç 0 · teklif ailesi istek/talep 0 · "
          f"{len(ONAYLI)} onaylı sabit · {len(ONAY_BEKLEYEN)} satır onay bekliyor [{ozet}]")
    return 0


if __name__ == "__main__":
    sys.exit(main())
