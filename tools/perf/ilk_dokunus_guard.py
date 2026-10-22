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
   `proGrafik` üstünde `.frame(height: normalizeHeight(260))` · `else` dalı
   `Color.clear` · filigran `.simulatedChartWatermark()` ve `.overlay { proChartState }`
   gövdede (eksiltme yok).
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
    "View/Main/Activity/ActivityView.swift": ["lfaVM.fetchEquippedItems()", "pnlStatsVM.getPnlStats()",
                                              "positionsVM.refreshPositions(forceRefresh: true)"],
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
        if not re.search(r"\bproGrafik\s*\n?\s*\.frame\(height:\s*normalizeHeight\(260\)\)", body):
            ihlaller.append("Y6 `proGrafik` üstünde `.frame(height: normalizeHeight(260))` yok — yer tutucu ile grafik farklı yerleşim.")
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
          f"Activity ağacı + Pro kökü {len(AKTIVITE_DOSYALARI)} dosyada öteki VM onAppear ağ çağrısı 0 · 7 yasa")
    return 0


sys.exit(main())
