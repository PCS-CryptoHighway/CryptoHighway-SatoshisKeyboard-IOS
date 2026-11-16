#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — X321 · Y7: Pro emir sayfası basılan tuşun yönüyle doğar (TF 2017 son doğrulama, 2026-11-16)

Ölçüm (`TF-2017-kanit/son-dogrulama-7629847f/tr/07a-reinforce-sheet-short-secili` · `07g` · `07f`): uygulama açıldıktan
sonraki İLK REINFORCE basışında emir sayfası «Short» seçili açılıyordu (REINFORCE = Long); sonraki basış doğru.
Kök: `CryptoView.tradeIsShort` (ilk değer `true`) gövdede hiç okunmuyordu — yalnız `.sheet(isPresented:)` içerik
kapanışında. Gövde o değeri izlemediği için REINFORCE `false` yazınca gövde yeniden kurulmadı ve sayfa ÖNCEKİ gövdenin
kapanışıyla (Short) sunuldu. ATTACK ilk değerle aynı yönde olduğu için hep doğruydu.
Onarım: içerik kapanışı yönü yakalama listesiyle gövde turunda okur (`{ [yon = tradeIsShort] in`) → gövde yönü izler.

  S  SÖZLEŞME — `showTradeSheet` sayfasının içerik kapanışı `{ [yon = tradeIsShort] in` ile açılır; `LongShortSheet`
     `isShort: yon` ve `.id(yon)` alır; kapanış içinde çıplak `tradeIsShort` okunmaz. Dosyada `tradeIsShort`u kapanış
     içinde okuyan başka sayfa yok (aynı rol: yön ön ayarlı sunum).
  O  ÖNKOŞUL — REINFORCE `tradeIsShort = false`, ATTACK `tradeIsShort = true` yazar ve İKİSİ DE yazımdan SONRA
     `showTradeSheet = true` der; `LongShortSheet` yönü `State(initialValue: isShort)` ile ilk değerden alır.
  V1 VAKUM — kaynaklar okunur; okunamayan = 🔴/ÖLÇÜLEMEDİ.

Koşum: python3 tools/numbers/x321_emir_yonu_guard.py · Mutasyon: `x321_emir_yonu_mutasyon.py` (SK_X321E_KOK=<kopya>).
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X321E_KOK") or Path(__file__).resolve().parents[2])
APP = KOK / "CryptoHighway"
PRO = APP / "View" / "Main" / "Terminal" / "CryptoView.swift"
SAYFA = APP / "NewComponents" / "Terminal" / "LongShortSheet" / "LongShortSheet.swift"


def oku(p: Path, yasa: dict[str, list[str]]) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except OSError as e:
        yasa["V1"].append(f"okunamadı: {p.name} ({e})")
        return ""


def kod(metin: str) -> str:
    return "\n".join(l for l in metin.splitlines() if not l.strip().startswith("//"))


def main() -> int:
    yasa: dict[str, list[str]] = {"S": [], "O": [], "V1": []}
    c = kod(oku(PRO, yasa))
    s = kod(oku(SAYFA, yasa))
    if c:
        m = re.search(r"\.sheet\(\s*isPresented: \$showTradeSheet,.*?\n                \) \{ (\[[^\]]*\])? ?in\n(.*?)\n                \}\n",
                      c, flags=re.S)
        if not m:
            m2 = re.search(r"\.sheet\(\s*isPresented: \$showTradeSheet,.*?\n                \) \{\n", c, flags=re.S)
            yasa["S"].append("emir sayfasının içerik kapanışı yakalama listesiz (yön önceki gövdeden gelir)" if m2
                             else "`showTradeSheet` sayfası bulunamadı")
        else:
            liste, ic = m.group(1) or "", m.group(2)
            if liste != "[yon = tradeIsShort]":
                yasa["S"].append(f"yakalama listesi `[yon = tradeIsShort]` değil: {liste or 'yok'}")
            if "LongShortSheet(coinName: piyasa, isShort: yon)" not in ic:
                yasa["S"].append("`LongShortSheet` yakalanan yönle (`isShort: yon`) kurulmuyor")
            if ".id(yon)" not in ic:
                yasa["S"].append("sayfa kimliği yakalanan yöne (`.id(yon)`) bağlı değil")
            if "tradeIsShort" in ic:
                yasa["S"].append("kapanış içinde çıplak `tradeIsShort` okunuyor (gövde izlemez)")
        # aynı rol: başka bir sunum kapanışı tradeIsShort'u okumasın
        for k in re.finditer(r"\.(?:sheet|fullScreenCover)\([^\n]*\n?.*?\) \{\n(.*?)\n                \}\n", c, flags=re.S):
            if "tradeIsShort" in k.group(1) and "[yon = tradeIsShort]" not in k.group(0):
                yasa["S"].append("başka bir sunum kapanışı `tradeIsShort`u yakalamadan okuyor")
                break
        for ad, deger in (("onReinforce", "false"), ("onAttack", "true")):
            g = re.search(ad + r": \{(.*?)\n            \}", c, flags=re.S)
            if not g:
                yasa["V1"].append(f"`{ad}` bulunamadı")
                continue
            b = g.group(1)
            i, j = b.find(f"tradeIsShort = {deger}"), b.find("showTradeSheet = true")
            if i < 0 or j < 0 or i > j:
                yasa["O"].append(f"`{ad}` yönü (`tradeIsShort = {deger}`) sunumdan önce yazmıyor")
    if s and "self._isShort = State(initialValue: isShort)" not in s:
        yasa["O"].append("`LongShortSheet` yönü ilk değerden almıyor")
    kirmizi = {k: v for k, v in yasa.items() if v}
    if kirmizi:
        print("🔴 x321_emir_yonu:")
        for k, v in kirmizi.items():
            for x in v:
                print(f"   {k}  {x}")
        return 1
    sunum = len(re.findall(r"\.(?:sheet|fullScreenCover)\(", c))
    okunan = sum(1 for x in (c, s) if x)
    print(f"✅ x321_emir_yonu: S emir sayfası yönü gövde turunda yakalar (`[yon = tradeIsShort]`, `isShort: yon`, `.id(yon)`) · "
          f"{sunum} sunumdan başkası `tradeIsShort` okumuyor · O REINFORCE=false / ATTACK=true sunumdan önce, sayfa ilk "
          f"değerden · {okunan} dosya okundu")
    return 0


if __name__ == "__main__":
    sys.exit(main())
