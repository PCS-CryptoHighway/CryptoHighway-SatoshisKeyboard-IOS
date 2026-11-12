#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""golge_rol_guard — X127-4 (X95 siyah rol notu, dilim 4/5, orkestra kabulü): gölge, vinyet ve kabartma kenarı TEMA ROLÜDÜR.

Önce: 30 yer kart / tost / modal gölgesini, vinyet ve atmosfer karartmasını, kabartma kenarının alt yüzünü sabit siyah α ile
çiziyordu (`.black.opacity(α)` / `Color.black.opacity(α)`). Beyaz zeminde tam siyah α kirli gri leke bırakıyordu (Dōjō araç rayı
kapsülü, X95-SIYAH-kare). Pro ve koyu temalar birebir: `rdlGolge(α)` orada varlık kataloğunun `colorBlack`'i, α çağrıdan.
Aynı dilimde: örtü üstündeki panel açık temada beyaz örtü üstünde beyaz kalıyordu → `rdlOrtuPaneli` (M0 `.sheet/.drawer .pane`).
Dayanak (KARAR 16): AI Automation L260 [00:25:10] eski renk sızıntısı taranır · L243 [01:03:11] stil tarifi tek dosyada.

  G1  `Color.rdlGolge(_:)`: Pro → `colorBlack.opacity(α)`; öteki temalar → `colorBlack.opacity(α × palet.golgeOrani)`.
  G2  Palet: `SKPalet.golgeOrani` var; 9 tema; koyu temalar 1 (bugünkü α); açık temalar (zemin FFFFFF) M0 oranı
      `.tabbar` gölgesi açık .12 / koyu .45 ≈ 0,27.
  G3  Notun gölge satırları token'la yazar: her dosyada `Color.rdlGolge(` beklenen sayıda.
  G4  Çivi: rol YALNIZ palet üzerinden okunur — `palet.golgeOrani` kodda tek yerde, `rdlGolge` tanımında.
  G5  Odak odası vinyetinin açık dalı bugünkü α'yı korur: `acik` dalının α'sı × açık `golgeOrani` ≈ 0,06.
  G6  Örtü paneli: `rdlOrtuPaneli` açıkta palet `kart`, ötekilerde `rdlZemin`; ⓘ sayfası · ☰ çekmece · yeni kabuk kartı onu
      çizer (kodda `rdlZemin` kalmaz); açık temada `kart` ≠ `ortu` (panel örtü üstünde görünür).
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
C = KOK / "CryptoHighway"
RENK = C / "Extensions&Enums/Color.swift"
TEMA = C / "Extensions&Enums/SKTema.swift"
ODAK = C / "Components/LFAGame/FocusChamberEnvironment.swift"
M0_ORANI = 0.12 / 0.45

GOLGE = {
    "Components/Animations/ItemDropPopup.swift": 1,
    "Components/CryptoMarket/LinearDotsSlider.swift": 1,
    "Components/Identity/DoctrineInvestitureHost.swift": 1,
    "Components/Identity/IdentityRevealHost.swift": 1,
    "Components/LFAGame/DropMultiplierLockedOverlayHost.swift": 1,
    "Components/LFAGame/LFAOmegatsuResultHost.swift": 1,
    "Components/LeaderBoard/ExpandablePicker.swift": 1,
    "Components/Tutorial/CoachmarkEngine.swift": 1,
    "NewComponents/Activity/CharacterHeroCard.swift": 1,
    "NewComponents/Common/ToastMessageView.swift": 1,
    "NewComponents/Common/TopNavigatorBar.swift": 1,
    "View/Disclaimer/DisclaimerModal.swift": 1,
    "View/Main/Game/LFAPlayView.swift": 2,
    "Components/LFAGame/DoctrineAtmosphere.swift": 1,
    "Components/LFAGame/FocusChamberEnvironment.swift": 2,
    "Components/Signal/OnegetsuOverlay.swift": 4,
    "NewComponents/Common/ReaderLoadingView.swift": 2,
    "NewComponents/Pulse/PulseKit.swift": 1,
    "View/Main/OrderHubView.swift": 1,
    "View/Main/Purchase/PurchaseScreen.swift": 3,
    "Components/Common/TierFrameView.swift": 1,
    "Extensions&Enums/Color.swift": 1,
}
PANEL = ["SK/Bilgi/SKBilgiSayfasi.swift", "SK/Kabuk/SKCekmece.swift", "SK/Kabuk/SKYeniKabukKarti.swift"]


def kod(p: Path) -> str:
    return "\n".join(re.sub(r"\s*//.*$", "", s) for s in p.read_text(encoding="utf-8").split("\n"))


