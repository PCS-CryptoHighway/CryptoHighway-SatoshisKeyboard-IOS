#!/usr/bin/env python3
"""
İLK DOKUNUŞ NÖBETİ — LFA ağ çağrısı ilk kuruluş turuna geri dönemez
(2026-10-15, iOS Blok 263; dal `sk-ios-ilk-263`)

═══ KAPATILAN KUSUR (ölçüldü, Blok 219 izi) ════════════════════════════
Pro dünyasına ilk dokunuş 533–595 ms, Pro › ACTIVITY'ye ilk dokunuş
422–431 ms takılıyordu (Time Profiler + Hangs, imzalı Release, sim).
Activity'nin gövdesinde `LFAEquipmentSection` `.onAppear { lfaVM.fetchAllBadgeSlots() }`
çağırıyordu: `.onAppear` ilk kuruluş turunun İÇİNDE koşar, `@Published`
setter aynı turda 71 ms ekliyordu. Aynı rol (LFAViewModel ağ çağrısı
`.onAppear` içinde) 12 dosyadaydı. Hepsi `.task`a taşındı: aynı görünme
olayı, bir SONRAKİ tur; çağrı sayısı, koşulu ve sırası aynen.

═══ YASALAR ════════════════════════════════════════════════════════════
Y1 `CryptoHighway/**/*.swift` içinde HİÇBİR `.onAppear { … }` gövdesi
   LFAViewModel ağ çağrısı taşımaz (`fetchAllBadgeSlots` · `fetchBadgeStatus` ·
   `fetchEquippedItems` · `fetchAvailableItems` · `fetchCryptoEquippedItems` ·
   `fetchCryptoAvailableItems` · `getLfaItems`). `DispatchQueue.main.async`
   sarmalı da onAppear'ın içindedir → yine kırmızı.
Y2 Taşınan 12 yer `.task { … }` gövdesinde durur (dosya → çağrı tablosu
   aşağıda, literal): çağrı silinmiş ya da başka kalıba kaçmışsa kırmızı
   (eksiltme yasak: her çağrı yerinde).
Y3 `LFAViewModel.fetchAllBadgeSlots` davranışı aynen: `getAllBadgeSlots(bearerToken:`
   ağ çağrısı · `badgeSlots = response.data` · `syncWornDoctrine()` gövdede.
Y4 Eksiltme yok: `ActivityView` `.refreshable` gövdesi ve `LFAGame`
   `selectPassive` onSuccess'i hâlâ `fetchAllBadgeSlots()` çağırır.
Y5 Ölçüm aracı yerinde: `scripts/kaydirma-olc.sh` `xctrace record`u
   `perl -e 'alarm` sınırıyla koşar; `scripts/kaydirma-trace-oku.py`
   hang başına sembol dökümü basar (`def semboller` + `UYGULAMA_IKILISI`).
Y7 Activity'nin ilk ağacı (`AKTIVITE_DOSYALARI`) ve Pro kökü (`CryptoView`):
   HİÇBİR `.onAppear` gövdesi başka VM'lerin ağ çağrısını da taşımaz
   (`fetchIfStale` · `fetchToday` · `fetchSignalProgress` · `getUserItems` ·
   `getUserWallet` · `getPnlStats` · `refreshPositions` · `marketVM.start`);
   izde `SignalViewModel.isProgressLoading.setter` 13 ms · `TrueMindViewModel
   .isLoading.setter` 5 ms aynı turdaydı. Kapsam bu iki ekranın ağacıdır
   (ölçülen ekranlar); uygulama geneli Y1'in LFA ailesiyle sınırlı.
Y6 Pro kökü (`CryptoView`) grafiği ilk kuruluş turunda kurmaz (Ö1 emsali
   `SKFiyatGrafigi`): `TradingChart(` tipte tek yerde, `proGrafik` gövdesinin
   `if proGrafikHazir {` dalında; `body`de yok · bayrak `@State private var
   proGrafikHazir = false` doğar, `true` yalnız `.onAppear` içindeki
   `DispatchQueue.main.async { proGrafikHazir = true }` kalıbıyla (tek yazım) ·
   `proGrafik` üstünde `.frame(height: normalizeHeight(260))` ya da tabanı 260 olan
   `proGrafikYuksekligi` (X60-C #5, tek çerçeve) · `else` dalı
   `Color.clear` · filigran `.simulatedChartWatermark()` ve `.overlay { proChartState }`
   gövdede (eksiltme yok).
Y8 (2026-10-22, iOS Blok 373) Ağ çağrısı taşıyan `.task` / `.onAppear`, BOŞ
   KALABİLEN bir `Group`un (araya giren değiştiricilerle birlikte) değiştiricisi
   OLAMAZ (bütün ağaç; Y1 + Y7 çağrı aileleri). Boş kalabilen = içerik yalnız
   `else`siz `if` zincirlerinden oluşuyor (`else { Color.clear… }` ya da `switch`
   ya da koşulsuz bir görünüm varsa Group hep bir üye taşır → görev koşar;
   `else { EmptyView() }` üye sayılmaz).
   İstisna tablosu `Y8_ISTISNA` dar ve kendiliğinden kapanır: aynı isteği
   aynı ebeveynde her dalda atan kardeş yerinde değilse istisna kırmızıdır. `Group` şeffaftır: değiştirici her
   üyeye uygulanır; içerik boşken üye 0 → görev 0 → istek 0 → içerik hiç
   dolmaz. `LFABadgeSection` 2026-04-03'ten beri böyleydi: taze oturumda
   `/lfa/badge` hiç gitmedi, kart çizilmedi ve THE WAY IN (`KeyNetworkSerit`
   `badgeStatus?.equippedCount ?? 0`) 3 eşyası takılı oyuncuya 0/3 KİLİTLİ
   dedi (R1 `yayin_ad`: `isBadgeLoading` ×0, ölçüldü). Emsal `TrueMindCard`
   (2026-08-26, iki kare): boş Group `EmptyView`dur, lifecycle almaz.
   Y8b Çapa kalıbı yerinde: `ISTEK_CAPALARI` tablosundaki gövdeler
   `VStack(spacing: 0) {` + `Color.clear.frame(height: 0)` ile açılır ve
   istek bu VStack'in kendi `.task`ındadır (araya değiştirici girmez →
   boşken yükseklik 0, doluyken çapa 0 pt + aralık 0 = içerik aynen).
Y0 VAKUM: dosyalar bulunur; bulunamazsa kırmızı.
Yorumlar ve string gövdeleri maskelenir (yorumdaki çağrı sayılmaz).
Çıkış: 0 yeşil · 1 kırmızı.
"""
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
KAYNAK = KOK / "CryptoHighway"
VM = KAYNAK / "ViewModel" / "LFAViewModel.swift"
PRO = KAYNAK / "View" / "Main" / "Terminal" / "CryptoView.swift"
OLC = KOK / "scripts" / "kaydirma-olc.sh"
OKU = KOK / "scripts" / "kaydirma-trace-oku.py"

