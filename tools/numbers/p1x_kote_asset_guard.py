#!/usr/bin/env python3
"""
P1X KOTE VARLIĞI — emeğin parası kendi pazarında geçer (2026-09-09)

═══ KAPATILAN SESSİZ KAYIP ══════════════════════════════════════════════════
Sunucu 2026-04-11'de (`a30a24c` "P1xelcrafts RPG Refactor") pazar enum'unu
göç ettirdi:

    TradeQuoteAsset { USD, ITEM }   →   NetworkQuoteAsset { P1X, ITEM }

ve aynı commit'te `quoteItemName`i `'USD'` yerine `'P1X'` göndermeye başladı.
(Ölçüm: canlı yerel DB'de `pg_enum` = P1X|ITEM — şema iddiası değil, TİP.)

iOS bu göçü YAPMADI ve **beş ay boyunca hiçbir şey kırmızı yanmadı**, çünkü
`PairData.quoteAsset` tipsiz bir `String`ti: enum olsaydı decode PATLARDI.
Tipsizlik denetlemedi, SUSTURDU.

Bedeli para yolundaydı ve oyuncuya SÖYLENMEDEN alınıyordu:
  · P1X sekmesi (`SelectPairSheet` case 2) HER ZAMAN BOŞ — kardeşi "ITEM"
    çalışıyordu: ASİMETRİK İKİZ, kusurun en sinsi hâli.
  · Limit alım kotası SIFIR — MAX/%75/%50 → 0, üstelik `clampNumpad`
    oyuncunun YAZDIĞI miktarı sessizce 0'a eziyordu.
  · Cüzdan satırı iki kartta da 0 yazıyordu (alım ve satış modu = İKİZ).

═══ YASALAR (bu nöbetin denetlediği) ════════════════════════════════════════
YASA-1 · GEÇİT TEKTİR VE İKİ KODU DA KABUL EDER
    `P1XSymbol.softCurrencyCodes` = {"P1X","USD"} ve `isSoftCurrency`
    gövdesi bu kümeyi KULLANIR. "USD"yi atmak tek yönlü bir kapanıştır:
    prod DB'nin P1X taşıdığı ÖLÇÜLMEDİ (kanıt commit atalığı + lokal enum
    + seed'dir), bilinmeyeni "yok" saymak yeni bir sessiz kayıp doğurur.
    Geçidi `return false`a park etmek de bu yasayı kırar.

YASA-2 · HAM MANDAL YOK
    `quoteAsset` / `quoteItemName` — ve bunlardan TÜREYEN yerel bağlar —
    ham `"USD"` / `"P1X"` literaliyle KARŞILAŞTIRILAMAZ. Karşılaştıran her
    yüzey `P1XSymbol.isSoftCurrency` geçidinden geçer. (Mühür kapsamı
    TİPTİR: her dosyada ayrı `== "P1X"` yazmak kimsenin vermediği bir aftır.)

YASA-3 · P1X SEKMESİ P1X ÇİFTLERİNİ SÜZER
    `SelectPairSheet.tabs` dizisindeki P1X sekmesinin İNDEKSİ türetilir
    (elle yazılmaz) ve o `case` bloğu geçitten geçmek ZORUNDADIR; kardeş
    "ITEM" bloğu da kendi literalini korumak zorundadır. Asimetrik ikiz
    bir daha sessizce doğmasın.

YASA-4 · İKİZ FETCH — İKİSİ BİRDEN
    `pair.quoteItemId` bağlayan HER `if` geçidin DEĞİLİNİ taşır ve bunlardan
    en az İKİ tane vardır (`NewTerminalView`: onAppear yolu + pair seçimi).
    ⚠ Bu yasa bir kaçaktan doğdu: düzeltmenin ilk turunda toplu değiştirme
    ikizin yalnız birine değdi — öteki GİRİNTİSİYLE saklanmıştı.

YASA-5 · CÜZDAN İKİZİ
    `usdBalance` basan dalların geçit mandalı taşıyanı ≥ 2 (alım kartı +
    satış kartı). Birini kapatıp ötekini bırakmak bu turun ana riskiydi.

YASA-6 · MUAFİYET TİPE BAĞLANIR, DOSYAYA DEĞİL
    İki komşu hat KASTEN kapsam dışıdır ve dosya adıyla değil İFADE
    BİÇİMİYLE ayrılır:
      · `item.currency` hattı (mağaza/kervan) — başka veri kaynağı
      · kripto sembol hattı (`hasSuffix`/`hasPrefix`/`replacingOccurrences`,
        BTCUSD/USDT) — gerçek piyasa verisi, bu kusurla ilgisiz
    Sınıflandırılamayan bir KARŞILAŞTIRMA görülürse nöbet KIRILIR: yeni bir
    hat, sessizce muaf olmaktansa gürültüyle sınıflandırılsın.

YASA-7 · VAKUM DALI AYRI
    `exit 0` yalan söyleyebilir. Taranan dosya sayısı, aday literal sayısı
    ve geçit çağrısı sayısı TABANLARIN altına düşerse nöbet KIRILIR — ve
    yorum ayıklamanın GERÇEKTEN çalıştığı, ham/ayıklanmış farkıyla kanıtlanır
    (bu dosyaların yorumları kusuru ANLATIRKEN "USD" kelimesini alıntılıyor;
    varlık sorgusu yapan bir nöbet kendi belgesini yakalardı).

═══ 🔴 NEDEN "USD GEÇİYOR MU" DİYE SORMUYOR ════════════════════════════════
[[feedback_varlik_sorgusu_kordur]]: *"X dosyada geçiyor mu"* biçimindeki her
metin nöbeti SÜSTÜR. Doğru soru **kaç kez · nerede · HANGİ ROLLE**. Bu nöbet
her literali ROLÜNE ayırır — KARŞILAŞTIRMA mı, GÖSTERİM mi — ve yalnız
karşılaştırma rolünü denetler. Emsal: `TerminalCashCardInfo` önizlemesindeki
`quoteAsset: "P1X"` bir DEĞERdir, ihlal değil; kontrol örneği tam olarak onu
sınar.

═══ MUTASYON KANITI (2026-09-09) ═══════════════════════════════════════════
Her mutasyon ÖNCE derlendi (`swiftc -parse`; P1XSymbol'dekiler ayrıca tam
`swiftc -typecheck` ile) — derlenmeyen mutasyon kanıt değildir.

  MP1 SelectPairSheet case 2 → `contains("ITEM")`      → 🔴 YASA-3
  MP2 softCurrencyCodes → ["P1X"] (geri uyum atılır)   → 🔴 YASA-1
  MP3 NewTerminalViewModel kotası → `== "USD"`         → 🔴 YASA-2
  MP4 NewTerminalView ikizin BİRİ → `!= "USD"`         → 🔴 YASA-2 + YASA-4
  MP5 TerminalCashCard cüzdan mandalı → `== "USD"`     → 🔴 YASA-2 + YASA-5
  MP6 isSoftCurrency → `return false` (park)           → 🔴 YASA-1
  MK1 KONTROL · yorum içine `pair.quoteAsset == "USD"` → 🟢 KALMALI
  MK2 KONTROL · önizleme değeri `quoteAsset: "USD"`    → 🟢 KALMALI (rol)

🔴 MP5 İLK TURDA YASA-5'İ KIRMADI ve bu kayda geçer: yasa o an bir SAYIydı
("geçitli cüzdan dalı ≥ 2") ve geçitli ÜÇÜNCÜ bir dal (limit-alım kotası)
kaybı emmişti — sayı tabanın üstünde kaldı. Yasa yeniden yazıldı: artık her
kote-koşullu cüzdan dalı TEK TEK sınanıyor (sayı yalnız vakum dalı olarak
kaldı). *Bir eşiğin altına düşmemek, kapının kapalı olması demek değildir.*
"""
from __future__ import annotations

