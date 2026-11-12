#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""cukur_rol_guard — X127-3 (X95 siyah rol notu, dilim 3/5, orkestra kabulü): kart İÇİNDEKİ gömük zemin TEMA ROLÜDÜR.

Önce: 28 yer segment, çip, rozet ve beyan kutusunun zeminini sabit siyah α ile çiziyordu (`.colorBlack.opacity(α)` /
`Color.black.opacity(α)`). Simple/Focus'ta beyaz zeminde gri leke oluyordu: Quantum beyan kutusu #BFBFBF, üstündeki soluk
yazı ≈ 2,7:1 (X95-SIYAH-kare). Pro ve koyu temalar birebir: `rdlCukur(α)` orada varlık kataloğunun `colorBlack`'i, α çağrıdan.
Dayanak (KARAR 16): AI Automation L260 [00:25:10] eski renk sızıntısı taranır · L243 [01:03:11] stil tarifi tek dosyada ·
S4 (L250 · L259 · L275) süs okunabilirliği bozamaz.

  Ç1  `Color.rdlCukur(_:)`: Pro ve `cukurOpak == false` → `colorBlack.opacity(α)`; açık temalar → `palet.girdi` opak.
  Ç2  Palet: `SKPalet.cukurOpak` var; 9 tema; açık temalar (zemin FFFFFF) `true`, ötekiler `false`; açıkta `girdi` ne
      zemin ne kart (gömük alan görünür kalır).
  Ç3  Notun 28 çukur satırı token'la yazar: her dosyada `Color.rdlCukur(` beklenen sayıda; toplam 28.
  Ç4  Çivi: rol YALNIZ palet üzerinden okunur — `palet.cukurOpak` kodda tek yerde, `rdlCukur` tanımında.
  Ç5  Seçim α'da kaybolmaz: açıkta α yok sayılır, bu yüzden α'sı koşullu (`? :`) her çukur bilinen yerdedir ve seçimi
      ikinci bir işaretle de gösterir (✓ ya da aksan kenarı).
  Ç6  AA: açık temalarda soluk ve ana metin çukur (`girdi`), kart ve zemin üstünde ≥ 4,5 (Quantum beyan kutusu yazısı soluk).
      Orkestra kararı 2026-11-12: açık soluk #707070 → #6A6A6A (çukurda 4,16 idi); M0 `--muted` aynı (M0/kayit/x127-3).
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
C = KOK / "CryptoHighway"
RENK = C / "Extensions&Enums/Color.swift"
TEMA = C / "Extensions&Enums/SKTema.swift"
ESIK = 4.5

CUKUR = {
    "Components/Common/TierFrameView.swift": 1,
    "Components/Footing/FootingSerit.swift": 1,
    "Components/LFAGame/LFAPairSelectCard.swift": 1,
    "Components/MainTab/SideMenuView.swift": 1,
    "Components/Profile/IdentityShowcaseCard.swift": 1,
    "Components/Settings/FPSCounterHUD.swift": 1,
    "Components/Settings/GraphicsSettingsView.swift": 1,
    "Components/Settings/NotificationsSettingsView.swift": 1,
    "NewComponents/Common/DoctrineSegmentedControl.swift": 1,
    "NewComponents/Terminal/LongShortSheet/LongShortSheet.swift": 4,
    "NewComponents/Terminal/TerminalCashCardInfo.swift": 1,
    "View/Main/Achievements/AchievementsView.swift": 1,
    "View/Main/Forge/QuantumForgeView.swift": 7,
    "View/Main/Game/CryptoEquipmentView.swift": 1,
    "View/Main/Game/LFAPlayView.swift": 1,
    "View/Main/Signal/Signal.swift": 2,
    "View/Main/Terminal/CryptoView.swift": 2,
}
# α'sı seçime bağlı çukurlar: (dosya, koşul, ikinci işaretin deseni)
SECIM = [
    ("Components/LFAGame/LFAPairSelectCard.swift", "currentMode == mode",
     r"strokeBorder\(accent\.opacity\(currentMode == mode \? 0\.4 : 0\)"),
    ("Components/Settings/GraphicsSettingsView.swift", "selected",
     r"\.stroke\(selected \?"),
    ("View/Main/Terminal/CryptoView.swift", "selectedCoin == coin.symbol",
     r"if selectedCoin == coin\.symbol \{\s*Image\(systemName: \"checkmark\"\)"),
]


def kod(p: Path) -> str:
    return "\n".join(re.sub(r"\s*//.*$", "", s) for s in p.read_text(encoding="utf-8").split("\n"))


def parlaklik(h: str) -> float:
    c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    c = [x / 12.92 if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4 for x in c]
    return 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2]


def kontrast(a: str, b: str) -> float:
    x, y = sorted((parlaklik(a), parlaklik(b)), reverse=True)
    return (x + 0.05) / (y + 0.05)


