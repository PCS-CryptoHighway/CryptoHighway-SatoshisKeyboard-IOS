#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — X305: grafik aralık çipinin dokunma alanı çizilen çipin tamamıdır (TF 2017 son doğrulama, 2026-11-15)

Ölçüm (`TF-2017-kanit/x304-kare`, XCUITest ağacı): EN Pro'da «All» 11,7 × 12,3 pt, «1D» 11,3 × 12,3 pt — dokunma alanı
yalnız yazının kutusu; TR «Tümü» 26,3 pt geniş (TR'de tek dokunuşta açılması bundan). Kök `TimeButtons`: seçili olmayan
çipin zemini `.foregroundStyle(.clear)` — SwiftUI saydam şekli dokunuşa saymaz, 6 pt yatay / 2 pt dikey kenar boşluğu
ölüydü. Aynı rol `IntervalsSheet` (Market › aralık seçimi): zemin yalnız çerçeve çizgisi, içi dokunulmazdı.

  R1 `TimeButtons` çip etiketi zincirinde `.background(RoundedRectangle(cornerRadius: normalize(6)) …)` SONRASINDA
     `.contentShape(RoundedRectangle(cornerRadius: normalize(6)))` (çizilen çip = dokunulan çip); kenar boşlukları önce.
  R2 `IntervalsSheet` çipinde `.background(…)` ile `.onTapGesture` ARASINDA `.contentShape(RoundedRectangle(cornerRadius: normalize(8)))`.
  R4 K163 (a) HÜCRE ≥ 44 × 44, ÖLÇEKSİZ (DERSLER KARAR 163, 2026-11-16) — `TimeButtons` çip zincirinde X305 şeklinden SONRA
     `.frame(minWidth: RDLOlcu.dokunmaTabani, minHeight: RDLOlcu.dokunmaTabani)` + `.contentShape(Rectangle())`; yatay kaydırma
     `.frame(height: RDLOlcu.dokunmaTabani)` (kaydırma kendi sınırı dışındaki dokunuşu almaz); hücre `normalize*` ile çarpılmaz;
     çizilen çip aynı (yazı 11 · dikey 2 · yatay 6 · köşe 6, R1 zinciri) ve satırın ortasında kalır (`.offset(y: -kayma)`).
  R5 K163 (b) KOMŞU — hücre yalnız çağıranın yazdığı boşluğa taşar: `satirBoyu = max(cipBoyu, hucre - komsuPayi.ust - komsuPayi.alt)`
     (boşluk yetmezse satır yükselir), `kayma` iki sınır arasında (`min(max(0, enAz), enCok)`), yerleşim gizli ölçü satırıyla çipin
     boyunda (`.frame(maxWidth: .infinity, minHeight: satirBoyu)`), ilk çipin hücresi sola taşar (`.padding(.leading, -ilkTasma)`).
     `TimeButtons(` / `TimeSelect(` çağıran her canlı yer (Önizleme hariç) `komsuPayi: AralikKomsuPayi(ust: …, alt: …)` yazar;
     varsayılan `.yok` (taşma yok, satır 44).
  R6 K163 (a) `IntervalsSheet` — çizilen çip aynı (`minWidth: normalizeWidth(72), minHeight: normalizeWidth(40)`), X305 şeklinden
     sonra `.padding(.vertical, Self.hucreTasmasi)` + `.contentShape(Rectangle())` + `.padding(.vertical, -Self.hucreTasmasi)`,
     `hucreTasmasi = max(0, (RDLOlcu.dokunmaTabani - normalizeWidth(40)) / 2)`; genişlik tabanı 72 ≥ 44.
  R3 ROL TARAMASI — uygulamada `MarketIntervals.bilinen` ya da `GrafikAraligiEtiketi.displayLabel` ile aralık çipi çizen
     başka dosya yok (varsa kural oraya da gerekir).
  V1 VAKUM — dosyalar okunur; okunamayan = 🔴.

Koşum: python3 tools/numbers/x305_aralik_hedef_guard.py · Mutasyon: `x305_aralik_hedef_mutasyon.py` (SK_X305_KOK=<kopya>).
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X305_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
TUS = UYG / "Components" / "CryptoMarket" / "TimeButtons.swift"
SAYFA = UYG / "Components" / "CryptoMarket" / "IntervalsSheet.swift"
SECICI = UYG / "NewComponents" / "Crypto" / "TimeSelect.swift"
IZINLI = {TUS, SAYFA, SECICI}
# K163 (b): aralık çipini çizen canlı yerleşimler (Önizleme dışı çağrı). ProView ölü yüzeydir (dosya başlığı) ama yine yazar.
CAGIRANLAR = {
    "View/Main/Terminal/CryptoView.swift": "TimeSelect(",
    "View/Main/Pro/CoinDetailView.swift": "TimeSelect(",
    "View/Main/Pro/ProView.swift": "TimeSelect(",
    "View/Main/Market/Market.swift": "TimeButtons(",
}


def oku(p: Path, yasa: dict[str, list[str]]) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except OSError as e:
        yasa["V1"].append(f"okunamadı: {p.name} ({e})")
        return ""


def yorumsuz(t: str) -> str:
    return "\n".join(l.split("//", 1)[0] for l in t.splitlines())


def r1(yasa: dict[str, list[str]], tus: str) -> None:
    t = yorumsuz(tus)
    i = t.find("cipYazisi(Text(displayLabel(for: time))")
    j = t.find(".buttonStyle(", i)
    if i < 0 or j < 0:
        yasa["R1"].append("TimeButtons çip etiketi (`cipYazisi(Text(displayLabel(for: time))` … `.buttonStyle(`) bulunamadı")
        return
    zincir = t[i:j]
    arka = zincir.find(".background(")
    sekil = zincir.find(".contentShape(RoundedRectangle(cornerRadius: normalize(6)))")
    yatay = zincir.find(".padding(.horizontal")
    if sekil < 0:
        yasa["R1"].append("TimeButtons çipinde `.contentShape(RoundedRectangle(cornerRadius: normalize(6)))` yok — dokunma alanı yalnız yazı")
    elif arka < 0 or sekil < arka or yatay < 0 or sekil < yatay:
        yasa["R1"].append("TimeButtons `.contentShape` kenar boşluğu + zeminden SONRA değil (çizilen çipi kapsamaz)")
    m = re.search(r"\.background\(\s*RoundedRectangle\(cornerRadius:\s*normalize\((\d+)\)\)", zincir)
    if not m or m.group(1) != "6":
        yasa["R1"].append("TimeButtons zemini `RoundedRectangle(cornerRadius: normalize(6))` değil (dokunma şekli zeminle aynı olmalı)")


def r2(yasa: dict[str, list[str]], sayfa: str) -> None:
    t = yorumsuz(sayfa)
    a = t.find(".background(")
    s = t.find(".contentShape(RoundedRectangle(cornerRadius: normalize(8)))")
    d = t.find(".onTapGesture")
    if s < 0:
        yasa["R2"].append("IntervalsSheet çipinde `.contentShape(RoundedRectangle(cornerRadius: normalize(8)))` yok — içi dokunulmaz")
    elif not (0 <= a < s < d):
        yasa["R2"].append("IntervalsSheet `.contentShape` `.background` ile `.onTapGesture` arasında değil")


def r4(yasa: dict[str, list[str]], tus: str) -> None:
    t = yorumsuz(tus)
    i = t.find("cipYazisi(Text(displayLabel(for: time))")
    j = t.find(".buttonStyle(", i)
    zincir = t[i:j] if i >= 0 and j > 0 else ""
    sekil6 = zincir.find(".contentShape(RoundedRectangle(cornerRadius: normalize(6)))")
    hucre = zincir.find(".frame(minWidth: RDLOlcu.dokunmaTabani, minHeight: RDLOlcu.dokunmaTabani)")
    dortgen = zincir.find(".contentShape(Rectangle())")
    orta = zincir.find(".offset(y: -kayma)")
    if hucre < 0:
        yasa["R4"].append("TimeButtons çipinde 44 × 44 hücre (`.frame(minWidth: RDLOlcu.dokunmaTabani, minHeight: RDLOlcu.dokunmaTabani)`) yok")
    elif not (0 <= sekil6 < hucre < dortgen):
        yasa["R4"].append("TimeButtons hücresi X305 şeklinden SONRA ve `.contentShape(Rectangle())` ile kapanmıyor (hücre dokunulmaz ya da çip büyür)")
    if orta < 0 or not (sekil6 < orta < hucre):
        yasa["R4"].append("TimeButtons çizilen çip hücrenin içinde satırın ortasına çekilmiyor (`.offset(y: -kayma)` şekil ile hücre arasında değil)")
    if "ScrollView(.horizontal" not in t or ".frame(height: RDLOlcu.dokunmaTabani)" not in t[t.find("ScrollView(.horizontal"):]:
        yasa["R4"].append("TimeButtons yatay kaydırması 44 pt boyda değil (`.frame(height: RDLOlcu.dokunmaTabani)`) — kaydırma sınırı dışındaki dokunuş düşer")
    if re.search(r"normalize\w*\([^)]*dokunmaTabani", t) or re.search(r"normalize\w*\(\s*hucre", t):
        yasa["R4"].append("TimeButtons hücresi `normalize*` ile çarpılıyor (taban ölçeksiz olmalı)")
    if "private var hucre: CGFloat { RDLOlcu.dokunmaTabani }" not in t:
        yasa["R4"].append("TimeButtons `hucre` = `RDLOlcu.dokunmaTabani` değil")


def r5(yasa: dict[str, list[str]], tus: str, secici: str) -> None:
    t = yorumsuz(tus)
    for parca, neden in [
        ("private var satirBoyu: CGFloat { max(cipBoyu, hucre - komsuPayi.ust - komsuPayi.alt) }", "boşluk yetmezse satır yükselmez"),
        ("let enAz = hucre / 2 - h / 2 - komsuPayi.ust", "hücre üst boşluğu aşabilir"),
        ("let enCok = h / 2 + komsuPayi.alt - hucre / 2", "hücre alt boşluğu aşabilir"),
        ("return min(max(0, enAz), enCok)", "kayma sınırların dışında"),
        (".frame(maxWidth: .infinity, minHeight: satirBoyu)", "yerleşim çipin boyunda değil"),
        (".onGeometryChange(for: CGFloat.self) { $0.size.height } action: { cipBoyu = $0 }", "çip boyu ölçülmüyor"),
        (".padding(kayma > 0 ? .top : .bottom, 2 * abs(kayma))", "hücre satırı kaymaya göre yerleşmiyor"),
        (".padding(.leading, -ilkTasma)", "ilk çipin hücresi sola taşmıyor (çizilen ilk çip kayar)"),
        ("static let yok = AralikKomsuPayi(ust: 0, alt: 0)", "varsayılan taşmasız değil"),
        ("var komsuPayi: AralikKomsuPayi = .yok", "TimeButtons varsayılanı `.yok` değil"),
    ]:
        if parca not in t:
            yasa["R5"].append(f"TimeButtons `{parca}` yok — {neden}")
    s = yorumsuz(secici)
    if "var komsuPayi: AralikKomsuPayi = .yok" not in s or "komsuPayi: komsuPayi)" not in s:
        yasa["R5"].append("TimeSelect `komsuPayi`yi TimeButtons'a geçirmiyor")
    for yol, cagri in CAGIRANLAR.items():
        p = UYG / yol
        try:
            m = yorumsuz(p.read_text(encoding="utf-8"))
        except OSError as e:
            yasa["V1"].append(f"okunamadı: {yol} ({e})")
            continue
        govde = m.split("#Preview", 1)[0]
        n = 0
        for k in re.finditer(re.escape(cagri), govde):
            n += 1
            kapanis = govde.find(")\n", k.end())
            parca = govde[k.end(): kapanis + 1]
            if not re.search(r"komsuPayi:\s*AralikKomsuPayi\(ust:\s*normalizeHeight\(\d+\),\s*alt:\s*normalizeHeight\(\d+\)\)", parca):
                yasa["R5"].append(f"{yol}: `{cagri}` çevre boşluğunu yazmıyor (`komsuPayi: AralikKomsuPayi(ust: normalizeHeight(…), alt: normalizeHeight(…))`)")
        if n == 0:
            yasa["R5"].append(f"{yol}: `{cagri}` çağrısı bulunamadı (çağıran listesi bayat)")


def r6(yasa: dict[str, list[str]], sayfa: str) -> None:
    t = yorumsuz(sayfa)
    s = t.find(".contentShape(RoundedRectangle(cornerRadius: normalize(8)))")
    a = t.find(".padding(.vertical, Self.hucreTasmasi)")
    r = t.find(".contentShape(Rectangle())")
    b = t.find(".padding(.vertical, -Self.hucreTasmasi)")
    d = t.find(".onTapGesture")
    if not (0 <= s < a < r < b < d):
        yasa["R6"].append("IntervalsSheet hücresi (`.padding(.vertical, Self.hucreTasmasi)` → `.contentShape(Rectangle())` → `.padding(.vertical, -Self.hucreTasmasi)`) X305 şekliyle dokunuş arasında değil")
    if "max(0, (RDLOlcu.dokunmaTabani - normalizeWidth(40)) / 2)" not in t:
        yasa["R6"].append("IntervalsSheet `hucreTasmasi` çizilen boydan (`normalizeWidth(40)`) 44'e tamamlamıyor")
    m = re.search(r"\.frame\(minWidth:\s*normalizeWidth\((\d+)\),\s*minHeight:\s*normalizeWidth\((\d+)\)\)", t)
    if not m or m.group(2) != "40":
        yasa["R6"].append("IntervalsSheet çizilen çip `minHeight: normalizeWidth(40)` değil (taşma hesabı bayat)")
    elif int(m.group(1)) < 44:
        yasa["R6"].append(f"IntervalsSheet çip genişliği tabanı {m.group(1)} < 44")


def r3(yasa: dict[str, list[str]]) -> int:
    baskalari = []
    n = 0
    for p in UYG.rglob("*.swift"):
        n += 1
        if p in IZINLI or "Test" in p.parts:
            continue
        t = yorumsuz(p.read_text(encoding="utf-8", errors="ignore"))
        if "MarketIntervals.bilinen" in t or "GrafikAraligiEtiketi.displayLabel" in t:
            baskalari.append(str(p.relative_to(UYG)))
    if baskalari:
        yasa["R3"].append(f"aralık çipi çizen başka dosya: {baskalari} (dokunma kuralı oraya da gerekir)")
    if n == 0:
        yasa["V1"].append("taranan Swift dosyası 0")
    return n


def main() -> int:
    yasa: dict[str, list[str]] = {"R1": [], "R2": [], "R3": [], "R4": [], "R5": [], "R6": [], "V1": []}
    tus = oku(TUS, yasa)
    sayfa = oku(SAYFA, yasa)
    secici = oku(SECICI, yasa)
    if tus:
        r1(yasa, tus)
        r4(yasa, tus)
        r5(yasa, tus, secici)
    if sayfa:
        r2(yasa, sayfa)
        r6(yasa, sayfa)
    n = r3(yasa)
    kirmizi = {k: v for k, v in yasa.items() if v}
    if kirmizi:
        print("🔴 x305_aralik_hedef:")
        for k, v in kirmizi.items():
            for s in v:
                print(f"   {k}  {s}")
        return 1
    print(f"✅ x305_aralik_hedef: 2 çip yüzeyi denetlendi — R1 TimeButtons çipi zemin şekliyle dokunulur (kenar boşluğu dahil) · "
          f"R2 IntervalsSheet çipinin içi dokunulur · R4 K163 hücre ≥ 44 × 44 ölçeksiz, çip aynı · R5 {len(CAGIRANLAR)} yerleşim çevre "
          f"boşluğunu yazar, hücre ona taşar ya da satır yükselir · R6 IntervalsSheet hücresi ≥ 44 · R3 {n} Swift dosyası tarandı, "
          f"başka aralık çipi çizen 0")
    return 0


if __name__ == "__main__":
    sys.exit(main())
