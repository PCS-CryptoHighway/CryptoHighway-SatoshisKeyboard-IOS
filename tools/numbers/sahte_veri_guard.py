#!/usr/bin/env python3
"""
SAHTE VERİ MAKETİ — uydurma satır, ölçülmüş gerçeğin yerinde (A6, 2026-09-15).

═══ ALET SÖZLEŞMESİ (AUTHENTICITY-KATMAN-0 §3) ═════════════════════════════

① NE ARIYOR — İKİ İMZA
   ① **TEKRARLI BOŞ SATIR**: `ForEach(0..<N)` ya da `ForEach(1...N)` ve gövde
      **indeksi HİÇ kullanmıyor** ⇒ N tane BİRBİRİNİN AYNI satır çizilir.
      Bu bir liste değil, liste TAKLİDİDİR.
   ② **PİYASA GÖRÜNÜMLÜ SABİT DİZİ**: `["…"]` biçiminde literal dizi ve
      elemanları CANLI VERİ kılığında — `$`, `%`, `/USDT`, ondalık sayı.
      Bilinen vaka: `CryptoHighwayHome` → `"P1X / USDT = 1 USDT"` × 15.

② NEREDE ARIYOR
   `CryptoHighway/**.swift` TAMAMI. ARAMADIĞI yer: `#Preview` blokları
   (önizleme oyuncu değildir) ve yorumlar.

③ NASIL YANILIR — adıyla, gizlemeden
   · **Menü/sekme/ön ayar dizileri SAHTE DEĞİLDİR** (`["Favorites","New"]`,
     `["S","A","B","C"]`). Ayrım: sahte veri, ÖLÇÜLMÜŞ bir gerçeğin yerini
     doldurur; menü etiketi bir gerçeği taklit etmez.
     ⇒ Bu yüzden ② imzası YALNIZ piyasa görünümlü elemanlarda tetiklenir.
   · `ForEach(0..<N)` bir IZGARA/İSKELET çiziyorsa (yükleme parıltısı,
     boş hücre) sahte veri DEĞİLDİR — ama gövdesi metin/sayı taşıyorsa
     ayrım kaybolur. ⇒ Gövdede `Text(` ARANIR; yoksa aday sayılmaz.
   · Dizi bir SUNUCU cevabından türetilmişse literal olmaz ⇒ KAÇMAZ.
   · **KAÇAR**: sahte veriyi bir ViewModel'de üretip `@Published` ile veren
     kod. Bilinçli sınır; o hâl "veri kaynağı" ekseninde ölçülür.

④ VAKUM SINAVI
   Bilinen kusuru YAKALAR (bilinen iki kalıp) + masum örnekte SUSAR
   (menü dizisi · indeks kullanan ForEach · iskelet). Ağaç küçükse kırmızı.

⑤ SINIFLANDIRMA
   Her isabet ADAYDIR. Dosya gezinme grafiğinde DEĞİLSE 🟡 diriliş borcu;
   ulaşılabilirse 🔴 canlı ihlal. Mandal aşağıda, gerekçesiyle.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
AGAC = KOK / "CryptoHighway"

BLOK_YORUM = re.compile(r"/\*[\s\S]*?\*/")
SATIR_YORUM = re.compile(r"(^|[^:])//[^\n]*")
ONIZLEME = re.compile(r"#Preview[^{]*\{")

# 🔴 MANDAL — ÖLÇÜLDÜ (2026-09-15). SIFIR DEĞİL ve bunu yazmak dürüstlüktür.
#
# Tek aday: `CryptoHighwayHome` — `ForEach(0..<15)` ile BİRBİRİNİN AYNI
# 15 satır çiziyor, hepsi `"P1X / USDT = 1 USDT"`. Bu bir liste değil,
# liste TAKLİDİDİR; oyuncu onu piyasa verisi sanardı.
#
# Ama ULAŞAMAZ: ekran deponun hiçbir yerinden çağrılmıyar — tek örnekleme
# kendi `#Preview`ında. ⇒ GEREK-0065 gereği 🔴 canlı ihlal DEĞİL,
# 🟡 DİRİLİŞ BORCU.
#
# ⚠ MANDAL BU BORCU SAKLAMAZ: aşağıdaki `ulasilabilir_mi()` her adayın
#   ekranını AYRICA ölçer. Ekran diriltilirse (dışarıdan tek çağrı yeter)
#   sayı 1 kalsa bile nöbet KIRMIZI yanar. Diriliş bedeli ÖNCE ödenir.
TABAN = 1

# Piyasa görünümlü eleman — canlı veri kılığı.
# ⚠ RAKAM ŞART — ÖLÇÜLDÜ, sonra daraltıldı.
#   İlk yazımda yalnız `USDT` geçmesi yetiyordu ve iki MASUM diziyi sahte
#   sandı: `SymbolFormatting.quotes` (sembol AYRIŞTIRMA sözlüğü) ve
#   `SymbolSearchViewModel.supportedSymbols` (BTC/ETH/SOL — GERÇEK kapsam,
#   sunucudaki SYMBOL_TO_COINGECKO ile aynı).
#   AYRIM: sahte veri bir DEĞER taklit eder, bir KİMLİK değil. Değerde
#   rakam vardır; sembol/kod listesinde yoktur.
PIYASA_GORUNUMU = re.compile(
    r"\$\s*\d"                    # $1,024.50
    r"|\d+\s*%"                    # +2.34%
    r"|\d[\d,]*\.\d"              # ondalık tutar
    r"|\d+\s*[A-Z]{3,5}\b"        # "1 USDT" — miktar + para birimi
)


def yorumsuz(k: str) -> str:
    return SATIR_YORUM.sub(r"\1", BLOK_YORUM.sub("", k))


def onizlemesiz(k: str) -> str:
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


def govde_al(k: str, bas: int) -> str:
    """`{` den dengeli `}` ye kadar."""
    i = k.find("{", bas)
    if i < 0:
        return ""
    d, j = 0, i
    while j < len(k):
        if k[j] == "{":
            d += 1
        elif k[j] == "}":
            d -= 1
            if d == 0:
                return k[i:j + 1]
        j += 1
    return k[i:]


# ── İMZA ① · tekrarlı boş satır ──────────────────────────────────────────
# 🔴 `\)` DEĞİL `[^)]*\)`.
#    İlk yazımda burada `\s*\)` vardı ve bilinen kusuru KAÇIRDI:
#    gerçek satır `ForEach(0..<15, id: \.self) {` biçiminde. Vakum sınavım
#    kendi kalıbımın kopyasını sınadığı için YEŞİL yandı — alet kendini
#    ölçtü, gerçeği değil. Düzeltme aşağıda: vakum artık GERÇEK dosyadan
#    okur (bkz. `vakum()`), uydurma örnekten değil.
TEKRAR = re.compile(r"ForEach\s*\(\s*(\d+)\s*\.\.[.<]\s*(\d+)\s*[^)]*\)\s*\{\s*(\w+)?")


def imza1(g: str, rel: str) -> list[str]:
    bulgu = []
    for m in TEKRAR.finditer(g):
        bas, son = int(m.group(1)), int(m.group(2))
        n = son - bas
        if n < 3:            # 1-2 satır bir liste taklidi değildir
            continue
        degisken = m.group(3)
        govde = govde_al(g, m.start())
        if "Text(" not in govde:      # iskelet/ızgara → sahte veri değil
            continue
        # İndeks gövdede KULLANILIYOR mu? Kullanılmıyorsa N aynı satır.
        kullanim = bool(degisken) and len(re.findall(r"\b" + re.escape(degisken) + r"\b", govde)) > 1
        if not kullanim:
            satir = g[:m.start()].count("\n") + 1
            bulgu.append(f"{rel}:{satir}  `ForEach({bas}..<{son})` — {n} AYNI satır, indeks kullanılmıyor")
    return bulgu


# ── İMZA ② · piyasa görünümlü sabit dizi ─────────────────────────────────
DIZI = re.compile(r"=\s*\[\s*((?:\"[^\"]*\"\s*,?\s*){2,})\]")


def imza2(g: str, rel: str) -> list[str]:
    bulgu = []
    for m in DIZI.finditer(g):
        icerik = m.group(1)
        if not PIYASA_GORUNUMU.search(icerik):
            continue
        satir = g[:m.start()].count("\n") + 1
        ornek = icerik.strip().replace("\n", " ")[:60]
        bulgu.append(f"{rel}:{satir}  piyasa görünümlü sabit dizi — {ornek}…")
    return bulgu


# 🔴 BİLİNEN KUSURUN GERÇEK ADRESİ.
# Vakum sınavı UYDURMA örnek üzerinde koşarsa aletin kendi kopyasını
# sınar ve HER ZAMAN yeşil yanar. Bu yüzden çıpa DOSYADIR.
BILINEN = AGAC / "View/Main/CryptoHighway/CryptoHighwayHome.swift"


TIP_ADI = re.compile(r"^\s*(?:public\s+|internal\s+)?struct\s+(\w+)\s*:\s*View\b", re.M)


def ulasilabilir_mi(p: Path, hepsi: list[Path]) -> bool:
    """Bu dosyadaki View tipi, KENDİ dosyası dışında bir yerde örnekleniyor mu?

    `#Preview` sayılmaz — önizleme oyuncu değildir. Bulunamazsa ekran
    gezinme grafiğinde yok demektir (GEREK-0065).
    """
    adlar = TIP_ADI.findall(p.read_text(encoding="utf-8"))
    if not adlar:
        return True          # tip adı okunamadıysa GÜVENLİ taraf: ulaşılabilir say
    for q in hepsi:
        if q == p:
            continue
        g = onizlemesiz(yorumsuz(q.read_text(encoding="utf-8")))
        for ad in adlar:
            if re.search(r"\b" + re.escape(ad) + r"\s*\(", g):
                return True
    return False


def vakum() -> list[str]:
    h = []

    # V1 — BİLİNEN KUSURU, GERÇEK DOSYADAN, YAKALIYOR MU?
    if BILINEN.exists():
        g = onizlemesiz(yorumsuz(BILINEN.read_text(encoding="utf-8")))
        if not imza1(g, "vakum"):
            h.append(
                "VAKUM: bilinen 15 tekrarlı maketi GERÇEK dosyada yakalamıyor "
                f"({BILINEN.name}) — kalıp gerçeğe değil kendine uyuyor."
            )
    # Dosya yoksa kusur kaldırılmış olabilir; bu bir hata değil, ama SÖYLENİR.

    # V2 — değer taklidini yakalar mı?
    for ornek in ('"P1X / USDT = 1 USDT"', '"$1,024.50"', '"+2.34%"'):
        if not PIYASA_GORUNUMU.search(ornek):
            h.append(f"VAKUM: değer taklidini yakalamıyor — {ornek}")

    # V3 — masum örnekte SUSAR mı? (üçü de bu depodan ÖLÇÜLDÜ)
    for ornek, neden in (
        ('"Favorites", "New"', "menü dizisi"),
        ('"S", "A", "B", "C"', "kuşak harfleri"),
        ('"USDT", "USDC", "BUSD"', "quote sözlüğü — SymbolFormatting"),
        ('"BTCUSDT", "ETHUSDT", "SOLUSDT"', "gerçek kapsam — SymbolSearchViewModel"),
        ('"1H", "4H", "1D", "1W"', "zaman düğmeleri"),
    ):
        if PIYASA_GORUNUMU.search(ornek):
            h.append(f"VAKUM: masum diziyi piyasa sanıyor ({neden}) — fazla geniş.")
    return h


def main() -> int:
    vh = vakum()
    if vh:
        print("🔴 VAKUM SINAVI DÜŞTÜ — alet kendi kusurunu ölçemiyor:")
        for x in vh:
            print(f"   ✕ {x}")
        return 1

    dosyalar = sorted(AGAC.rglob("*.swift"))
    if len(dosyalar) < 400:
        print(f"🔴 VAKUM: yalnız {len(dosyalar)} dosya — kök yanlış olabilir.")
        return 1

    bulgular: list[str] = []
    canli: list[str] = []
    for p in dosyalar:
        g = onizlemesiz(yorumsuz(p.read_text(encoding="utf-8")))
        rel = str(p.relative_to(KOK))
        yeni = imza1(g, rel) + imza2(g, rel)
        if yeni and ulasilabilir_mi(p, dosyalar):
            canli += yeni
        bulgular += yeni

    print("═══ SAHTE VERİ MAKETİ (A6) ═══")
    print()
    print(f"   taranan dosya : {len(dosyalar)}")
    print(f"   aday          : {len(bulgular)}   (mandal {TABAN})")
    print(f"   🔴 ulaşılan   : {len(canli)}   (mandal 0 — pazarlık yok)")
    if not BILINEN.exists():
        print()
        print("   ⚠ VAKUM ÇIPASI DÜŞTÜ: bilinen kusur dosyası artık yok.")
        print("     Sınav hâlâ koşuyor ama GERÇEK bir kusura karşı DEĞİL;")
        print("     yeni bir çıpa seçilmeli (KATMAN-0 §6).")
    print()
    for b in bulgular[:25]:
        print(f"   🔎 {b}")
    if len(bulgular) > 25:
        print(f"   … ve {len(bulgular) - 25} tane daha")

    if canli:
        print("\n🔴 CANLI SAHTE VERİ — oyuncunun ULAŞTIĞI yüzeyde maket:")
        for x in canli:
            print(f"   ✕ {x}")
        print("   Bu mandalla korunmaz: ulaşılabilir maket her zaman ihlaldir.")
        return 1

    if len(bulgular) > TABAN:
        print(f"\n🔴 SAHTE VERİ MANDALI KIRILDI — {TABAN} → {len(bulgular)}.")
        print("   Uydurma satır, ölçülmüş gerçeğin yerini doldurur; oyuncu onu")
        print("   veri sanır. Her aday SINIFLANDIRILIR: ulaşılamaz yüzeyse")
        print("   🟡 diriliş borcu, ulaşılabilirse 🔴 canlı ihlal.")
        return 1

    if TABAN == 0:
        print("\n🟢 SAHTE VERİ ADAYI YOK.")
    else:
        print(f"\n🟢 MANDAL TUTUYOR — aday {len(bulgular)} ≤ {TABAN} · ulaşılan 0")
        print(f"   ⚠ BU 'SIFIR' DEĞİL: {len(bulgular)} maket GERÇEKTEN var,")
        print("     hepsi ULAŞILAMAZ yüzeyde (🟡 diriliş borcu).")
    return 0


sys.exit(main())
