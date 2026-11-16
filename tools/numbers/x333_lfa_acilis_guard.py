#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — X333: LFA Teçhizatı · LFA Core · Streak sayfalarının ilk açılışı tek turda kurulmaz (TF 2017 öncesi, 2026-11-16)

Ölçüm (`TF-2017-kanit/son-dogrulama-79c36e7e/RAPOR-HIZ.md` + `TF-2017-kanit/x333-hiz/OLCUM.md`; Debug sim, xctrace Time
Profiler + Hangs, a11y sorgusu yok): LFA Teçhizatı açılışı Microhang 3 / 3 (266–317 ms) · LFA Core ilk açılışı 2 / 2
(274–301 ms) · Streak açılışı 1 / 3 (254 ms). Kök üçünde de aynı kalıp: sayfanın bütün ağacı (ilk kez görülen tipler +
bütün yerleşim + CA commit), onu açan dünya / çip değişimiyle AYNI turda kuruluyordu; pay tek bir görünümde değil
(ablation: sayfa boşken aynı tur 100–135 ms, sayfa doluyken 275–302 ms). Onarım X256 (`CryptoView`) · X277 (`Settings`)
emsali: içerik kademeli kurulur, kademeler arasında ana thread GERÇEKTEN boşa düşer (`SKBosta`).