import pathlib
import re
import sys

KOK = pathlib.Path(__file__).resolve().parents[2]
sys.path.insert(0, str(KOK / "tools" / "ortak"))
from kaynak import yorumsuz  # noqa: E402

SWIFT_KOK = KOK / "CryptoHighway"
GECIT_DOSYA = SWIFT_KOK / "Extensions&Enums" / "P1XSymbol.swift"
SEKME_DOSYA = SWIFT_KOK / "NewComponents" / "Sheets" / "SelectPairSheet.swift"
FETCH_DOSYA = SWIFT_KOK / "View" / "Main" / "Terminal" / "NewTerminalView.swift"

# Yumuşak para KODLARI — geçidin kendi kümesiyle aynı olmalı (YASA-1 sınar).
YUMUSAK = {"USD", "P1X"}
GECIT = "P1XSymbol.isSoftCurrency"

# Çekirdek jetonlar: kote varlığını TAŞIYAN alanlar.
TOHUM = {"quoteAsset", "quoteItemName"}

# TİP muafiyetleri (dosya adı DEĞİL, ifade biçimi).
MUAF_ITEM_JETON = "currency"
MUAF_SEMBOL_OP = {"hasSuffix", "hasPrefix", "replacingOccurrences", "starts"}
MUAF_SEMBOL_JETON = {"symbol", "symbols", "sym", "coin", "ticker", "pairName"}

