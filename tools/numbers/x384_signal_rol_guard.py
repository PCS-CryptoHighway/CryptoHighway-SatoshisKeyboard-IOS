#!/usr/bin/env python3
"""X384 + X385 · SIGNAL ROL: EKSEN TEK BOY · UFUK BAŞLIKLARI ORTAK ORAN (2026-11-17, TF 2017 · V3 Parça S Y1 + Y2 · Ajan W)

═══ NEDEN DOĞDU ══════════════════════════════════════════════════════════════
Activity ve Signal'deki «Güncel Piyasa» / «Current Market» kartının eksen sayıları iki boydaydı: TR
`-1,0 · -0,5 · 0` küçük ve ince, `0,5 · 1,0` büyük (EN aynı). Kök `TrendChart.swift`: `skTekSatir()`
(lineLimit 1 + `minimumScaleFactor`) beş sayının KABINA verilmişti; SwiftUI bunu her `Text`e ayrı
uygular. 64 pt aralıklı satır (≈ 400 pt) karta sığmayınca HStack eksi işaretli iki sayıyı ve sağı
boşluk dolgulu «0    »ı kendi oranlarıyla sıkıştırdı. Aynı rol (eksen sayısı, `satirMetni`) iki boy =
plan § 0.3 «Rol kuralları» ihlali. Onarım: her sayı okun kendi çentiğinin altında (`signalArrow.svg`
çentikleri 81 · 161 · 241 → adım 80 pt), `fixedSize` ile tam boyda; kendi başına küçülen sayı yok.

X385: aynı kartın altındaki üç ufuk başlığı (`Macro Environment` · `Medium` · `Long`; TR `Makro Ortam` ·
`Orta` · `Uzun`) aynı rol (`kartBasligi`). EN «Environment» makro kartına tam boyda sığmıyor, yalnız o
başlık kendi `minimumScaleFactor(0.6)`ıyla küçülüyordu. Onay 292 kalem 5 kalıbı: kardeşler ORTAK oranla,
var olan şerit merdiveniyle (`SKMetinSozlesmesi.seritBasamaklari` 1 · 0,92 · 0,84 · 0,76) küçülür.

═══ YASALAR ══════════════════════════════════════════════════════════════════
  E1 · KENDİ BAŞINA KÜÇÜLME YOK — `TrendChart.swift`te `skTekSatir` / `minimumScaleFactor` yok.
  E2 · BEŞ SAYI ÇENTİKTE   — beş eksen `Text`i `.fixedSize()` taşır, ofsetleri −2 · −1 · 0 · 1 · 2 ×
                             `eksenAdimi`; boşluk dolgulu sayı («0    ») yok.
  E3 · ADIM = ÇENTİK        — `eksenAdimi` `signalArrow.svg` çentik aralığına eşit (±1 pt) ve orta
                             çentik görselin ortasında (ofset 0 = orta).
  E4 · AYNI ROL             — eksen kabı `satirMetni` (onaylı dikey eksen `Probabilities.swift` beş sayısı
                             da `satirMetni`, ölçeksiz); iki eksenin rolü aynı.
  E5 · AYNI TÜRDEN HER YER  — `signalArrow` eksenini çizen tek bileşen `TrendChart` (başka kopya yok).
  B1 · ORTAK ORAN           — üç ufuk başlığının her biri `.rdlYazi(.kartBasligi)` + `.environment(
                             \.skYaziOlcegi, baslikOlcegi)`; başka oranla çizilen ufuk başlığı yok.
  B2 · MERDİVEN             — `ortakBaslikOlcegi` basamakları `SKMetinSozlesmesi.seritBasamaklari`ndan,
                             tabanı `asgariOlcek`; sabit oran (0,92 · 0,84 · 0,6 …) yazılmaz.
  B3 · DAVRANIŞ (swiftc)    — gerçek `ortakBaslikOlcegi` + gerçek `SKMetinSozlesmesi` derlenir: sığan İLK
                             basamak, sığmazsa taban, ölçü yoksa 1 (11 vaka).
  B4 · ÖLÇÜ                 — yuva makro başlığın kendisinden (`onGeometryChange` → `makroYuva`), doğal
                             genişlik ölçek 1'deki gizli `fixedSize` kopyadan (`makroDogal`).
  V1 · ÖLÇÜLEMEDİ          — dosya okunamadı / çapa yok / swiftc yok.

Mutasyon: `python3 tools/numbers/x384_signal_rol_mutasyon.py`. Kök: `SK_X384_KOK` (mutasyon kopyası).
"""
from __future__ import annotations

