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
  E1 · KENDİ BAŞINA KÜÇÜLME YOK — `TrendChart.swift`te `skTekSatir` / `minimumScaleFactor` yok; beş sayının
                             kabında sayı başına `scaleEffect` / `skYaziOlcegi` / `.font(` yok (denetim tur 20 · 13 b).
  E2 · BEŞ SAYI ÇENTİKTE   — beş eksen `Text`i `.fixedSize()` taşır, ofsetleri −2 · −1 · 0 · 1 · 2 ×
                             `eksenAdimi`; kapları argümansız `ZStack` (yan yana dizilmez, 13 a); dolgulu «0» yok.
  E3 · ADIM = ÇENTİK        — `eksenAdimi` `signalArrow.svg` çentik aralığına eşit (±1 pt) ve orta
                             çentik görselin ortasında (ofset 0 = orta); `Image("signalArrow")` `resizable` değil.
  E4 · AYNI ROL             — eksen kabı `satirMetni` (onaylı dikey eksen `Probabilities.swift` beş sayısı
                             da `satirMetni`, ölçeksiz); iki eksenin rolü aynı.
  E5 · AYNI TÜRDEN HER YER  — `signalArrow` eksenini çizen tek bileşen `TrendChart` (başka kopya yok).
  E6 · ORTAK ORAN, KART İÇİ  — denetim tur 20 şart 1: beşine tek `.environment(\.skYaziOlcegi, eksenOlcegi)`;
                             `eksenOlcegi` merdivenden (sabit oran yok), kart eni kabın kendisinden, uç sayıların
                             doğal eni ölçek 1'deki gizli `fixedSize` kopyadan; swiftc: uç sayının dış kenarı kart
                             içinde (+1 fiziksel piksel) kalan İLK basamak, sığmazsa taban, ölçü yoksa 1 (12 vaka).
  B1 · ORTAK ORAN           — üç ufuk başlığının her biri `.rdlYazi(.kartBasligi)` + `.environment(
                             \.skYaziOlcegi, baslikOlcegi)`; başka oranla çizilen ufuk başlığı yok.
  ⚠ Onay 294 · 1.g (A, X403 2026-11-17): B2–B4 yeni düzene taşındı — oran artık `ViewThatFits` adayından gelir
    (yan yana 1 · 0,92 · 0,84 · 0,76 → alt alta 1 … 0,76 → son çare alt alta + `asgariOlcek`); eski
    `ortakBaslikOlcegi` + ölçü kopyası kalktı. Eski metin (tarihçe):
  B2 · MERDİVEN             — `ortakBaslikOlcegi` basamakları `SKMetinSozlesmesi.seritBasamaklari`ndan,
                             tabanı `asgariOlcek`; sabit oran (0,92 · 0,84 · 0,6 …) yazılmaz.
  B3 · DAVRANIŞ (swiftc)    — gerçek `ortakBaslikOlcegi` + gerçek `SKMetinSozlesmesi` derlenir: sığan İLK
                             basamak, sığmazsa taban, ölçü yoksa 1 (11 vaka).
  B4 · ÖLÇÜ                 — yuva makro başlığın kendisinden (`onGeometryChange` → `makroYuva`), doğal
                             genişlik ölçek 1'deki gizli `fixedSize` kopyadan (`makroDogal`).
  Yeni (X403): B2 · ADAY SIRASI — `let b = SKMetinSozlesmesi.seritBasamaklari`; aday dizisi birebir yan yana b[0..3] ·
                             alt alta b[0..3] · `altAlta(1, olcekli: true)`; sabit oran yok.
               B3 · DİZİLİM — yan yana `SKEsitIkiliDuzen(aralik: 8)` üç kart aynı oran (HStack yok); alt alta VStack, üç
                             kart aynı oran + son çarede `asgariOlcek`.
               B4 · KENDİ ÖLÇEĞİ YOK — başlıkta `minimumScaleFactor(0.x)` / `onGeometryChange` / makroYuva / makroDogal yok;
                             üç kart işlevi oranı parametre (`baslikOlcegi`) olarak alır.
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
# (uç doğal eni, kart eni, piksel) → beklenen oran. Uç merkez ±160 pt; 375 pt kart 344,4 · 402 pt 369,2.
E6_VAKALAR = [
    (24.0, 344.4, 0.0, 1.0),
    (24.0, 344.0, 0.0, 1.0),     # tam sınır
    (24.0, 343.9, 0.0, 0.92),
    (24.0, 345.0, 0.5, 1.0),     # piksel payı sığar
    (24.0, 344.9, 0.5, 0.92),    # piksel payı sınırı
    (25.0, 344.4, 0.5, 0.92),    # 375 mini SF Mono varsayılan (CoreText 25,2)
    (29.4, 344.4, 0.5, 0.76),    # 375 mini SF Mono XL
    (26.6, 344.4, 0.5, 0.84),    # SE XL (XCUITest: 0,92'de kenarı 0,1 pt aşıyordu)
    (25.4, 369.2, 0.333, 1.0),   # 402
    (60.0, 344.4, 0.5, 0.76),    # tabanda da sığmaz → taban (X382)
    (0.0, 344.4, 0.5, 1.0),
    (25.0, 0.0, 0.5, 1.0),
]
E6_HARNESS = """
import Foundation
import CoreGraphics
let vakalar: [(CGFloat, CGFloat, CGFloat)] = [%s]
for (d, y, p) in vakalar { print("VAKA|\\(d)|\\(y)|\\(TrendChart.eksenOlcegi(ucDogal: d, kart: y, piksel: p))") }
"""
B3_HARNESS = """
import Foundation
import CoreGraphics
let vakalar: [(CGFloat, CGFloat)] = [%s]
for (d, y) in vakalar { print("VAKA|\\(d)|\\(y)|\\(Probabilities.ortakBaslikOlcegi(dogal: d, yuva: y))") }
"""

