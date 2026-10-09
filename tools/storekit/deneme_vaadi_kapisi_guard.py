#!/usr/bin/env python3
"""
DENEME VAADİ KAPISI — "7 gün ücretsiz" cümlesi TEK kapıdan geçer.
(2026-09-08, PK-dil-08)

═══ KALEM NE DİYORDU, ÖLÇÜM NE DEDİ ═══════════════════════════════════════════
Kalem: *"7 günlük ücretsiz deneme copy'si iki katalogda da diskte duruyor ama
StoreKit tarafında intro-offer kodu SIFIR — teslim yolu olmayan çeviri."*

ÖNCÜLÜ BAYAT: teslim yolu 2026-09-04'te (F11.14) kuruldu ve canlı —
`IAPManager.IntroOffer` + `introOffers` sözlüğü + `PurchaseScreen.denemeSatiri`.
`free_trial_parity` de 4/4 abonelikte FREE_TRIAL (free · P1W · ×1) diyor.

🔴 AMA ASIL BOŞLUK BAŞKA YERDEYDİ VE AÇIKTI: **`canPromiseTrial` — 0 nöbet.**
Ölçüldü: `grep -rl canPromiseTrial tools/` → BOŞ. On nöbet `IAPManager`ı
okuyor, hiçbiri bu kapıyı okumuyordu. Oysa o kapı ücretsiz deneme vaadinin
TEK karar noktası:

    var canPromiseTrial: Bool { isEligible && isFreeTrial }

İki terimden biri düşerse ne olur, ölçülebilir:
  · `isEligible` düşerse → GERİ DÖNEN abone (hak kazanmayan hesap) ekranda
    "7 gün ücretsiz" okur ve **anında ücretlendirilir**. Apple 3.1.1/3.1.2 ve
    kırık vaat; oyuncu parasını beklemediği anda verir — sessiz kayıp.
  · `isFreeTrial` düşerse → PARALI giriş dönemi (`.payAsYouGo` / `.payUpFront`)
    "ücretsiz" diye satılır. `introductoryOffer`ın VAR OLMASI onun ücretsiz
    olduğu anlamına GELMEZ; `IAPManager` bu ayrımı zaten yazıyor, ama hiçbir
    kapı onu koruyordu.

Yani teslim yolu vardı, **vaadin kapısı korumasızdı**. Bu nöbet o kapıdır.

═══ NEDEN "YÜZEY SAYISI" DEĞİL "KAPIDAN GEÇİŞ" ════════════════════════════════
`IAPManager`ın kendi yorumu doğru soruyu koyuyor: *"Üç yüzey (paywall · upgrade
rozeti · offers rail) bu soruyu ayrı ayrı kurarsa biri eksik kurar ve kırık
vaat oradan sızar."* Bu yüzden nöbet yüzey SAYMAZ: `IAPManager` dışındaki
hiçbir dosyanın `isFreeTrial`/`isEligible`i TEK BAŞINA okumadığını ölçer.
Tek başına okumak, kapıyı kendi elinde yeniden kurmaktır.

═══ VAKUM KORUMASI ════════════════════════════════════════════════════════════
Sembol taşınırsa hiçbir şey bulunmaz ve "ihlal yok" denirdi. Üç çapa (kapı ·
cümle kurucu · copy anahtarı) ÖNCE aranır; biri yoksa çıkış 2. Tablolar da
sayılır (<500 anahtar = okuma kırık).

Kullanım:  python3 tools/storekit/deneme_vaadi_kapisi_guard.py
Çıkış   :  0 yeşil · 1 ihlal · 2 vakum
"""

import re
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from cogul_metin import cogul_metinleri  # noqa: E402 — stringsdict girişleri de tablodadır (Blok 156)

KOK = Path(__file__).resolve().parents[2]
AGAC = KOK / "CryptoHighway"

IAP = "CryptoHighway/Service/IAPManager.swift"
EKRAN = "CryptoHighway/View/Main/Purchase/PurchaseScreen.swift"
KAPI = "canPromiseTrial"
CUMLE_KURUCU = "denemeSatiri"
COPY = "subs.trial.line"

