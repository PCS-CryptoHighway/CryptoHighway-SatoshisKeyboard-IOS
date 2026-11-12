#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""kazima_rol_guard — X127-5 (X95 siyah rol notu, dilim 5/5, orkestra kabulü): oyma yazının alt katmanı TEMA ROLÜDÜR.

Notun 14 «metin altı» satırı ölçüyle ikiye ayrıldı (X127-5-kare):
- KAZIMA (5): üst katman TEMALI yazı ya da glif (`rdlMetin`, `rdlAltinMetin`) — oyma değer, VIP oyma yazı, Zincir oyması, eşya
  yıldızı, satın alma ✓. Açıkta üst katman koyu; siyah alt katman onu bulandırıyordu, beyaz alt katman ışık verir (letterpress).
- KONTUR / SAHNE (9) siyah kalır: LFA kombo sayısı SABİT beyaz (açıkta açık materyal üstünde: beyaz ya da saydam kontur yazıyı
  okunmaz bırakır), LFA «+$» rakamı kimlik rengi (`wornAccent`) 4 yönlü 1 px kontur, Onegetsu lazer çizgisi ve Reader yükleme
  perde sahnesinin içinde. Rol kontura uygulanmaz — perde emsali.
Pro birebir: `rdlKazima(α)` Pro'da varlık kataloğunun `colorBlack`'i, α çağrıdan.
Dayanak (KARAR 16): AI Automation L260 [00:25:10] eski renk sızıntısı taranır · S4 (L250 · L259 · L275) süs okunabilirliği bozamaz.

  K1  `Color.rdlKazima(_:)`: Pro → `colorBlack.opacity(α)`; öteki temalar → `Color(hex: palet.kazima).opacity(α)`.
  K2  Palet: `SKPalet.kazima` var; 9 tema; kazıma ana metnin zıt tonu (kazıma × metin ≥ 4,5); koyu temalar 000000 (bugünkü).
  K3  Beş kazıma yeri token'la yazar.
  K4  Çivi: rol YALNIZ palet üzerinden okunur — `palet.kazima` kodda tek yerde, `rdlKazima` tanımında.
  K5  Kontur / sahne (9 satır) siyah kalır ve o dosyalarda `rdlKazima` yok.
  K6  Kazımanın üstündeki katman TEMALI rol (kazıma onun zıttıdır; sabit renkli üst katman kazıma alamaz).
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