# 36. denetim 1.h KARARI (`DENETIM-TUR36-X403-2026-11-17.md:7`): iki eksenin uçları ondalıksız; emsal aynı eksenlerde «0».
UC_HANE = {"-1.0": "0", "1.0": "0"}

YASALAR = {
    "E1": "eksen sayısı kendi başına küçülmez",
    "E2": "beş sayı çentikte, fixedSize",
    "E3": "eksenAdimi = svg çentik aralığı",
    "E4": "iki eksen aynı rol (satirMetni)",
    "E5": "signalArrow ekseni tek bileşende",
    "E6": "beş sayı ortak oranla, kart içinde",
    "E7": "uç sayılar kısa biçim «-1» / «1» (1.h KARARI)",
    "B1": "üç ufuk başlığı ortak oranla",
    "B2": "aday sırası şerit merdiveninden",
    "B3": "yan yana HStack · alt alta · son çare",
    "B4": "başlıkta kendi ölçeği / ölçü düzeneği yok",
    "B5": "etiket ideali en uzun sözcük (yan yana gereksiz düşmez)",
}


def b3_kos(olas: str, iki: str, isaret: str = "X385", yapi: str = "Probabilities",
           vakalar_: list = B3_VAKALAR, harness: str = B3_HARNESS) -> list[str]:
    """Gerçek işlevi derler; yasa ihlallerini döner. Ölçülemezse RuntimeError."""
    blok = re.search(r"// " + isaret + r"-OLCEK:BAS\n(.*?)// " + isaret + r"-OLCEK:SON", olas, re.S)
    soz = re.search(r"\nenum SKMetinSozlesmesi \{.*?\n\}", iki, re.S)
    if not blok or not soz:
        raise RuntimeError(f"{isaret}-OLCEK bloğu ya da SKMetinSozlesmesi bulunamadı")
    swiftc = shutil.which("swiftc")
    if not swiftc:
        raise RuntimeError("swiftc yok")
    kaynak = ("import Foundation\nimport CoreGraphics\n" + soz.group(0) + f"\nstruct {yapi} {{\n"
              + blok.group(1) + "}\n")
    vakalar = ", ".join("(" + ", ".join(str(x) for x in v[:-1]) + ")" for v in vakalar_)
    with tempfile.TemporaryDirectory(prefix="sk-x385-") as tmp:
        yol = Path(tmp)
        (yol / "Olcek.swift").write_text(kaynak, encoding="utf-8")
        (yol / "main.swift").write_text(harness % vakalar, encoding="utf-8")
        d = subprocess.run([swiftc, "-o", str(yol / "n"), str(yol / "main.swift"), str(yol / "Olcek.swift")],
                           capture_output=True, text=True, timeout=300)
        if d.returncode != 0:
            raise RuntimeError("derlenmedi: " + (d.stderr or "")[-800:])
        k = subprocess.run([str(yol / "n")], capture_output=True, text=True, timeout=60)
    satir = [s.split("|") for s in k.stdout.splitlines() if s.startswith("VAKA|")]
    if len(satir) != len(vakalar_):
        raise RuntimeError(f"{len(vakalar_)} vaka beklendi, {len(satir)} okundu")
    hata = []
    for v, (_, _, _, cikti) in zip(vakalar_, satir):
        if abs(float(cikti) - v[-1]) > 1e-6:
            hata.append(f"girdi {v[:-1]} → {cikti} (beklenen {v[-1]})")
    return hata