TABLOLAR = {
    "en": "CryptoHighway/Localization/en.lproj/Localizable.strings",
    "tr": "CryptoHighway/Localization/tr.lproj/Localizable.strings",
}

# Apple 3.1.2 üçlüsü — copy'nin İKİ dilde de taşıması gereken bilgi.
# Kelime değil KAVRAM aranır; her kavram için dile göre eş anlamlılar.
UCLU = {
    "süre": {"en": [r"%1\$d\s*day"], "tr": [r"%1\$d\s*gün"]},
    "sonraki fiyat": {"en": [r"then\s*%2\$@"], "tr": [r"sonra\s*%2\$@"]},
    "otomatik yenileme": {"en": [r"auto-?renew"], "tr": [r"otomatik\s*yenilen"]},
}

STRINGS_SATIR = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=\s*"((?:[^"\\]|\\.)*)"\s*;\s*$')


def _yorum_soy(kaynak: str) -> str:
    """Yorumları boşlukla doldurur; satır yapısı korunur.

    Zorunlu: bu depoda yorum bir KAYITTIR ve `UpgradeBadge.swift`in gerekçe
    yorumu `canPromiseTrial`ı ADIYLA anıyor. Soyulmazsa nöbet o yorumu bir
    KAPI GEÇİŞİ sanardı ([[feedback_yorum_kodu_taklit_eder]]).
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


def _govde(kod, desen):
    m = desen.search(kod)
    if not m:
        return None
    bas = kod.find("{", m.end() - 1)
    if bas == -1:
        return None
    d = 0
    for j in range(bas, len(kod)):
        if kod[j] == "{":
            d += 1
        elif kod[j] == "}":
            d -= 1
            if d == 0:
                return kod[bas:j + 1]
    return None


def _tablo_oku(yol: Path) -> dict:
    out = {}
    if not yol.exists():
        return out
    for satir in yol.read_text(encoding="utf-8").splitlines():
        m = STRINGS_SATIR.match(satir)
        if m:
            out.setdefault(m.group(1), m.group(2))
    for k, v in cogul_metinleri(yol).items():
        out.setdefault(k, v)
    return out


def main():
    swiftler = sorted(AGAC.rglob("*.swift"))
    if len(swiftler) < 400:
        print(f"🔴 VAKUM: ağaçta {len(swiftler)} .swift bulundu — çok az.")
        return 2

    for bagil in (IAP, EKRAN):
        if not (KOK / bagil).exists():
            print(f"🔴 VAKUM: dosya yok — {bagil}")
            print("   Yüzey taşındıysa nöbetin yolu da taşınmalı; sessiz yeşil YOK.")
            return 2

    iap_kod = _yorum_soy((KOK / IAP).read_text(encoding="utf-8"))
    ekran_kod = _yorum_soy((KOK / EKRAN).read_text(encoding="utf-8"))

    for ad, kod, capa in (("IAPManager", iap_kod, KAPI),
                          ("PurchaseScreen", ekran_kod, CUMLE_KURUCU)):
        if capa not in kod:
            print(f"🔴 VAKUM: `{capa}` {ad} içinde YOK (yorum dışı).")
            print("   Kapı yeniden adlandırılmış olabilir; ölçüm anlamsızdır.")
            return 2

    tablolar = {a: _tablo_oku(KOK / y) for a, y in TABLOLAR.items()}
    for a, t in tablolar.items():
        if len(t) < 500:
            print(f"🔴 VAKUM: {a} tablosu {len(t)} anahtar — çok az.")
            return 2

    ihlal = []

    # ═══ Y1 · TEK KAPI: uygunluk VE ücretsizlik, İKİSİ BİRDEN ════════════
    m_kapi = re.search(r"var\s+" + KAPI + r"\s*:\s*Bool\s*\{([^}]*)\}", iap_kod)
    if m_kapi is None:
        print(f"🔴 VAKUM: `{KAPI}` gövdesi ayrıştırılamadı.")
        return 2
    kapi_govde = m_kapi.group(1)
    if "isEligible" not in kapi_govde:
        ihlal.append(
            f"`{KAPI}` UYGUNLUĞU sormuyor — hak kazanmayan (geri dönen) abone "
            "'ücretsiz' okur ve ANINDA ücretlendirilir. Apple 3.1.1 ve kırık vaat.")
    if "isFreeTrial" not in kapi_govde:
        ihlal.append(
            f"`{KAPI}` ÜCRETSİZLİĞİ sormuyor — teklifin VAR OLMASI onun ücretsiz "
            "olduğu anlamına gelmez; paralı giriş dönemi 'bedava' diye satılır.")
    if "&&" not in kapi_govde:
        ihlal.append(
            f"`{KAPI}` iki koşulu VE ile bağlamıyor — biri yetiyorsa kapı kapı "
            "değildir.")

    # ═══ Y2 · ÜCRETSİZLİK ÖDEME MODUNDAN OKUNUR ══════════════════════════
    m_free = re.search(r"var\s+isFreeTrial\s*:\s*Bool\s*\{([^}]*)\}", iap_kod)
    if m_free is None:
        ihlal.append("`isFreeTrial` bildirimi YOK — ücretsizlik ölçülmüyor.")
    elif "paymentMode" not in m_free.group(1) or ".freeTrial" not in m_free.group(1):
        ihlal.append(
            "`isFreeTrial` ödeme MODUNU sormuyor (`paymentMode == .freeTrial`) — "
            "`.payAsYouGo`/`.payUpFront` giriş dönemleri de 'ücretsiz' sayılır.")

    # ═══ Y3 · YÜZEY KAPIYI KENDİ ELİNDE YENİDEN KURAMAZ ══════════════════
    # `IAPManager` dışında hiçbir dosya `isFreeTrial`/`isEligible`i TEK BAŞINA
    # okuyamaz — okuduğu an kapıyı kopyalamış olur ve kopya eksik kurulur.
    kapi_gecen, tek_basina = set(), []
    for dosya in swiftler:
        bagil = dosya.relative_to(KOK).as_posix()
        if bagil == IAP:
            continue
        try:
            gk = _yorum_soy(dosya.read_text(encoding="utf-8"))
        except (UnicodeDecodeError, OSError):
            continue
        if KAPI in gk:
            kapi_gecen.add(bagil)
        for sembol in ("isFreeTrial", "isEligible"):
            if re.search(r"\.\s*" + sembol + r"\b", gk) and KAPI not in gk:
                tek_basina.append((bagil, sembol))
    for bagil, sembol in tek_basina:
        ihlal.append(
            f"`{bagil}` `{sembol}`i TEK BAŞINA okuyor — deneme kapısını kendi "
            f"elinde yeniden kuruyor. Tek kapı `{KAPI}`dır; kopya eksik kurulur "
            "ve kırık vaat oradan sızar.")
    # ═══ Y4 · CÜMLE KURUCU KAPIDAN GEÇER ═════════════════════════════════
    kurucu = _govde(ekran_kod, re.compile(r"func\s+" + CUMLE_KURUCU + r"\s*\("))
    if kurucu is None:
        print(f"🔴 VAKUM: `{CUMLE_KURUCU}` gövdesi ayrıştırılamadı.")
        return 2
    if KAPI not in kurucu:
        ihlal.append(
            f"`{CUMLE_KURUCU}` `{KAPI}` kapısından GEÇMİYOR — deneme cümlesi "
            "uygunluk sorulmadan kuruluyor.")

    # 🔴 SIRA: bu vakum Y4'TEN SONRA gelir, bilerek. İlk yazımda ÖNCE geliyordu
    #    ve kapıyı `denemeSatiri`den söken mutasyon (MF3) "ölçemedim" (çıkış 2)
    #    üretiyordu — doğru ama BULANIK. Gerçek ihlal ölçülemezlikten ÖNCE
    #    basılır; vakum yalnız GERÇEKTEN ölçülemeyen hâli anlatır.
    if not kapi_gecen and KAPI in kurucu:
        print(f"🔴 VAKUM: `{KAPI}` hiçbir yüzeyde kullanılmıyor.")
        print("   Kapı VAR ama kimse geçmiyorsa deneme cümlesi ya hiç kurulmuyor")
        print("   ya da kapısız kuruluyor — ikisi de ölçülmemiş demektir.")
        return 2

    # ═══ Y5 · SÜRE TÜRETİLİR, YAZILMAZ ═══════════════════════════════════
    # 🔴 İLK YAZIMIM `teklif.period`in VARLIĞINA bakıyordu ve MF5'i KAÇIRDI:
    #    gün sayısını `let gun = 7` diye sabitlemek, üstteki
    #    `switch teklif.period.unit` bloğunu yerinde bıraktığı için nöbeti
    #    yeşil tutuyordu. Varlık kör bir sorudur; ölçülmesi gereken şey
    #    TÜRETMENİN GİRDİLERİDİR ([[feedback_varlik_sorgusu_kordur]]).
    sik = kurucu.replace(" ", "")
    for girdi, ne in (("teklif.period.value", "dönem UZUNLUĞU"),
                      ("teklif.periodCount", "dönem SAYISI")):
        if girdi not in sik:
            ihlal.append(
                f"`{CUMLE_KURUCU}` süreyi türetirken `{girdi}` kullanmıyor "
                f"({ne} kayboldu) — elle yazılan bir '7' Apple'ın bildirdiği "
                "dönemle ayrışabilir ve ekran yanlış sayı vaat eder.")
    m_gun = re.search(r"let\s+gun\s*=\s*([^\n]+)", kurucu)
    if m_gun and re.fullmatch(r"\d+", m_gun.group(1).strip()):
        ihlal.append(
            f"`{CUMLE_KURUCU}` gün sayısını SABİT yazıyor "
            f"(`{m_gun.group(1).strip()}`) — StoreKit dönemi değişince ekran "
            "eski sayıyı vaat etmeye devam eder.")
    if "renewalDisplayPrice" not in kurucu:
        ihlal.append(
            f"`{CUMLE_KURUCU}` deneme SONRASI fiyatı taşımıyor — Apple 3.1.2'nin "
            "'sonra ne olacak' yarısı düşer.")

    # ═══ Y6 · COPY İKİ DİLDE, ÜÇLÜSÜYLE ══════════════════════════════════
    en, tr = tablolar["en"].get(COPY), tablolar["tr"].get(COPY)
    if not en:
        ihlal.append(f"`{COPY}` EN tablosunda YOK ya da boş.")
    if not tr:
        ihlal.append(f"`{COPY}` TR tablosunda YOK ya da boş.")
    if en and tr and en == tr:
        ihlal.append(
            f"`{COPY}` TR değeri EN ile BİREBİR AYNI — oyuncu para vaadini "
            "yabancı dilde okur.")
    for kavram, diller in UCLU.items():
        for dil, deger in (("en", en), ("tr", tr)):
            if not deger:
                continue
            if not any(re.search(d, deger, re.I) for d in diller[dil]):
                ihlal.append(
                    f"`{COPY}` {dil.upper()} değeri **{kavram}** bilgisini "
                    "taşımıyor — Apple 3.1.2 üç ifşayı birlikte ister "
                    "(süre · sonraki fiyat · otomatik yenileme).")

    # ═══ YENİLEME CÜMLESİ YALNIZ ABONELİK SEKMESİNDE (2026-09-14) ══════════
    #
    # 🔴 SİMÜLATÖR TURUNDA BULUNDU. `PurchaseScreen`in hukuk dipnotu
    # `switch selectedTab`in DIŞINDA duruyor ve üç sekmede de TEK cümleyi
    # basıyordu: *"Auto-renew monthly. Cancel in Settings."*
    #
    # Ama GOLD ve PACKS sekmesindeki ürünler TÜKETİLİR (tek seferlik). Oyuncu
    # $0.99'luk Gold Pouch'u alırken "aylık otomatik yenilenir" okuyordu:
    #   · aldığı şey hakkında YANLIŞ bir cümle (iddia doğruluğu, rank 2),
    #   · ve tam PARA KAPISINDA tereddüt ("beni her ay borçlandıracak mı?").
    #
    # ⚠ YÖN TERS: Apple 3.1.2 yenileme ifşasını ABONELİK ödeme ekranında ŞART
    #   koşar; tüketilir ürün ekranında o cümle bir GEREK değil bir HATADIR.
    #   Terms/Privacy bağlantıları her sekmede kalır — ayrışan yalnız yenileme
    #   cümlesidir.
    #
    # Bu yasa bu nöbete AİT: burası "para vaadi DOĞRU olmak zorunda"
    # ailesidir; ayrı bir 301. kapı açmak aileyi böler.
    YENILEME = "purchase.legal.autorenew"
    TEK_SEFER = "purchase.legal.onetime"
    ekran_ham = (KOK / EKRAN).read_text(encoding="utf-8")
    ekran = _yorum_soy(ekran_ham)

    # ① Yenileme cümlesi KOŞULSUZ basılamaz — sekmeye bağlı olmalı.
    if YENILEME in ekran and "selectedTab == .subscriptions" not in ekran:
        ihlal.append(
            f"`{YENILEME}` sekmeden BAĞIMSIZ basılıyor — tüketilir ürün "
            "(Gold/Packs) satın alan oyuncuya 'aylık otomatik yenilenir' "
            "denir; aldığı şey hakkında yanlış cümle.")

    # ② Tüketilir dalın kendi cümlesi VAR olmalı (boş dal = sessiz ihlal).
    if TEK_SEFER not in ekran:
        ihlal.append(
            f"`{TEK_SEFER}` ekranda yok — tüketilir sekmelerin hukuk dipnotu "
            "ya boş kalır ya yenileme cümlesine düşer.")

    # ③ VAKUM: çıpalar çürüdüyse yasa SUSMAZ.
    if YENILEME not in ekran_ham:
        ihlal.append(
            f"VAKUM: `{YENILEME}` çapası `{EKRAN}`da hiç yok — yasa kör.")
    if _yorum_soy("// " + YENILEME).strip():
        ihlal.append("VAKUM: yorum ayıklama çalışmıyor (yorum kod sayılıyor).")

    # ④ İki cümle de EN+TR'de KARŞILIĞI olmalı ve yenileme SÖZÜ İÇERMEMELİ.
    YENILEME_IZI = (r"auto[- ]?renew", r"otomatik\s+yenile")
    for dil in ("en", "tr"):
        tablo = _tablo_oku(KOK / f"CryptoHighway/Localization/{dil}.lproj/Localizable.strings")
        deger = tablo.get(TEK_SEFER)
        if not deger:
            ihlal.append(f"`{TEK_SEFER}` {dil.upper()} karşılığı YOK.")
            continue
        if any(re.search(d, deger, re.I) for d in YENILEME_IZI):
            ihlal.append(
                f"`{TEK_SEFER}` {dil.upper()} değeri yenileme sözü taşıyor — "
                "tek seferlik alım yenilenmez.")

    if ihlal:
        print(f"🔴 DENEME VAADİ KAPISI KIRILDI — {len(ihlal)} ihlal:")
        for s in ihlal:
            print(f"   ✕ {s}")
        print("   'Ücretsiz deneme' bir para vaadidir: yanlış kurulursa oyuncu")
        print("   beklemediği anda ücretlendirilir. Vaat TEK kapıdan geçer ve o")
        print("   kapı UYGUNLUK ile ÜCRETSİZLİĞİ birlikte sorar.")
        return 1

    print(f"✅ Deneme vaadi tek kapıdan: `{KAPI}` = uygunluk ∧ ücretsizlik · "
          f"{len(swiftler)} .swift tarandı, kapısız okuma 0 · "
          f"cümle kurucu süreyi TÜRETİYOR · copy EN+TR 3/3 ifşa · "
          f"yenileme cümlesi YALNIZ abonelik sekmesinde")
    return 0


sys.exit(main())
