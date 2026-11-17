#!/usr/bin/env python3
"""X384 · SIGNAL «GÜNCEL PİYASA» EKSENİ TEK BOY (2026-11-17, TF 2017 · V3 Parça S Y1 · Ajan W)

═══ NEDEN DOĞDU ══════════════════════════════════════════════════════════════
Activity ve Signal'deki «Güncel Piyasa» / «Current Market» kartının eksen sayıları iki boydaydı: TR
`-1,0 · -0,5 · 0` küçük ve ince, `0,5 · 1,0` büyük (EN aynı). Kök `TrendChart.swift`: `skTekSatir()`
(lineLimit 1 + `minimumScaleFactor`) beş sayının KABINA verilmişti; SwiftUI bunu her `Text`e ayrı
uygular. 64 pt aralıklı satır (≈ 400 pt) karta sığmayınca HStack eksi işaretli iki sayıyı ve sağı
boşluk dolgulu «0    »ı kendi oranlarıyla sıkıştırdı. Aynı rol (eksen sayısı, `satirMetni`) iki boy =
plan § 0.3 «Rol kuralları» ihlali. Onarım: her sayı okun kendi çentiğinin altında (`signalArrow.svg`
çentikleri 81 · 161 · 241 → adım 80 pt), `fixedSize` ile tam boyda; kendi başına küçülen sayı yok.

═══ YASALAR ══════════════════════════════════════════════════════════════════
  E1 · KENDİ BAŞINA KÜÇÜLME YOK — `TrendChart.swift`te `skTekSatir` / `minimumScaleFactor` yok.
  E2 · BEŞ SAYI ÇENTİKTE   — beş eksen `Text`i `.fixedSize()` taşır, ofsetleri −2 · −1 · 0 · 1 · 2 ×
                             `eksenAdimi`; boşluk dolgulu sayı («0    ») yok.
  E3 · ADIM = ÇENTİK        — `eksenAdimi` `signalArrow.svg` çentik aralığına eşit (±1 pt) ve orta
                             çentik görselin ortasında (ofset 0 = orta).
  E4 · AYNI ROL             — eksen kabı `satirMetni` (onaylı dikey eksen `Probabilities.swift` beş sayısı
                             da `satirMetni`, ölçeksiz); iki eksenin rolü aynı.
  E5 · AYNI TÜRDEN HER YER  — `signalArrow` eksenini çizen tek bileşen `TrendChart` (başka kopya yok).
  V1 · ÖLÇÜLEMEDİ          — dosya okunamadı / çapa yok.

Mutasyon: `python3 tools/numbers/x384_signal_rol_mutasyon.py`. Kök: `SK_X384_KOK` (mutasyon kopyası).
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X384_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
TREND = UYG / "Components/Signal/TrendChart.swift"
OLAS = UYG / "Components/Signal/Probabilities.swift"
SVG = UYG / "Assets.xcassets/Images/signal/signalArrow.imageset/signalArrow.svg"

YASALAR = {
    "E1": "eksen sayısı kendi başına küçülmez",
    "E2": "beş sayı çentikte, fixedSize",
    "E3": "eksenAdimi = svg çentik aralığı",
    "E4": "iki eksen aynı rol (satirMetni)",
    "E5": "signalArrow ekseni tek bileşende",
}


def kodsuz(t: str) -> str:
    """Satır yorumlarını atar (yorumdaki eski kod yasaya girmez)."""
    return "\n".join(re.sub(r"//.*$", "", s) for s in t.splitlines())


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in [*YASALAR, "V1"]}
    try:
        trend = TREND.read_text(encoding="utf-8")
        olas = OLAS.read_text(encoding="utf-8")
        svg = SVG.read_text(encoding="utf-8")
    except OSError as e:
        print(f"⚪ V1 ÖLÇÜLEMEDİ — {e}")
        return 2
    tk = kodsuz(trend)

    # E1
    for desen in (r"\.skTekSatir\(", r"\.minimumScaleFactor\("):
        if re.search(desen, tk):
            yasa["E1"].append(f"TrendChart.swift `{desen}` taşıyor (her Text kendi oranıyla küçülür)")

    # E2
    sayilar = re.findall(
        r'Text\(verbatim: (SKSayi\.sayi\((-?[0-9.]+), hane: 1, dil: AppLocale\.paraDili\)|"([^"]*)")\)\s*'
        r'\.fixedSize\(\)(?:\.offset\(x: (-?\d) \* Self\.eksenAdimi\))?', tk)
    beklenen = {"-1.0": -2, "-0.5": -1, "0": 0, "0.5": 1, "1.0": 2}
    gorulen = {}
    for _, sayi, lit, ofs in sayilar:
        anahtar = sayi if sayi else lit
        gorulen[anahtar] = int(ofs) if ofs else 0
    if gorulen != beklenen:
        yasa["E2"].append(f"eksen sayıları / ofsetleri {gorulen} ≠ {beklenen}")
    if re.search(r'Text\(verbatim: "\s*0\s+"\)|Text\(verbatim: "\s+0\s*"\)', tk):
        yasa["E2"].append("boşluk dolgulu «0» duruyor (hiza dolguyla değil ofsetle)")
    if re.search(r"HStack\(spacing: normalizeWidth\(64\)\)", tk):
        yasa["E2"].append("eski 64 pt aralıklı satır duruyor")

    # E3
    m = re.search(r"static let eksenAdimi: CGFloat = ([0-9.]+)", tk)
    gen = re.search(r'<svg width="([0-9.]+)"', svg)
    cent = sorted({float(x) for x in re.findall(r"M([0-9.]+) 1\.5V", svg)})
    if not m or not gen or len(cent) != 3:
        yasa["V1"].append(f"eksenAdimi / svg genişliği / 3 çentik okunamadı (çentik {cent})")
    else:
        adim, w = float(m.group(1)), float(gen.group(1))
        araliklar = [b - a for a, b in zip(cent, cent[1:])]
        if any(abs(a - adim) > 1 for a in araliklar):
            yasa["E3"].append(f"eksenAdimi {adim} ≠ svg çentik aralığı {araliklar}")
        if abs(cent[1] - w / 2) > 1:
            yasa["E3"].append(f"orta çentik {cent[1]} görselin ortasında değil ({w / 2})")
        if abs(2 * adim - (w / 2)) > 3:
            yasa["E3"].append(f"uç sayılar (±{2 * adim}) okun uçlarında değil (yarı genişlik {w / 2})")

    # E4
    if not re.search(r"\}\s*(?://[^\n]*\n\s*)*\.rdlYazi\(\.satirMetni\)\s*\.foregroundStyle", trend):
        yasa["E4"].append("TrendChart ekseni `satirMetni` rolünde değil")
    dikey = re.findall(r"Text\(verbatim: SKSayi\.sayi\((-?[0-9.]+), hane: 1, dil: AppLocale\.paraDili\)\)\s*"
                       r"\.rdlYazi\(\.(\w+)\)\.skTekSatir\(\)", olas)
    dikey0 = re.findall(r'Text\("0"\)\s*\.rdlYazi\(\.(\w+)\)', olas)
    if len(dikey) != 4 or len(dikey0) != 1:
        yasa["V1"].append(f"Probabilities dikey ekseni okunamadı ({len(dikey)} + {len(dikey0)})")
    elif {r for _, r in dikey} | set(dikey0) != {"satirMetni"}:
        yasa["E4"].append(f"onaylı dikey eksen rolü {set(r for _, r in dikey) | set(dikey0)} ≠ satirMetni")

    # E5
    for p in sorted(UYG.rglob("*.swift")):
        if p == TREND:
            continue
        try:
            t = kodsuz(p.read_text(encoding="utf-8"))
        except OSError:
            continue
        if 'Image("signalArrow")' in t:
            yasa["E5"].append(f"{p.relative_to(KOK)} signalArrow eksenini kendi çiziyor (TrendChart kullanılmalı)")

    kirmizi = [k for k, v in yasa.items() if v]
    for k in YASALAR:
        if yasa[k]:
            print(f"🔴 {k} {YASALAR[k]}")
            for s in yasa[k]:
                print(f"     · {s}")
        else:
            print(f"✓ {k} {YASALAR[k]}")
    if yasa["V1"]:
        print("⚪ V1 ÖLÇÜLEMEDİ")
        for s in yasa["V1"]:
            print(f"     · {s}")
        return 2
    print("🟢 x384_signal_rol temiz" if not kirmizi else "🔴 x384_signal_rol KIRMIZI")
    return 1 if kirmizi else 0


if __name__ == "__main__":
    raise SystemExit(main())