Her sayfa için ortak yasa (K): `@State private var kademe = 0` · `@State private var kademeBasladi = false` ·
`private static let sonKademe = N` · `kademeIlerlet()` atlamayı `SKBosta.calistir {` ile yapar (`DispatchQueue.main.async`
değil), `guard kademe < Self.sonKademe` ile durur; sayaç YALNIZ orada artar; kuruluş `kademeBasladi` ile bir kez başlar;
kademe koşulu yalnız `if kademe >= N {` biçiminde ve her N için tam bir blok (LFAGame'de kademe 1 iki blok: içerik +
alt şerit).

  T  LFA TEÇHİZATI — `LFAGame` (N = 3): kademe 0 (blokların dışı) zemin + başlık + kaydırma kabı + yapışkan kart
     (`DoctrineAtmosphere(` · `HeaderView(` · `ScrollView(` · `LFAYapiskanIcerik(mod: .equipment)`; yasa Ç); kademe 1
     iki blok: içerik bloğu (kabın İÇİNDE: `heroSection`) + alt şerit bloğu (kabın altında: `BareChainSatiri(` · köprü ·
     PLAY); içerik bloğunun içinde kademe 2 bloğu (FOOTING + STATS: `FootingSerit(` · `statsHeader` · 2 `LFAScoreView(` ·
     `mrBox`) ve ondan SONRA kademe 3 bloğu (`ZincirSahnesi(` · `LFAItemEquipSection()` · `badgePassiveSection(`). STATS
     nabzı kart kurulunca başlar: `mrPulse = true` yalnız `mrNabziBaslat()` içinde (`guard kademe >= 2`), kartın
     `.onAppear`ı onu çağırır.
  C  LFA CORE — `LFAPlayView` (N = 1): `body` yalnız taban rengi (`Color.rdlDerinlik`) + `if kademe >= 1 { sahne }`;
     sahnenin parçaları (`FocusChamberEnvironment(` · `MultiTouchTapView(` · lento · `gameArea` · `scoreBubble` ·
     `actionButtons` · `LFASlashOverlay()`) ve yaşam döngüsü (varış sıralaması `floorLit` / `heroSettled` / `railIn` ·
     `lfaSessionStart()` · `.onDisappear`) `sahne`nin içinde, `body`de değil: sahne kurulunca aynen koşar.
  S  STREAK — `StreakHubView` (N = 2): kademe 0 zemin + başlık + kaydırma kabı + yapışkan kart (yasa Ç); kademe 1 bloğu
     (kabın İÇİNDE) sayfa başlığı + hero + gün sınırı + zincir karoları; içinde kademe 2 bloğu (düşüş oranı kartı · rozet
     merdiveni · istatistik · nasıl · PLAY). Doktrin çizgisinin açılışı başlık kurulunca tetiklenir:
     `chromeRevealed = true` tam bir kez ve kademe 1 bloğunun içinde.
  Ç  ÇUBUK 0. KADEMEDE (denetim 2026-11-16) — SK'de üst çubuk + ray bu iki sayfada kaydırma kabının İÇİNDE çizilir
     (`LFAYapiskanIcerik`: `if cubukIcerikte {` → `SKCamCubuk(dunya: dunya, etkinCip: etkinCip)`, sabitlenen başlık
     `LFAModeStickyHeader(currentMode: mod)`). Kap 1. kademedeyken Pro › STREAK ve Train › LFA EQUIPMENT çipine HER
     basışta ve itilen sayfada çubuk + ray bir-iki kare yok çiziliyordu (kayıt `TF-2017-kanit/x333-hiz/OLCUM.md` § 7).
     `ScrollView(` + `LFAYapiskanIcerik(mod: …)` kademe bloklarının DIŞINDA ve kademe 1 içerik bloğundan ÖNCE; kademe 1
     içerik bloğu `LFAYapiskanIcerik` kapanışının İÇİNDE (kademelenen yalnız içerik, chrome değil).
  H  HAZIR SİNYALİ (denetim 2026-11-16; Piyasa'nın X332 yasası H ile aynı rol) — yönlendirici her itmede 120 ms'lik perde
     süresi kurar, hedef ekran `.onAppear`da `router.dismissNavLoading()` ile iptal eder (`PageTitleModifier`). Başlığı
     ELLE yazan (`router.pageTitle = …`) ekran sinyali de elle verir; yoksa perde (`ReaderLoadingView`) kurulmuş ekranı
     450 ms örter (kayıt `OLCUM.md` § 8). `StreakHubView` · `DailyChallengeView`: sinyal başlık yazımıyla AYNI
     `.onAppear` bloğunda, tam bir kez. `LFAPlayView`: sinyal `body`de (taban karesiyle aynı turda), `sahne`de DEĞİL —
     sahnenin `.onAppear`ı bir tur sonra koşar. Rol taraması: `router.pageTitle =` yazan her Swift dosyası
     `dismissNavLoading` da çağırır; açık istisna `ActivityView.swift` (X331'in dosyası; sinyal gelince istisna 🔴 olur,
     satırı silinir). Yönlendiricinin sözleşmesi yerinde (`dismissNavLoading` süreyi iptal eder + açık perdeyi kapatır).
  E  EKSİLTME YOK — üç sayfanın parçaları yerinde ve birer kez (sayım aşağıda `BEKLENEN`): kademe bir parça düşürerek
     "hızlanamaz".
  B  BOŞA DÜŞME — `SKBosta`: run loop `beforeWaiting` / `afterWaiting` gözcüsü, uyku ≥ `enAzUyku` (5 ms), en geç `enGec`,
     iş tam bir kez (X256 · X277 ile ortak yardımcı; bu üç sayfanın kademesi de ona dayanır).
  İ  İSKELE — ölçüm iskelesi (`-x333` argümanı, `enum X333`) hiçbir Swift dosyasında yok.
  V1 VAKUM — kaynaklar okunur, gövdeler bulunur; okunamayan / bulunamayan = 🔴.

Koşum: python3 tools/numbers/x333_lfa_acilis_guard.py · Mutasyon: `x333_lfa_acilis_mutasyon.py` (SK_X333_KOK=<kopya>).
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X333_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
TEC = UYG / "View" / "Main" / "Game" / "LFAGame.swift"
CORE = UYG / "View" / "Main" / "Game" / "LFAPlayView.swift"
STREAK = UYG / "View" / "Main" / "Streak" / "StreakHubView.swift"
GUNLUK = UYG / "View" / "Main" / "DailyChallenge" / "DailyChallengeView.swift"
YAPISKAN = UYG / "Components" / "LFAGame" / "LFAPairSelectCard.swift"
ROUTER = UYG / "Routing" / "MainFlowRouter.swift"
BASLIK = UYG / "Components" / "Common" / "PageTitleModifier.swift"
# H · başlığı elle yazıp hazır sinyali vermeyen, sahibi başka dal olan ekranlar (kendiliğinden kapanır: sinyal gelince 🔴).
H_ISTISNA = {"View/Main/Activity/ActivityView.swift"}
BOSTA = UYG / "Components" / "Common" / "SKBosta.swift"
SAYAC: dict[str, int] = {"swift": 0}

# E · bütün dosyada (yorumsuz) geçiş sayısı
BEKLENEN_T = {
    "DoctrineAtmosphere(": 2, "HeaderView(": 1, "LFAYapiskanIcerik(mod: .equipment)": 1, "FootingSerit(alan: .lfa)": 1,
    "LFAScoreView(": 2, "ZincirSahnesi(": 1, "LFAItemEquipSection()": 1, "BareChainSatiri(": 1, "cardWrap {": 3,
    "router.pushInventory()": 1, "router.pushLFAPlay()": 1, "LaserFocusLine(": 1,
}
BEKLENEN_C = {
    "FocusChamberEnvironment(": 1, "MultiTouchTapView(": 1, "LFAModeStickyHeader(currentMode: .core": 1,
    "LFASlashOverlay()": 1, "FunnelTelemetry.shared.lfaSessionStart()": 1,
}
BEKLENEN_S = {
    "DoctrineAtmosphere(": 1, "HeaderView(": 1, "LFAYapiskanIcerik(mod: .hub)": 1, 'coachmarkAnchor("streak.hero")': 1,
    'coachmarkAnchor("streak.drop")': 1, 'coachmarkAnchor("streak.play")': 1, '.id("streak.son")': 1,
}
T_K0 = ("ScrollView(", "LFAYapiskanIcerik(mod: .equipment)")
T_K1 = ("heroSection",)
T_K1_ALT = ("BareChainSatiri(", "router.pushInventory()", "router.pushLFAPlay()")
T_K2 = ("FootingSerit(alan: .lfa)", "statsHeader", "LFAScoreView(", "mrBox", ".onAppear { mrNabziBaslat() }")
T_K3 = ("ZincirSahnesi(", "LFAItemEquipSection()", "badgePassiveSection(badgeSlot)")
T_AGIR = ("heroSection", "FootingSerit(", "LFAScoreView(", "ZincirSahnesi(",
          "LFAItemEquipSection()", "BareChainSatiri(", "cardWrap {", "router.pushLFAPlay()", "router.pushInventory()")
C_SAHNE = ("FocusChamberEnvironment(", "MultiTouchTapView(", "LFAModeStickyHeader(currentMode: .core", "gameArea",
           "scoreBubble", "actionButtons", "LFASlashOverlay()", "floorLit = true", "heroSettled = true", "railIn = true",
           "FunnelTelemetry.shared.lfaSessionStart()", ".onDisappear {", "lfaVM.getLfaItems")
S_K0 = ("ScrollViewReader", "ScrollView(", "LFAYapiskanIcerik(mod: .hub)")
S_K1 = ("streakPageHeader", "streakHero", "dayBoundaryLine", "chainsAndBonusRow", "chromeRevealed = true")
S_K2 = ("dropAnalysisCard", "streakFramesShowcase", "statsRow", "howToCard", "playButton")
S_AGIR = ("streakPageHeader", "streakHero", "dayBoundaryLine", "chainsAndBonusRow",
          "dropAnalysisCard", "streakFramesShowcase", "statsRow", "howToCard", "playButton")


def oku(p: Path, yasa: dict[str, list[str]]) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except OSError as e:
        yasa["V1"].append(f"okunamadı: {p} ({e})")
        return ""


def kodsuz(t: str) -> str:
    """Yorum satırları düşer (`//`), kod kalır."""
    return "\n".join(l for l in t.splitlines() if not l.strip().startswith("//"))


def blok_araligi(t: str, bas: int) -> tuple[int, int]:
    """`bas` konumundan sonraki ilk `{`'den eşleşen `}`'e: (gövde başı, gövde sonu). Dize ve satır sonu yorumu sayılmaz."""
    i = t.index("{", bas)
    derinlik, k, n = 0, i, len(t)
    while k < n:
        c = t[k]
        if c == '"':
            k += 1
            while k < n and t[k] != '"':
                k += 2 if t[k] == "\\" else 1
        elif c == "/" and t[k:k + 2] == "//":
            while k < n and t[k] != "\n":
                k += 1
        elif c == "{":
            derinlik += 1
        elif c == "}":
            derinlik -= 1
            if derinlik == 0:
                return i + 1, k
        k += 1
    return i + 1, n


def bloklar(t: str, baslik: str) -> list[tuple[int, int]]:
    return [blok_araligi(t, m.start()) for m in re.finditer(re.escape(baslik), t)]


def ortak(yasa: list[str], ad: str, t: str, son: int, blok1: int = 1) -> None:
    """K — sayaç, atlama, tek başlangıç, koşul biçimi. `blok1`: kademe 1 bloğunun sayısı (LFAGame: içerik + alt şerit)."""
    for parca, ne in (("@State private var kademe = 0", "`kademe` sayacı"),
                      ("@State private var kademeBasladi = false", "`kademeBasladi` bayrağı"),
                      (f"private static let sonKademe = {son}", f"`sonKademe = {son}`")):
        if parca not in t:
            yasa.append(f"{ad} {ne} yok (`{parca}`)")
    ilerlet = bloklar(t, "private func kademeIlerlet()")
    if len(ilerlet) != 1:
        yasa.append(f"{ad} `private func kademeIlerlet()` {len(ilerlet)} kez (1 olmalı)")
    else:
        g = t[ilerlet[0][0]:ilerlet[0][1]]
        if "SKBosta.calistir {" not in g:
            yasa.append(f"{ad} `kademeIlerlet` atlamayı `SKBosta.calistir {{` ile yapmıyor (turlar ardışık koşar)")
        if "DispatchQueue.main.async" in g:
            yasa.append(f"{ad} `kademeIlerlet` içinde `DispatchQueue.main.async` (uyku beklemeyen atlama)")
        if "guard kademe < Self.sonKademe else { return }" not in g:
            yasa.append(f"{ad} `kademeIlerlet` son kademede durmuyor (`guard kademe < Self.sonKademe else {{ return }}`)")
        if not re.search(r"SKBosta\.calistir \{\s*kademe \+= 1\s*kademeIlerlet\(\)\s*\}", g):
            yasa.append(f"{ad} `kademeIlerlet` gövdesi `kademe += 1` + `kademeIlerlet()` değil")
    n_artis = len(re.findall(r"\bkademe\s*\+=", t))
    n_atama = len(re.findall(r"\bkademe\s*=[^=]", t))   # yalnız `@State private var kademe = 0`
    if n_artis != 1 or n_atama != 1:
        yasa.append(f"{ad} `kademe` {n_artis} yerde artıyor, {n_atama} yerde atanıyor (1 artış · yalnız ilk değer)")
    n_basla = t.count(".onAppear { if !kademeBasladi { kademeBasladi = true; kademeIlerlet() } }")
    if n_basla != 1 or t.count("kademeIlerlet()") != 3:
        yasa.append(f"{ad} kademeli kuruluş bir kez başlamıyor (`.onAppear {{ if !kademeBasladi … }}` {n_basla} kez · "
                    f"`kademeIlerlet()` {t.count('kademeIlerlet()')} kez; 1 ve 3 olmalı)")
    for n in range(1, son + 1):
        k = len(bloklar(t, f"if kademe >= {n} {{"))
        beklenen = blok1 if n == 1 else 1
        if k != beklenen:
            yasa.append(f"{ad} `if kademe >= {n} {{` bloğu {k} kez (tam {beklenen} olmalı)")
    izinli = "|".join(str(n) for n in range(1, son + 1))
    for m in re.finditer(r"\bif\s+kademe\b[^{\n]*\{", t):
        if not re.fullmatch(rf"if kademe >= (?:{izinli}) \{{", m.group(0)):
            yasa.append(f"{ad} kademe koşulu izinli biçimin dışında: `{m.group(0)}`")
    if re.search(r"if\s+(?:true|false)\s*\{\s*//\s*X333", t):
        yasa.append(f"{ad} kademe koşulu sabite dönmüş (`if true {{ // X333 …`)")


def tek_blok(t: str, baslik: str) -> tuple[int, int] | None:
    b = bloklar(t, baslik)
    return b[0] if len(b) == 1 else None


def cubuk(yasa: list[str], ad: str, g: str, b1: tuple[int, int], k0: tuple[str, ...], kap: str) -> None:
    """Ç — kap (çubuk + ray + yapışkan kartın taşıyıcısı) kademe bloklarının dışında, kademe 1 içerik bloğundan önce;
    içerik bloğu kabın kapanışının içinde."""
    kademeli = [a for n in (1, 2, 3) for a in bloklar(g, f"if kademe >= {n} {{")]
    for p in k0:
        yerler = [m.start() for m in re.finditer(re.escape(p), g)]
        if len(yerler) != 1:
            yasa.append(f"{ad} `{p}` gövdede {len(yerler)} kez (1 olmalı)")
            continue
        y = yerler[0]
        if any(a <= y < z for a, z in kademeli):
            yasa.append(f"{ad} `{p}` bir kademe bloğunun içinde — SK üst çubuğu + ray ilk karede çizilmez (kırpışma)")
        elif y > b1[0]:
            yasa.append(f"{ad} `{p}` kademe 1 içerik bloğundan sonra (kap içeriği sarmıyor)")
    y = g.find(kap)
    if y >= 0:
        k = blok_araligi(g, y)
        if not (k[0] < b1[0] and b1[1] <= k[1]):
            yasa.append(f"{ad} kademe 1 içerik bloğu `{kap}` kapanışının içinde değil (içerik kabın dışına düşmüş)")


def yapiskan(yasa: list[str], kaynak: str) -> None:
    """Ç — kabın sözleşmesi: çubuğu ve sabitlenen kartı `LFAYapiskanIcerik` çizer."""
    if not kaynak:
        return
    t = kodsuz(kaynak)
    y = tek_blok(t, "struct LFAYapiskanIcerik<Icerik: View>: View")
    if y is None:
        yasa.append("LFAYapiskanIcerik bulunamadı (çubuğun taşıyıcısı)")
        return
    g = t[y[0]:y[1]]
    for p in ("if cubukIcerikte {", "SKCamCubuk(dunya: dunya, etkinCip: etkinCip)", "LFAModeStickyHeader(currentMode: mod)",
              "pinnedViews: [.sectionHeaders]"):
        if g.count(p) != 1:
            yasa.append(f"LFAYapiskanIcerik `{p}` {g.count(p)} kez (1 olmalı) — çubuk / yapışkan kart kabın içinde değil")


def techizat(yasa: dict[str, list[str]], kaynak: str) -> None:
    if not kaynak:
        return
    t = kodsuz(kaynak)
    ortak(yasa["T"], "LFAGame", t, 3, blok1=2)
    govde = tek_blok(t, "var body: some View")
    if govde is None:
        yasa["V1"].append("LFAGame `body` gövdesi bulunamadı")
        return
    g = t[govde[0]:govde[1]]
    birler = bloklar(g, "if kademe >= 1 {")
    b2, b3 = (tek_blok(g, f"if kademe >= {n} {{") for n in (2, 3))
    if not (len(birler) == 2 and b2 and b3):
        yasa["T"].append("LFAGame kademe blokları `body` içinde değil (kademe 1: içerik + alt şerit · 2 · 3)")
        return
    b1, b1alt = birler
    if not (b1[0] < b2[0] and b2[1] < b3[0] and b3[1] < b1[1] and b1[1] < b1alt[0]):
        yasa["T"].append("LFAGame kademe sırası bozuk (2 ve 3, kademe 1 içerik bloğunun içinde; 3, 2'den sonra ve ayrı; "
                         "alt şerit bloğu içerik bloğundan sonra olmalı)")
    g2, g3 = g[b2[0]:b2[1]], g[b3[0]:b3[1]]
    yalniz1 = g[b1[0]:b2[0]] + g[b2[1]:b3[0]] + g[b3[1]:b1[1]]
    for p in T_K1:
        if p not in yalniz1:
            yasa["T"].append(f"LFAGame kademe 1 içerik bloğu (2 ve 3'ün dışı) `{p}` taşımıyor")
    for p in T_K1_ALT:
        if p not in g[b1alt[0]:b1alt[1]]:
            yasa["T"].append(f"LFAGame kademe 1 alt şerit bloğu `{p}` taşımıyor")
    cubuk(yasa["Ç"], "LFAGame", g, b1, T_K0, "LFAYapiskanIcerik(mod: .equipment)")
    for p in T_K2:
        if p not in g2:
            yasa["T"].append(f"LFAGame kademe 2 bloğu `{p}` taşımıyor")
    for p in T_K3:
        if p not in g3:
            yasa["T"].append(f"LFAGame kademe 3 bloğu `{p}` taşımıyor")
    for p in T_K3:
        if p in yalniz1 or p in g2:
            yasa["T"].append(f"LFAGame kıvrımın altı (`{p}`) erken kademeye taşınmış")
    for p in ("FootingSerit(", "LFAScoreView(", "statsHeader"):
        if p in yalniz1:
            yasa["T"].append(f"LFAGame FOOTING / STATS (`{p}`) kademe 1'e taşınmış")
    disari = g[:b1[0]] + g[b1[1]:b1alt[0]] + g[b1alt[1]:]
    for p in T_AGIR:
        if p in disari:
            yasa["T"].append(f"LFAGame kademe 0 (blokların dışı) `{p}` taşıyor — içerik ilk turda kurulur")
    for p in ("DoctrineAtmosphere(", "HeaderView("):
        if p not in g[:b1[0]]:
            yasa["T"].append(f"LFAGame kademe 0 `{p}` taşımıyor (zemin + başlık ilk turda, kademe 1 bloğundan önce)")
    # STATS nabzı kart kurulunca başlar
    nabiz = tek_blok(t, "private func mrNabziBaslat()")
    if nabiz is None:
        yasa["T"].append("LFAGame `mrNabziBaslat()` yok")
    else:
        n = t[nabiz[0]:nabiz[1]]
        if "guard kademe >= 2 else { return }" not in n or "repeatForever" not in n or "mrPulse = true" not in n:
            yasa["T"].append("LFAGame `mrNabziBaslat` kart kurulmadan başlıyor ya da döngü değil "
                             "(`guard kademe >= 2 else { return }` + `repeatForever` + `mrPulse = true`)")
    if t.count("mrPulse = true") != 1:
        yasa["T"].append(f"LFAGame `mrPulse = true` {t.count('mrPulse = true')} yerde (yalnız `mrNabziBaslat` içinde olmalı)")
    if t.count("mrNabziBaslat()") != 3:
        yasa["T"].append(f"LFAGame `mrNabziBaslat()` {t.count('mrNabziBaslat()')} kez (tanım + kartın `.onAppear`ı + kök `.onAppear`: 3)")
    for p, n in BEKLENEN_T.items():
        if t.count(p) != n:
            yasa["E"].append(f"LFAGame `{p}` {t.count(p)} kez ({n} olmalı)")


def core(yasa: dict[str, list[str]], kaynak: str) -> None:
    if not kaynak:
        return
    t = kodsuz(kaynak)
    ortak(yasa["C"], "LFAPlayView", t, 1)
    govde = tek_blok(t, "var body: some View")
    sahne = tek_blok(t, "private var sahne: some View")
    if govde is None or sahne is None:
        yasa["V1"].append(f"LFAPlayView `body` / `sahne` gövdesi bulunamadı ({govde is not None} · {sahne is not None})")
        return
    g, s = t[govde[0]:govde[1]], t[sahne[0]:sahne[1]]
    b1 = tek_blok(g, "if kademe >= 1 {")
    if b1 is None:
        yasa["C"].append("LFAPlayView `if kademe >= 1 {` bloğu `body` içinde değil")
    else:
        if re.sub(r"//[^\n]*", "", g[b1[0]:b1[1]]).strip() != "sahne":
            yasa["C"].append("LFAPlayView kademe 1 bloğu yalnız `sahne` değil")
        disari = g[:b1[0]] + g[b1[1]:]
        if "Color.rdlDerinlik" not in disari:
            yasa["C"].append("LFAPlayView kademe 0 taban rengi yok (`Color.rdlDerinlik`)")
        for p in ("DisableTabSwipeKey.self, value: true", ".toolbar(.hidden, for: .navigationBar)"):
            if p not in disari:
                yasa["C"].append(f"LFAPlayView `body` `{p}` taşımıyor (taban karesinde de geçerli olmalı)")
    for p in C_SAHNE:
        if p in g:
            yasa["C"].append(f"LFAPlayView `body` `{p}` taşıyor — sahne ilk turda kurulur / yaşam döngüsü sahneden kopar")
        if p not in s:
            yasa["C"].append(f"LFAPlayView `sahne` `{p}` taşımıyor")
    for p in ("floorLit = true", "heroSettled = true", "railIn = true"):
        if t.count(p) != 1:
            yasa["C"].append(f"LFAPlayView `{p}` {t.count(p)} yerde (yalnız `sahne`nin `.onAppear`ında, 1 olmalı)")
    for p, n in BEKLENEN_C.items():
        if t.count(p) != n:
            yasa["E"].append(f"LFAPlayView `{p}` {t.count(p)} kez ({n} olmalı)")


def streak(yasa: dict[str, list[str]], kaynak: str) -> None:
    if not kaynak:
        return
    t = kodsuz(kaynak)
    ortak(yasa["S"], "StreakHubView", t, 2)
    govde = tek_blok(t, "var body: some View")
    if govde is None:
        yasa["V1"].append("StreakHubView `body` gövdesi bulunamadı")
        return
    g = t[govde[0]:govde[1]]
    b1, b2 = (tek_blok(g, f"if kademe >= {n} {{") for n in (1, 2))
    if not (b1 and b2):
        yasa["S"].append("StreakHubView iki kademe bloğu `body` içinde değil")
        return
    if not (b1[0] < b2[0] and b2[1] < b1[1]):
        yasa["S"].append("StreakHubView kademe sırası bozuk (2, 1'in içinde olmalı)")
    g2 = g[b2[0]:b2[1]]
    yalniz1 = g[b1[0]:b2[0]] + g[b2[1]:b1[1]]
    for p in S_K1:
        if p not in yalniz1:
            yasa["S"].append(f"StreakHubView kademe 1 (2'nin dışı) `{p}` taşımıyor")
    for p in S_K2:
        if p not in g2:
            yasa["S"].append(f"StreakHubView kademe 2 bloğu `{p}` taşımıyor")
        if p in yalniz1:
            yasa["S"].append(f"StreakHubView kıvrım çizgisi ve altı (`{p}`) kademe 1'e taşınmış")
    disari = g[:b1[0]] + g[b1[1]:]
    for p in S_AGIR:
        if p in disari:
            yasa["S"].append(f"StreakHubView kademe 0 (blokların dışı) `{p}` taşıyor — içerik ilk turda kurulur")
    for p in ("DoctrineAtmosphere(", "HeaderView("):
        if p not in g[:b1[0]]:
            yasa["S"].append(f"StreakHubView kademe 0 `{p}` taşımıyor (zemin + başlık ilk turda, kademe 1 bloğundan önce)")
    cubuk(yasa["Ç"], "StreakHubView", g, b1, S_K0, "LFAYapiskanIcerik(mod: .hub)")
    if t.count("chromeRevealed = true") != 1:
        yasa["S"].append(f"StreakHubView `chromeRevealed = true` {t.count('chromeRevealed = true')} yerde "
                         "(yalnız başlığın `.onAppear`ında, 1 olmalı)")
    for p, n in BEKLENEN_S.items():
        if t.count(p) != n:
            yasa["E"].append(f"StreakHubView `{p}` {t.count(p)} kez ({n} olmalı)")


def onappear_bloklari(t: str) -> list[str]:
    return [t[a:z] for a, z in bloklar(t, ".onAppear {")]


def hazir(yasa: dict[str, list[str]], streak_k: str, core_k: str, gunluk_k: str, router_k: str, baslik_k: str) -> None:
    """H — başlığı elle yazan itilen ekran hazır sinyalini de elle verir."""
    SINYAL = "router.dismissNavLoading()"
    for ad, kaynak, baslik in (("StreakHubView", streak_k, 'router.pageTitle = AppLocale.t("lfa.hub.name")'),
                               ("DailyChallengeView", gunluk_k, 'router.pageTitle = AppLocale.t("page.dailyChallenge")')):
        if not kaynak:
            continue
        t = kodsuz(kaynak)
        if t.count(SINYAL) != 1:
            yasa["H"].append(f"{ad} `{SINYAL}` {t.count(SINYAL)} kez (1 olmalı) — itilen sayfayı perde örter")
            continue
        ayni = [b for b in onappear_bloklari(t) if SINYAL in b and baslik in b]
        if len(ayni) != 1:
            yasa["H"].append(f"{ad} hazır sinyali başlık yazımıyla (`{baslik}`) aynı `.onAppear` bloğunda değil")
        govde = tek_blok(t, "var body: some View")
        if govde and any(a <= t.find(SINYAL) - govde[0] < z for n in (1, 2, 3)
                         for a, z in bloklar(t[govde[0]:govde[1]], f"if kademe >= {n} {{")):
            yasa["H"].append(f"{ad} hazır sinyali bir kademe bloğunun içinde (ilk turda verilmez)")
    if core_k:
        t = kodsuz(core_k)
        govde, sahne = tek_blok(t, "var body: some View"), tek_blok(t, "private var sahne: some View")
        if t.count(SINYAL) != 1 or not govde or not sahne:
            yasa["H"].append(f"LFAPlayView `{SINYAL}` {t.count(SINYAL)} kez (1 olmalı) — itilen sahneyi perde örter")
        else:
            if ".onAppear { router.dismissNavLoading() }" not in t[govde[0]:govde[1]]:
                yasa["H"].append("LFAPlayView hazır sinyali `body`de değil (`.onAppear { router.dismissNavLoading() }`) — "
                                 "`sahne`nin `.onAppear`ı bir tur sonra koşar")
            if SINYAL in t[sahne[0]:sahne[1]]:
                yasa["H"].append("LFAPlayView hazır sinyali `sahne`de (taban karesinin turunda verilmez)")
    if router_k:
        t = kodsuz(router_k)
        d = tek_blok(t, "func dismissNavLoading()")
        if d is None or "curtainArmedSession = nil" not in t[d[0]:d[1]] or "isLoadingDestination = false" not in t[d[0]:d[1]]:
            yasa["H"].append("MainFlowRouter `dismissNavLoading` perde süresini iptal etmiyor / açık perdeyi kapatmıyor (sözleşme değişti)")
        tr = tek_blok(t, "func triggerNavLoading(durationMs: Int = 450)")
        if tr is None or "curtainArmedSession = mySession" not in t[tr[0]:tr[1]] or ".milliseconds(120)" not in t[tr[0]:tr[1]]:
            yasa["H"].append("MainFlowRouter `triggerNavLoading` 120 ms'lik perde süresini kurmuyor (sözleşme değişti)")
    if baslik_k and "router.dismissNavLoading()" not in kodsuz(baslik_k):
        yasa["H"].append("PageTitleModifier hazır sinyali vermiyor (rolün emsali değişti)")
    # Rol taraması — başlığı elle yazan her dosya sinyali de verir.
    for p in sorted(UYG.rglob("*.swift")):
        g = p.relative_to(UYG).as_posix()
        m = kodsuz(p.read_text(encoding="utf-8", errors="ignore"))
        if not re.search(r"router\.pageTitle\s*=[^=]", m):
            continue
        var = "dismissNavLoading" in m
        if g in H_ISTISNA:
            if var:
                yasa["H"].append(f"{g}: açık istisna KAPANDI (sinyal artık veriliyor) — `H_ISTISNA` satırını sil")
        elif not var:
            yasa["H"].append(f"{g}: `router.pageTitle =` yazıyor, hazır sinyali (`dismissNavLoading`) vermiyor")


def bosta(yasa: dict[str, list[str]], kaynak: str) -> None:
    if not kaynak:
        return
    b = kodsuz(kaynak)
    for parca, ad in (("CFRunLoopActivity.beforeWaiting.rawValue | CFRunLoopActivity.afterWaiting.rawValue", "run loop gözcüsü"),
                      ("} else if kutu.uykuBasi > 0, simdi - kutu.uykuBasi >= enAzUyku {", "uyku eşiği"),
                      ("static let enAzUyku: CFTimeInterval = 0.005", "`enAzUyku` 5 ms"),
                      ("DispatchQueue.main.asyncAfter(deadline: .now() + enGec) { kos() }", "en geç koşu"),
                      ("guard !kutu.bitti else { return }", "tek koşu")):
        if parca not in b:
            yasa["B"].append(f"SKBosta: {ad} yok (`{parca[:60]}`)")


def iskele(yasa: dict[str, list[str]]) -> None:
    for p in UYG.rglob("*.swift"):
        SAYAC["swift"] += 1
        m = p.read_text(encoding="utf-8", errors="ignore")
        if '"-x333' in m or "enum X333" in m or "X333.a(" in m:
            yasa["İ"].append(f"{p.relative_to(UYG)}: ölçüm iskelesi (`-x333` / `enum X333`) repoda")
    if SAYAC["swift"] < 500:
        yasa["V1"].append(f"yalnız {SAYAC['swift']} Swift dosyası tarandı (≥ 500 beklenir) — tarama daralmış")


def main() -> int:
    yasa: dict[str, list[str]] = {"T": [], "C": [], "S": [], "Ç": [], "H": [], "E": [], "B": [], "İ": [], "V1": []}
    tec_k, core_k, streak_k = oku(TEC, yasa), oku(CORE, yasa), oku(STREAK, yasa)
    techizat(yasa, tec_k)
    core(yasa, core_k)
    streak(yasa, streak_k)
    yapiskan(yasa["Ç"], oku(YAPISKAN, yasa))
    hazir(yasa, streak_k, core_k, oku(GUNLUK, yasa), oku(ROUTER, yasa), oku(BASLIK, yasa))
    bosta(yasa, oku(BOSTA, yasa))
    iskele(yasa)
    kirmizi = {k: v for k, v in yasa.items() if v}
    if kirmizi:
        print("🔴 x333_lfa_acilis:")
        for k, v in kirmizi.items():
            for s in v:
                print(f"   {k}  {s}")
        return 1
    parcalar = [
        "T LFA Teçhizatı kademeli (0 zemin + başlık + kap + yapışkan kart · 1 hero + alt şerit · 2 FOOTING + STATS · "
        "3 zincir sahnesi + EQUIPMENT + BADGE; STATS nabzı kart kurulunca)",
        "C LFA Core kademeli (0 taban rengi · 1 sahnenin tamamı; varış sıralaması sahnenin kendi `.onAppear`ında)",
        "S Streak kademeli (0 zemin + başlık + kap + yapışkan kart · 1 başlık + hero + gün sınırı + karolar · 2 düşüş "
        "oranı ve altı; doktrin çizgisi başlık kurulunca)",
        "Ç SK üst çubuğu + ray 0. kademede (kap kademe bloklarının dışında; kademelenen yalnız içerik)",
        "H hazır sinyali (Streak · LFA Core · Günlük Görev; başlığı elle yazan her ekran, açık istisna "
        f"{len(H_ISTISNA)})",
        "atlama SKBosta (gerçek uyku)", "E eksiltme yok", "B SKBosta uyku gözcüsü",
    ]
    print(f"✅ x333_lfa_acilis: {len(parcalar) - 5} sayfa kademeli · " + " · ".join(parcalar)
          + f" · İ ölçüm iskelesi repoda yok ({SAYAC['swift']} Swift dosyası tarandı)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
