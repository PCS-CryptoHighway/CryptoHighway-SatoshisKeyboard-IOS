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
    i = t.find("Text(displayLabel(for: time))")
    j = t.find(".buttonStyle(", i)
    if i < 0 or j < 0:
        yasa["R1"].append("TimeButtons çip etiketi (`Text(displayLabel(for: time))` … `.buttonStyle(`) bulunamadı")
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
    yasa: dict[str, list[str]] = {"R1": [], "R2": [], "R3": [], "V1": []}
    tus = oku(TUS, yasa)
    sayfa = oku(SAYFA, yasa)
    if tus:
        r1(yasa, tus)
    if sayfa:
        r2(yasa, sayfa)
    n = r3(yasa)
    kirmizi = {k: v for k, v in yasa.items() if v}
    if kirmizi:
        print("🔴 x305_aralik_hedef:")
        for k, v in kirmizi.items():
            for s in v:
                print(f"   {k}  {s}")
        return 1
    print(f"✅ x305_aralik_hedef: 2 çip yüzeyi denetlendi — R1 TimeButtons çipi zemin şekliyle dokunulur (kenar boşluğu dahil) · "
          f"R2 IntervalsSheet çipinin içi dokunulur · R3 {n} Swift dosyası tarandı, başka aralık çipi çizen 0")
    return 0


if __name__ == "__main__":
    sys.exit(main())