def main() -> int:
    yollar = [RENK, TEMA] + [C / f for f in GOLGE] + [C / f for f in PANEL]
    eksik = [str(p.relative_to(C)) for p in yollar if not p.exists()]
    if eksik:
        print("🔴 VAKUM: dosya yok: " + ", ".join(eksik))
        return 1
    r, t = kod(RENK), kod(TEMA)
    h: list[str] = []

    if not re.search(r"static func rdlGolge\(_ alfa: Double\) -> Color \{\s*TemaYonetici\.ortak\.etkinTema == \.pro\s*"
                     r"\? Color\.colorBlack\.opacity\(alfa\)\s*"
                     r": Color\.colorBlack\.opacity\(alfa \* TemaYonetici\.palet\.golgeOrani\)\s*\}", r):
        h.append("G1 `rdlGolge` Pro'da `colorBlack.opacity(α)`, ötekilerde `α × palet.golgeOrani` değil")

    if not re.search(r"struct SKPalet \{[^}]*\blet golgeOrani: Double", t):
        h.append("G2 `SKPalet.golgeOrani` alanı yok")
    paletler = re.findall(r'case \.(\w+):\s*return SKPalet\(([^)]*)\)', t, re.S)
    if len(paletler) < 9:
        h.append(f"G2 palet okunamadı ({len(paletler)} tema)")
    acik_oran = None
    acik = 0
    for tema, govde in paletler:
        z = re.search(r'zemin: "([0-9A-Fa-f]{6})"', govde)
        k = re.search(r'kart: "([0-9A-Fa-f]{6})"', govde)
        o = re.search(r'ortu: "([0-9A-Fa-f]{6})"', govde)
        g = re.search(r"golgeOrani: ([0-9.]+)", govde)
        if not (z and k and o and g):
            h.append(f"G2 {tema}: zemin/kart/ortu/golgeOrani okunamadı")
            continue
        oran = float(g.group(1))
        if z.group(1).upper() == "FFFFFF":
            acik += 1
            acik_oran = oran
            if abs(oran - M0_ORANI) > 0.01:
                h.append(f"G2 {tema}: açık tema gölge oranı {oran} ≠ M0 {M0_ORANI:.2f}")
            if k.group(1).upper() == o.group(1).upper():
                h.append(f"G6 {tema}: kart {k.group(1)} = örtü {o.group(1)} (panel örtü üstünde görünmez)")
        elif oran != 1:
            h.append(f"G2 {tema}: koyu tema gölge oranı {oran} ≠ 1 (bugünkü α)")
    if paletler and acik < 2:
        h.append(f"G2 açık tema sayısı {acik} (< 2: Simple + Focus)")

    toplam = 0
    for f, n in GOLGE.items():
        k = kod(C / f).count("Color.rdlGolge(")
        toplam += k
        if k != n:
            h.append(f"G3 {f}: `Color.rdlGolge(` {k} yerde (beklenen {n})")

    okuyan = []
    for p in C.rglob("*.swift"):
        k = kod(p).count("palet.golgeOrani")
        if k and not (p == RENK and k == 1):
            okuyan.append(f"{p.relative_to(C)}×{k}")
    if okuyan or "palet.golgeOrani" not in r:
        h.append("G4 `palet.golgeOrani` yalnız `rdlGolge` tanımında okunmalı: " + (", ".join(okuyan) or "tanımda yok"))

    m = re.search(r"Color\.rdlGolge\(acik \? ([0-9.]+) : 0\.42\)", kod(ODAK))
    if not m:
        h.append("G5 odak odası vinyeti `rdlGolge(acik ? … : 0.42)` biçiminde değil")
    elif acik_oran is not None and abs(float(m.group(1)) * acik_oran - 0.06) > 0.005:
        h.append(f"G5 odak vinyeti açıkta α {float(m.group(1)) * acik_oran:.3f} ≠ bugünkü 0,06")

    if not re.search(r"static var rdlOrtuPaneli: Color \{\s*TemaYonetici\.ortak\.etkinTema\.acik \? "
                     r"Color\(hex: TemaYonetici\.palet\.kart\) : rdlZemin\s*\}", r):
        h.append("G6 `rdlOrtuPaneli` açıkta palet `kart`, ötekilerde `rdlZemin` değil")
    for f in PANEL:
        g = kod(C / f)
        if "rdlOrtuPaneli" not in g:
            h.append(f"G6 {f}: örtü paneli `rdlOrtuPaneli` değil")
        if re.search(r"\.rdlZemin\b", g):
            h.append(f"G6 {f}: örtü üstünde `rdlZemin` panel kaldı")

    if h:
        print(f"🔴 golge_rol_guard — {len(h)} ihlal")
        for x in h:
            print("  🔴 " + x)
        return 1
    print(f"✅ golge_rol_guard — token Pro birebir · {len(paletler)} tema ({acik} açık: oran {acik_oran}) · "
          f"{toplam} gölge çağrısı rolde · palet tek kapıdan · odak vinyeti bugünkü α · örtü paneli {len(PANEL)} yerde · 6 yasa")
    return 0


if __name__ == "__main__":
    sys.exit(main())