def main() -> int:
    yollar = [RENK, TEMA] + [C / f for f in CUKUR]
    eksik = [str(p.relative_to(C)) for p in yollar if not p.exists()]
    if eksik:
        print("🔴 VAKUM: dosya yok: " + ", ".join(eksik))
        return 1
    r, t = kod(RENK), kod(TEMA)
    h: list[str] = []

    if not re.search(r"static func rdlCukur\(_ alfa: Double\) -> Color \{\s*TemaYonetici\.ortak\.etkinTema != \.pro && "
                     r"TemaYonetici\.palet\.cukurOpak\s*\? Color\(hex: TemaYonetici\.palet\.girdi\)\s*"
                     r": Color\.colorBlack\.opacity\(alfa\)\s*\}", r):
        h.append("Ç1 `rdlCukur` Pro/koyuda `colorBlack.opacity(α)`, açıkta `palet.girdi` opak değil")

    if not re.search(r"struct SKPalet \{[^}]*\blet cukurOpak: Bool", t):
        h.append("Ç2 `SKPalet.cukurOpak` alanı yok")
    paletler = re.findall(r'case \.(\w+):\s*return SKPalet\(([^)]*)\)', t, re.S)
    if len(paletler) < 9:
        h.append(f"Ç2 palet okunamadı ({len(paletler)} tema)")
    acik, en_dusuk = 0, 99.0
    for tema, govde in paletler:
        alan = dict(re.findall(r'(\w+): "([0-9A-Fa-f]{6})"', govde))
        op = re.search(r"cukurOpak: (true|false)", govde)
        if not op or not all(k in alan for k in ("zemin", "kart", "girdi", "soluk", "metin")):
            h.append(f"Ç2 {tema}: zemin/kart/girdi/soluk/metin/cukurOpak okunamadı")
            continue
        zemin, kart, girdi = alan["zemin"].upper(), alan["kart"].upper(), alan["girdi"].upper()
        if zemin == "FFFFFF":
            acik += 1
            if op.group(1) != "true":
                h.append(f"Ç2 {tema}: açık tema çukuru opak değil (siyah α beyazda gri leke)")
            if girdi in (zemin, kart):
                h.append(f"Ç2 {tema}: girdi {girdi} zemin/kartla aynı (gömük alan görünmez)")
            for rol in ("soluk", "metin"):
                for yuzey, renk in (("çukur", girdi), ("kart", kart), ("zemin", zemin)):
                    k = kontrast(alan[rol], renk)
                    en_dusuk = min(en_dusuk, k)
                    if k < ESIK:
                        h.append(f"Ç6 {tema}: {rol} {alan[rol]} / {yuzey} {renk} = {k:.2f}:1 < {ESIK}")
        elif op.group(1) != "false":
            h.append(f"Ç2 {tema}: koyu tema çukuru opak (bugünkü siyah α değil)")
    if paletler and acik < 2:
        h.append(f"Ç2 açık tema sayısı {acik} (< 2: Simple + Focus)")

    toplam = 0
    for f, n in CUKUR.items():
        k = kod(C / f).count("Color.rdlCukur(")
        toplam += k
        if k != n:
            h.append(f"Ç3 {f}: `Color.rdlCukur(` {k} yerde (beklenen {n})")
    if toplam != sum(CUKUR.values()):
        h.append(f"Ç3 toplam {toplam} ≠ {sum(CUKUR.values())}")

    okuyan = []
    for p in C.rglob("*.swift"):
        k = kod(p).count("palet.cukurOpak")
        if k and not (p == RENK and k == 1):
            okuyan.append(f"{p.relative_to(C)}×{k}")
    if okuyan or "palet.cukurOpak" not in r:
        h.append("Ç4 `palet.cukurOpak` yalnız `rdlCukur` tanımında okunmalı: " + (", ".join(okuyan) or "tanımda yok"))

    bilinen = {f: kosul for f, kosul, _ in SECIM}
    for p in C.rglob("*.swift"):
        for m in re.finditer(r"rdlCukur\(([^()\n]*\?[^()\n]*)\)", kod(p)):
            f = str(p.relative_to(C))
            if f not in bilinen or bilinen[f] not in m.group(1):
                h.append(f"Ç5 {f}: α'sı koşullu çukur `{m.group(1).strip()}` bilinmiyor (açıkta seçim kaybolur)")
    for f, kosul, desen in SECIM:
        if not re.search(desen, kod(C / f)):
            h.append(f"Ç5 {f}: `{kosul}` seçimi ikinci işaretini (✓ / aksan kenarı) kaybetti")

    if h:
        print(f"🔴 cukur_rol_guard — {len(h)} ihlal")
        for x in h:
            print("  🔴 " + x)
        return 1
    print(f"✅ cukur_rol_guard — token Pro/koyu birebir · {len(paletler)} tema ({acik} açık: girdi opak) · "
          f"{toplam} çukur yeri rolde · palet tek kapıdan · {len(SECIM)} seçim ikinci işaretli · "
          f"açıkta yazı/çukur en düşük {en_dusuk:.2f}:1 · 6 yasa")
    return 0


if __name__ == "__main__":
    sys.exit(main())
