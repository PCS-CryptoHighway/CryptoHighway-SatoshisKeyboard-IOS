#!/usr/bin/env python3
"""
SİMÜLE KAPSAM NÖBETİ — "her fiyat yüzeyi işaretli mi?" (2026-08-22, PK-compliance-08)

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
FIYAT = re.compile(r"formattedPrice\(|LivePriceText\(")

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
ISARET = re.compile(
    r'Text\(\s*"[^"]*SIMULATED|TradingDisclaimerFooter\(\)|simulatedChartWatermark\(\)'
)

VIEW_TIPI = re.compile(r"struct\s+(\w+)\s*:\s*View\b")

# ── CIRCIR TABANI (2026-08-22 ölçümü, History düzeltmesinden SONRA).
# Düzeltme ÖNCESİ 17'ydi; HistoryCard (host üzerinden) ve HistoryDetailView
# (kendi) kapandı → 15. Bu sayı ARTAMAZ. Düşürmek serbest ve teşvik edilir.
BORC_TABANI = 15
BORC_ADLARI = {
    "Components/Common/LivePriceText.swift",
    "Components/CryptoMarket/CandleStickGraph.swift",
    "Components/CryptoMarket/CoinAction.swift",
    "Components/CryptoMarket/LeverageLimitMarket.swift",
    "Components/CryptoMarket/Positions/PositionsCard.swift",
    "Components/CryptoMarket/SelectableTickerPicker.swift",
    "Components/CryptoMarket/TradesCard.swift",
    "Components/Signal/Probabilities.swift",
    "NewComponents/Sheets/PriceSheet.swift",
    "NewComponents/Terminal/TerminalCashCard.swift",
    "NewComponents/Terminal/TerminalCashCardInfo.swift",
    "NewComponents/Terminal/TerminalMerchantsCard.swift",
    "View/Main/Pro/ProSearchView.swift",
    "View/Main/Profile/ProfileSubViews/Wallet.swift",
    "View/Main/Terminal/TerminalCaravanView.swift",
}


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

    muaf: dict[Path, str] = {}
    census: dict[Path, list[str]] = {}
    for p, t in kod.items():
        if not FIYAT.search(t):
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

    kapsanan = set(isaretli)
    for _ in range(8):
        yeni = set()
        for p in census:
            if p in kapsanan:
                continue
            hs = hostlar[p]
            # `hs and` ŞART: host'u olmayan bir ekran kökü için `all([])` True
            # döner ve yüzey sessizce "kapsanmış" sayılırdı.
            if hs and all(
                (h in kapsanan) or (h not in census and ISARET.search(kod[h]))
                for h in hs
            ):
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
        oran_satiri = re.search(r'Text\(\s*\n?\s*"[^"]*formattedPrice\(price\)[^"]*"', kart)
        if not oran_satiri:
            ihlaller.append(
                "HistoryCard: `formattedPrice(price)` tek bir Text dizesinde "
                "bulunamadı — oran satırı değişmiş, iddia yeniden çapalanmalı."
            )
        elif "SIMULATED" not in oran_satiri.group(0):
            ihlaller.append(
                "🔴 HistoryCard: oran satırı `SIMULATED` taşımıyor — kart fiyat "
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
        if "formattedPrice(params.price)" not in detay:
            ihlaller.append(
                "HistoryDetailView `formattedPrice(params.price)` basmıyor — "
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
    if len(acik) < BORC_TABANI:
        print(f"   ✅ BORÇ ERİDİ: {BORC_TABANI} → {len(acik)}. BORC_TABANI ve "
              "BORC_ADLARI güncellensin (cırcır ancak sıkılırsa cırcırdır).")
    else:
        print("   ⓘ açık borç ad ad: " + ", ".join(acik))
    return 0


if __name__ == "__main__":
    sys.exit(main())