# VAKUM TABANLARI — ölçüldü 2026-09-09 (iddia değil, o günün sayımı):
#   618 swift dosyası · ham 86 literal → yorum ayıklanınca 51 aday ·
#   11 geçit çağrısı · sınıflar: GOSTERIM 28 · MUAF-ITEM 11 · MUAF-SEMBOL 12
# Tabanlar ölçümün ALTINDA tutulur: taban bir hedef değil, bir DİP alarmıdır.
TABAN_DOSYA = 150
TABAN_ADAY = 25
TABAN_GECIT = 10
TABAN_CUZDAN_IKIZ = 2

DEVAM_OP = ("=", "?", ":", ",", "+", "&&", "||", "??", "(", "[", ".")
DEVAM_BAS = ("?", ":", ".", "+", "&&", "||", "??", ")", "]", ",")


def swift_dosyalari() -> list[pathlib.Path]:
    return [
        f
        for f in sorted(SWIFT_KOK.rglob("*.swift"))
        if "/build/" not in str(f) and "/DerivedData/" not in str(f)
    ]


# ── Kote TAŞIYICILARI: `assetToShow` gibi türev bağlar ──────────────────────
def tasiyicilar(kod: str) -> set[str]:
    """`quoteAsset`/`quoteItemName`den TÜREYEN yerel bağların adları.

    Kusurun iki kalemi (`assetToShow`) alanı doğrudan değil bir yerel bağ
    üzerinden karşılaştırıyordu. Yalnız alan adını arayan bir nöbet o ikisini
    GÖREMEZDİ — bu yüzden bağ, sabit noktaya kadar izlenir.
    """
    satirlar = kod.split("\n")
    tasiyici: set[str] = set()
    for _ in range(4):  # sabit nokta (taşıyıcıdan taşıyıcı doğabilir)
        onceki = len(tasiyici)
        for i, satir in enumerate(satirlar):
            m = re.search(r"\b(?:let|var)\s+([A-Za-z_]\w*)", satir)
            if not m:
                continue
            ad = m.group(1)
            if ad in tasiyici:
                continue
            if ad in TOHUM:
                tasiyici.add(ad)
                continue
            govde = _bag_govdesi(satirlar, i)
            jetonlar = set(re.findall(r"[A-Za-z_]\w*", govde))
            if jetonlar & (TOHUM | tasiyici):
                tasiyici.add(ad)
        if len(tasiyici) == onceki:
            break
    return tasiyici


