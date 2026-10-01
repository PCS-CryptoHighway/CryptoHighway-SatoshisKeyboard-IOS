#!/usr/bin/env python3
"""
PAZAR ARALIĞI AYNASI — ekranın sunduğu aralık, sunucunun bildiği aralıktır.

═══ KAPATILAN CANLI İHLAL (Katman 1 · adım 4 · zincir sınaması, 2026-09-15) ═

Piyasa ekranı oyuncuya **sunucunun tanımadığı** zaman aralıkları sunuyordu:

    SUNUCU  src/features/market/market.service.ts
            TICK_INTERVALS       = ['1s','1m','1h']
            KNOWN_LONG_INTERVALS = ['1D','7D','1M','3M','1Y','ALL']
            bilinmeyen aralık    → `default: return 1`  (1 GÜN)

    iOS     MarketScreenViewModel = ["1s","1m","3m","5m","30m","1h"]
            IntervalsSheet        = 12 aralık, 3'ü bilinen
            TimeButtons.order     = 15 aralık, 7'si bilinen
            TimeButtons varsayılan= ["1s","1m","1h","4h","1D"]  ← `4h` KARŞILIKSIZ

⇒ Oyuncu "5m"e basıyordu; sunucu aralığı tanımıyor, sessizce **1 günlük**
  grafiği dönüyordu. Grafik yeniden çiziliyor — ekran CEVAP VERMİŞ gibi
  görünüyor ama düğmenin yazdığını göstermiyor. Hata değil, SESSİZ YANLIŞ
  CEVAP; sunucu `market.getChart.unknown_interval` diye logluyor, oyuncuda iz yok.

🔴 **NİYE HİÇBİR NÖBET GÖRMEDİ:** iki depo da KENDİ İÇİNDE tutarlıydı. Bu
   kusuru yalnız İKİ DEPOYU BİRDEN okuyan bir nöbet görebilir. Emsal: LFA
   düşüş oranlarının iki defteri.

═══ YASALAR ════════════════════════════════════════════════════════════════
Y1 · iOS `MarketIntervals.tick` == sunucu `TICK_INTERVALS` (sıra dahil).
Y2 · iOS `MarketIntervals.uzun` ⊆ sunucu `KNOWN_LONG_INTERVALS`.
Y3 · `varsayilan` kümesinin her üyesi `bilinen` içindedir.
Y4 · Aralık listesi ELLE YAZILMAZ: `TimeButtons` · `IntervalsSheet` ·
     `MarketScreenViewModel` · `TimeSelect` dosyalarında `MarketIntervals`
     geçer ve **bilinmeyen aralık dizgisi** geçmez.
Y5 · `1Y` ekranda YOKTUR — ölçülmüş gerekçe: sunucu CoinGecko gününü 365'e
     kırpıyor, `1Y` ve `ALL` AYNI veriyi döner; iki düğme aynı sonucu
     veriyorsa biri yalandır.

═══ VAKUM ══════════════════════════════════════════════════════════════════
· Sunucu deposu bulunamazsa nöbet KIRMIZI yanar — "karşılaştıramadım"
  bir başarı değildir. (İki depo yan yana: ../CryptoH1/... worktree.)
· Sunucu dosyasından hiç aralık okunamazsa KIRMIZI (kalıp çürümüş).
· Bilinen bir KARŞILIKSIZ aralığı (`5m`) yakalar mı — kodda sınanır.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "ortak"))
from sunucu_kok import ortak_kok  # noqa: E402 — sunucu kökü tek kapıdan (iOS-KOPRU-18)

KOK = Path(__file__).resolve().parents[2]
IOS = KOK / "CryptoHighway/Extensions&Enums/MarketIntervals.swift"

# İki depo yan yana durur; sunucu bir worktree'de olabilir.
SUNUCU_ADAYLARI = [
    ortak_kok("kardes") / "src/features/market/market.service.ts",
    ortak_kok("kardes") / "src/features/market/market.service.ts",
]

# Aralık listesi ELLE yazılmamalı — bu dosyalar tek kaynaktan okur.
TUKETICILER = [
    KOK / "CryptoHighway/Components/CryptoMarket/TimeButtons.swift",
    KOK / "CryptoHighway/Components/CryptoMarket/IntervalsSheet.swift",
    KOK / "CryptoHighway/View/Main/Market/MarketScreenViewModel.swift",
    KOK / "CryptoHighway/NewComponents/Crypto/TimeSelect.swift",
    # ⚠ İKİZ — ulaşılamaz ama ölçüldü ve kapatıldı (2026-09-15). Listeye
    #   ALINDI ki ekran bir gün diriltilirse kusur onunla birlikte dirilmesin.
    KOK / "CryptoHighway/View/Main/CryptoHighway/CryptoMarket.swift",
]

BLOK_YORUM = re.compile(r"/\*[\s\S]*?\*/")
SATIR_YORUM = re.compile(r"(^|[^:])//[^\n]*")
TS_SATIR_YORUM = re.compile(r"(^|[^:])//[^\n]*")


ONIZLEME = re.compile(r"#Preview[^{]*\{")


def yorumsuz(k: str) -> str:
    return SATIR_YORUM.sub(r"\1", BLOK_YORUM.sub("", k))


def onizlemesiz(k: str) -> str:
    """`#Preview` blokları atılır — önizleme oyuncu değildir."""
    out, i = [], 0
    while True:
        m = ONIZLEME.search(k, i)
        if not m:
            out.append(k[i:])
            break
        out.append(k[i:m.start()])
        d, j = 1, m.end()
        while j < len(k) and d > 0:
            if k[j] == "{":
                d += 1
            elif k[j] == "}":
                d -= 1
            j += 1
        i = j
    return "".join(out)


def dizi_oku(metin: str, ad: str) -> list[str] | None:
    """`ad = [ ... ]` içindeki tırnaklı dizgileri sırasıyla verir."""
    # Tip açıklaması serbest: `[String]`, `Set<String>`, `as const` …
    # ⚠ Tip açıklamasının KENDİSİ `[` taşıyabilir (`: [String]`). İlk yazımda
    #   `[^=\[]+` vardı ve tam o yüzden `static let tick: [String] = [...]`
    #   satırını OKUYAMADI — nöbet vakumdan kırmızı yandı ve sebebi söyledi.
    m = re.search(re.escape(ad) + r"\s*(?::[^=]*)?=\s*\[([^\]]*)\]", metin)
    if not m:
        return None
    return re.findall(r"['\"]([^'\"]+)['\"]", m.group(1))


ETIKET_FN = re.compile(r"func\s+displayLabel\s*\(")


def etiketsiz(k: str) -> str:
    """`displayLabel` gövdesi çıkarılır — orası ARALIK değil ETİKET üretir."""
    m = ETIKET_FN.search(k)
    if not m:
        return k
    i = k.find("{", m.end())
    if i < 0:
        return k
    d, j = 0, i
    while j < len(k):
        if k[j] == "{":
            d += 1
        elif k[j] == "}":
            d -= 1
            if d == 0:
                return k[:m.start()] + k[j + 1:]
        j += 1
    return k[:m.start()]


def sunucu_dosyasi() -> tuple[Path | None, list[str]]:
    """Var olan TÜM sunucu defterlerini okur ve AYNI ŞEYİ söylüyorlar mı bakar.

    ⚠ İLK BULUNANI DÖNMEK VAKUMDUR. Bu makinede iki kopya var (ana kasa ve
      `kusak-0` worktree'si) ve biri BAYAT olabilir; sessizce birini seçmek,
      yanlış deftere karşı "ayna tutuyor" demenin yoludur — yani bu nöbetin
      avladığı kusurun tam kendisi. Kopyalar ayrışırsa nöbet KIRMIZI yanar
      ve hangi dosyaların ayrıştığını SÖYLER.
    """
    varolan = [p for p in SUNUCU_ADAYLARI if p.exists()]
    if not varolan:
        return None, []
    okumalar = {}
    for p in varolan:
        g = yorumsuz(p.read_text(encoding="utf-8"))
        okumalar[p] = (dizi_oku(g, "const TICK_INTERVALS"),
                       dizi_oku(g, "const KNOWN_LONG_INTERVALS"))
    ilk = okumalar[varolan[0]]
    ayrisan = [str(p) for p, v in okumalar.items() if v != ilk]
    return varolan[0], ayrisan


def main() -> int:
    hatalar: list[str] = []

    # ── VAKUM · iki depo da elimizde mi ──────────────────────────────────
    sp, ayrisan = sunucu_dosyasi()
    if ayrisan:
        print("═══ PAZAR ARALIĞI AYNASI ═══")
        print()
        print("🔴 SUNUCU DEFTERİ İKİ YERDE VE AYNI ŞEYİ SÖYLEMİYOR:")
        for x in ayrisan:
            print(f"   ✕ {x}")
        print("   Hangisinin doğru olduğunu nöbet SEÇEMEZ; seçseydi yanlış")
        print("   deftere karşı 'ayna tutuyor' diyebilirdi.")
        return 1
    if sp is None:
        print("═══ PAZAR ARALIĞI AYNASI ═══")
        print()
        print("🔴 VAKUM: sunucu deposu bulunamadı — AYNA TUTULAMADI.")
        for p in SUNUCU_ADAYLARI:
            print(f"   arandı: {p}")
        print("   'Karşılaştıramadım' bir başarı DEĞİLDİR: bu nöbetin tek işi")
        print("   iki defteri yan yana koymaktır.")
        return 1
    if not IOS.exists():
        print(f"🔴 VAKUM: {IOS.name} yok — tek kaynak kaybolmuş.")
        return 1

    sg = yorumsuz(sp.read_text(encoding="utf-8"))
    ig = yorumsuz(IOS.read_text(encoding="utf-8"))

    s_tick = dizi_oku(sg, "const TICK_INTERVALS")
    s_uzun = dizi_oku(sg, "const KNOWN_LONG_INTERVALS")
    i_tick = dizi_oku(ig, "static let tick")
    i_uzun = dizi_oku(ig, "static let uzun")
    i_vars = dizi_oku(ig, "static let varsayilan")

    if not s_tick or not s_uzun:
        print("🔴 VAKUM: sunucu dosyasından aralık okunamadı — kalıp çürümüş.")
        print(f"   TICK_INTERVALS={s_tick} · KNOWN_LONG_INTERVALS={s_uzun}")
        return 1
    if not i_tick or not i_uzun or not i_vars:
        print("🔴 VAKUM: iOS tek kaynağından aralık okunamadı.")
        return 1

    i_bilinen = i_tick + i_uzun

    # ── Y1 · tick aynası, SIRA DAHİL ─────────────────────────────────────
    if i_tick != s_tick:
        hatalar.append(f"Y1 tick aynası bozuk — sunucu {s_tick} · iOS {i_tick}")

    # ── Y2 · uzun küme alt küme mi ───────────────────────────────────────
    fazla = [x for x in i_uzun if x not in s_uzun]
    if fazla:
        hatalar.append(f"Y2 sunucunun BİLMEDİĞİ uzun aralık ekranda: {fazla}")

    # ── Y3 · varsayılan bilinen mi ───────────────────────────────────────
    kacak = [x for x in i_vars if x not in i_bilinen]
    if kacak:
        hatalar.append(f"Y3 varsayılan seçimde bilinmeyen aralık: {kacak}")

    # ── Y5 · 1Y ekranda olmamalı ─────────────────────────────────────────
    if "1Y" in i_bilinen:
        hatalar.append("Y5 `1Y` ekranda — `ALL` ile AYNI veriyi döner (365 gün kırpması)")

    # ── Y4 · tüketiciler elle liste yazmıyor ─────────────────────────────
    for p in TUKETICILER:
        if not p.exists():
            hatalar.append(f"Y4 tüketici dosya yok: {p.name}")
            continue
        g = onizlemesiz(yorumsuz(p.read_text(encoding="utf-8")))
        if "MarketIntervals" not in g:
            hatalar.append(f"Y4 {p.name} tek kaynağı okumuyor")
        # ⚠ GENİŞ TARAMA — dosyadaki HER aralık biçimli dizge. `= [...]` ile
        #   daraltmayı denedim ve bir DELİK açtığını ölçtüm: `TimeSelect`in
        #   süzgeç listesi `{ [...].contains($0) }` biçiminde, yani `=` yok.
        #   Geniş taranır, TEK istisna adıyla yazılır:
        #
        #   `displayLabel` gövdesi — orada dönen şey bir SUNUCU ARALIĞI değil
        #   bir EKRAN ETİKETİdir (`case "7D": return "1W"`; sunucuya giden
        #   hâlâ "7D", yalnız yazan kelime değişir). Bu, muafiyet değil TİP
        #   ayrımıdır: etiket ile aralık aynı şey değildir.
        #   (`#Preview` zaten yukarıda atıldı — önizleme oyuncu değildir.)
        for aralik in re.findall(r'"(\d+[smhdwDWMY]|ALL)"', etiketsiz(g)):
            if aralik not in i_bilinen:
                hatalar.append(
                    f"Y4 {p.name} elle yazılmış BİLİNMEYEN aralık: \"{aralik}\"")

    # ── VAKUM · bilinen bir karşılıksız aralığı yakalar mı ───────────────
    if "5m" in s_tick + s_uzun:
        hatalar.append("VAKUM: `5m` sunucu kümesinde görünüyor — okuma yanlış.")

    print("═══ PAZAR ARALIĞI AYNASI ═══")
    print()
    print(f"   sunucu defteri : {sp}")
    print(f"   okunan kopya   : {len([p for p in SUNUCU_ADAYLARI if p.exists()])} "
          f"(hepsi aynı şeyi söylüyor)")
    print(f"   sunucu tick    : {s_tick}")
    print(f"   sunucu uzun    : {s_uzun}")
    print(f"   iOS bilinen    : {i_bilinen}")
    print(f"   iOS varsayılan : {i_vars}")
    print()

    if hatalar:
        print(f"🔴 AYNA TUTMUYOR — {len(hatalar)} ihlal:")
        for h in hatalar:
            print(f"   ✕ {h}")
        print()
        print("   Ekranın sunduğu her aralık sunucuda KARŞILIĞI OLAN bir")
        print("   aralıktır. Karşılıksız aralık sessizce 1 günlük grafiğe")
        print("   düşer: düğme bir şey der, ekran başka bir şey gösterir.")
        return 1

    print("🟢 AYNA TUTUYOR — ekranın sunduğu her aralığın sunucuda karşılığı var.")
    return 0


sys.exit(main())
