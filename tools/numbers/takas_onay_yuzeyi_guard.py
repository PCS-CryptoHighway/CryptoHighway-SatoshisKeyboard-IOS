#!/usr/bin/env python3
"""
TAKAS ONAY YÜZEYİ NÖBETİ — para el değiştiren üç modal SAHİPLENİR.
(2026-09-08, PK-compliance-34)

═══ KALEM NE DİYORDU ══════════════════════════════════════════════════════════
*"BuyItemModal + StoreItemMarketBuyModal + AcceptOrRejectSheet — üç satın
alma/takas modalı sahipsiz; 'teslim edilemez yüzey istemciye dönmemeli' ve
'fiyat deterministik ve önden görünür' kuralları buralarda ölçülmüyor."*

═══ ÜÇ MODAL, ÜÇ AYRI GERÇEK ([[feedback_ham_sayi_yaniltir]]) ═════════════════
Kalem "üç modal" diyor; ölçüm üçünü de AYRI bir hâlde buldu:

  1. `StoreItemMarketBuyModal` — MÜHÜRLÜ VE ÖLÜ. Gövdesi `EmptyView`; P2P Buy
     modalı Apple anti-fraud gereği söküldü. Dış referans 0. Bu bir kusur
     değil bir KARARDIR; burada ölçülen şey "geri sızmasın".
  2. `BuyItemModal` — CANLI, ama dosya adı `BuyItemSheet.swift`. Kalemin
     dosya adıyla arayan her denetimi bunu BULAMAZ; bu nöbet SEMBOLLE arar
     ([[feedback_satir_referansi_curur]]).
  3. `AcceptOrRejectSheet` — CANLI, üç çağrı yeri.

═══ NE BULUNDU (2026-09-08, ölçüm) ════════════════════════════════════════════
🔴 `Trade.swift` teklif REDDETME onayını HAM İNGİLİZCE CÜMLEYLE çağırıyordu:
   `AcceptOrRejectSheet(text: "Do you want to reject this request?")`
   İki kardeşi (`orders.mine.confirm.*` · `trade.bid.cancel.confirm`) düzgün
   anahtar kullanıyordu — tek yerde kapatılan kusur ikizinde yaşıyordu
   ([[feedback_ikiz_ekran]]).

🔴 Ve cümle PARA SONUCUNU SÖYLEMİYORDU. Sunucu ölçüldü:
   `rejectStoreItemBid` → `releaseFunds(tx, …, RELEASE,
   'Bid rejected by seller — reservation released to bidder')`
   yani teklif sahibinin P1X'i GERİ DÖNÜYOR. Kardeş cümleler bunu adıyla
   söylüyor ("Tuttuğu P1X sana geri döner"); reddetme cümlesi susuyordu.

🔴 `AcceptOrRejectSheet.text` VARSAYILAN taşıyordu ve o varsayılan cümle İKİ
   TABLODA DA YOKTU. Bugün yalnız `#Preview` kullanıyordu — ama `text:`
   yazmayı unutan her yeni çağrı yeri Türkçe ekranda ham İngilizce basardı.
   Varsayılan söküldü: unutmak artık DERLEME HATASI.

═══ VAKUM KORUMASI ════════════════════════════════════════════════════════════
Bu aracın başarısızlığı başarısıyla aynı şekle sahip olabilirdi: sembol
taşınırsa hiçbir şey bulunmaz ve "ihlal yok" denirdi. Üç sembol de ÖNCE
aranır; biri yoksa çıkış 2. Tablolar da sayılır (<500 anahtar = okuma kırık).

Kullanım:  python3 tools/numbers/takas_onay_yuzeyi_guard.py
Çıkış   :  0 yeşil · 1 ihlal · 2 vakum
"""

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
AGAC = KOK / "CryptoHighway"

TABLOLAR = {
    "en": "CryptoHighway/Localization/en.lproj/Localizable.strings",
    "tr": "CryptoHighway/Localization/tr.lproj/Localizable.strings",
}