def _bag_govdesi(satirlar: list[str], i: int, azami: int = 20) -> str:
    """Bir bağın gövdesi: çok satırlı ternary ve hesaplanan özellik dahil."""
    ilk = satirlar[i]
    parca = [ilk]
    if ilk.rstrip().endswith("{"):  # hesaplanan özellik → süslü denge
        derinlik = ilk.count("{") - ilk.count("}")
        j = i + 1
        while j < len(satirlar) and derinlik > 0 and j - i < azami:
            parca.append(satirlar[j])
            derinlik += satirlar[j].count("{") - satirlar[j].count("}")
            j += 1
        return "\n".join(parca)

    j = i + 1
    while j < len(satirlar) and j - i < 8:
        onceki = parca[-1].rstrip()
        sonraki = satirlar[j].strip()
        if not sonraki:
            break
        devam = onceki.endswith(DEVAM_OP) or sonraki.startswith(DEVAM_BAS)
        if not devam:
            break
        parca.append(satirlar[j])
        j += 1
    return "\n".join(parca)


# ── ROL: karşılaştırma mı, gösterim mi ─────────────────────────────────────
OP_ESLE = [
    (re.compile(r"(==|!=)\s*$"), "KARSILASTIRMA"),
    (re.compile(r"\.(contains|hasSuffix|hasPrefix|starts)\s*\(\s*(?:with:\s*)?$"), "CAGRI"),
    (re.compile(r"\breplacingOccurrences\s*\(\s*of:\s*$"), "CAGRI"),
    # 🔴 BU SATIR BİR TUR BOYUNCA ÖLÜ KODDU (2026-09-10, çürütme turu buldu).
    # Deseni `\bcase\s+$` idi ve `tara()` onu `.rstrip()` edilmiş `sol`a
    # uyguluyor — yani sağda ASLA boşluk kalmıyor, `\s+$` hiç eşleşmiyordu.
    # Kural yazılıydı, adı vardı, karnede görünüyordu ve HİÇ ISIRMIYORDU.
    # Bir kapının var olması, koştuğu anlamına gelmez.
    # ⚠ `\s*$` yanlış alarm üretmiyor: depodaki 336 `case "literal":` satırı
    # ölçüldü — `case usd = "USD"` (enum rawValue) ve `case .usd: return "USD"`
    # solları `=` / `return` ile bittiği için GOSTERIM rolünde kalıyor.
    (re.compile(r"\bcase\s*$"), "KARSILASTIRMA"),
]


def rol_ve_alici(sol: str) -> tuple[str, str, set[str]]:
    """Literalin SOLUNA bakarak rolü, operatör adını ve alıcı jetonlarını ver."""
    for desen, rol in OP_ESLE:
        m = desen.search(sol)
        if not m:
            continue
        op = m.group(1) if m.lastindex else ""
        if desen.pattern.startswith(r"\breplacingOccurrences"):
            op = "replacingOccurrences"
        kalan = sol[: m.start()]
        kuyruk = kalan[-90:]
        jetonlar = set(re.findall(r"[A-Za-z_]\w*", kuyruk))
        return rol, op, jetonlar
    return "GOSTERIM", "", set()


def sinifla(rol: str, op: str, jetonlar: set[str], tasiyici: set[str]) -> str:
    if jetonlar & (TOHUM | tasiyici):
        return "KOTE"          # denetlenir
    if rol == "GOSTERIM":
        return "GOSTERIM"      # değer/argüman — ihlal DEĞİL
    if any(MUAF_ITEM_JETON in j.lower() for j in jetonlar):
        return "MUAF-ITEM"
    if op in MUAF_SEMBOL_OP:
        return "MUAF-SEMBOL-BICIM"
    if jetonlar & MUAF_SEMBOL_JETON or any(
        "symbol" in j.lower() or "coin" in j.lower() for j in jetonlar
    ):
        return "MUAF-KRIPTO"
    return "SINIFLANDIRILMAMIS"


LITERAL = re.compile(r'"([A-Za-z0-9]{2,6})"')