AG_CAGRILARI = ("fetchAllBadgeSlots", "fetchBadgeStatus", "fetchEquippedItems", "fetchAvailableItems",
                "fetchCryptoEquippedItems", "fetchCryptoAvailableItems", "getLfaItems")
AG_DESENI = re.compile(r"\.(" + "|".join(AG_CAGRILARI) + r")\s*\(")
GENIS_AG = ("fetchIfStale", "fetchToday", "fetchSignalProgress", "getUserItems", "getUserWallet",
            "getPnlStats", "refreshPositions", "start")
GENIS_DESENI = re.compile(r"\b(?:\w+(?:\.shared)?)\.(" + "|".join(GENIS_AG) + r")\s*\(")
AKTIVITE_DOSYALARI = [
    "View/Main/Activity/ActivityView.swift", "View/Main/Terminal/CryptoView.swift",
    "NewComponents/Activity/CharacterHeroCard.swift", "Components/TrueMind/TrueMindCard.swift",
    "NewComponents/Activity/GameModulesCard.swift", "NewComponents/Activity/DailyReturnActivityCard.swift",
    "NewComponents/Activity/DailyChallengeActivityCard.swift", "NewComponents/Activity/QuestStripView.swift",
    "NewComponents/Activity/OrderPresenceCard.swift", "NewComponents/Common/IdentityLinesRail.swift",
    "NewComponents/Activity/LFAEquipmentSection.swift", "NewComponents/Activity/LFABadgeSection.swift",
    "NewComponents/Terminal/MarketProvenanceLine.swift",
]

