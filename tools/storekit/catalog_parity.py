#!/usr/bin/env python3
"""
KATALOG PARİTESİ — `.storekit` ↔ sunucu kanonik fiyat listesi (2026-08-21)

═══ NEDEN VAR ═══════════════════════════════════════════════════════════════
İki taraf hiç karşılaştırılmıyordu ve bu deponun en pahalı hata sınıfı tam
budur. Ölçüm (2026-08-21):

  · `com.cryptohighway.pack.hpremium.s2` sunucu kataloğunda AKTİF ($4.99) ama
    HER İKİ `.storekit` dosyasında da YOKTU → Sezon 2 premium pass'i
    simülatörde HİÇ test edilemiyordu. Sezon devri gecesi satılacak ürün,
    geliştirme ortamında var olmayan bir üründü.

Daha önce aynı sınıftan iki olay yaşandı ve ikisi de kayıtlı:
  · `.storekit`te premium 4.99 / pro 14.99 yazıyordu, katalog 1.99 / 8.99 —
    her QA oturumu YANLIŞ fiyat okuyordu (N-03).
  · `gold_tier2` ASC'de "5,000 Gold" derken sunucu 7.500 teslim ediyordu.

═══ NE YAPAR ════════════════════════════════════════════════════════════════
İKİ YÖNLÜ karşılaştırır:
  (a) katalogda olup `.storekit`te olmayan → simülatörde TEST EDİLEMEZ
  (b) `.storekit`te olup katalogda olmayan → test edilir ama SATILAMAZ
  (c) ikisinde de var ama FİYAT farklı → QA yanlış rakam okur

`KNOWN_UNTESTABLE`: bilinçli ayrışmalar, GEREKÇESİYLE. Boş bir istisna
kabul edilmez — gerekçesiz muafiyet, kuralın sessizce delinmesidir.

⚠ YAPILAMAYAN KARŞILAŞTIRMA "TEMİZ" DEĞİLDİR: sunucu deposu bulunamazsa bu
script exit 1 verir. "Bakamadım" ile "temiz" aynı şey değildir — bu deponun
kayıtlı vakum kuralı.

═══ İKİNCİ SINIF: TÜKETİM PARİTESİ (2026-08-22) ════════════════════════════
Yukarıdaki üç soru "iki KATALOG aynı şeyi mi söylüyor" diye sorar. Dördüncü
soru aynı tezin bir adım ötesidir: **yapılandırma bir şey söylüyorsa, KOD
onu duyuyor mu?**

ÖLÇÜM (2026-08-22): `.storekit`in dördünde de 7 günlük FREE_TRIAL tanımlıydı
ve ASC'de 175 ülkede CANLIYDI — ama 574 Swift dosyasında `introductoryOffer`
sözcüğünün **sıfır kod isabeti** vardı. Yapılandırma doğruydu, katalog
doğruydu, iki nöbet de yeşildi; oyuncu HAK ETTİĞİ denemeyi yine de GÖRMÜYORDU.
Doğru yapılandırılmış ama hiç okunmayan bir alan, hiç yapılandırılmamış
alanla AYNI EKRANI üretir — ve tek isabet `UpgradeBadge.swift`teki bir
YORUMDU: kuralı ANLATAN satır, kuralı UYGULAYAN satır sanılabilirdi.

═══ NİYE BURADA, free_trial_parity'DE DEĞİL ════════════════════════════════
İkisi FARKLI soru sorar, ikiz değildir:
  · `free_trial_parity.py` → teklif İYİ BİÇİMLİ mi (tür/süre/periyot/kimlik).
    Tek artefaktın kendi içinde tutarlılığı.
  · burası → İKİ AYRI ARTEFAKT anlaşıyor mu (`.storekit` ↔ Swift kaynağı).
    Bu dosyanın tezi zaten budur; teklifin TÜRÜ burada hâlâ ÖLÇÜLMEZ.
Teklif `.storekit`ten kaldırılırsa buradaki kural boşa düşer (okunacak teklif
yoktur) — ama o durumu free_trial_parity KIRMIZI yakalar. İki kapı birlikte
kapatır; hiçbiri diğerinin sorusunu tekrarlamaz.

⚠ YORUMLAR SÖKÜLEREK taranır ve sökücü `iap_contract_guard`dan İTHAL edilir
(ikinci bir kopya yazmak, iki sökücünün sessizce ayrışması demekti). İthal
edilen sökücü burada YENİDEN sınanır: ödünç alınan araç da körelebilir.

Çıkış kodu: ayrışma ya da ölçülemezlik varsa 1, temizse 0.
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_adaylar  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

IOS_KOK = Path(__file__).resolve().parents[2]
STOREKIT = [
    IOS_KOK / "CryptoHighway" / "CryptoHighway.storekit",
    IOS_KOK / "CryptoHighway" / "CryptoHighwaySynced.storekit",
]

# Sunucu deposunun bilinen konumları (geliştirme makinesi düzeni).
SUNUCU_ADAYLARI = [
    *ortak_adaylar("kardes", "kok"),
]
KATALOG_REL = Path("src/features/store-product/catalog-prices.config.ts")

# Bilinçli ayrışmalar — HER BİRİ GEREKÇELİ. Gerekçesiz giriş kabul edilmez.
KNOWN_UNTESTABLE: dict[str, str] = {
    # (bugün boş — s2 eklendikten sonra ayrışma kalmadı)
}


def storekit_urunleri(yol: Path) -> dict[str, str]:
    """productID → displayPrice (ürünler + abonelikler + yenilenmeyen abonelikler)."""
    d = json.loads(yol.read_text(encoding="utf-8"))
    sonuc: dict[str, str] = {}
    for p in d.get("products", []):
        sonuc[p["productID"]] = str(p.get("displayPrice", ""))
    for g in d.get("subscriptionGroups", []):
        for s in g.get("subscriptions", []):
            sonuc[s["productID"]] = str(s.get("displayPrice", ""))
    # ⚠ KÖR NOKTA KAPATILDI (2026-08-22): `nonRenewingSubscriptions` hiç
    # okunmuyordu. Bugün liste BOŞ, yani davranış DEĞİŞMİYOR — ama oraya bir
    # ürün eklendiği gün bu nöbet onu GÖRMEZDİ: katalogda satılan bir ürün
    # `.storekit`te "yok" sayılır, ya da `.storekit`teki ürün sessizce
    # karşılaştırma dışında kalırdı. İki yön de bu dosyanın tam olarak
    # engellemek için var olduğu hata sınıfı.
    for n in d.get("nonRenewingSubscriptions", []):
        pid = n.get("productID")
        if pid:
            sonuc[pid] = str(n.get("displayPrice", ""))
    return sonuc


# `'id': fiyat` deseni. TEK KAYNAK: hem gerçek ayrıştırma hem kör-testi bunu
# kullanır. Daha önce kör-testinin AYRI bir kopyası vardı ve bu yüzden hiçbir
# ayrıştırıcı değişikliğini yakalayamıyordu (aşağıya bak).
FIYAT_DESENI = r"'(com\.cryptohighway\.[\w.]+)'\s*:\s*([\d.]+)"


def katalog_fiyatlari_metinden(ham: str) -> dict[str, str]:
    """`CATALOG_USD_PRICES` benzeri bloktan `'id': fiyat` çiftlerini çıkarır.

    Metin alır (dosya değil) ki kör-testi GERÇEK ayrıştırıcıyı koşabilsin —
    ölçer, ölçtüğü kodun ta kendisini çalıştırmalı.
    """
    # Yorumları sök — kuralı ANLATAN satır katalog girdisi değildir.
    kod = re.sub(r"/\*[\s\S]*?\*/", "", ham)
    kod = "\n".join(
        (l if l.find("//") < 0 else l[: l.find("//")]) for l in kod.split("\n")
    )
    return {m.group(1): m.group(2) for m in re.finditer(FIYAT_DESENI, kod)}


def katalog_fiyatlari(dosya: Path) -> dict[str, str]:
    """Dosya sarmalayıcısı — ayrıştırma mantığı `katalog_fiyatlari_metinden`de."""
    return katalog_fiyatlari_metinden(dosya.read_text(encoding="utf-8"))


def dedektor_kor_mu() -> str | None:
    """
    🔴 VAKUM KORUMASI — ÖLÇERİN KENDİSİNİ ÖLÇER.

    KUSUR NEYDİ: burada duran eski kontrol bir PLASEBOYDU. Şöyle yazıyordu:

        if not re.search(r"'(com\\.cryptohighway\\.[\\w.]+)'...", "'com...x': 1.99")

    yani deseni AYRI BİR KOPYASINDAN alıp KENDİ yazdığı sabit metne
    uyguluyordu; `katalog_fiyatlari`yi hiç çağırmıyordu. Yanındaki
    `ornek = katalog_fiyatlari.__doc__` satırı da atanıp hiç kullanılmıyordu.

    NASIL GÖRÜNÜYORDU: hiçbir şekilde. ÖLÇÜLDÜ (2026-08-22) —
    `katalog_fiyatlari` içindeki yorum-sökme adımı kaldırıldı; kontrol
    "DEDEKTÖR KÖR" satırını SIFIR kez bastı. Bir kapı kendi kurulumunu
    ölçüyordu ve her koşumda yeşil kalmaya mahkûmdu.

    NEDEN BU ÇÖZÜM: kör-testi artık gerçek ayrıştırıcıyı, gerçek bir katalog
    parçasına karşı koşuyor ve SONUCU BİREBİR karşılaştırıyor. Yalnız "bir şey
    buldu mu" diye sormak yetmez ([[feedback-var-olmak-anlamli-degil]]):
    canlı girdi doğru FİYATLA bulunmalı, emekli (`//`) ve blok (`/* */`)
    girdileri ise bulunMAmalı. Ayrıştırıcının her iki yönü de bozulabilir.
    """
    FIKSTUR = """
