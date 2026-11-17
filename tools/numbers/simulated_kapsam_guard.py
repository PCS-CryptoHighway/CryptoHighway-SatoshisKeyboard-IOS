#!/usr/bin/env python3
"""
SİMÜLE KAPSAM NÖBETİ — "her fiyat yüzeyi işaretli mi?" (2026-08-22, PK-compliance-08)

⚖ ÇİVİLEDİĞİ ANAYASA KURALI: **GEREK-0137** — *"Her trading yüzeyi SIMULATED
çerçevesi taşımalı (watermark · SIM rozeti · footer)."* Kural adı 2026-08-25'te
buraya YAZILDI: kapı zaten vardı ama anayasa kaydı `mevcutKapi: "YOK"` diyordu.
İd'yi anmak bir üslup tercihi değil bir MEKANİZMADIR — `anayasa_kapi_kaydi_guard`
bu satırı görüp kaydı kendi günceller, ve kayıt bir daha elle bakım istemez.

═══ KAPATILAN KUSUR ═════════════════════════════════════════════════════════
History zinciri (HistoryView · HistoryDetailView · HistoryCard) fiyat
gösteriyordu ve ÜÇÜNDE DE simüle işareti SIFIRDI:

    grep -cE 'SIMULATED|TradingDisclaimerFooter' → 0 · 0 · 0

Aynı anda CoinValue, TerminalValueCard ve grafik filigranı ibareyi taşıyordu —
yani Apple 3.1.5(a) yasası vardı, bu zincire İNMEMİŞTİ. Ekran tarih · çift ·
oran · miktar · "Status: Success" ile tam bir MAKBUZ gibi okunuyordu.

═══ NİYE BU NÖBET "MUTLAK" DEĞİL, CIRCIR ════════════════════════════════════
🔴 Kalemin ilk tarifi (kova (a)'daki HER yaprak ya kendi ya host işaretli
olsun, değilse exit 1) ÖLÇÜLDÜ ve **DOĞDUĞU GÜN KIRMIZI DOĞUYOR**: bugün 15
yüzey açık. Böyle bir nöbet ya ilk gün devre dışı bırakılır ya da 15 dosya
kanıtsız değiştirilir — ikisi de bu programın kuralına aykırı
([[feedback_ham_sayi_yaniltir]]: kalem "N tane" diyorsa N'i ÖNCE sınıflandır).

Bu yüzden yasa iki parçaya ayrıldı:
  1. HISTORY ZİNCİRİ  → MUTLAK. Bugün kapatılan kusur bir daha açılamaz ve
                        iddia YAPISALDIR (işaret fiyatın yanında mı), "dosyada
                        o kelime geçiyor mu" değil.
  2. GERİ KALAN BORÇ  → CIRCIR. Sayı ve AD KÜMESİ dondu; büyüyemez, erimesi
                        serbest ve teşvik edilir. (c8/c11 taban emsali.)

Cırcırın ad kümesi de tutulur, çünkü yalnız SAYI tutmak takas'a kördür:
bir yüzey işaretlenip başka biri işaretsiz doğduğunda toplam AYNI kalır.

═══ SINIFLANDIRMA (ölçüm, tahmin değil) ═════════════════════════════════════
  MUAF        : `formattedPrice` geçiyor ama görünüm DEĞİL (tanımın kendisi /
                ViewModel). Bunlar ekrana bir şey basmaz.
  KENDİ       : dosya işareti kendi taşıyor.
  HOST-KAPSAR : yaprak taşımıyor ama onu çağıran HER host kapsanmış
                (sabit-nokta; "herhangi biri" DEĞİL — tek işaretsiz rota
                kapsanmamış demektir).
  AÇIK BORÇ   : ne kendi ne rotası. Cırcırın konusu.

⚠ `Market.swift` işaretli sayılıyor ama kendi başlığında ÖLÜ YÜZEY MÜHÜRÜ var
(2026-08-14, üretimde sıfır çağrı). Kapsama katkısı yine de gerçektir: ölü
yüzeyin işaretini SÖKMEK, dirildiği gün kusuru geri getirir.

═══ EK BÖLÜM (2026-08-22, kalem PK-compliance-09): AİLE KÖKÜ ÖLÜ ════════════
🔴 KAPATILAN KUSUR — "kusur GERÇEK ama ULAŞILAMAZ" hâli ölçüsüzdü.
Kalem "SearchAndFavoritesSheet CANLI fiyat listeliyor, SIMULATED yok" dedi.
Rozetin yokluğu doğrulandı; "CANLI" ÇÜRÜTÜLDÜ. `LivePriceText(` tam DÖRT
yerden çağrılıyor ve dördü de tek bir köke iniyor:

    FavoritesRowContainer  → SearchAndFavoritesSheet  → Market.swift
    CoinAction             → MarketBottomControls     → Market.swift
    SelectableTickerPicker → FavoritesCoinsAndSearch  → Market.swift
    PriceLineChart         → MarketChartSection       → Market.swift

`Market(` ise tüm ağaçta TEK kez doğuyor — Market.swift'in KENDİ #Preview'ı.
O dosya 2026-08-14'ten beri ÖLÜ YÜZEY MÜHÜRÜ taşıyor. Yani dört yaprağı
bugün hiçbir oyuncu görmüyor (GEREK-0065).

NİYE BU NÖBET GEREKLİ — İKİ KÖRLÜK:
  1. YUKARIDAKİ CIRCIR BUNU GÖREMEZ. Cırcır "işaretsiz yüzey SAYISI artmasın"
     der; ölü kökün canlanması sayıyı ARTIRMAZ (yapraklar zaten borç
     listesinde). Yani Market dirildiği gün dört çıplak `$` yüzeyi CANLIYA
     çıkar ve nöbet YEŞİL kalır — başarısızlık başarıyla aynı şekle sahip
     ([[feedback_vakum_basari]]).
  2. `SearchAndFavoritesSheet` cırcırda "host-kapsar" görünüyor, çünkü
     Market.swift `TradingDisclaimerFooter()` taşıyor. Ama o bir `.sheet`:
     host'un footer'ı MODALIN ARKASINDA kalır. Kalıtım burada bir VARSAYIM,
     ölçüm değil — bu yüzden diriliş günü yaprakların KENDİ işareti şart
     koşulur, host'unki sayılmaz.

⚠ Bu bölüm bugün hiçbir dosyayı DEĞİŞTİRMEZ ve doğduğu gün YEŞİL doğar:
ulaşılamayan kodu kanıtsız değiştirmek bu programın kuralına aykırı. Yaptığı
tek şey, Market.swift'in başındaki "canlandırılırsa ÜÇ şart" listesine
ÖLÇÜLEN bir DÖRDÜNCÜ şart eklemek.

Çıkış kodu: ihlal varsa 1.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

IOS_KOK = Path(__file__).resolve().parents[2]
SWIFT_KOK = IOS_KOK / "CryptoHighway"

KART = SWIFT_KOK / "NewComponents" / "History" / "HistoryCard.swift"
LISTE = SWIFT_KOK / "View" / "Main" / "History" / "HistoryView.swift"
DETAY = SWIFT_KOK / "View" / "Main" / "History" / "HistoryDetailView.swift"

# Fiyat BASAN/TAŞIYAN desen. `formattedPrice(` biçimlendirici, `LivePriceText(`
# canlı fiyat bileşeni — ikisi de ekranda bir SAYIYA dönüşür.
# X377 · Onay 292 Kalem 4 (2026-11-17): eşya çifti fiyatı `SKCiftFiyati.metin(` kapısından basılır (Terminal kartı +
# çift listesi) — o da ekranda bir FİYAT; desen onu görmezse kart yüzey sayımından düşer (VAKUM 19) ve borç sahte erir.
FIYAT = re.compile(r"formattedPrice\(|LivePriceText\(|SKCiftFiyati\.metin\(")
# K6 · I-K6-9 (2026-10-08): eski CH fiyatı artık `SKSayi.fiyat/eksen` de
# basabiliyor (LiveFeedView, CandleStickGraph ekseni) — SK DIŞI dosyada o da
# fiyat yüzeyidir. SK/** kendi kabuğunun işaret düzenindedir, burada sayılmaz.
FIYAT_SKSAYI = re.compile(r"SKSayi\.(?:fiyat|eksen)\(")

# Simüle işaretinin kanonik biçimleri — HEPSİ OYUNCUNUN GÖRDÜĞÜ bir şeydir.
#
# 🔴 "SIMULATED" GEÇMESİ YETMEZ, GÖRÜNMESİ GEREKİR ([[feedback_var_olmak_anlamli_degil]]).
# İlk taslak düz `"SIMULATED"` arıyordu ve iki yönden de yanlıştı:
#   · DAR: HistoryCard ibareyi oran metninin İÇİNDE taşıyor
#     (`"… \(formattedPrice(price)) · SIMULATED"`) — tırnak bitişik olmadığı
#     için görülmüyordu. Mutasyon turunda yakalandı.
#   · GENİŞ olsaydı: TradesCard · OrdersCard · PositionsCard "SIMULATED"i
#     `UIPasteboard.general.string`e yazıyor — PANOYA kazınan sicil, EKRANDA
#     görünen bir şey DEĞİL. Düz arama bu üçünü "işaretli" sayar ve borcu
#     15'ten 12'ye SAHTE düşürürdü.
# Bu yüzden ibare bir `Text(` argümanı olmak ZORUNDA.
# M1-E · E-0 (2026-09-28, plan §0.3 "Canlı dil — SIMULATED ailesi bitti"):
# ibare artık `sim.badge` anahtarı (EN "VIRTUAL $" · TR "SANAL $") ve metin
# içinde "· virtual $". Görev aynı (fiyat yüzeyi açıkça işaretli, 3.1.5(a));
# yalnız kelime değişti. Eski biçim desende kalır: geri gelirse
# `canli_dil_guard` ayrıca kırmızı yakar.
ISARET = re.compile(
    r'Text\(\s*"[^"]*(?:SIMULATED|· virtual \$)|Text\(\s*AppLocale\.t\("sim\.badge"\)'
    r'|TradingDisclaimerFooter\(\)|simulatedChartWatermark\(\)'
)

VIEW_TIPI = re.compile(r"struct\s+(\w+)\s*:\s*View\b")

# ── CIRCIR TABANI (2026-08-22 ölçümü, History düzeltmesinden SONRA).
# Düzeltme ÖNCESİ 17'ydi; HistoryCard (host üzerinden) ve HistoryDetailView
# (kendi) kapandı → 15. Bu sayı ARTAMAZ. Düşürmek serbest ve teşvik edilir.
#
# 2026-09-08 · 15 → 14 (PK-compliance-11 · Wallet). Cüzdan hero'su oyunun EN
#   BÜYÜK para rakamını basıyor ve işaretsizdi. Alttaki "Asla satılmaz —
#   oyunda kazanılır" satırı BU DEĞİLDİR: o PARA ETİĞİ cümlesidir ("P1X
#   satılmaz"), "bu bakiye gerçek para değildir" demez. İkisini birbirinin
#   yerine saymak kapının kendisini yanıltmaktı.
#   İbare EN kaldı (kanonik emsal SimulatedChartWatermark), kapsül biçimi
#   CoinValue'dan BİREBİR — yeniden tasarım değil, aynı reçete.
# 🔴 MANDAL SIKILDI 14 → 10 (2026-09-14). Market ekranı ölü yüzeyden
# diriltilince bu nöbet dört yaprağı yakaladı ve dördü de kapatıldı:
#   · CandleStickGraph        → `.simulatedChartWatermark()`
#   · CoinAction              → fiyatın yanında SIMULATED çipi
#   · SelectableTickerPicker  → şerit başına tek mühür (satır 8 punto, sığmaz)
#   · SearchAndFavoritesSheet → liste başına tek mühür
# Nöbetin kendi kuralı: *"cırcır ancak SIKILIRSA cırcırdır."*
# 🔴 MANDAL SIKILDI 10 → 6 (2026-10-08 · K6 I-K6-9). Geçiş kabı kapsaması
#   (`kapsar`): fiyatı basmayan liste kabı (`TradesList`, `OrdersList` …)
#   kendisini gösteren her ekran işaretliyse kapsanır — census'taki host
#   kuralının aynısı, bir kat yukarı. Kapananlar: LivePriceText ·
#   LeverageLimitMarket · TradesCard · ProSearchView (ölü) ·
#   TerminalCaravanView.
# 🔴 MANDAL SIKILDI 6 → 5 (2026-11-17 · X378). `Components/Signal/Probabilities.swift` fiyat yüzeyi değil artık:
#   MTPI / LTPI iki haneli endeks basıyor (e620e7ae, X289 B43); nöbet «BORÇ ERİDİ 6 → 5» diyordu (5cedb065'te de).
BORC_TABANI = 5
BORC_ADLARI = {
    "Components/CryptoMarket/Positions/PositionsCard.swift",
    "NewComponents/Sheets/PriceSheet.swift",
    "NewComponents/Terminal/TerminalCashCard.swift",
    "NewComponents/Terminal/TerminalCashCardInfo.swift",
    "NewComponents/Terminal/TerminalMerchantsCard.swift",
}


# ── AİLE KÖKÜ ÖLÜ (PK-compliance-09) — ölçülen kütük.
# Yaprak = `LivePriceText(` ÇAĞIRAN dosya (bileşenin kendi tanımı değil).
LPT_YAPRAKLARI = {
    "Components/CryptoMarket/CandleStickGraph.swift",
    "Components/CryptoMarket/CoinAction.swift",
    "Components/CryptoMarket/SearchAndFavoritesSheet/SearchAndFavoritesSheet.swift",
    "Components/CryptoMarket/SelectableTickerPicker.swift",
}
LPT_KOK_ADI = "Market"  # View/Main/Market/Market.swift — ÖLÜ YÜZEY MÜHÜRLÜ

# Lookbehind'da `"` de var: `Text("Market (Beta)")` gibi bir DİZE doğum
# sayılmamalı. Kök adı kısa ve yaygın bir sözcük olduğu için bu tuzak gerçek —
# `CryptoMarket(` ise `\w` ile zaten eleniyor.
CAGRI_LPT = re.compile(r"(?<![\w.\"])LivePriceText\s*\(")
CAGRI_KOK = re.compile(rf"(?<![\w.\"]){LPT_KOK_ADI}\s*\(")
ONIZLEME_BAS = re.compile(r"#Preview\b")


def onizlemeyi_ayikla(src: str) -> str:
    """`#Preview { … }` bloklarını süslü parantez eşleyerek söker.

    🔴 ZORUNLU: bir View'ın TEK doğum yeri kendi `#Preview`ı olabilir —
    `Market()` tam olarak öyle. Önizleme sayılırsa ölü kök CANLI görünür ve
    bu bölüm hiçbir zaman kırmızıya dönmez.
    """
    cikti: list[str] = []
    i, n = 0, len(src)
    while i < n:
        m = ONIZLEME_BAS.search(src, i)
        if not m:
            cikti.append(src[i:])
            break
        cikti.append(src[i:m.start()])
        acilis = src.find("{", m.end())
        if acilis < 0:
            i = m.end()
            continue
        derinlik, k = 0, acilis
        while k < n:
            if src[k] == "{":
                derinlik += 1
            elif src[k] == "}":
                derinlik -= 1
                if derinlik == 0:
                    k += 1
                    break
            k += 1
        i = k
    return "".join(cikti)


def kodu_ayikla(src: str) -> str:
    """Blok + satır yorumlarını söker. Satır yorumu ararken tırnak sayısı tek
    ise `//` bir DİZENİN İÇİNDEDİR (ör. bir URL) ve kesilmez."""
    src = re.sub(r"/\*[\s\S]*?\*/", "", src)
    cikti = []
    for satir in src.split("\n"):
        i = satir.find("//")
        if i < 0:
            cikti.append(satir)
            continue
        once = satir[:i]
        cikti.append(satir if once.count('"') % 2 == 1 else once)
    return "\n".join(cikti)


def main() -> int:
    if not SWIFT_KOK.is_dir():
        print("🔴 ÖLÇÜLEMEDİ: CryptoHighway kaynak ağacı yok — 'bakamadım' ≠ 'temiz'.")
        return 1

    kod: dict[Path, str] = {}
    for p in SWIFT_KOK.rglob("*.swift"):
        try:
            kod[p] = kodu_ayikla(p.read_text(encoding="utf-8", errors="replace"))
        except OSError:
            print(f"🔴 ÖLÇÜLEMEDİ: {p} okunamadı.")
            return 1

    # ── 🔴 VAKUM 1 — DEDEKTÖR KÖR MÜ? Yorum sökücü çalışmıyorsa yorumdaki her
    # "SIMULATED" işaret sayılır ve nöbet HERKESİ temiz görür (yeşil = kör).
    if ISARET.search(kodu_ayikla('// Text("SIMULATED") burası bir YORUM')):
        print("🔴 DEDEKTÖR KÖR: yorum sökücü bozuk — yorumdaki işaret sayılıyor.")
        return 1
    if not ISARET.search(kodu_ayikla('Text(AppLocale.t("sim.badge"))')):
        print("🔴 DEDEKTÖR KÖR: anahtarlı işaret (`sim.badge`) yakalanamıyor.")
        return 1
    if not ISARET.search(kodu_ayikla('Text("SIMULATED")')):
        print("🔴 DEDEKTÖR KÖR: gerçek işaret yakalanamıyor.")
        return 1
    # İbare metnin İÇİNDE de sayılmalı (HistoryCard oran satırı biçimi).
    if not ISARET.search('Text("\\(a) / \\(b) · \\(formattedPrice(price)) · SIMULATED")'):
        print("🔴 DEDEKTÖR KÖR: metin İÇİNDEKİ ibare yakalanamıyor.")
        return 1
    # 🔴 VE GEVŞEK OLMAMALI: panoya kazınan sicil EKRAN işareti DEĞİLDİR.
    # Bu dal olmadan üç kart (Trades/Orders/Positions) sahte olarak "işaretli"
    # sayılır ve borç 15 → 12 diye YALAN söylerdi.
    if ISARET.search(
        'UIPasteboard.general.string = "\\(coinName) · SIMULATED — CryptoHighway"'
    ):
        print("🔴 DEDEKTÖR GEVŞEK: panoya kazınan ibare ekran işareti sayılıyor.")
        return 1

    # ── 🔴 VAKUM 2 — TARAMA GERÇEKTEN KOŞTU MU? Boş küme `all([])` ile yeşil
    # kalır; bu depoda tam olarak o tuzak kayıtlı ([[feedback_vakum_basari]]).
    if len(kod) < 200:
        print(f"🔴 VAKUM: yalnız {len(kod)} .swift okundu — tarama yola çıkmamış.")
        return 1

    # ── 🔴 VAKUM 2b — ÖNİZLEME SÖKÜCÜ SAĞLAM MI? İki yönden de bozulabilir:
    # hiç sökmezse ölü kök CANLI görünür (nöbet asla kızarmaz); fazla sökerse
    # gerçek gövde kaybolur ve aile SIFIR yaprağa iner (yine yeşil). İkisi de
    # sessizdir, o yüzden ikisi de burada sınanır.
    _yem = (
        'struct A: View { var body: some View { Market() } }\n'
        '#Preview("ad") {\n    Market()\n}\n'
    )
    _sonuc = onizlemeyi_ayikla(_yem)
    if "#Preview" in _sonuc:
        print("🔴 DEDEKTÖR KÖR: #Preview bloğu sökülmüyor — ölü kök canlı görünür.")
        return 1
    if _sonuc.count("Market()") != 1:
        print("🔴 DEDEKTÖR KÖR: #Preview sökücü gövdeyi de yiyor "
              f"({_sonuc.count('Market()')} kalan, 1 beklenir).")
        return 1

    muaf: dict[Path, str] = {}
    census: dict[Path, list[str]] = {}
    for p, t in kod.items():
        if not (FIYAT.search(t) or (FIYAT_SKSAYI.search(t)
                                     and not str(p.relative_to(SWIFT_KOK)).startswith("SK/"))):
            continue
        tipler = VIEW_TIPI.findall(t)
        if tipler:
            census[p] = tipler
        else:
            muaf[p] = "görünüm değil (biçimlendirici tanımı / ViewModel)"

    if len(census) < 20:
        print(f"🔴 VAKUM: fiyat yüzeyi sayımı {len(census)} — desen körelmiş "
              "(beklenen 20+). 'Sıfır borç' burada iyi haber DEĞİLDİR.")
        return 1

    isaretli = {p for p in census if ISARET.search(kod[p])}

    # ── 🔴 VAKUM 3 — BİLİNEN EMSALLER GÖRÜLÜYOR MU? CoinValue ve
    # TerminalValueCard aylardır işaret taşıyor. Görünmüyorlarsa sorun onlarda
    # değil, BU NÖBETTEDİR.
    for emsal in ("CoinValue.swift", "TerminalValueCard.swift"):
        if not any(p.name == emsal for p in isaretli):
            print(f"🔴 VAKUM: bilinen emsal {emsal} işaretli görünmüyor — dedektör kör.")
            return 1
    footer_yerleri = [p for p, t in kod.items() if "TradingDisclaimerFooter()" in t]
    if len(footer_yerleri) < 4:
        print(f"🔴 VAKUM: `TradingDisclaimerFooter()` yalnız {len(footer_yerleri)} "
              "yerde — emsal bileşen sökülmüş ya da desen bozuk.")
        return 1

    # ── HOST GRAFİĞİ + SABİT NOKTA
    hostlar: dict[Path, set[Path]] = {}
    for p, tipler in census.items():
        hs: set[Path] = set()
        for tip in tipler:
            cagri = re.compile(rf"(?<![\w.]){tip}\s*\(")
            for q, s in kod.items():
                if q is not p and cagri.search(s):
                    hs.add(q)
        hostlar[p] = hs

    # GEÇİŞ KABI (K6 · I-K6-9): fiyatı BASMAYAN ama fiyat yüzeyini gövdesinde
    # taşıyan liste (`OrdersList` → `OrdersCard`) census'ta değildir. Önceden
    # kendisi `formattedPrice` çağırdığı için census'taydı ve kendi host'ları
    # üzerinden kapsanırdı; biçimlemeyi karta bırakınca (çift ayrıştırma hatası,
    # `$84`) zincir koptu. Kural aynı kalır: geçiş kabı, ONU gösteren her ekran
    # kapsanmışsa kapsanmıştır (ya da kendisi işaret taşır).
    def kap_hostlari(q: Path) -> set[Path]:
        hs: set[Path] = set()
        for tip in VIEW_TIPI.findall(kod[q]):
            cagri = re.compile(rf"(?<![\w.]){tip}\s*\(")
            hs |= {r for r, s in kod.items() if r is not q and cagri.search(s)}
        return hs

    gecis_hostlari: dict[Path, set[Path]] = {}
    for hs in hostlar.values():
        for h in hs:
            if h not in census and h not in gecis_hostlari and VIEW_TIPI.search(kod[h]):
                gecis_hostlari[h] = kap_hostlari(h)

    def kapsar(h: Path, kapsanan: set[Path]) -> bool:
        if h in kapsanan:
            return True
        if h in census:
            return False
        if ISARET.search(kod[h]):
            return True
        ust = gecis_hostlari.get(h, set())
        return bool(ust) and all((u in kapsanan) or (u not in census and ISARET.search(kod[u])) for u in ust)

    kapsanan = set(isaretli)
    for _ in range(8):
        yeni = set()
        for p in census:
            if p in kapsanan:
                continue
            hs = hostlar[p]
            # `hs and` ŞART: host'u olmayan bir ekran kökü için `all([])` True
            # döner ve yüzey sessizce "kapsanmış" sayılırdı.
            if hs and all(kapsar(h, kapsanan) for h in hs):
                yeni.add(p)
        if not yeni:
            break
        kapsanan |= yeni

    acik = sorted(
        str(p.relative_to(SWIFT_KOK)) for p in (set(census) - kapsanan)
    )

    ihlaller: list[str] = []

    # ══ 1) HISTORY ZİNCİRİ — MUTLAK ve YAPISAL ═══════════════════════════
    for y in (KART, LISTE, DETAY):
        if y not in kod:
            ihlaller.append(f"🔴 {y.name} okunamadı/yok — zincir ölçülemez.")
    if not ihlaller:
        kart, liste, detay = kod[KART], kod[LISTE], kod[DETAY]

        # (a) Kart: işaret fiyatın KENDİ metninde olmalı. "dosyada bir yerde
        #     SIMULATED geçiyor" yeterli sayılsaydı, ibareyi kartın görünmeyen
        #     bir köşesine taşıyan mutasyon YEŞİL kalırdı.
        # Çapa (dalga-7, 2026-10-02): fiyat `HistoryPara.fiyat(price, …)` ile
        # basılır (dolarlı ağda ÷100); iddia aynı — ibare o Text'in içinde.
        oran_satiri = re.search(r'Text\(\s*\n?\s*"[^"]*HistoryPara\.fiyat\(price[^"]*"', kart)
        if not oran_satiri:
            ihlaller.append(
                "HistoryCard: `HistoryPara.fiyat(price, …)` tek bir Text dizesinde "
                "bulunamadı — oran satırı değişmiş, iddia yeniden çapalanmalı."
            )
        elif "· virtual $" not in oran_satiri.group(0):
            ihlaller.append(
                "🔴 HistoryCard: oran satırı `· virtual $` taşımıyor — kart fiyat "
                "basıyor ama simüle olduğunu SÖYLEMİYOR (Apple 3.1.5(a))."
            )

        # (b) Liste ekranı: hem işareti taşımalı HEM DE kartın gerçek host'u
        #     olmalı. İkincisi olmadan "host kapsıyor" bir VARSAYIMDIR.
        if not ISARET.search(liste):
            ihlaller.append(
                "🔴 HistoryView: ekran düzeyi simüle işareti yok — liste "
                "kaydırılınca kart-içi ibare tek kanıt kalır."
            )
        if "HistoryCard(" not in liste:
            ihlaller.append(
                "HistoryView artık HistoryCard'ı çağırmıyor — kapsama zinciri "
                "kopmuş, kartın host'u yeniden ölçülmeli."
            )

        # (c) Detay ekranı: fiyatı KENDİ basıyor → işareti KENDİ taşımalı.
        if not re.search(r"HistoryPara\.oranSatiri\([^)]*price:\s*params\.price", detay):
            ihlaller.append(
                "HistoryDetailView `HistoryPara.oranSatiri(…, price: params.price)` basmıyor — "
                "iddia bayat, sembol yeniden çapalanmalı."
            )
        if not ISARET.search(detay):
            ihlaller.append(
                "🔴 HistoryDetailView: simüle işareti yok — 'Rate / Status: "
                "Success / Paid' üçlüsü gerçek bir MAKBUZ gibi okunur."
            )

    # ══ 2) GERİ KALAN BORÇ — CIRCIR (sayı VE ad kümesi) ══════════════════
    yeni_borc = sorted(set(acik) - BORC_ADLARI)
    if yeni_borc:
        ihlaller.append(
            "🔴 CIRCIR KIRILDI — taban listesinde OLMAYAN işaretsiz fiyat "
            f"yüzeyi doğdu ({len(yeni_borc)}): " + ", ".join(yeni_borc)
        )
    if len(acik) > BORC_TABANI:
        ihlaller.append(
            f"🔴 CIRCIR KIRILDI — açık borç {BORC_TABANI} → {len(acik)}."
        )

    # ══ 3) AİLE KÖKÜ ÖLÜ — `LivePriceText` zinciri (PK-compliance-09) ═════
    # Cırcır bu ekseni GÖREMEZ (sayı artmaz), bu yüzden ayrı ölçülür.
    onizlemesiz = {p: onizlemeyi_ayikla(t) for p, t in kod.items()}
    lpt_yaprak = {
        str(p.relative_to(SWIFT_KOK))
        for p, t in onizlemesiz.items()
        if CAGRI_LPT.search(t)
    }
    kok_dogum = sorted(
        str(p.relative_to(SWIFT_KOK))
        for p, t in onizlemesiz.items()
        if CAGRI_KOK.search(t)
    )

    if lpt_yaprak != LPT_YAPRAKLARI:
        eksik = sorted(LPT_YAPRAKLARI - lpt_yaprak)
        fazla = sorted(lpt_yaprak - LPT_YAPRAKLARI)
        ihlaller.append(
            "🔴 LivePriceText AİLESİ DEĞİŞTİ — kütük bayat, ÖNCE SINIFLANDIR "
            "([[feedback_ham_sayi_yaniltir]]): "
            + (f"yeni çağrı yeri: {', '.join(fazla)}. " if fazla else "")
            + (f"kaybolan: {', '.join(eksik)}. " if eksik else "")
            + "Yeni yaprak CANLI bir köke bağlıysa `Text(\"SIMULATED\")` "
            "taşımadan inemez; ölü kökteyse LPT_YAPRAKLARI güncellensin."
        )

    if kok_dogum:
        # Kök canlandı. Host kalıtımı BURADA SAYILMAZ: yaprakların en az biri
        # `.sheet` ile sunuluyor ve host'un footer'ı modalın ARKASINDA kalır.
        isaretsiz = sorted(
            y for y in lpt_yaprak
            if not ISARET.search(kod.get(SWIFT_KOK / y, ""))
        )
        if isaretsiz:
            ihlaller.append(
                f"🔴 AİLE KÖKÜ CANLANDI ({LPT_KOK_ADI} — önizleme DIŞI doğum: "
                + ", ".join(kok_dogum)
                + f") ama {len(isaretsiz)} yaprak hâlâ çıplak `$` basıyor: "
                + ", ".join(isaretsiz)
                + ". Apple 3.1.5(a) — emsal CoinValue.swift `Text(\"SIMULATED\")`."
            )

    if ihlaller:
        print(f"🔴 SİMÜLE KAPSAM İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"   ✕ {i}")
        print(f"\n   ⓘ sayım: census {len(census)} · kendi {len(isaretli)} · "
              f"host-kapsar {len(kapsanan - isaretli)} · açık {len(acik)}")
        return 1

    print("✅ SİMÜLE KAPSAM TEMİZ")
    print(f"   · fiyat yüzeyi {len(census)} (+ {len(muaf)} muaf: görünüm değil)")
    print(f"   · kendi işaretli {len(isaretli)} · host-kapsar "
          f"{len(kapsanan - isaretli)} · açık borç {len(acik)}/{BORC_TABANI}")
    print("   · History zinciri MUTLAK: kart oran satırında · liste HUD'da · "
          "detay ekranında")
    print(f"   · LivePriceText ailesi {len(lpt_yaprak)} yaprak · kök "
          f"{LPT_KOK_ADI} ÖLÜ (önizleme dışı doğum {len(kok_dogum)})")
    if len(acik) < BORC_TABANI:
        print(f"   ✅ BORÇ ERİDİ: {BORC_TABANI} → {len(acik)}. BORC_TABANI ve "
              "BORC_ADLARI güncellensin (cırcır ancak sıkılırsa cırcırdır).")
    else:
        print("   ⓘ açık borç ad ad: " + ", ".join(acik))
    return 0


if __name__ == "__main__":
    sys.exit(main())