# Y2 — dosya → `.task` gövdesinde beklenen çağrılar (literal).
TASK_YERLERI = {
    "NewComponents/Activity/LFAEquipmentSection.swift": ["lfaVM.fetchAllBadgeSlots()"],
    "NewComponents/Activity/LFABadgeSection.swift": ["lfaVM.fetchBadgeStatus()"],
    "NewComponents/Terminal/MarketProvenanceLine.swift": ["lfaVM.fetchAllBadgeSlots()"],
    "NewComponents/Terminal/LongShortSheet/LongShortSheet.swift": ["lfaVM.fetchAllBadgeSlots()", "lfaVM.fetchCryptoEquippedItems()"],
    "View/Main/Game/LFAGame.swift": ["lfaVM.fetchEquippedItems()", "lfaVM.fetchAllBadgeSlots()"],
    "Components/LFAGame/CryptoMarketEquipSection.swift": ["lfaVM.fetchCryptoEquippedItems()"],
    "Components/LFAGame/LFAItemEquipSection.swift": ["lfaVM.fetchEquippedItems()"],
    "View/Main/Game/LFAModeSelectionView.swift": ["lfaVM.fetchEquippedItems()"],
    "View/Main/Game/CryptoEquipmentView.swift": ["lfaVM.fetchCryptoEquippedItems()"],
    "View/Main/Profile/ProfileSubViews/ItemStageView.swift": ["lfaVM.fetchEquippedItems()", "lfaVM.fetchAvailableItems()",
                                                             "lfaVM.fetchCryptoEquippedItems()", "lfaVM.fetchCryptoAvailableItems()"],
    # X217: hedefsiz `refreshPositions` `.task`ı kalktı (ölüydü; sayı WS `positionsReady` ile beslenir).
    "View/Main/Activity/ActivityView.swift": ["lfaVM.fetchEquippedItems()", "pnlStatsVM.getPnlStats()"],
    "Components/Signal/LFAButton.swift": ["lfaVM.fetchEquippedItems()"],
    "NewComponents/Activity/CharacterHeroCard.swift": ["signalVM.fetchSignalProgress()", "userVM.getUserItems()"],
    "Components/TrueMind/TrueMindCard.swift": ["vm.fetchIfStale()"],
    "NewComponents/Activity/GameModulesCard.swift": ["arenaVM.fetchIfStale()"],
    "NewComponents/Activity/DailyReturnActivityCard.swift": ["vm.fetchIfStale()"],
    "NewComponents/Activity/DailyChallengeActivityCard.swift": ["vm.fetchToday()"],
    "NewComponents/Activity/QuestStripView.swift": ["vm.fetchIfStale()"],
    "NewComponents/Activity/OrderPresenceCard.swift": ["vm.fetchIfStale()"],
    "NewComponents/Common/IdentityLinesRail.swift": ["userVM.getUserItems(forceRefresh: false)"],
    "View/Main/Terminal/CryptoView.swift": ["marketVM.start(", "ReforgeTrialViewModel.shared.fetchIfStale()"],
}

# Y8b — her zaman monte olan çapa: dosya → `.task` gövdesindeki istek (literal).
ISTEK_CAPALARI = {
    "NewComponents/Activity/LFABadgeSection.swift": "lfaVM.fetchBadgeStatus()",
    "View/Main/Activity/ActivityView.swift": "pnlStatsVM.getPnlStats()",
    "Components/TrueMind/TrueMindCard.swift": "vm.fetchIfStale()",
}
# Y8 istisnası: (dosya, görünüm) → (kardeş görünüm, aynı istek). Kardeşin Group'u
# boş kalamaz ve iki görünüm aynı ebeveynde art arda çizilir; değilse kırmızı.
# OrderStandingStrand: çapa Purchase'ta Order'sız oyuncuya kalıcı yığın aralığı
# eklerdi (görünüm farkı); istek kardeş PathLedger'dan zaten gidiyor.
Y8_ISTISNA = {
    ("View/Main/Purchase/PurchaseScreen.swift", "OrderStandingStrand"): ("PathLedger", "ordersVM.fetchIfStale()"),
}