def tara() -> dict:
    bulgu = {"KOTE": [], "SINIFLANDIRILMAMIS": [], "sayim": {}, "ham": 0, "ayik": 0}
    dosyalar = swift_dosyalari()
    gecit_cagri = 0
    for f in dosyalar:
        ham = f.read_text(encoding="utf-8", errors="replace")
        kod = yorumsuz(ham)
        bulgu["ham"] += sum(
            1 for m in LITERAL.finditer(ham) if m.group(1).upper() in YUMUSAK
        )
        gecit_cagri += kod.count(GECIT + "(")
        satir_bas = [0]
        for ch in kod:
            satir_bas.append(satir_bas[-1] + (1 if ch == "\n" else 0))
        for m in LITERAL.finditer(kod):
            if m.group(1).upper() not in YUMUSAK:
                continue
            bulgu["ayik"] += 1
            sol = kod[max(0, m.start() - 200) : m.start()].rstrip()
            rol, op, jetonlar = rol_ve_alici(sol)
            sinif = sinifla(rol, op, jetonlar, tasiyicilar(kod))
            bulgu["sayim"][sinif] = bulgu["sayim"].get(sinif, 0) + 1
            if sinif in ("KOTE", "SINIFLANDIRILMAMIS"):
                satir = kod[: m.start()].count("\n") + 1
                metin = kod.split("\n")[satir - 1].strip()[:120]
                bulgu[sinif].append(f"{f.relative_to(KOK)}:{satir}: {metin}")
    bulgu["dosya"] = len(dosyalar)
    bulgu["gecit"] = gecit_cagri
    return bulgu


# ── YASA-1: geçit ──────────────────────────────────────────────────────────
def yasa1() -> list[str]:
    hata = []
    kod = yorumsuz(GECIT_DOSYA.read_text(encoding="utf-8"))
    m = re.search(r"softCurrencyCodes\s*:\s*Set<String>\s*=\s*\[([^\]]*)\]", kod)
    if not m:
        return ["YASA-1: `softCurrencyCodes` kümesi BULUNAMADI (geçit yok/taşındı)"]
    kumeler = {x.strip().strip('"').upper() for x in m.group(1).split(",") if x.strip()}
    if kumeler != YUMUSAK:
        hata.append(
            f"YASA-1: softCurrencyCodes = {sorted(kumeler)} — beklenen {sorted(YUMUSAK)}. "
            "'USD'yi atmak göç öncesi kaydı sessizce eşya sayar (tek yönlü kapanış)."
        )
    g = re.search(r"static func isSoftCurrency\([^)]*\)\s*->\s*Bool\s*\{(.*?)\n    \}", kod, re.S)
    if not g:
        hata.append("YASA-1: `isSoftCurrency` gövdesi bulunamadı")
    elif "softCurrencyCodes.contains" not in g.group(1):
        hata.append(
            "YASA-1: `isSoftCurrency` artık `softCurrencyCodes.contains` kullanmıyor "
            "(sabite park edilmiş olabilir) — geçit körelmiş"
        )
    return hata


# ── YASA-3: P1X sekmesi ────────────────────────────────────────────────────
def _case_bloklari(kod: str) -> dict[int, str]:
    m = re.search(r"var filteredPairs:\s*\[PairData\]\s*\{(.*?)\n    \}", kod, re.S)
    if not m:
        return {}
    govde = m.group(1)
    parcalar = re.split(r"\n\s*(?=case\s+\d+:|default:)", govde)
    bloklar = {}
    for p in parcalar:
        c = re.match(r"\s*case\s+(\d+):", p)
        if c:
            bloklar[int(c.group(1))] = p
    return bloklar