def govde_bul(kaynak: str, imza: str) -> str:
    """`imza`dan başlayan işlevin gövdesi (süslü parantez dengesiyle); yoksa boş."""
    i = kaynak.find(imza)
    if i < 0:
        return ""
    j = kaynak.find("{", i + len(imza) - 1)
    derin = 0
    for k in range(j, len(kaynak)):
        derin += {"{": 1, "}": -1}.get(kaynak[k], 0)
        if derin == 0:
            return kaynak[j:k + 1]
    return ""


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
    kap = re.search(r"\n\s*(\w+)(\([^)\n]*\))? \{\s*\n(?:\s*//[^\n]*\n)*\s*Text\(verbatim: SKSayi\.sayi\(-1\.0", tk)
    kap_blok = ""
    if not kap:
        yasa["E2"].append("beş sayının kabı bulunamadı")
    else:
        son = tk.find(".rdlYazi(.satirMetni)", kap.end())
        kap_blok = tk[kap.start():son if son > 0 else len(tk)]
        if kap.group(1) != "ZStack" or kap.group(2):
            yasa["E2"].append(f"beş sayının kabı `{kap.group(1)}{kap.group(2) or ''}` (argümansız ZStack olmalı: "
                              "yan yana dizilen kapta ofset çentikten kopar)")
        for desen, ne in ((r"\.scaleEffect\(", "scaleEffect"), (r"skYaziOlcegi", "skYaziOlcegi"),
                          (r"\.font\(", ".font("), (r"\.dynamicTypeSize\(", "dynamicTypeSize")):
            if re.search(desen, kap_blok):
                yasa["E1"].append(f"beş sayının kabında sayı başına `{ne}` (bir sayı ötekilerden farklı boyda)")

    # E2
    sayilar = re.findall(
        r'Text\(verbatim: (SKSayi\.sayi\((-?[0-9.]+), hane: (\d), dil: AppLocale\.paraDili\)|"([^"]*)")\)\s*'
        r'\.fixedSize\(\)(?:\.offset\(x: (-?\d) \* Self\.eksenAdimi\))?', tk)
    beklenen = {"-1.0": -2, "-0.5": -1, "0": 0, "0.5": 1, "1.0": 2}
    gorulen = {}
    for _, sayi, hane, lit, ofs in sayilar:
        anahtar = sayi if sayi else lit
        gorulen[anahtar] = int(ofs) if ofs else 0
        # E7 · 36. denetim 1.h KARARI: uç sayılar kısa biçim («-1» / «1», hane 0), ara sayılar «±0,5» (hane 1)
        if sayi and hane != UC_HANE.get(sayi, "1"):
            yasa["E7"].append(f"TrendChart {sayi} hane {hane} (beklenen {UC_HANE.get(sayi, '1')})")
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

    if re.search(r'Image\("signalArrow"\)\s*\.resizable', tk):
        yasa["E3"].append("signalArrow `resizable` (görsel ölçeklenir, 80 pt adım çentikten kopar)")

    # E6 · ortak oran, kart içi
    if len(re.findall(r"\.environment\(\\\.skYaziOlcegi, eksenOlcegi\)", tk)) != 1 or not re.search(
            r"\.rdlYazi\(\.satirMetni\)\s*\.foregroundStyle\([^\n]*\)\s*\.environment\(\\\.skYaziOlcegi, eksenOlcegi\)", tk):
        yasa["E6"].append("beş sayının kabı ortak `eksenOlcegi` ile çizilmiyor")
    ef = re.search(r"static func eksenOlcegi\(ucDogal: CGFloat, kart: CGFloat, piksel: CGFloat\) -> CGFloat \{(.*?)\n    \}", tk, re.S)
    if not ef:
        yasa["V1"].append("eksenOlcegi bulunamadı")
    else:
        if "SKMetinSozlesmesi.seritBasamaklari" not in ef.group(1) or "SKMetinSozlesmesi.asgariOlcek" not in ef.group(1):
            yasa["E6"].append("eksenOlcegi basamakları / tabanı şerit merdiveninden değil")
        sabit = re.findall(r"\b0\.\d+", ef.group(1))
        if sabit:
            yasa["E6"].append(f"eksenOlcegi sabit oran yazmış: {sabit}")
    if "Self.eksenOlcegi(ucDogal: ucDogal, kart: kartGenisligi, piksel: 1 / max(ekranOlcegi, 1))" not in tk:
        yasa["E6"].append("eksenOlcegi iki ölçüden türemiyor")
    if not re.search(r"\.frame\(maxWidth: \.infinity\)\s*\.onGeometryChange\(for: CGFloat\.self\) \{ \$0\.size\.width \} "
                     r"action: \{ kartGenisligi = \$0 \}", tk):
        yasa["E6"].append("kart eni kabın tam genişliğinden ölçülmüyor")
    if not re.search(r"VStack \{\s*Text\(verbatim: SKSayi\.sayi\(-1\.0, hane: 0, dil: AppLocale\.paraDili\)\)\s*"
                     r"Text\(verbatim: SKSayi\.sayi\(1\.0, hane: 0, dil: AppLocale\.paraDili\)\)\s*\}\s*"
                     r"\.rdlYazi\(\.satirMetni\)\s*\.environment\(\\\.skYaziOlcegi, 1\)\s*\.fixedSize\(\)\s*\.hidden\(\)\s*"
                     r"\.onGeometryChange\(for: CGFloat\.self\) \{ \$0\.size\.width \} action: \{ ucDogal = \$0 \}", tk):
        yasa["E6"].append("uç sayıların doğal eni ölçek 1'deki gizli fixedSize kopyadan ölçülmüyor")
    try:
        yasa["E6"].extend(b3_kos(trend, iki, "X384", "TrendChart", E6_VAKALAR, E6_HARNESS))
    except RuntimeError as e:
        yasa["V1"].append(f"E6: {e}")

    # E4
    if not re.search(r"\}\s*(?://[^\n]*\n\s*)*\.rdlYazi\(\.satirMetni\)\s*\.foregroundStyle", trend):
        yasa["E4"].append("TrendChart ekseni `satirMetni` rolünde değil")
    dikey_h = re.findall(r"Text\(verbatim: SKSayi\.sayi\((-?[0-9.]+), hane: (\d), dil: AppLocale\.paraDili\)\)\s*"
                         r"\.rdlYazi\(\.(\w+)\)\.skTekSatir\(\)", olas)
    dikey = [(s_, r_) for s_, _, r_ in dikey_h]
    # #475 (alfa): orta «0» da komşularıyla aynı biçimleyiciden — `SKSayi.sayi(0.0, hane: 0, …)`, çıplak `Text("0")` yok.
    PR_HANE = {**UC_HANE, "0.0": "0"}
    for s_, h_, _ in dikey_h:
        if h_ != PR_HANE.get(s_, "1"):
            yasa["E7"].append(f"Probabilities {s_} hane {h_} (beklenen {PR_HANE.get(s_, '1')})")
    dikey0 = re.findall(r'Text\("0"\)\s*\.rdlYazi\(\.(\w+)\)', olas)
    if len(dikey) != 5 or dikey0:
        yasa["V1"].append(f"Probabilities dikey ekseni okunamadı ({len(dikey)} verbatim + {len(dikey0)} çıplak «0»; beklenen 5 + 0)")
    elif {r for _, r in dikey} != {"satirMetni"}:
        yasa["E4"].append(f"onaylı dikey eksen rolü {set(r for _, r in dikey)} ≠ satirMetni")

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
    basliklar = [r'Text\(AppLocale\.t\("Macro\\nEnvironment"\)\)', r'Text\(AppLocale\.t\("Medium"\)\)', r'Text\(AppLocale\.t\("signal\.horizon\.long"\)\)']
    ok_ = r'(?:\s*//[^\n]*)?\s*\.rdlYazi\(\.kartBasligi\)\s*\.environment\(\\\.skYaziOlcegi, baslikOlcegi\)'
    for b in basliklar:
        if len(re.findall(b + ok_, olas)) != 1:
            yasa["B1"].append(f"{b} ortak oranla çizilmiyor")
    if len(re.findall(r"\.environment\(\\\.skYaziOlcegi, baslikOlcegi\)", kodsuz(olas))) != 3:
        yasa["B1"].append("ortak oran tam üç başlıkta değil")
    satirlar = olas.splitlines()
    for i, sat in enumerate(satirlar):
        if any(re.search(b, sat) for b in basliklar):
            j = i + 1
            while j < len(satirlar) and satirlar[j].strip().startswith("."):
                if re.search(r"\.font\(|\.scaleEffect\(|\.dynamicTypeSize\(", satirlar[j]):
                    yasa["B1"].append(f"ufuk başlığı kendi boyunu yazıyor: {satirlar[j].strip()}")
                j += 1

    # B2 · merdiven (Onay 294 · 1.g A: ortak oran artık `ViewThatFits` adaylarında; X403)
    dz = re.search(r"// UFUK-DIZILIM:BAS\n(.*?)// UFUK-DIZILIM:SON", olas, re.S)
    if not dz:
        yasa["V1"].append("UFUK-DIZILIM bloğu bulunamadı")
    else:
        g = kodsuz(dz.group(1))
        aday = re.search(r"ViewThatFits\(in: \.horizontal\) \{\s*(.*?)\n\s*\}", g, re.S)
        beklenen = ("yanYana(b[0]); yanYana(b[1]); yanYana(b[2]); yanYana(b[3]) "
                    "altAlta(b[0]); altAlta(b[1]); altAlta(b[2]); altAlta(b[3]) altAlta(1, olcekli: true)")
        if "let b = SKMetinSozlesmesi.seritBasamaklari" not in g:
            yasa["B2"].append("adaylar şerit merdiveninden değil")
        if not aday or " ".join(aday.group(1).split()) != beklenen:
            yasa["B2"].append("aday sırası yan yana 1→0,76 · alt alta 1→0,76 · son çare değil")
        sabit = re.findall(r"\b0\.\d+", g)
        if sabit:
            yasa["B2"].append(f"sabit oran yazılmış: {sabit}")

        # B3 · dizilim: yan yana eşit üçte bir, alt alta tam genişlik, aynı oran; son çare asgariOlcek
        yy = govde_bul(g, "private func yanYana(_ oran: CGFloat) -> some View {")
        if not re.search(r"HStack\(spacing: 8\) \{\s*makroKarti\(oran\)\s*ortaKarti\(oran\)\s*uzunKarti\(oran\)\s*\}", yy):
            yasa["B3"].append("yan yana dizilim bugünkü dağılım (HStack, 8) + üç kart aynı oran değil")
        aa = govde_bul(g, "private func altAlta(_ oran: CGFloat, olcekli: Bool = false) -> some View {")
        if "VStack(spacing: 8) {" not in aa:
            yasa["B3"].append("alt alta dizilim VStack değil")
        for k in ("makroKarti", "ortaKarti", "uzunKarti"):
            if f"{k}(oran).minimumScaleFactor(olcekli ? SKMetinSozlesmesi.asgariOlcek : 1)" not in aa:
                yasa["B3"].append(f"alt alta {k} aynı oran + son çare asgariOlcek değil")
        if "SKEsitIkiliDuzen" in g:
            yasa["B3"].append("eşit üçte bir halka kartını sıkıştırır (cihazda son kart kesildi)")

    # B4 · başlıkta kendi ölçeği / ölçü düzeneği yok (oran yalnız adaydan)
    ok = kodsuz(olas)
    if "minimumScaleFactor(0.6)" in ok or re.search(r"\.minimumScaleFactor\(0\.\d", ok):
        yasa["B4"].append("ufuk başlığında kendi minimumScaleFactor'ı var (makro tek başına küçülür)")
    if "onGeometryChange" in ok or "makroYuva" in ok or "makroDogal" in ok:
        yasa["B4"].append("eski ölçü düzeneği (yuva / doğal genişlik) kaldı")
    for k in ("makroKarti", "ortaKarti", "uzunKarti"):
        if f"private func {k}(_ baslikOlcegi: CGFloat) -> some View {{" not in ok:
            yasa["B4"].append(f"{k} oranı adaydan almıyor")

    # B5 · sözcük ideali (X403, cihaz: EN L'de satır eni ideal sayılınca yan yana gereksiz alt altaya düşüyordu)
    if len(re.findall(r'Text\(AppLocale\.t\("signal\.trendProbability"\)\)\s*\.rdlYazi\(\.etiket\)\s*\.foregroundStyle\([^)]*\)\s*'
                      r'\.multilineTextAlignment\(\.center\)\s*\.skSozcukIdeali\(AppLocale\.t\("signal\.trendProbability"\)\)', ok)) != 2:
        yasa["B5"].append("iki ufuk etiketi sözcük idealiyle ölçülmüyor")
    if not re.search(r"Text\(verbatim: Self\.makroHukmu\(signalVM\.signalData\?\.mtpiValue\)\)[\s\S]{0,200}?"
                     r"\.skSozcukIdeali\(Self\.makroHukmu\(signalVM\.signalData\?\.mtpiValue\)\)", ok):
        yasa["B5"].append("makro hüküm sözcük idealiyle ölçülmüyor")
    si = re.search(r"// SOZCUK-IDEALI:BAS\n(.*?)// SOZCUK-IDEALI:SON", olas, re.S)
    if not si:
        yasa["V1"].append("SOZCUK-IDEALI bloğu yok")
    else:
        b = kodsuz(si.group(1))
        if "guard proposal.width == nil else { return ana.sizeThatFits(proposal) }" not in b:
            yasa["B5"].append("somut öneride metin aynen çizilmiyor")
        if "let en = max(0, (subviews.dropFirst().first?.sizeThatFits(.unspecified).width ?? 0) - sonAralik)" not in b \
                or "SKSozcukIdealDuzeni(sonAralik: RDLYaziRolu.etiket.araliki)" not in b \
                or 'joined(separator: "\\n")' not in b or ".fixedSize()" not in b or ".hidden()" not in b:
            yasa["B5"].append("ideal en, sözcük başına satırlı gizli kopyadan değil")
        if ".rdlYazi(.etiket)" not in b:
            yasa["B5"].append("ölçü kopyası etiket rolünde değil")
    if "skIdealEnsiz" in ok or "CGSize(width: 0, height: b.height)" in ok:
        yasa["B5"].append("halka ideal dışı (HStack halkaya yerini verir; oran makro başlığa yanlış seçilir, cihazda kesildi)")
    if "ForEach(" in ok:
        yasa["B5"].append("Probabilities'te ForEach (ViewThatFits adaylarında aynı kimlik çöker)")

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
    print("🟢 x384_signal_rol temiz (eksen ortak oran kart içinde · üç başlık ortak oran, ViewThatFits adayları · swiftc 12 vaka)" if not kirmizi else "🔴 x384_signal_rol KIRMIZI")
    return 1 if kirmizi else 0


if __name__ == "__main__":
    sys.exit(main())