def maskele(metin: str) -> str:
    """Yorumları ve string gövdelerini boşlukla değiştirir (satır sayısı korunur)."""
    out = []
    i, n = 0, len(metin)
    while i < n:
        c = metin[i]
        if metin.startswith("//", i):
            j = metin.find("\n", i)
            j = n if j < 0 else j
            out.append(" " * (j - i)); i = j
        elif metin.startswith("/*", i):
            j = metin.find("*/", i + 2)
            j = n if j < 0 else j + 2
            out.append(re.sub(r"[^\n]", " ", metin[i:j])); i = j
        elif c == '"':
            j = i + 1
            while j < n and metin[j] != '"':
                j += 2 if metin[j] == "\\" else 1
            j = min(n, j + 1)
            out.append('"' + " " * max(0, j - i - 2) + '"'); i = j
        else:
            out.append(c); i += 1
    return "".join(out)


def blok(kaynak: str, i: int):
    """`i` konumundaki `{` ile başlayan süslü gövdeyi döndürür."""
    derinlik, j = 0, i
    while j < len(kaynak):
        if kaynak[j] == "{":
            derinlik += 1
        elif kaynak[j] == "}":
            derinlik -= 1
            if derinlik == 0:
                return kaynak[i:j + 1]
        j += 1
    return None


def degistirici_govdeleri(kaynak: str, ad: str):
    """`.<ad>` sonrası gövdeler: `( … )` argümanı (`(perform: { … })` kapanışı
    da gövdedir) VE/VEYA sondaki `{ … }` kapanışı. İkisi de aynı satır
    numarasıyla verilir."""
    for m in re.finditer(r"\." + ad + r"\b", kaynak):
        k = m.end()
        satir = kaynak[:m.start()].count("\n") + 1
        if k < len(kaynak) and kaynak[k] == "(":
            derinlik, bas = 0, k
            while k < len(kaynak):
                if kaynak[k] == "(":
                    derinlik += 1
                elif kaynak[k] == ")":
                    derinlik -= 1
                    if derinlik == 0:
                        k += 1
                        break
                k += 1
            yield satir, kaynak[bas:k]
        while k < len(kaynak) and kaynak[k] in " \t\n":
            k += 1
        if k < len(kaynak) and kaynak[k] == "{":
            g = blok(kaynak, k)
            if g is not None:
                yield satir, g


def kendi_govdeleri(kaynak: str, konum: int, ad: str):
    """Yalnız `konum`daki `.<ad>` değiştiricisinin gövdeleri (sonrakiler değil)."""
    return [g for satir, g in degistirici_govdeleri(kaynak[konum:], ad) if satir == 1]


def on_islemcisiz(kaynak: str) -> str:
    """`#if` / `#else` / `#endif` satırlarını boşlukla örter (zincir yürüyüşü için)."""
    return re.sub(r"(?m)^[ \t]*#(?:if|elseif|else|endif)\b[^\n]*", lambda m: " " * len(m.group(0)), kaynak)


def es(kaynak: str, j: int, ac: str, kapa: str) -> int:
    """`j`deki kapanış ayracının açılışını geri doğru bulur; yoksa -1."""
    derinlik = 0
    while j >= 0:
        if kaynak[j] == kapa:
            derinlik += 1
        elif kaynak[j] == ac:
            derinlik -= 1
            if derinlik == 0:
                return j
        j -= 1
    return -1


def alici_koku(kaynak: str, nokta: int, bas: bool = False):
    """`.<değiştirici>` noktasından geri yürüyüp zincirin kök görünümünün adını
    verir (`Group { … }.padding().task` → `Group`); çözülemezse None.
    `bas=True` → (ad, kökün içerik `{` konumu ya da None)."""
    j = nokta - 1
    while True:
        blok_bas = None
        while j >= 0 and kaynak[j] in " \t\n":
            j -= 1
        if j < 0:
            return (None, None) if bas else None
        if kaynak[j] == "}":
            blok_bas = es(kaynak, j, "{", "}")
            j = blok_bas - 1
            if blok_bas < 0:
                return (None, None) if bas else None
            while j >= 0 and kaynak[j] in " \t\n":
                j -= 1
        if j >= 0 and kaynak[j] == ")":
            j = es(kaynak, j, "(", ")") - 1
            if j < -1:
                return (None, None) if bas else None
        son = j + 1
        while j >= 0 and (kaynak[j].isalnum() or kaynak[j] == "_"):
            j -= 1
        ad = kaynak[j + 1:son]
        if not ad:
            return (None, None) if bas else None
        if j >= 0 and kaynak[j] == ".":
            j -= 1          # zincirde bir değiştirici daha: devam
            continue
        return (ad, blok_bas) if bas else ad