export const CATALOG_USD_PRICES = {
  'com.cryptohighway.gold_tier_1': 0.99,
  'com.cryptohighway.pack.hpremium.s2': 4.99,   // sezon 2 premium
  // 'com.cryptohighway.emekli.urun': 9.99,
  'com.cryptohighway.sub.ultimate': 44.99,
  'com.baskafirma.urun': 1.11,
};
/* eski blok — artık satılmıyor:
  'com.cryptohighway.blok.icinde': 1.23,
*/
"""
    BEKLENEN = {
        "com.cryptohighway.gold_tier_1": "0.99",
        "com.cryptohighway.pack.hpremium.s2": "4.99",
        "com.cryptohighway.sub.ultimate": "44.99",
    }
    try:
        bulunan = katalog_fiyatlari_metinden(FIKSTUR)
    except Exception as e:  # ayrıştırıcı patlıyorsa yeşil rapor yalandır
        return f"ayrıştırıcı fikstürde patladı — {e!r}"
    if bulunan != BEKLENEN:
        eksik = {k: v for k, v in BEKLENEN.items() if bulunan.get(k) != v}
        fazla = {k: v for k, v in bulunan.items() if k not in BEKLENEN}
        return (
            f"fikstür ayrıştırması BEKLENENDEN farklı · eksik/yanlış={eksik} · "
            f"fazla={fazla} (emekli `//` ve `/* */` girdileri sızmış olabilir)"
        )
    return None


def esit_fiyat(a: str, b: str) -> bool:
    try:
        return abs(float(a) - float(b)) < 0.005
    except ValueError:
        return False


# ═══════════════════════════════════════════════════════════════════════════
# TÜKETİM PARİTESİ — `.storekit` teklif TANIMLIYOR ↔ Swift onu OKUYOR MU?
# ═══════════════════════════════════════════════════════════════════════════

SWIFT_KOK = IOS_KOK / "CryptoHighway"

# Teklifi OKUMAK için gereken sembol.
OKUMA_SEMBOLU = "introductoryOffer"
# Teklifi okuyanın ZORUNLU ikinci yarısı: bu hesap ona hak kazanıyor mu.
# Uygunluk sorulmadan gösterilen deneme, hakkı bitmiş oyuncuya KIRIK VAATtir
# (2026-07-18'de UpgradeBadge'den tam bu yüzden sökülen cümle).
UYGUNLUK_SEMBOLU = "isEligibleForIntroOffer"

try:
    # İKİZ YARATMA: yorum sökücünün kanıtlanmış tek kopyası orada.
    sys.path.insert(0, str(Path(__file__).resolve().parent))
    from iap_contract_guard import kodu_ayikla  # noqa: E402
except Exception as _ithal_hata:  # pragma: no cover
    kodu_ayikla = None
    _ITHAL_HATA = repr(_ithal_hata)
else:
    _ITHAL_HATA = ""


def swift_dosyalari() -> list[Path]:
    """`CryptoHighway/` altındaki gerçek kaynak. `build/` ağacında ~20.900
    TÜRETİLMİŞ kopya var; oradan gelen isabet 'kod bunu okuyor' demek DEĞİLDİR."""
    return [p for p in SWIFT_KOK.rglob("*.swift") if "/build/" not in str(p)]


def sembol_isabetleri(sembol: str, dosyalar: list[Path]) -> list[str]:
    """`sembol`ün YORUM DIŞI geçtiği yerler → "dosya:satır" listesi.

    Önce ucuz ham arama yapılır; yalnız isabet veren dosyada yorum sökülür
    (574 dosya × 5 MB, koşucunun 30sn bütçesi ortak)."""
    bulunan: list[str] = []
    for p in dosyalar:
        try:
            ham = p.read_text(encoding="utf-8", errors="replace")
        except OSError:
            continue
        if sembol not in ham:
            continue
        for i, satir in enumerate(kodu_ayikla(ham).split("\n"), 1):
            if sembol in satir:
                bulunan.append(f"{p.relative_to(IOS_KOK)}:{i}")
    return bulunan


def tuketim_dedektor_kor_mu() -> str | None:
    """
    🔴 VAKUM KORUMASI — SENTETİK girdiyle, GÜNÜN DURUMUYLA DEĞİL.

    Bir kapı "bugün 0 isabet var" diye çapalanırsa, düzeltme indiği gün
    KIRILIR ve düzeltmeyi cezalandırır. Bu yüzden ölçer, diskteki gerçeğe
    değil elde yazılmış iki fikstüre karşı sınanır.

    ÖLÇÜLEN GERÇEK TUZAK: `UpgradeBadge.swift` şu satırı taşıyor —
        // StoreKit isEligibleForIntroOffer kontrolüyle geri gelebilir.
    Ham `grep` bunu İSABET sayar ve nöbet "kod uygunluğu okuyor" diye
    yeşil kalır. BİR YORUM KODU TAKLİT EDEBİLİR; sökücü olmadan bu nöbetin
    tamamı anlamsızdır.
    """
    if kodu_ayikla is None:
        return f"yorum sökücü İTHAL EDİLEMEDİ ({_ITHAL_HATA}) — sessizce zayıf bir kopyaya düşmek yerine durulur."

    # İthal edilen araç da körelebilir: iki yönü de burada yeniden sınanır.
    if kodu_ayikla("// await bir.sey()").strip():
        return "ithal sökücü YORUMU KESMİYOR — her yorum kod sayılır, nöbet sahte-yeşil verir."
    if not kodu_ayikla('let s = "// bu bir dize, yorum değil"').strip():
        return "ithal sökücü DİZE içindeki `//`yi kesiyor — gerçek kod satırları kaybolur."

    # Asıl iddia: sembol YORUMDAysa görülmemeli, KODDAysa görülmeli.
    yorumda = "// StoreKit introductoryOffer kontrolüyle geri gelebilir.\nlet x = 1\n"
    kodda = "let t = product.subscription?.introductoryOffer\n"
    if OKUMA_SEMBOLU in kodu_ayikla(yorumda):
        return (
            f"`{OKUMA_SEMBOLU}` YALNIZ YORUMDA geçtiği hâlde isabet sayıldı — "
            "kuralı anlatan satır, kuralı uygulayan satır sanılıyor."
        )
    if OKUMA_SEMBOLU not in kodu_ayikla(kodda):
        return f"`{OKUMA_SEMBOLU}` GERÇEK KOD satırında bulunamadı — sökücü kodu yiyor."
    return None


def tuketim_sorunlari() -> tuple[list[str], list[str], bool]:
    """(sorunlar, bilgi_satirlari, onaylanabilir).

    ÜÇ hâl vardır, iki değil — ve üçüncüsü tam da bu deponun kayıtlı vakum
    sınıfıdır: `onaylanabilir=False` "sorun yok" DEMEK DEĞİL, "ölçülecek bir
    şey yoktu" demektir. Çağıran o hâlde ✅ BASMAZ; ölçülmemiş bir şeyi
    onaylayan yeşil satır, aracın başarısızlığını başarısıyla aynı şekle
    sokar. (Bu ayrım M-C mutasyonunda bir kez yanlış basıldığı için var.)
    """
    sorunlar: list[str] = []
    bilgi: list[str] = []

    # ── KAYNAK A: yapılandırma ne söylüyor?
    teklifli: set[str] = set()
    for yol in STOREKIT:
        if not yol.exists():
            return ([f"ÖLÇÜLEMEDİ: {yol.name} yok — 'bakamadım' ile 'temiz' aynı şey değildir."], bilgi, False)
        try:
            veri = json.loads(yol.read_text(encoding="utf-8"))
        except json.JSONDecodeError as e:
            return ([f"ÖLÇÜLEMEDİ: {yol.name} ayrıştırılamadı — {e}"], bilgi, False)
        for g in veri.get("subscriptionGroups", []):
            for s in g.get("subscriptions", []):
                if isinstance(s.get("introductoryOffer"), dict) and s.get("productID"):
                    teklifli.add(s["productID"])

    # ── KAYNAK B: kod ne okuyor?
    dosyalar = swift_dosyalari()
    if len(dosyalar) < 100:
        # Yol bozulmuşsa "0 isabet" ile "hiç bakmadım" AYNI ŞEKLE sahiptir.
        return ([f"VAKUM: {SWIFT_KOK} altında yalnız {len(dosyalar)} .swift okundu — yol bozuk."], bilgi, False)

    okuma = sembol_isabetleri(OKUMA_SEMBOLU, dosyalar)
    uygunluk = sembol_isabetleri(UYGUNLUK_SEMBOLU, dosyalar)
    bilgi.append(f"swift kaynağı  : {len(dosyalar)} dosya (build/ hariç)")
    bilgi.append(f"`.storekit` teklifli abonelik : {len(teklifli)}")
    bilgi.append(f"kod isabeti (yorum dışı) : {OKUMA_SEMBOLU}={len(okuma)} · {UYGUNLUK_SEMBOLU}={len(uygunluk)}")

    if not teklifli:
        # Kural boşa düştü: okunacak teklif YOK. Bu dosya bunu ihlal saymaz —
        # ama o hâli free_trial_parity KIRMIZI yakalar (orada teklif ZORUNLU).
        # ⚠ `bilgi` DEĞİL `sorunlar` da değil, ÜÇÜNCÜ hâl: çağıran bunu
        # görünce "okunuyor" ✅'ini BASMAZ. Ölçülmemiş bir şeyi onaylayan
        # yeşil satır, kırmızıdan daha zararlıdır (M-C'de bir kez basıldı).
        bilgi.append("ⓘ `.storekit`te teklif tanımlı DEĞİL → tüketim kuralı boşa düştü, ONAY YOK.")
        bilgi.append("   Bu hâli free_trial_parity KIRMIZI yakalar (orada teklif ZORUNLU) — ölçüldü.")
        return (sorunlar, bilgi, False)

    if not okuma:
        sorunlar.append(
            f"TEKLİF OKUNMUYOR: `.storekit` {len(teklifli)} abonelikte giriş teklifi "
            f"tanımlıyor ama Swift kaynağında `{OKUMA_SEMBOLU}` YORUM DIŞI 0 isabet. "
            "ASC'de 175 ülkede canlı olan deneme oyuncuya HİÇ gösterilmiyor: doğru "
            "yapılandırılmış ama hiç okunmayan alan, hiç yapılandırılmamış alanla "
            "aynı ekranı üretir."
        )
    elif not uygunluk:
        sorunlar.append(
            f"UYGUNLUK SORULMUYOR: `{OKUMA_SEMBOLU}` okunuyor ({len(okuma)} isabet) ama "
            f"`{UYGUNLUK_SEMBOLU}` YORUM DIŞI 0 isabet. Denemesini daha önce kullanmış "
            "hesap onu bir daha ALAMAZ — uygunluk sorulmadan gösterilen 'ücretsiz "
            "deneme' KIRIK VAATtir (2026-07-18'de UpgradeBadge'den tam bu yüzden söküldü)."
        )
    return (sorunlar, bilgi, True)


def main() -> int:
    # ── Önce ölçer sınanır, sonra ölçülen. Kör bir dedektörün yeşili YALANDIR.
    kor = dedektor_kor_mu()
    if kor:
        print(f"🔴 DEDEKTÖR KÖR: {kor}")
        print("   Ayrıştırıcı bozukken 'parite tam' demek anlamsızdır — bu yüzden exit 1.")
        return 1

    # İkinci sınıfın ölçeri de KENDİ körlük testinden geçer; yorum sökücü
    # bozukken "kod teklifi okuyor" demek, YORUM okumakla aynı şeydir.
    kor2 = tuketim_dedektor_kor_mu()
    if kor2:
        print(f"🔴 TÜKETİM DEDEKTÖRÜ KÖR: {kor2}")
        return 1

    # ── Sunucu kataloğu bulunabildi mi?
    katalog_dosya = None
    for aday in SUNUCU_ADAYLARI:
        y = aday / KATALOG_REL
        if y.exists():
            katalog_dosya = y
            break
    if katalog_dosya is None:
        print("🔴 ÖLÇÜLEMEDİ: sunucu kataloğu bulunamadı.")
        print("   Aranan yerler:")
        for a in SUNUCU_ADAYLARI:
            print(f"     {a / KATALOG_REL}")
        print('   "Bakamadım" ile "temiz" aynı şey DEĞİLDİR — bu yüzden exit 1.')
        return 1

    katalog = katalog_fiyatlari(katalog_dosya)
    print(f"sunucu kataloğu : {katalog_dosya.name} · {len(katalog)} ürün")

    # 🔴 VAKUM KORUMASI: katalog boş okunduysa aşağıdaki her karşılaştırma
    # "storekit fazla" der ve rapor gürültüye döner.
    if len(katalog) < 5:
        print(f"🔴 VAKUM: katalogdan yalnız {len(katalog)} ürün okundu — ayrıştırıcı bozuk.")
        return 1

    toplam_sorun = 0
    for sk_yol in STOREKIT:
        if not sk_yol.exists():
            print(f"🔴 ÖLÇÜLEMEDİ: {sk_yol.name} yok.")
            return 1
        sk = storekit_urunleri(sk_yol)
        print(f"\n── {sk_yol.name} · {len(sk)} ürün ──")

        eksik = [k for k in katalog if k not in sk and k not in KNOWN_UNTESTABLE]
        fazla = [k for k in sk if k not in katalog and k not in KNOWN_UNTESTABLE]
        fiyat_farki = [
            (k, katalog[k], sk[k]) for k in katalog if k in sk and not esit_fiyat(katalog[k], sk[k])
        ]

        for k in eksik:
            print(f"   🔴 KATALOGDA VAR, .storekit'TE YOK: {k} (${katalog[k]})")
            print("      → simülatörde TEST EDİLEMEZ")
        for k in fazla:
            print(f"   🔴 .storekit'TE VAR, KATALOGDA YOK: {k}")
            print("      → test edilir ama SATILAMAZ")
        for k, kf, sf in fiyat_farki:
            print(f"   🔴 FİYAT AYRIŞMASI: {k} katalog=${kf} storekit=${sf}")
            print("      → QA yanlış rakam okur (N-03 sınıfı)")

        n = len(eksik) + len(fazla) + len(fiyat_farki)
        toplam_sorun += n
        if n == 0:
            print("   ✅ parite tam")

    # Gerekçesiz muafiyet kuralın sessizce delinmesidir.
    gerekcesiz = [k for k, v in KNOWN_UNTESTABLE.items() if not v.strip()]
    if gerekcesiz:
        print(f"\n🔴 GEREKÇESİZ MUAFİYET: {', '.join(gerekcesiz)}")
        toplam_sorun += len(gerekcesiz)

    # ── İKİNCİ SINIF: yapılandırma teklif tanımlıyorsa KOD onu okumalı.
    t_sorun, t_bilgi, t_onay = tuketim_sorunlari()
    print("\n── TÜKETİM PARİTESİ (`.storekit` ↔ Swift kaynağı) ──")
    for b in t_bilgi:
        print(f"   {b}")
    for s in t_sorun:
        print(f"   🔴 {s}")
    toplam_sorun += len(t_sorun)
    # ✅ YALNIZ gerçekten ölçüldüyse basılır — `t_onay` False iken sessiz kalmak,
    # "ölçmedim ama onaylıyorum" demekten iyidir.
    if not t_sorun and t_onay:
        print("   ✅ tanımlanan teklif KOD TARAFINDAN okunuyor (uygunluk dahil)")

    print()
    if toplam_sorun == 0:
        print("✅ KATALOG PARİTESİ TAM — iki taraf da aynı ürünleri aynı fiyatla tanıyor.")
        # ⚠ KAPSAM AÇIKÇA YAZILIR: bu satır KİMLİK + FİYAT + TÜKETİM içindir,
        # teklifin TÜRÜNÜ kapsamaz. Tam da bu yeşil satır "her şey yolunda" diye
        # okunduğu için 4/4 abonelikte `introductoryOffer` NULL'ken kimse fark
        # etmedi. Kapsamı bastırmak, yeşili yanlış okumayı zorlaştırır.
        print("   kapsam: ürün kimliği + fiyat + teklifin KOD TARAFINDAN okunması.")
        print("   Giriş teklifinin TÜRÜ (free/süre/periyot) AYRI nöbette ölçülür")
        print("   → tools/storekit/free_trial_parity.py")
        return 0
    print(f"🔴 TOPLAM AYRIŞMA: {toplam_sorun}")
    return 1


if __name__ == "__main__":
    sys.exit(main())