import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(os.environ.get("SK_X384_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
TREND = UYG / "Components/Signal/TrendChart.swift"
OLAS = UYG / "Components/Signal/Probabilities.swift"
SVG = UYG / "Assets.xcassets/Images/signal/signalArrow.imageset/signalArrow.svg"
IKI = UYG / "SK/Bilgi/SKIkiKatman.swift"

# (doğal, yuva) → beklenen oran. Basamaklar 1 · 0,92 · 0,84 · 0,76.
B3_VAKALAR = [
    (40.0, 76.0, 1.0),     # TR «Makro» tam boy sığar
    (90.0, 90.0, 1.0),     # tam sınır
    (90.0, 83.0, 0.92),
    (90.0, 82.7, 0.84),
    (90.0, 75.6, 0.84),
    (90.0, 75.5, 0.76),    # EN «Environment» 402 pt (kare: yuva ≈ 74–76)
    (90.0, 68.4, 0.76),
    (90.0, 60.0, 0.76),    # tabanda da sığmaz → taban (son çare başlığın kendi ölçeği)
    (0.0, 76.0, 1.0),      # ölçü gelmedi → tam boy
    (90.0, 0.0, 1.0),
    (-1.0, 50.0, 1.0),
]
B3_HARNESS = """
import Foundation
import CoreGraphics
let vakalar: [(CGFloat, CGFloat)] = [%s]
for (d, y) in vakalar { print("VAKA|\\(d)|\\(y)|\\(Probabilities.ortakBaslikOlcegi(dogal: d, yuva: y))") }
"""

YASALAR = {
    "E1": "eksen sayısı kendi başına küçülmez",
    "E2": "beş sayı çentikte, fixedSize",
    "E3": "eksenAdimi = svg çentik aralığı",
    "E4": "iki eksen aynı rol (satirMetni)",
    "E5": "signalArrow ekseni tek bileşende",
    "B1": "üç ufuk başlığı ortak oranla",
    "B2": "oran şerit merdiveninden",
    "B3": "ortakBaslikOlcegi davranışı (swiftc)",
    "B4": "yuva + doğal genişlik ölçüsü",
}


def b3_kos(olas: str, iki: str) -> list[str]:
    """Gerçek işlevi derler; yasa ihlallerini döner. Ölçülemezse RuntimeError."""
    blok = re.search(r"// X385-OLCEK:BAS\n(.*?)// X385-OLCEK:SON", olas, re.S)
    soz = re.search(r"\nenum SKMetinSozlesmesi \{.*?\n\}", iki, re.S)
    if not blok or not soz:
        raise RuntimeError("X385-OLCEK bloğu ya da SKMetinSozlesmesi bulunamadı")
    swiftc = shutil.which("swiftc")
    if not swiftc:
        raise RuntimeError("swiftc yok")
    kaynak = ("import Foundation\nimport CoreGraphics\n" + soz.group(0) + "\nstruct Probabilities {\n"
              + blok.group(1) + "}\n")
    vakalar = ", ".join(f"({d}, {y})" for d, y, _ in B3_VAKALAR)
    with tempfile.TemporaryDirectory(prefix="sk-x385-") as tmp:
        yol = Path(tmp)
        (yol / "Olcek.swift").write_text(kaynak, encoding="utf-8")
        (yol / "main.swift").write_text(B3_HARNESS % vakalar, encoding="utf-8")
        d = subprocess.run([swiftc, "-o", str(yol / "n"), str(yol / "main.swift"), str(yol / "Olcek.swift")],
                           capture_output=True, text=True, timeout=300)
        if d.returncode != 0:
            raise RuntimeError("derlenmedi: " + (d.stderr or "")[-800:])
        k = subprocess.run([str(yol / "n")], capture_output=True, text=True, timeout=60)
    satir = [s.split("|") for s in k.stdout.splitlines() if s.startswith("VAKA|")]
    if len(satir) != len(B3_VAKALAR):
        raise RuntimeError(f"{len(B3_VAKALAR)} vaka beklendi, {len(satir)} okundu")
    hata = []
    for (dd, yy, bek), (_, _, _, cikti) in zip(B3_VAKALAR, satir):
        if abs(float(cikti) - bek) > 1e-6:
            hata.append(f"doğal {dd} · yuva {yy} → {cikti} (beklenen {bek})")
    return hata


def kodsuz(t: str) -> str:
    """Satır yorumlarını atar (yorumdaki eski kod yasaya girmez)."""
    return "\n".join(re.sub(r"//.*$", "", s) for s in t.splitlines())


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in [*YASALAR, "V1"]}
    try:
        trend = TREND.read_text(encoding="utf-8")
        olas = OLAS.read_text(encoding="utf-8")
        svg = SVG.read_text(encoding="utf-8")
        iki = IKI.read_text(encoding="utf-8")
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

    # B1 · üç ufuk başlığı
    basliklar = [r'Text\("Macro\\nEnvironment"\)', r'Text\("Medium"\)', r'Text\(AppLocale\.t\("signal\.horizon\.long"\)\)']
    ok_ = r'(?:\s*//[^\n]*)?\s*\.rdlYazi\(\.kartBasligi\)\s*\.environment\(\\\.skYaziOlcegi, baslikOlcegi\)'
    for b in basliklar:
        if len(re.findall(b + ok_, olas)) != 1:
            yasa["B1"].append(f"{b} ortak oranla çizilmiyor")
    if len(re.findall(r"\.environment\(\\\.skYaziOlcegi, baslikOlcegi\)", kodsuz(olas))) != 3:
        yasa["B1"].append("ortak oran tam üç başlıkta değil")

    # B2 · merdiven
    blok = re.search(r"static func ortakBaslikOlcegi\(dogal: CGFloat, yuva: CGFloat\) -> CGFloat \{(.*?)\n    \}", olas, re.S)
    if not blok:
        yasa["V1"].append("ortakBaslikOlcegi bulunamadı")
    else:
        g = kodsuz(blok.group(1))
        if "SKMetinSozlesmesi.seritBasamaklari" not in g or "SKMetinSozlesmesi.asgariOlcek" not in g:
            yasa["B2"].append("basamaklar / taban şerit merdiveninden değil")
        sabit = re.findall(r"\b0\.\d+", g)
        if sabit:
            yasa["B2"].append(f"sabit oran yazılmış: {sabit}")

    # B3 · davranış
    try:
        yasa["B3"].extend(b3_kos(olas, iki))
    except RuntimeError as e:
        yasa["V1"].append(f"B3: {e}")

    # B4 · ölçü
    if not re.search(r'\.onGeometryChange\(for: CGFloat\.self\) \{ \$0\.size\.width \} action: \{ makroYuva = \$0 \}', olas):
        yasa["B4"].append("makroYuva makro başlıktan ölçülmüyor")
    if not re.search(r'Text\("Macro\\nEnvironment"\)\s*\.rdlYazi\(\.kartBasligi\)\s*\.environment\(\\\.skYaziOlcegi, 1\)'
                     r'[^}]*?\.fixedSize\(\)\s*\.hidden\(\)\s*\.onGeometryChange\(for: CGFloat\.self\) \{ \$0\.size\.width \} '
                     r'action: \{ makroDogal = \$0 \}', olas, re.S):
        yasa["B4"].append("makroDogal ölçek 1'deki gizli fixedSize kopyadan ölçülmüyor")
    if "Self.ortakBaslikOlcegi(dogal: makroDogal, yuva: makroYuva)" not in olas:
        yasa["B4"].append("baslikOlcegi iki ölçüden türemiyor")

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
    print("🟢 x384_signal_rol temiz (eksen tek boy · üç başlık ortak oran · swiftc 11 vaka)" if not kirmizi else "🔴 x384_signal_rol KIRMIZI")
    return 1 if kirmizi else 0


if __name__ == "__main__":
    raise SystemExit(main())
