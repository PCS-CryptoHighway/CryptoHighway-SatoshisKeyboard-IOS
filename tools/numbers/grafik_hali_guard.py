#!/usr/bin/env python3
"""
GRAFİK HÂLİ NÖBETİ — "fiyat grafiği veri gelmeyince NE diyor?" (kalem [26])

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
`CryptoView` (Pro) coin ya da interval değişiminde 260pt'lik alanı ÇIPLAK GRID
olarak bırakıyordu ve fetch hatasını SESSİZCE yutuyordu. Sebep tesisat eksikliği
DEĞİLDİ: `MarketViewModel` hem `isLoading` hem `lastError` yayınlıyor —

    @Published var candles: [Candle] = []
    @Published var isLoading = false
    @Published var lastError: String?

— Pro ekranı ÜÇÜNDEN İKİSİNİ HİÇ OKUMUYORDU. Grafiğin hata dili (`ChartErrorView`,
`SIGNAL LOST` + `RE-READ THE TAPE`) depoda KURULMUŞTU ve yalnız `MarketChartSection`
üzerinden konuşuyordu; o da mühürlü/ölü `Market.swift` ekranına bağlı. Yani oyuncunun
GERÇEKTEN gördüğü grafikte dil YOKTU. Hiçbir test düşmedi, hiçbir şey kırmızı
değildi — çünkü bunu ölçen bir kapı yoktu.

═══ 🔴 NİYE AYRI NÖBET — KARDEŞLER BUNU GÖREMEZ ═════════════════════════════
Yakın üç araç önce OKUNDU ([[İKİZ YARATMA]] yasağı):

  · `tek_bos_durum_recete_guard.py` — kendi gövdesinde SINIRI YAZIYOR:
      "Hata kolunun sözleşmesi BAŞKADIR (mesaj + RE-READ) … hata kolları
       bilinçli olarak dışarıda — kapsamları AYRI BİR KALEMDİR."
    Yani hata kolu orada ÖLÇÜLMEZ, `HATA_KOSULU` ile ELENİR. Bu nöbet tam o
    bilinçli boşluğu doldurur.
  · `tek_yukleme_dili_guard.py` — EKSEN: bekleme işaretinin DİLİ tek mi
    (`ProgressView` sayısı artmasın, `ReaderLoadingView` düşmesin). Sorusu
    "hangi çark"tır. Bu nöbetin sorusu "ÇARK VAR MI"dır. Bir dosya orada
    yeşil olup burada kırmızı olabilir: hiç bekleme işareti YOKSA sayı da
    artmaz, o nöbet susar.
  · `simulated_kapsam_guard.py` — EKSEN: fiyat yüzeyinde SIMULATED işareti.
    Grafiğin işaretini ölçer, VERİSİZ hâlini değil.

Yorum sökücü ÇOĞALTILMADI: `maskele` / `dal_gövdesi` / `govde_sinirlari` kardeş
nöbetten, `onizlemeyi_dus` de yükleme-dili nöbetinden İTHAL edilir. İkinci bir
gerçek doğmaz.

═══ 🔴 HAM SAYI ÖNCE SINIFLANDIRILDI ════════════════════════════════════════
"Grafik çağrısı" ham grep'i 6 der. 6 ölçülecek sayı DEĞİLDİR:

  · `NewComponents/Crypto/TradingChart.swift`  → TANIM, çağrı değil (elenir)
  · `Components/CryptoMarket/CandleStickGraph.swift:585` → `#Preview` içinde;
    oyuncuya GÖNDERİLMEZ (elenir)
  · `View/Main/CryptoHighway/CryptoMarket.swift:140` → YORUM satırı; bir yorum
    kodu taklit eder (elenir)

Geriye ÖLÇÜLEN küme kalır: gerçekten grafik doğuran 4 dosya.

═══ ÇİVİLENEN SÖZLEŞME ══════════════════════════════════════════════════════
Fiyat grafiği doğuran her dosya İKİ SORUYA da cevap vermek zorundadır:

  BEKLEME — mumun kendi kanalını (`candles`) test eden bir `if`/`else if` dalı,
            gövdesinde bir bekleme yüzeyi taşır: `.shimmering(` ·
            `ProgressView(` · `ReaderLoadingView(`.
  HATA    — bir hata sembolü (`*err*`/`*Error*`) VE `candles` kanalını birlikte
            test eden dal, gövdesinde `ChartErrorView(` çağırır ve o çağrının
            `onRetry:` kapanışı BOŞ DEĞİLDİR (en az bir çağrı içerir).

⚠ İKİ KOŞUL DA `candles` KANALINI ANMAK ZORUNDA — ve bu bir süs değil, ÖLÇÜLMÜŞ
bir yanlış-yeşil kesicisidir. `CoinDetailView` grafiğin YANINDA `if isLoadingDesc
{ ProgressView() }` taşır; bu, coin AÇIKLAMASININ yükleyicisidir, grafiğin değil.
Kanal şartı olmasaydı o dosya "bekleme cevabı var" diye AKLANIRDI.

⚠ CEVAP DALDA ARANIR, DOSYADA DEĞİL. "Dosyada `ChartErrorView` kelimesi geçiyor"
bir iddia değildir: hiçbir koşula bağlı olmayan bir hata görünümü ya hep çizilir
ya hiç. Ölçülen şey YAPIDIR.

═══ NİYE MUTLAK DEĞİL, CIRCIR ═══════════════════════════════════════════════
Bugün ölçüldü: 4 grafik dosyasının 2'si cevap veriyor, 2'si BORÇ
(`CoinDetailView` — router'dan CANLI erişilebilir · `ProView` — çağrı yeri
yalnız kendi `#Preview`ı). Doğduğu gün kırmızı yanan bir nöbet ya devre dışı
bırakılır ya da sahibi olmadığın dosyaları kanıtsız değiştirmeye zorlar. Bu
yüzden yasa AD KÜMESİ üzerinde çivilenir:

    KAPSANAN küme tabanın SÜPER KÜMESİ olmak zorundadır.

Büyümek serbest ve sessizdir (bir borç kapandığında nöbet KIRILMAZ — düzeltmeyi
cezalandıran kapı, kapı değildir). Küçülmek KIRMIZI'dır. Sayı değil AD tutulur,
çünkü yalnız sayı takasa kördür: bir dosya cevabını kaybederken başka biri
kazanırsa toplam AYNI kalır.

Kullanım :  python3 tools/numbers/grafik_hali_guard.py [--liste]
Çıkış    :  ihlal / vakum → 1 · temiz → 0
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
KAYNAK = IOS_KOK / "CryptoHighway"
TABAN_DOSYA = Path(__file__).with_name("grafik_hali_taban.txt")

sys.path.insert(0, str(Path(__file__).parent))
try:
    from tek_bos_durum_recete_guard import (  # noqa: E402
        IF_BASI,
        dal_gövdesi,
        kapsayan_sembol,
        maskele,
    )
except Exception as hata:  # pragma: no cover
    # Vakum yasağı: sökücüyü İTHAL EDEMİYORSAK kendi zayıf kopyamızı
    # uydurmayız — ikinci bir "gerçek" doğurmak kusurun ta kendisidir.
    print(f"🔴 VAKUM: tek_bos_durum_recete_guard içe aktarılamadı ({hata}).")
    sys.exit(1)
try:
    from tek_yukleme_dili_guard import onizlemeyi_dus  # noqa: E402
except Exception as hata:  # pragma: no cover
    print(f"🔴 VAKUM: tek_yukleme_dili_guard içe aktarılamadı ({hata}).")
    sys.exit(1)

# ── ÖLÇÜLEN YÜZEY ────────────────────────────────────────────────────────────
# Fiyat grafiği DOĞURAN çağrılar. Tanım dosyalarının kendisi elenir (aşağıda).
GRAFIK = re.compile(r"\b(TradingChart|PriceLineChart)\s*\(")
# Tanımın kendisi çağrı değildir: `struct TradingChart: UIViewRepresentable`.
TANIM = re.compile(r"\b(?:struct|class)\s+(TradingChart|PriceLineChart)\b")

# Cevap yüzeyleri.
BEKLEME_YUZEYI = (".shimmering(", "ProgressView(", "ReaderLoadingView(")
HATA_YUZEYI = "ChartErrorView("

# Hata kanalı — kardeş nöbetin `HATA_KOSULU` deseniyle AYNI aile.
HATA_SEMBOLU = re.compile(r"\b\w*[eE]rr(?:or)?\w*\b")
# Mumun kendi kanalı. Kelime sınırı DEĞİL: `chartCandles` gibi bir yeniden
# adlandırma kanalı hâlâ anar; sınır koymak yarın sessiz bir kör nokta açardı.
MUM_KANALI = re.compile(r"(?i)candles")

# Depo ölçeği — `all([])` True'dur; boş listeye bakıp "ihlal yok" demek yalandır.
ASGARI_SWIFT = 300
ASGARI_GRAFIK_DOSYASI = 3


def _es_suslu(kod: str, acilis: int) -> int:
    derinlik = 0
    for i in range(acilis, len(kod)):
        if kod[i] == "{":
            derinlik += 1
        elif kod[i] == "}":
            derinlik -= 1
            if derinlik == 0:
                return i
    return len(kod) - 1


def _es_paren(kod: str, acilis: int) -> int:
    derinlik = 0
    for i in range(acilis, len(kod)):
        if kod[i] == "(":
            derinlik += 1
        elif kod[i] == ")":
            derinlik -= 1
            if derinlik == 0:
                return i
    return len(kod) - 1


def retry_dolu(govde: str) -> bool:
    """`ChartErrorView(` çağrısının `onRetry:` kapanışı GERÇEKTEN bir şey yapıyor mu?

    🔴 `onRetry: { }` bir cevap DEĞİLDİR — bu deponun kapattığı ölü CTA sınıfının
    ta kendisidir (basılı-hâl var, dokununca hiçbir şey olmaz). Kapanış gövdesinde
    en az bir ÇAĞRI aranır; `Text`/atama yeterli sayılmaz çünkü yeniden okuma bir
    EYLEMDİR.
    """
    for m in re.finditer(re.escape(HATA_YUZEYI), govde):
        son = _es_paren(govde, m.end() - 1)
        arglar = govde[m.end():son]
        k = re.search(r"\b(?:onRetry|retry)\s*:\s*\{", arglar)
        if not k:
            continue
        kapanis = arglar[k.end() - 1: _es_suslu(arglar, k.end() - 1) + 1]
        if re.search(r"[A-Za-z_]\w*\s*\(", kapanis):
            return True
    return False


def ulasilabilir(kod: str, if_konumu: int) -> bool:
    """Cevap dalı GERÇEKTEN çiziliyor mu — yoksa yalnız TANIMLI mı?

    🔴 BU KONTROL BİR MUTASYONDAN DOĞDU (2026-08-23). Kusur geri getirilirken
    yalnız TEK satır silindi — `.overlay { proChartState }`. Dallar dosyada
    AYNEN kaldı, grafik yine çıplak grid oldu, hata yine sessizce yutuldu ve bu
    nöbetin ilk sürümü YEŞİL bastı. Bir cevabın VAR OLMASI, ÇİZİLDİĞİ anlamına
    gelmez ([[feedback_var_olmak_anlamli_degil]]): `first(where:)` BULDU diye
    "veri var" sanmakla aynı hata.

    Ölçüm: dalın kapsayıcı bildirimi `body` ise doğrudan çizilir. Adlandırılmış
    bir yardımcıysa (`proChartState`, `hal`) o ad dosyada EN AZ İKİ kez geçmek
    zorundadır: bildirimi + en az bir KULLANIMI. Bir kez geçiyorsa yardımcı ölü
    koddur ve verdiği cevabı hiçbir oyuncu görmez.
    """
    sembol = kapsayan_sembol(kod, if_konumu)
    if sembol == "body":
        return True
    if sembol == "?":
        # Kapsayıcı okunamadı: cevabı ÇİZİLİYOR SAYMAK yanlış yeşil olurdu.
        # Yanlış kırmızı insanı okumaya çağırır; yanlış yeşil kusuru saklar.
        return False
    return len(re.findall(r"\b" + re.escape(sembol) + r"\b", kod)) >= 2


def cevaplar(kod: str) -> tuple[bool, bool]:
    """(bekleme_cevabı_var, hata_cevabı_var) — YAPIDAN, kelime varlığından değil."""
    bekleme = False
    hata = False
    for m in IF_BASI.finditer(kod):
        parca = dal_gövdesi(kod, m.start())
        if parca is None:
            continue
        kosul, govde, _ = parca
        if not MUM_KANALI.search(kosul):
            # Kanal şartı: grafiğin KENDİ verisine bağlanmayan bir bekleme/hata
            # dalı bu grafik hakkında hiçbir şey söylemez.
            continue
        if not ulasilabilir(kod, m.start()):
            continue
        if any(y in govde for y in BEKLEME_YUZEYI):
            bekleme = True
        if HATA_SEMBOLU.search(kosul) and HATA_YUZEYI in govde and retry_dolu(govde):
            hata = True
    return bekleme, hata


def grafik_dosyalari() -> tuple[dict[str, tuple[bool, bool]], int]:
    """{göreli yol: (bekleme, hata)} — YALNIZ grafik DOĞURAN dosyalar."""
    sonuc: dict[str, tuple[bool, bool]] = {}
    taranan = 0
    for yol in sorted(KAYNAK.rglob("*.swift")):
        p = str(yol)
        if any(x in p for x in ("/build/", "/.build/", "/DerivedData/", "/Pods/")):
            continue
        taranan += 1
        ham = yol.read_text(encoding="utf-8", errors="replace")
        if "TradingChart" not in ham and "PriceLineChart" not in ham:
            continue
        kod = onizlemeyi_dus(maskele(ham))
        if TANIM.search(kod):
            continue  # tanım dosyası: çağrı değil
        if not GRAFIK.search(kod):
            continue  # yalnız yorumda/önizlemede geçiyormuş
        sonuc[str(yol.relative_to(IOS_KOK))] = cevaplar(kod)
    return sonuc, taranan


# ── 🔴 VAKUM: DEDEKTÖR SENTETİK GİRDİYLE SINANIR ─────────────────────────────
# Çapa GÜNÜN DURUMUNA kurulmaz. "Bugün 2 dosya kapsanmış" gibi bir iddia, borç
# kapandığı gün nöbeti kırar ve DÜZELTMEYİ CEZALANDIRIR. Aşağıdaki girdiler
# depodan bağımsızdır; yalnız dedektörün ayırt ettiğini ölçerler.
SENTETIK_TAM = '''
struct Sahte: View {
    var body: some View {
        TradingChart(candles: vm.candles, symbol: s, interval: i)
            .overlay { hal }
    }
    @ViewBuilder
    private var hal: some View {
        if let e = vm.lastError, vm.candles.isEmpty {
            ChartErrorView(message: e, onRetry: { vm.start(symbol: s) })
        } else if vm.candles.isEmpty {
            RoundedRectangle(cornerRadius: 12).shimmering(active: vm.isLoading)
        }
    }
}
'''

SENTETIK_CIPLAK = '''
struct Sahte: View {
    // if let e = vm.lastError, vm.candles.isEmpty {
    //     ChartErrorView(message: e, onRetry: { vm.start() })
    // }
    var body: some View {
        TradingChart(candles: vm.candles, symbol: s, interval: i)
    }
}
'''

SENTETIK_OLU_RETRY = SENTETIK_TAM.replace(
    "onRetry: { vm.start(symbol: s) }", "onRetry: { }")

SENTETIK_YABANCI_KANAL = SENTETIK_TAM.replace(
    "} else if vm.candles.isEmpty {",
    "} else if aciklamaVM.isLoading {")

# Kusuru gerçekten geri getiren mutasyon: cevaplar DOSYADA KALIR, yalnız
# grafiğe BAĞLANMAZ. İlk sürüm bunu yeşil bastı; `ulasilabilir` bu yüzden var.
SENTETIK_KOPUK = SENTETIK_TAM.replace("            .overlay { hal }\n", "")

SENTETIK_ONIZLEME = '''
struct Yardimci: View {
    var body: some View { Text("x") }
}
#Preview {
    PriceLineChart(symbol: "BTCUSDT", interval: "1D")
}
'''


def _oku(src: str) -> tuple[bool, bool]:
    return cevaplar(onizlemeyi_dus(maskele(src)))


def kendini_sina() -> list[str]:
    hata: list[str] = []

    if _oku(SENTETIK_TAM) != (True, True):
        hata.append(f"TAM sentetikte iki cevap da görülmedi → {_oku(SENTETIK_TAM)}")
    if _oku(SENTETIK_CIPLAK) != (False, False):
        hata.append("YORUMDAKİ hata kolu cevap sayıldı — bir yorum kodu taklit etti "
                    f"→ {_oku(SENTETIK_CIPLAK)}")
    if _oku(SENTETIK_OLU_RETRY) != (True, False):
        hata.append("BOŞ `onRetry: { }` gerçek cevap sayıldı (ölü CTA aklandı) "
                    f"→ {_oku(SENTETIK_OLU_RETRY)}")
    if _oku(SENTETIK_YABANCI_KANAL) != (False, True):
        hata.append("YABANCI kanalın yükleyicisi (`aciklamaVM.isLoading`) grafiğin "
                    f"bekleme cevabı sayıldı → {_oku(SENTETIK_YABANCI_KANAL)}")
    if SENTETIK_KOPUK == SENTETIK_TAM:
        hata.append("KOPUK sentetik TAM ile aynı — `.overlay` çapası kaymış, "
                    "ulaşılabilirlik hiç sınanmıyor.")
    if _oku(SENTETIK_KOPUK) != (False, False):
        hata.append("BAĞLANMAMIŞ cevap (yardımcı tanımlı ama hiç çizilmiyor) "
                    f"gerçek cevap sayıldı → {_oku(SENTETIK_KOPUK)}")

    # Keşif: önizlemedeki grafik çağrı yeri DEĞİLDİR.
    if GRAFIK.search(onizlemeyi_dus(maskele(SENTETIK_ONIZLEME))):
        hata.append("`#Preview` içindeki grafik gönderilen kod sayıldı.")
    if not GRAFIK.search(onizlemeyi_dus(maskele(SENTETIK_TAM))):
        hata.append("gerçek grafik çağrısı yakalanamıyor — desen bozuk.")
    if not TANIM.search("struct TradingChart: UIViewRepresentable {"):
        hata.append("tanım eleyicisi `struct TradingChart` satırını göremiyor.")
    if TANIM.search("TradingChart(candles: c)"):
        hata.append("çağrı satırı TANIM sanıldı — gerçek yüzeyler elenirdi.")
    return hata


def taban_oku() -> set[str] | None:
    if not TABAN_DOSYA.is_file():
        return None
    kume = {s.strip() for s in TABAN_DOSYA.read_text(encoding="utf-8").splitlines()
            if s.strip() and not s.strip().startswith("#")}
    return kume or None


def main() -> int:
    # ADIM 0 — VAKUM ÖNCE. Dedektör körse "0 ihlal" iyi haber DEĞİLDİR.
    kor = kendini_sina()
    if kor:
        print("🔴 VAKUM: nöbetin KENDİ dedektörü sentetik girdide kaldı.")
        for h in kor:
            print(f"   ✕ {h}")
        return 1

    if not KAYNAK.is_dir():
        print(f"🔴 VAKUM: kaynak kökü yok → {KAYNAK}")
        return 1

    dosyalar, taranan = grafik_dosyalari()
    if taranan < ASGARI_SWIFT:
        print(f"🔴 VAKUM: yalnız {taranan} .swift tarandı (≥{ASGARI_SWIFT} bekleniyor).")
        return 1
    if len(dosyalar) < ASGARI_GRAFIK_DOSYASI:
        print(f"🔴 VAKUM: yalnız {len(dosyalar)} grafik yüzeyi bulundu "
              f"(≥{ASGARI_GRAFIK_DOSYASI} bekleniyor) — desen ya da yol kaymış.")
        return 1

    kapsanan = {y for y, (b, h) in dosyalar.items() if b and h}
    borc = {y: (b, h) for y, (b, h) in dosyalar.items() if not (b and h)}

    print("══ GRAFİK HÂLİ ══")
    print(f"   · taranan .swift        : {taranan}")
    print(f"   · grafik doğuran dosya  : {len(dosyalar)}")
    print(f"   · CEVAP VEREN (bekleme+hata): {len(kapsanan)}")
    if "--liste" in sys.argv:
        for y, (b, h) in sorted(dosyalar.items()):
            isaret = "✅" if (b and h) else "⚠"
            print(f"     {isaret} {y}  bekleme={'var' if b else 'YOK'} "
                  f"hata={'var' if h else 'YOK'}")

    taban = taban_oku()
    if taban is None:
        print(f"🔴 TABAN OKUNAMADI: {TABAN_DOSYA} yok ya da boş.")
        print(f"   Ölçülen kapsanan küme: {sorted(kapsanan)}")
        return 1

    kayip = sorted(taban - kapsanan)
    if kayip:
        print(f"\n🔴 CEVAP KAYBI: tabandaki {len(kayip)} yüzey artık cevap vermiyor.")
        for y in kayip:
            b, h = dosyalar.get(y, (False, False))
            nerede = "dosya grafik doğurmuyor" if y not in dosyalar else \
                     f"bekleme={'var' if b else 'YOK'} · hata={'var' if h else 'YOK'}"
            print(f"   ✕ {y} — {nerede}")
        print("   Grafik verisiz kalınca oyuncu yine çıplak grid görür ve hata")
        print("   sessizce yutulur. Çözüm: `ChartErrorView(onRetry:)` + `candles`")
        print("   kanalına bağlı bekleme yüzeyi (emsal: CryptoView.proChartState).")
        return 1

    yeni = sorted(kapsanan - taban)
    if yeni:
        print(f"\n   ⓘ TABANIN ÜSTÜNDE {len(yeni)} yeni cevap: {yeni}")
        print(f"   ⚠ TABANI SIKIŞTIR: {TABAN_DOSYA.name} dosyasına ekle.")

    print(f"\n✅ GRAFİK HÂLİ TUTUYOR: {len(kapsanan)}/{len(dosyalar)} yüzey "
          f"bekleme+hata cevabı veriyor (taban {len(taban)}, kayıp yok)")
    if borc:
        print(f"   ⚠ AÇIK BORÇ ({len(borc)}) — kapatılacak, mazeret değil:")
        for y, (b, h) in sorted(borc.items()):
            print(f"     · {y}  bekleme={'var' if b else 'YOK'} "
                  f"hata={'var' if h else 'YOK'}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