# ── Sembol → dosya. ADLA DEĞİL SEMBOLLE bağlanır; `BuyItemModal` dosyası
#    `BuyItemSheet.swift`tir ve dosya adıyla arayan denetim onu KAÇIRIR.
CANLI_MODALLAR = {
    "BuyItemModal": "CryptoHighway/Components/Silkroad/BuyItemSheet.swift",
    "AcceptOrRejectSheet": "CryptoHighway/Components/Trade/AcceptOrRejectSheet.swift",
}

# ── Mühürlü-ölü yüzey: gövdesi boş OLMALI ve dışarıdan SUNULMAMALI.
#    Gerekçe zorunlu — gerekçesiz kayıt bir muafiyet değil bir DELİKTİR.
OLU_MODALLAR = {
    "StoreItemMarketBuyModal": (
        "CryptoHighway/NewComponents/Sheets/StoreItemMarketBuyModal.swift",
        "P2P Buy modalı Apple anti-fraud gereği SÖKÜLDÜ (MÜHÜR 2026-08-22, "
        "C anlamı: yok). Dosya silinmez — [[feedback_transform_dont_delete]] ve "
        "`muhur_envanter_guard` yüzeyi 131'lik envanterde saymaya devam eder.",
    ),
}

# ── Kısaltan biçimleyiciler. Satın alma ONAY yüzeyinde ödenecek rakam asla
#    kısaltılmaz (SAYI POLİTİKASI §7b.2 FACT-4/FACT-5).
KISALTANLAR = [
    "TrueScale.short", "TrueScale.compact", "TrueScale.abbreviated",
    "abbreviate(", ".formatted(.number.notation(.compactName))",
]

ANAHTAR_CAGRI = re.compile(r'AppLocale\.t\(\s*"([^"]+)"\s*\)')
STRINGS_SATIR = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;\s*$')
# Onay sheet'inin çağrısında `text:` argümanı — ham dize mi, anahtar mı.
TEXT_ARG = re.compile(r"AcceptOrRejectSheet\s*\(\s*text\s*:\s*([^\n]+)")
# 🔴 HER KULLANIM — parantezli de, PARANTEZSİZ de.
#    İlk yazımım yalnız `AcceptOrRejectSheet(text:` arıyordu ve DÖRDÜNCÜ çağrı
#    yerini kaçırdı: `AcceptOrRejectSheet { … } mainAction: { … }` (trailing
#    closure, parantez YOK). Onu DERLEYİCİ buldu, ben değil — çünkü metin
#    araması "kaç kez · nerede · hangi rolle" sormuyordu
#    ([[feedback_varlik_sorgusu_kordur]]). Bu desen KULLANIMI sayar; her
#    kullanımın `text:` taşıdığı ayrıca ölçülür.
HER_KULLANIM = re.compile(r"\bAcceptOrRejectSheet\b\s*[({]")


def _yorum_soy(kaynak: str) -> str:
    """Yorumları boşlukla doldurur; satır yapısı korunur.

    Neden: bu depoda yorum bir KAYITTIR ve bu nöbetin gerekçe yorumları
    yasakladığı dizeleri ALINTILAR ([[feedback_yorum_kodu_taklit_eder]]).
    Soyulmazsa nöbet kendi dokümantasyonuna kırmızı yakardı.
    """
    cikti = []
    i, n, durum = 0, len(kaynak), "normal"
    while i < n:
        ch, ikili = kaynak[i], kaynak[i:i + 2]
        if durum == "normal":
            if ikili == "//":
                durum, i = "satir", i + 2
                cikti.append("  ")
                continue
            if ikili == "/*":
                durum, i = "blok", i + 2
                cikti.append("  ")
                continue
            if ch == '"':
                durum = "string"
            cikti.append(ch)
            i += 1
            continue
        if durum == "satir":
            cikti.append("\n" if ch == "\n" else " ")
            if ch == "\n":
                durum = "normal"
            i += 1
            continue
        if durum == "blok":
            if ikili == "*/":
                durum, i = "normal", i + 2
                cikti.append("  ")
                continue
            cikti.append("\n" if ch == "\n" else " ")
            i += 1
            continue
        if ch == "\\" and i + 1 < n:
            cikti.append(kaynak[i:i + 2])
            i += 2
            continue
        if ch == '"' or ch == "\n":
            durum = "normal"
        cikti.append(ch)
        i += 1
    return "".join(cikti)