def yasa3() -> list[str]:
    hata = []
    kod = yorumsuz(SEKME_DOSYA.read_text(encoding="utf-8"))
    m = re.search(r"\blet\s+tabs\s*=\s*\[([^\]]*)\]", kod)
    if not m:
        return ["YASA-3: `tabs` dizisi bulunamadı (sekme indeksi TÜRETİLEMEDİ)"]
    ogeler = [x.strip() for x in m.group(1).split(",")]
    p1x_i = next(
        # dalga-8 (2026-10-03, h.34): yumuşak para sekmesinin etiketi "$" →
        # `P1XSymbol.isaret`; eski iki biçim de tanınır (indeks yine türetilir).
        (i for i, o in enumerate(ogeler) if o in ("P1XSymbol.code", '"P1X"', "P1XSymbol.isaret")), None
    )
    item_i = next((i for i, o in enumerate(ogeler) if o.strip('"').upper() == "ITEM"), None)
    if p1x_i is None or item_i is None:
        return [f"YASA-3: sekme indeksleri türetilemedi (tabs={ogeler})"]
    bloklar = _case_bloklari(kod)
    if p1x_i not in bloklar or item_i not in bloklar:
        return [f"YASA-3: `case {p1x_i}:`/`case {item_i}:` blokları bulunamadı"]
    p1x_blok = bloklar[p1x_i]
    if GECIT not in p1x_blok:
        hata.append(
            f"YASA-3: P1X sekmesi (`case {p1x_i}:`) geçitten GEÇMİYOR → sekme boş kalır. "
            f"Blok: {' '.join(p1x_blok.split())[:110]}"
        )
    kacak = [x for x in LITERAL.findall(p1x_blok) if x.upper() in YUMUSAK | {"ITEM"}]
    if kacak:
        hata.append(
            f"YASA-3: P1X sekmesi ham literal taşıyor {kacak} — asimetrik ikiz geri döndü"
        )
    if '"ITEM"' not in bloklar[item_i]:
        hata.append(f"YASA-3: ITEM sekmesi (`case {item_i}:`) kendi literalini kaybetti")
    return hata


# ── YASA-4: ikiz fetch ─────────────────────────────────────────────────────
def yasa4() -> list[str]:
    hata = []
    kod = yorumsuz(FETCH_DOSYA.read_text(encoding="utf-8"))
    satirlar = kod.split("\n")
    kapili = 0
    toplam = 0
    for i, s in enumerate(satirlar):
        if not re.search(r"\blet\s+\w+\s*=\s*pair\.quoteItemId\b", s):
            continue
        toplam += 1
        pencere = "\n".join(satirlar[max(0, i - 6) : i + 1])
        if "!" + GECIT in pencere.replace(" ", "").replace("!P1XSymbol", "!P1XSymbol"):
            kapili += 1
        elif re.search(r"!\s*" + re.escape(GECIT), pencere):
            kapili += 1
        else:
            hata.append(
                f"YASA-4: {FETCH_DOSYA.relative_to(KOK)}:{i+1} — `quoteItemId` bağı "
                f"geçidin DEĞİLİYLE korunmuyor: {s.strip()[:100]}"
            )
    if toplam < 2:
        hata.append(
            f"YASA-4 (İKİZ/VAKUM): `quoteItemId` bağı {toplam} yerde bulundu, en az 2 "
            "olmalı — ikizlerden biri silinmiş ya da taşınmış olabilir"
        )
    return hata


# ── YASA-5: cüzdan ikizi ───────────────────────────────────────────────────
def _kapsayan_if(satirlar: list[str], i: int, geriye: int = 12) -> str | None:
    """`i`. satırı saran en yakın `if` KOŞULU (çok satırlıysa tamamı)."""
    for j in range(i, max(-1, i - geriye) - 1, -1):
        if re.search(r"(^|\s)if\s", satirlar[j]):
            kosul = [satirlar[j]]
            k = j + 1
            while k <= i and "{" not in "".join(kosul) and k - j < 5:
                kosul.append(satirlar[k])
                k += 1
            return "\n".join(kosul)
    return None