# dosya → üst katmanın temalı rolü (K6)
KAZIMA = {
    "Components/Common/ItemIcon.swift": r'Image\(systemName: "star\.fill"\)\s*\.font\([^\n]*\n\s*\.foregroundStyle\(Color\.rdlAltinMetin\)\s*\.shadow\(color: Color\.rdlKazima',
    "Components/LFAGame/Zincir/ZincirSahnesi.swift": r"Color\.rdlKazima\(0\.55\)\)\s*\.offset\(y: 1\)\s*Text\(text\)\s*\.foregroundStyle\(Color\.rdlMetin\)",
    "NewComponents/Activity/CharacterHeroCard.swift": r"Text\(deed\.value\)\.foregroundStyle\(Color\.rdlKazima\(0\.5\)\)\.offset\(y: 1\)\s*Text\(deed\.value\)\.foregroundStyle\(Color\.rdlMetin",
    "View/Main/Purchase/PurchaseScreen.swift": r'Image\(systemName: "checkmark\.circle\.fill"\)\s*\.font\([^\n]*\n\s*\.foregroundStyle\(Color\.rdlMetin[^\n]*\n\s*\.shadow\(color: Color\.rdlKazima',
    "View/Main/VIP/VIPStatusView.swift": r"Color\.rdlKazima\(0\.55\)\)\s*\.offset\(y: 1\)\s*Text\(text\)\s*\.foregroundStyle\(Color\.rdlMetin\)",
}
# dosya → siyah kalması gereken kontur / sahne satırları (K5)
KONTUR = {
    "Components/Signal/LFAButton.swift": [r"\.foregroundStyle\(comboAccent\([^\n]*\n[^\n]*\n\s*\.shadow\(color: \.black\.opacity\(0\.5\), radius: 1\)"],
    "View/Main/Game/LFAPlayView.swift": [r"\.shadow\(color: \.black, radius: 0, x: 1, y: 0\)", r"\.shadow\(color: \.black, radius: 0, x: -1, y: 0\)",
                                         r"\.shadow\(color: \.black, radius: 0, x: 0, y: 1\)", r"\.shadow\(color: \.black, radius: 0, x: 0, y: -1\)"],
    "Components/Signal/OnegetsuOverlay.swift": [r"\.fill\(Color\.black\)[^\n]*\n[^\n]*\n[^\n]*\n\s*\.shadow\(color: \.black\.opacity\(0\.5\), radius: 1\)"],
    "NewComponents/Common/ReaderLoadingView.swift": [r"\.shadow\(color: \.black\.opacity\(0\.9\), radius: 4\)",
                                                     r"(?s)\.shadow\(color: \.black\.opacity\(0\.85\), radius: 3\).*\.shadow\(color: \.black\.opacity\(0\.85\), radius: 3\)"],
}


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
    yollar = [RENK, TEMA] + [C / f for f in KAZIMA] + [C / f for f in KONTUR]
    eksik = [str(p.relative_to(C)) for p in yollar if not p.exists()]
    if eksik:
        print("🔴 VAKUM: dosya yok: " + ", ".join(eksik))
        return 1
    r, t = kod(RENK), kod(TEMA)
    h: list[str] = []

    if not re.search(r"static func rdlKazima\(_ alfa: Double\) -> Color \{\s*TemaYonetici\.ortak\.etkinTema == \.pro\s*"
                     r"\? Color\.colorBlack\.opacity\(alfa\)\s*"
                     r": Color\(hex: TemaYonetici\.palet\.kazima\)\.opacity\(alfa\)\s*\}", r):
        h.append("K1 `rdlKazima` Pro'da `colorBlack.opacity(α)`, ötekilerde `palet.kazima` α'lı değil")

    if not re.search(r"struct SKPalet \{[^}]*\blet kazima: String", t):
        h.append("K2 `SKPalet.kazima` alanı yok")
    paletler = re.findall(r'case \.(\w+):\s*return SKPalet\(([^)]*)\)', t, re.S)
    if len(paletler) < 9:
        h.append(f"K2 palet okunamadı ({len(paletler)} tema)")
    en_dusuk = 99.0
    for tema, govde in paletler:
        z = re.search(r'zemin: "([0-9A-Fa-f]{6})"', govde)
        m = re.search(r'metin: "([0-9A-Fa-f]{6})"', govde)
        k = re.search(r'kazima: "([0-9A-Fa-f]{6})"', govde)
        if not (z and m and k):
            h.append(f"K2 {tema}: zemin/metin/kazima okunamadı")
            continue
        oran = kontrast(k.group(1), m.group(1))
        en_dusuk = min(en_dusuk, oran)
        if oran < ESIK:
            h.append(f"K2 {tema}: kazıma {k.group(1)} / metin {m.group(1)} = {oran:.2f}:1 < {ESIK} (zıt ton değil)")
        if z.group(1).upper() != "FFFFFF" and k.group(1).upper() != "000000":
            h.append(f"K2 {tema}: koyu tema kazıması {k.group(1)} ≠ 000000 (bugünkü)")

    for f, desen in KAZIMA.items():
        g = kod(C / f)
        if g.count("Color.rdlKazima(") != 1:
            h.append(f"K3 {f}: `Color.rdlKazima(` {g.count('Color.rdlKazima(')} yerde (beklenen 1)")
        if not re.search(desen, g):
            h.append(f"K6 {f}: kazımanın üst katmanı temalı rol değil")

    okuyan = []
    for p in C.rglob("*.swift"):
        k = kod(p).count("palet.kazima")
        if k and not (p == RENK and k == 1):
            okuyan.append(f"{p.relative_to(C)}×{k}")
    if okuyan or "palet.kazima" not in r:
        h.append("K4 `palet.kazima` yalnız `rdlKazima` tanımında okunmalı: " + (", ".join(okuyan) or "tanımda yok"))

    for f, desenler in KONTUR.items():
        g = kod(C / f)
        for d in desenler:
            if not re.search(d, g):
                h.append(f"K5 {f}: siyah kontur/sahne satırı yerinde değil")
        if "rdlKazima" in g:
            h.append(f"K5 {f}: kontur/sahne kazıma rolüne göçmüş (siyah kalır)")

    if h:
        print(f"🔴 kazima_rol_guard — {len(h)} ihlal")
        for x in h:
            print("  🔴 " + x)
        return 1
    print(f"✅ kazima_rol_guard — token Pro birebir · {len(paletler)} tema (kazıma/metin en düşük {en_dusuk:.2f}:1) · "
          f"{len(KAZIMA)} kazıma yeri rolde, üstü temalı · palet tek kapıdan · kontur/sahne 9 satır siyah · 6 yasa")
    return 0


if __name__ == "__main__":
    sys.exit(main())