def _preview_disi(kod: str) -> str:
    """`#Preview { … }` bloklarını çıkarır — önizleme oyuncunun gördüğü yer
    değildir ([[feedback_nobet_sadakati]]); orada `text:` sabiti serbesttir."""
    out, i, n = [], 0, len(kod)
    while True:
        m = re.compile(r"#Preview\b[^{]*\{").search(kod, i)
        if not m:
            out.append(kod[i:])
            break
        out.append(kod[i:m.start()])
        d, j = 0, m.end() - 1
        while j < n:
            if kod[j] == "{":
                d += 1
            elif kod[j] == "}":
                d -= 1
                if d == 0:
                    break
            j += 1
        i = j + 1
    return "".join(out)


def _tablo_oku(yol: Path) -> dict:
    out = {}
    if not yol.exists():
        return out
    for satir in yol.read_text(encoding="utf-8").splitlines():
        m = STRINGS_SATIR.match(satir)
        if m:
            out.setdefault(m.group(1), m.group(2))
    return out


def main():
    # ── VAKUM 1: ağaç ────────────────────────────────────────────────────
    swiftler = sorted(AGAC.rglob("*.swift"))
    if len(swiftler) < 400:
        print(f"🔴 VAKUM: ağaçta {len(swiftler)} .swift bulundu — çok az.")
        print(f"   Kök: {AGAC}")
        return 2

    # ── VAKUM 2: üç sembolün üçü de yerinde mi ───────────────────────────
    kodlar = {}
    for sembol, bagil in list(CANLI_MODALLAR.items()) + \
            [(s, y) for s, (y, _) in OLU_MODALLAR.items()]:
        p = KOK / bagil
        if not p.exists():
            print(f"🔴 VAKUM: `{sembol}` dosyası yok — {bagil}")
            print("   Yüzey taşındıysa nöbetin yolu da taşınmalı; sessiz yeşil YOK.")
            return 2
        ham = p.read_text(encoding="utf-8")
        if not re.search(r"struct\s+" + sembol + r"\s*:", ham):
            print(f"🔴 VAKUM: `{bagil}` içinde `struct {sembol}` bildirimi YOK.")
            print("   Sembol yeniden adlandırılmış olabilir; ölçüm anlamsızdır.")
            return 2
        kodlar[sembol] = _yorum_soy(ham)

    tablolar = {ad: _tablo_oku(KOK / y) for ad, y in TABLOLAR.items()}
    for ad, t in tablolar.items():
        if len(t) < 500:
            print(f"🔴 VAKUM: {ad} tablosu {len(t)} anahtar okundu — çok az.")
            return 2

    ihlal = []

    # ═══ Y1 · FİYAT ÖNDEN VE TAM ═════════════════════════════════════════
    # "fiyat deterministik ve önden görünür": satın alma onay yüzeyinde
    # ödenecek rakam TAM basılır ve gövdede yaşar — hata dalında değil.
    buy = kodlar["BuyItemModal"]
    # dalga-8 (2026-10-03, h.34): tam fiyat `P1XSymbol.tutar(itemPrice, …)` —
    # yumuşak parada tam sanal $ (`SKSanalDolar.metin`), GOLD/ITEM'de
    # `TrueScale.exactAmount`. İkisi de kısaltmasız.
    sikisik = buy.replace(" ", "")
    if "exactAmount(itemPrice)" not in sikisik and "P1XSymbol.tutar(itemPrice," not in sikisik:
        ihlal.append(
            "`BuyItemModal` fiyatı TAM basmıyor — `P1XSymbol.tutar(itemPrice, …)` "
            "(ya da `exactAmount(itemPrice)`) yok. Ödenecek rakam bu yüzeyde kısaltılamaz.")
    for k in KISALTANLAR:
        if k in buy:
            ihlal.append(
                f"`BuyItemModal` KISALTAN biçimleyici kullanıyor (`{k}`) — "
                "onay yüzeyinde '1.2M' gibi bir rakam ödenen şeyi gizler.")
    if "itemPrice" not in buy:
        ihlal.append("`BuyItemModal` `itemPrice` alanını hiç kullanmıyor — fiyat yüzeyde YOK.")

    # ═══ Y2 · KESE PROAKTİF ══════════════════════════════════════════════
    # Oyuncu ödemeyi DENEMEDEN neye sahip olduğunu görür (C-15). Kese satırı
    # bir HATA tepkisi değil, karar anının parçasıdır.
    # 🔴 İLK YAZIMIM SEMBOLÜN VARLIĞINA BAKIYORDU VE MT6'YI KAÇIRDI.
    #    Kese satırının ÇİZİMİ silinip bildirimi (`private var purseLine`)
    #    bırakıldığında nöbet yeşil kaldı — oysa oyuncu hiçbir şey görmüyordu.
    #    "Var mı" kör bir sorudur; doğru soru KAÇ KEZ ve HANGİ ROLLE
    #    ([[feedback_varlik_sorgusu_kordur]]). Bildirim 1, kullanım ≥1 ⇒ ≥2.
    purse_gecis = len(re.findall(r"\bpurseLine\b", buy))
    if purse_gecis < 2:
        ihlal.append(
            f"`BuyItemModal` kese satırını ÇİZMİYOR (`purseLine` {purse_gecis} kez "
            "geçiyor; bildirim + en az bir kullanım beklenir). Bildirilmiş ama "
            "çizilmemiş satır oyuncu için YOKTUR — bakiye yine ancak ödeme "
            "DÜŞTÜKTEN sonra görünür (reaktif bakiye = sessiz kayıp).")
    if "purseAmount" not in buy:
        ihlal.append("`BuyItemModal` `purseAmount` hesabını kaybetmiş — kese satırı boş konuşur.")
    if ("exactAmount(userVM.wallet?.usdBalance" not in buy.replace(" ", "")
            and "P1XSymbol.dolar(userVM.wallet?.usdBalance," not in buy.replace(" ", "")):
        ihlal.append(
            "Kese satırı bakiyeyi TAM basmıyor — kısaltılmış bakiye üstteki tam "
            "fiyatla karşılaştırılamaz (SAYI POLİTİKASI §7b.2).")

    # ═══ Y3 · ONAY METNİ VARSAYILANSIZ, ÇAĞRI YERİ ANAHTARLI ═════════════
    acc = kodlar["AcceptOrRejectSheet"]
    m_text = re.search(r"var\s+text\s*:\s*String\s*(=)?", acc)
    if m_text is None:
        ihlal.append("`AcceptOrRejectSheet` `text` alanını kaybetmiş.")
    elif m_text.group(1):
        ihlal.append(
            "`AcceptOrRejectSheet.text` yeniden VARSAYILAN değer taşıyor — "
            "`text:` yazmayı unutan çağrı yeri Türkçe ekranda ham İngilizce "
            "basar ve hiçbir şey uyarmaz. Varsayılansızlık DERLEME nöbetidir.")

    kullanilan_anahtarlar = set()
    for dosya in swiftler:
        try:
            gk = _preview_disi(_yorum_soy(dosya.read_text(encoding="utf-8")))
        except (UnicodeDecodeError, OSError):
            continue
        bagil_d = dosya.relative_to(KOK).as_posix()
        if bagil_d != CANLI_MODALLAR["AcceptOrRejectSheet"]:
            kullanim = len(HER_KULLANIM.findall(gk))
            metinli = len(TEXT_ARG.findall(gk))
            if kullanim > metinli:
                ihlal.append(
                    f"`{bagil_d}` onay sheet'ini {kullanim} kez kullanıyor ama "
                    f"yalnız {metinli}'inde `text:` veriyor — kalanı PARANTEZSİZ "
                    "trailing-closure çağrısıdır ve onay cümlesini hiç "
                    "söylemez. Para anında oyuncu ne onayladığını bilmez.")
        for m in TEXT_ARG.finditer(gk):
            arg = m.group(1).strip()
            bagil = dosya.relative_to(KOK).as_posix()
            ma = ANAHTAR_CAGRI.search(arg)
            if ma:
                kullanilan_anahtarlar.add(ma.group(1))
            elif arg.startswith('"'):
                ihlal.append(
                    f"`{bagil}` onay metnini HAM DİZEYLE veriyor ({arg[:48]}…) — "
                    "kardeş çağrı yerleri anahtar kullanıyor; tek yerde kapatılan "
                    "kusur ikizinde yaşıyor.")
            elif "(" in arg and "AppLocale" not in arg:
                # Yardımcı fonksiyon (ör. `onayMetni(order)`) — gövdesi bu
                # dosyada aranır; anahtarları toplanır.
                ad = arg.split("(")[0].strip()
                mg = re.search(r"func\s+" + re.escape(ad) + r"\s*\(", gk)
                if mg:
                    kuyruk = gk[mg.end():mg.end() + 800]
                    bulunan = set(ANAHTAR_CAGRI.findall(kuyruk))
                    if not bulunan:
                        ihlal.append(
                            f"`{bagil}` onay metnini `{ad}(…)` ile veriyor ama o "
                            "fonksiyon hiçbir çeviri anahtarı kullanmıyor.")
                    kullanilan_anahtarlar |= bulunan

    if not kullanilan_anahtarlar:
        print("🔴 VAKUM: hiçbir onay-metni anahtarı toplanamadı.")
        print("   `AcceptOrRejectSheet(text:…)` çağrı deseni değişmiş olabilir;")
        print("   kısmi kapsamla 'ihlal yok' demek KÖRLÜKTÜR.")
        return 2

    # ═══ Y4 · PARA SONUCU İKİ DİLDE BEYAN EDİLİR ═════════════════════════
    for anahtar in sorted(kullanilan_anahtarlar):
        en, tr = tablolar["en"].get(anahtar), tablolar["tr"].get(anahtar)
        if not en:
            ihlal.append(f"`{anahtar}` EN tablosunda YOK ya da boş.")
        if not tr:
            ihlal.append(f"`{anahtar}` TR tablosunda YOK ya da boş.")
        if en and tr and en == tr:
            ihlal.append(
                f"`{anahtar}` TR değeri EN ile BİREBİR AYNI — kopya çeviri "
                "değildir; oyuncu para onayını yabancı dilde okur.")

    # ═══ Y5 · TESLİM EDİLEMEZ YÜZEY İSTEMCİYE DÖNMEZ ═════════════════════
    for sembol, (bagil, gerekce) in OLU_MODALLAR.items():
        if not gerekce.strip():
            ihlal.append(f"`{sembol}` gerekçesiz muafiyet taşıyor — kayıt bir DELİKTİR.")
        gov = kodlar[sembol]
        if "EmptyView()" not in gov:
            ihlal.append(
                f"`{sembol}` artık boş DEĞİL — mühürlü ölü yüzey yeniden çiziyor. "
                "Sökülme gerekçesi (Apple anti-fraud) hâlâ geçerliyse bu bir geri sızmadır.")
        dis = 0
        for dosya in swiftler:
            if dosya.relative_to(KOK).as_posix() == bagil:
                continue
            try:
                gk = _yorum_soy(dosya.read_text(encoding="utf-8"))
            except (UnicodeDecodeError, OSError):
                continue
            dis += len(re.findall(r"\b" + sembol + r"\s*\(", gk))
        if dis:
            ihlal.append(
                f"`{sembol}` mühürlü ÖLÜ yüzey ama {dis} yerden SUNULUYOR — "
                "oyuncuya boş bir sayfa açılır (teslim edilemez yüzey istemciye döndü).")

    if ihlal:
        print(f"🔴 TAKAS ONAY YÜZEYİ NÖBETİ KIRILDI — {len(ihlal)} ihlal:")
        for satir in ihlal:
            print(f"   ✕ {satir}")
        print("   Bu üç modal para el değiştiren yüzeylerdir: ödenecek rakam TAM")
        print("   ve ÖNDEN görünür, onay cümlesi para sonucunu SÖYLER, sökülmüş")
        print("   yüzey oyuncuya geri dönmez.")
        return 1

    print(f"✅ Takas onay yüzeyi sahipli: {len(swiftler)} .swift · "
          f"{len(CANLI_MODALLAR)} canlı modal (fiyat TAM + kese proaktif) · "
          f"{len(kullanilan_anahtarlar)} onay anahtarı EN+TR eşli · "
          f"{len(OLU_MODALLAR)} mühürlü ölü yüzey sunum 0")
    return 0


sys.exit(main())