def yasa5() -> list[str]:
    """CÜZDAN İKİZİ — kote-koşullu HER cüzdan dalı geçitten geçer.

    ⚠ İLK YAZIMIM SAYIYDI ve MP5'te SESSİZ KALDI: geçitli üçüncü bir dal
    (limit-alım kotası) sayıyı tabanın üstünde tutuyordu. Sayı bir eşiktir,
    KAPI değil — bu yüzden yasa artık her sahayı TEK TEK sınar.
    """
    hata: list[str] = []
    kote_kosullu = 0
    for f in swift_dosyalari():
        kod = yorumsuz(f.read_text(encoding="utf-8", errors="replace"))
        if "usdBalance" not in kod:
            continue
        tas = tasiyicilar(kod)
        satirlar = kod.split("\n")
        for i, s in enumerate(satirlar):
            if "usdBalance" not in s:
                continue
            kosul = _kapsayan_if(satirlar, i)
            if kosul is None:
                continue
            jetonlar = set(re.findall(r"[A-Za-z_]\w*", kosul))
            if not (jetonlar & (TOHUM | tas)):
                continue  # kote ile ilgisi yok (ör. `item.currency` hattı)
            kote_kosullu += 1
            if GECIT not in kosul:
                hata.append(
                    f"YASA-5 (CÜZDAN İKİZİ): {f.relative_to(KOK)}:{i+1} — cüzdan "
                    f"bakiyesi kote-koşullu bir dalda ama geçit YOK: "
                    f"{' '.join(kosul.split())[:100]}"
                )
    if kote_kosullu < TABAN_CUZDAN_IKIZ:
        hata.append(
            f"YASA-5 (VAKUM): kote-koşullu cüzdan dalı {kote_kosullu} — taban "
            f"{TABAN_CUZDAN_IKIZ}. Alım kartı ve satış kartı AYNI satırın "
            "ikizidir; ikisi de kaybolduysa nöbet boşluğa bakıyor demektir."
        )
    return hata


def main() -> int:
    b = tara()
    hatalar: list[str] = []
    hatalar += yasa1()
    hatalar += yasa3()
    hatalar += yasa4()
    hatalar += yasa5()

    for satir in b["KOTE"]:
        hatalar.append(f"YASA-2: kote varlığı HAM literalle karşılaştırılıyor → {satir}")
    for satir in b["SINIFLANDIRILMAMIS"]:
        hatalar.append(
            f"YASA-6: sınıflandırılmamış karşılaştırma (tip muafiyeti yok) → {satir}"
        )

    # YASA-7 · VAKUM
    if b["dosya"] < TABAN_DOSYA:
        hatalar.append(f"YASA-7 (VAKUM): {b['dosya']} swift dosyası tarandı, taban {TABAN_DOSYA}")
    if b["ayik"] < TABAN_ADAY:
        hatalar.append(f"YASA-7 (VAKUM): {b['ayik']} aday literal, taban {TABAN_ADAY}")
    if b["gecit"] < TABAN_GECIT:
        hatalar.append(
            f"YASA-7 (VAKUM): geçit çağrısı {b['gecit']}, taban {TABAN_GECIT} — "
            "yüzeyler geçidi terk etmiş olabilir"
        )
    if b["ham"] <= b["ayik"]:
        hatalar.append(
            f"YASA-7: yorum ayıklama ÇALIŞMIYOR (ham {b['ham']} ≤ ayıklanmış {b['ayik']}). "
            "Bu dosyaların yorumları kusuru anlatırken \"USD\" kelimesini alıntılıyor; "
            "fark sıfırsa nöbet kendi belgesini kod sanıyor demektir."
        )

    print("═══ P1X KOTE VARLIĞI NÖBETİ ═══")
    print(f"  taranan swift dosyası : {b['dosya']}")
    print(f"  yumuşak-para literali : ham {b['ham']} → yorum ayıklanmış {b['ayik']}")
    print(f"  geçit çağrısı ({GECIT}) : {b['gecit']}")
    print("  ROL/SINIF dağılımı    : " + ", ".join(
        f"{k}={v}" for k, v in sorted(b["sayim"].items())
    ))
    print()

    if hatalar:
        print(f"🔴 {len(hatalar)} İHLAL")
        for h in hatalar:
            print(f"   · {h}")
        return 1
    print("🟢 TEMİZ — emeğin parası kendi pazarında geçiyor")
    return 0


if __name__ == "__main__":
    sys.exit(main())