def bos_kalabilir(icerik: str) -> bool:
    """ViewBuilder içeriği (süslüler hariç) hiçbir üye üretmeyebilir mi?
    Yalnız `else`siz `if` zincirlerinden oluşuyorsa True."""
    k, n = 0, len(icerik)
    while True:
        while k < n and icerik[k] in " \t\n;":
            k += 1
        if k >= n:
            return True
        if re.match(r"(?:let|var)\b", icerik[k:]):
            e = icerik.find("\n", k)
            k = n if e < 0 else e
            continue
        if not re.match(r"if\b", icerik[k:]):
            return False        # switch, koşulsuz görünüm → hep bir üye
        while True:             # if … { } [else if … { }]* [else { }]
            parantez, b = 0, k + 2
            while b < n and not (icerik[b] == "{" and parantez == 0):
                parantez += {"(": 1, ")": -1, "[": 1, "]": -1}.get(icerik[b], 0)
                b += 1
            g = blok(icerik, b) if b < n else None
            if g is None:
                return False
            k = b + len(g)
            m = re.match(r"\s*else\b\s*", icerik[k:])
            if not m:
                break           # else'siz zincir → bu ifade boş kalabilir
            k += m.end()
            if re.match(r"if\b", icerik[k:]):
                continue
            son = blok(icerik, k) if k < n and icerik[k] == "{" else None
            if son is not None and son[1:-1].strip() == "EmptyView()":
                k += len(son)   # `else { EmptyView() }` üye üretmez (lifecycle yok)
                break
            return False        # son `else { … }` → hep bir üye


def struct_adi(kaynak: str, konum: int):
    adlar = re.findall(r"\bstruct\s+(\w+)", kaynak[:konum])
    return adlar[-1] if adlar else None


def govde(kaynak: str, baslik_deseni: str):
    m = re.search(baslik_deseni, kaynak)
    if not m:
        return None
    i = kaynak.find("{", m.end())
    return None if i < 0 else blok(kaynak, i)


def main() -> int:
    ihlaller = []
    for p in (VM, PRO, OLC, OKU):
        if not p.exists():
            print(f"🔴 Y0 VAKUM: {p.relative_to(KOK)} yok — ölçülemedi.")
            return 1
    for d in list(TASK_YERLERI) + AKTIVITE_DOSYALARI:
        if not (KAYNAK / d).exists():
            print(f"🔴 Y0 VAKUM: CryptoHighway/{d} yok — ölçülemedi.")
            return 1

    # Y1 — hiçbir onAppear gövdesi LFA ağ çağrısı taşımaz (bütün ağaç).
    dosya_sayisi, onappear_sayisi = 0, 0
    for p in sorted(KAYNAK.rglob("*.swift")):
        dosya_sayisi += 1
        kaynak = maskele(p.read_text(encoding="utf-8", errors="replace"))
        for satir, g in degistirici_govdeleri(kaynak, "onAppear"):
            onappear_sayisi += 1
            for m in AG_DESENI.finditer(g):
                ihlaller.append(f"Y1 {p.relative_to(KOK)}:{satir} `.onAppear` gövdesi `{m.group(1)}(` çağırıyor — ağ çağrısı ilk kuruluş turuna geri döndü.")

    # Y2 — taşınan yerler `.task` gövdesinde (literal tablo).
    task_yeri = 0
    for d, cagrilar in TASK_YERLERI.items():
        kaynak = maskele((KAYNAK / d).read_text(encoding="utf-8"))
        govdeler = [g for _, g in degistirici_govdeleri(kaynak, "task")]
        for c in cagrilar:
            if any(c in g for g in govdeler):
                task_yeri += 1
            else:
                ihlaller.append(f"Y2 CryptoHighway/{d}: `{c}` bir `.task` gövdesinde değil (silinmiş ya da başka kalıba kaçmış).")

    # Y3 — VM davranışı aynen.
    vm = maskele(VM.read_text(encoding="utf-8"))
    f = govde(vm, r"\bfunc fetchAllBadgeSlots\s*\(\s*\)")
    if f is None:
        ihlaller.append("Y3 `LFAViewModel.fetchAllBadgeSlots()` gövdesi bulunamadı.")
    else:
        for parca in ("getAllBadgeSlots(bearerToken:", "badgeSlots = response.data", "syncWornDoctrine()"):
            if parca not in f:
                ihlaller.append(f"Y3 `fetchAllBadgeSlots` gövdesinde `{parca}` yok — davranış değişti.")

    # Y4 — eksiltme yok.
    act = maskele((KAYNAK / "View/Main/Activity/ActivityView.swift").read_text(encoding="utf-8"))
    yenile = [g for _, g in degistirici_govdeleri(act, "refreshable")]
    if not any("lfaVM.fetchAllBadgeSlots()" in g for g in yenile):
        ihlaller.append("Y4 `ActivityView` `.refreshable` gövdesi `lfaVM.fetchAllBadgeSlots()` çağırmıyor — çek-yenile eksildi.")
    oyun = maskele((KAYNAK / "View/Main/Game/LFAGame.swift").read_text(encoding="utf-8"))
    if not re.search(r"selectPassive\(slot:\s*1,\s*itemCode:\s*passive\)\s*\{\s*lfaVM\.fetchAllBadgeSlots\(\)", oyun):
        ihlaller.append("Y4 `LFAGame` `selectPassive` onSuccess'i `fetchAllBadgeSlots()` çağırmıyor — pasif seçimi sonrası tazeleme eksildi.")

    # Y5 — ölçüm aracı.
    olc = OLC.read_text(encoding="utf-8")
    if "perl -e 'alarm" not in olc or "xctrace record" not in olc:
        ihlaller.append("Y5 `scripts/kaydirma-olc.sh` `xctrace record`u `perl -e 'alarm` dış sınırıyla koşmuyor.")
    oku = OKU.read_text(encoding="utf-8")
    if "def semboller" not in oku or "UYGULAMA_IKILISI" not in oku:
        ihlaller.append("Y5 `scripts/kaydirma-trace-oku.py` hang başına sembol dökümü basmıyor (`def semboller` / `UYGULAMA_IKILISI`).")

    # Y7 — Activity ağacı + Pro kökü: öteki VM'lerin ağ çağrısı da onAppear'da değil.
    for d in AKTIVITE_DOSYALARI:
        kaynak = maskele((KAYNAK / d).read_text(encoding="utf-8"))
        for satir, g in degistirici_govdeleri(kaynak, "onAppear"):
            for m in GENIS_DESENI.finditer(g):
                ihlaller.append(f"Y7 CryptoHighway/{d}:{satir} `.onAppear` gövdesi `{m.group(1)}(` çağırıyor — ağ çağrısı ilk kuruluş turuna geri döndü.")

    # Y8 — ağ çağrısı taşıyan `.task`/`.onAppear` boş kalabilen `Group` zincirine bağlı olamaz.
    y8_govde, y8_istisna = 0, 0
    for p in sorted(KAYNAK.rglob("*.swift")):
        kaynak = on_islemcisiz(maskele(p.read_text(encoding="utf-8", errors="replace")))
        d = str(p.relative_to(KAYNAK))
        for ad in ("task", "onAppear"):
            for m in re.finditer(r"\." + ad + r"\b", kaynak):
                govdeler = kendi_govdeleri(kaynak, m.start(), ad)
                if not any(AG_DESENI.search(g) or GENIS_DESENI.search(g) for g in govdeler):
                    continue
                y8_govde += 1
                kok, blok_bas = alici_koku(kaynak, m.start(), bas=True)
                if kok != "Group" or blok_bas is None:
                    continue
                if not bos_kalabilir(blok(kaynak, blok_bas)[1:-1]):
                    continue
                gorunum = struct_adi(kaynak, m.start())
                satir = kaynak[:m.start()].count("\n") + 1
                istisna = Y8_ISTISNA.get((d, gorunum))
                if istisna:
                    kardes, cagri = istisna
                    kardes_tamam = False
                    km = re.search(r"\bstruct\s+" + kardes + r"\s*:\s*View", kaynak)
                    if km:
                        kg = govde(kaynak, r"\bstruct\s+" + kardes + r"\s*:\s*View")
                        for km2 in re.finditer(r"\.(?:task|onAppear)\b", kg or ""):
                            gg = kendi_govdeleri(kg, km2.start(), kg[km2.start() + 1:km2.end()])
                            if any(cagri in g for g in gg):
                                kk, kb = alici_koku(kg, km2.start(), bas=True)
                                if kb is None or kk != "Group" or not bos_kalabilir(blok(kg, kb)[1:-1]):
                                    kardes_tamam = True
                    ardisik = re.search(r"\b" + kardes + r"\([^\n]*\)\s*\n\s*" + gorunum + r"\(", kaynak)
                    if kardes_tamam and ardisik and any(cagri in g for g in govdeler):
                        y8_istisna += 1
                        continue
                    ihlaller.append(f"Y8 istisna {p.relative_to(KOK)}:{satir} `{gorunum}`: kardeş `{kardes}` `{cagri}`ı her dalda atmıyor ya da art arda çizilmiyor — istisna kapandı, çapa kalıbı uygulanmalı.")
                    continue
                ihlaller.append(f"Y8 {p.relative_to(KOK)}:{satir} `{gorunum}` ağ çağrılı `.{ad}` boş kalabilen bir `Group`a bağlı — içerik boşken görev hiç koşmaz, istek hiç gitmez.")

    # Y8b — çapa kalıbı: VStack(spacing: 0) + sıfır yükseklikli Color.clear, istek o VStack'in `.task`ında.
    for d, cagri in ISTEK_CAPALARI.items():
        kaynak = on_islemcisiz(maskele((KAYNAK / d).read_text(encoding="utf-8")))
        bulundu = False
        for m in re.finditer(r"\.task\b", kaynak):
            govdeler = kendi_govdeleri(kaynak, m.start(), "task")
            if not any(cagri in g for g in govdeler):
                continue
            bulundu = True
            ara = kaynak[:m.start()].rstrip()
            ac = es(kaynak, len(ara) - 1, "{", "}") if ara.endswith("}") else -1
            once = kaynak[:ac].rstrip() if ac >= 0 else ""
            dogru = (once.endswith("VStack(spacing: 0)")
                     and re.search(r"\bvar body\s*:\s*some View\s*\{$", once[:-len("VStack(spacing: 0)")].rstrip())
                     and re.match(r"\{\s*Color\.clear\.frame\(height:\s*0\)\s*\n", kaynak[ac:]))
            if not dogru:
                ihlaller.append(f"Y8 CryptoHighway/{d}: `{cagri}` taşıyan `.task` doğrudan `var body` başındaki "
                                f"`VStack(spacing: 0) {{ Color.clear.frame(height: 0)` çapasına bağlı değil — boşken görünüm yok ya da araya değiştirici girdi.")
        if not bulundu:
            ihlaller.append(f"Y8 CryptoHighway/{d}: `{cagri}` bir `.task` gövdesinde değil.")

    # Y6 — Pro kökü grafiği sonraki turda (Ö1 emsali).
    pro = maskele(PRO.read_text(encoding="utf-8"))
    tip = govde(pro, r"struct CryptoView\s*:\s*View")
    body = govde(tip, r"\bvar body\s*:\s*some View") if tip else None
    grafik = govde(tip, r"private var proGrafik\s*:\s*some View") if tip else None
    if tip is None or body is None or grafik is None:
        ihlaller.append("Y6 `CryptoView` / `body` / `proGrafik` gövdesi bulunamadı.")
    else:
        if "TradingChart(" in body:
            ihlaller.append("Y6 `CryptoView.body` `TradingChart(` kuruyor — WKWebView ilk kuruluş turuna geri döndü.")
        dal = govde(grafik, r"\bif\s+proGrafikHazir\s*")
        if dal is None or "TradingChart(" not in dal:
            ihlaller.append("Y6 `TradingChart(` `if proGrafikHazir {` dalının içinde değil.")
        if tip.count("TradingChart(") != 1:
            ihlaller.append(f"Y6 `TradingChart(` CryptoView'da {tip.count('TradingChart(')} kez geçiyor (tek yer: `proGrafik`).")
        if not re.search(r"@State\s+private\s+var\s+proGrafikHazir\s*=\s*false", tip):
            ihlaller.append("Y6 `@State private var proGrafikHazir = false` yok — bayrak false doğmuyor.")
        yazim = re.findall(r"proGrafikHazir\s*=\s*(true|false)", tip)
        if yazim.count("true") != 1:
            ihlaller.append(f"Y6 `proGrafikHazir = true` {yazim.count('true')} kez yazılıyor (tek yer olmalı).")
        kalip = re.compile(r"DispatchQueue\.main\.async\s*\{\s*proGrafikHazir\s*=\s*true\s*\}")
        if not any(kalip.search(g) for _, g in degistirici_govdeleri(body, "onAppear")):
            ihlaller.append("Y6 `DispatchQueue.main.async { proGrafikHazir = true }` kalıbı `.onAppear` içinde değil — grafik aynı turda kuruluyor.")
        # X60-C (548 çapraz #5): boy TEK çerçevede kalır (yer tutucu ve grafik aynı `proGrafik` gövdesi);
        # literal ya da `proGrafikYuksekligi` — o zaman hesabın TABANI `normalizeHeight(260)` olmalı.
        yuks = govde(tip, r"private var proGrafikYuksekligi\s*:\s*CGFloat")
        literal = re.search(r"\bproGrafik\s*\n?\s*\.frame\(height:\s*normalizeHeight\(260\)\)", body)
        hesap = re.search(r"\bproGrafik\s*\n?\s*\.frame\(height:\s*proGrafikYuksekligi\)", body) and yuks is not None \
            and re.search(r"let\s+taban\s*=\s*normalizeHeight\(260\)", yuks)
        if not (literal or hesap):
            ihlaller.append("Y6 `proGrafik` üstünde `.frame(height: normalizeHeight(260))` (ya da tabanı 260 olan `proGrafikYuksekligi`) yok — yer tutucu ile grafik farklı yerleşim.")
        else_dali = govde(grafik, r"\}\s*else\s*")
        if else_dali is None or "Color.clear" not in else_dali:
            ihlaller.append("Y6 `proGrafik` `else` dalı `Color.clear` değil — yer tutucu piksel çiziyor.")
        for parca in (".simulatedChartWatermark()", ".overlay { proChartState }"):
            if parca not in body:
                ihlaller.append(f"Y6 `CryptoView.body` `{parca}` taşımıyor — filigran/hâl kaplaması eksildi.")

    if ihlaller:
        print(f"🔴 İLK DOKUNUŞ İHLALİ: {len(ihlaller)}\n")
        for i in ihlaller:
            print(f"  ✕ {i}")
        print("\n  Dayanak: Blok 219 Time Profiler (sim) — Pro 533–595 ms · Activity 422–431 ms; DURUM.md › Blok 263.")
        return 1
    beklenen = sum(len(v) for v in TASK_YERLERI.values())
    print(f"✅ İLK DOKUNUŞ TEMİZ: {dosya_sayisi} Swift dosyasında {onappear_sayisi} `.onAppear` gövdesi, LFA ağ çağrısı 0 · "
          f"`.task` yeri {task_yeri}/{beklenen} ({len(TASK_YERLERI)} dosya) · VM gövdesi 3/3 parça · "
          f"çek-yenile + pasif seçimi yerinde 2/2 · ölçüm aracı alarm'lı + sembol dökümü · "
          f"Pro grafiği `TradingChart(` {tip.count('TradingChart(')}/1 yerde, `if proGrafikHazir` dalında, 260 pt saydam · "
          f"Activity ağacı + Pro kökü {len(AKTIVITE_DOSYALARI)} dosyada öteki VM onAppear ağ çağrısı 0 · "
          f"ağ çağrılı görev {y8_govde}, boş kalabilen Group'a bağlı 0 (istisna {y8_istisna}/{len(Y8_ISTISNA)}) · "
          f"çapa {len(ISTEK_CAPALARI)}/{len(ISTEK_CAPALARI)} · 8 yasa")
    return 0


sys.exit(main())
