#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — Terminal pazar kalıntısı (KUYRUK; 544-b karesi: ETH formunda BTC'nin 77932 TP/SL'si)

Pilot `sk-prototype/src/screens/terminal/terminalStore.ts` › `setMarket`: pazar değişince form
`{ ...s.form, tp: '', sl: '', trailPct: '' }` — TP · SL · TRAIL boşalır, marj ve taraf kalır; ajanın ön
dolumu (`fill`) pazar değişiyorsa aynı üçlüyü boşaltır. iOS'ta bu kural `SKTerminalDurumu.sembol`ün TEK
kapısındadır.

  P1 KAPI — `var sembol` `didSet`i yalnız değer DEĞİŞİNCE (`sembol != oldValue`) `pazarDegisti()` der
     (aynı pazar kartına basmak oyuncunun yazdığını silmez).
  P2 BOŞALAN — `pazarDegisti` gövdesi `tpMetni` · `slMetni` · `trailMetni`yi `""` yapar ve eski pazarın
     kotasyonunu düşürür (`sonKotasyon = nil`; yoksa yeni kotasyon gelene dek ETH formunda BTC giriş ·
     likidasyon fiyatı basılır).
  P3 KALAN — gövde `marjMetni` (USD) · `kaldirac` (klavyenin) · `onerilenYon`a dokunmaz (pilot korur).
  P4 YAZANLAR — Terminal pazarını yazan her yer özelliğin kendisinden geçer: `.sembol = ` yazımları
     yalnız bilinen üç yerde (pazar listesi · tahta kopyası · SK·AI ön dolumu) ve `SKTerminalDurumu`
     dışında saklı bir sembol alanı / `_sembol` yok.
  P5 GÖVDE TEK YER — `tpMetni = ""` gibi pazar sıfırlaması `SKTerminalDurumu` dışında pazar yazımının
     yanına kopyalanmaz (tek kapı; açılış başarısındaki form boşaltma `SKEmirPaneli`de ayrı olaydır).

Kök: `SK_TPAZAR_KOK` (mutasyon sınavı geçici kopyayı verir), yoksa repo.
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
KOK = Path(os.environ.get("SK_TPAZAR_KOK") or REPO)
TER = KOK / "CryptoHighway/SK/Terminal"
TDUR = TER / "SKTerminalDurumu.swift"

# Pazarı yazan bilinen yerler: dosya → beklenen `.sembol = ` yazım sayısı.
YAZANLAR = {
    "SKPazarListesi.swift": 1,   # pazar kartı
    "SKTahtaPaneli.swift": 1,    # tahta satırı kopyası
    "SKAjanDurumu.swift": 1,     # SK·AI ön dolumu
}


def yorumsuz(t: str) -> str:
    return re.sub(r"//[^\n]*", "", t)


def govde(t: str, imza: str) -> str | None:
    i = t.find(imza)
    if i < 0:
        return None
    i = t.index("{", i)
    d = 0
    for j in range(i, len(t)):
        d += {"{": 1, "}": -1}.get(t[j], 0)
        if d == 0:
            return t[i:j + 1]
    return None


def main() -> int:
    hatalar: list[str] = []
    if not TDUR.is_file():
        print(f"🔴 terminal_pazar: {TDUR} yok — ölçülemedi")
        return 1
    t = yorumsuz(TDUR.read_text(encoding="utf-8"))

    # P1
    m = re.search(r"var sembol\s*=\s*\"[A-Z]+\"\s*\{\s*didSet\s*\{\s*if\s+sembol\s*!=\s*oldValue\s*\{\s*pazarDegisti\(\)\s*\}\s*\}\s*\}", t)
    if not m:
        hatalar.append("P1 `var sembol` didSet'i değişimde `pazarDegisti()` demiyor (ya da oldValue kapısı yok)")

    # P2 · P3
    g = govde(t, "func pazarDegisti()")
    if g is None:
        hatalar.append("P2 `pazarDegisti()` gövdesi yok")
    else:
        for alan in ("tpMetni", "slMetni", "trailMetni"):
            if not re.search(rf"\b{alan}\s*=\s*\"\"", g):
                hatalar.append(f"P2 `pazarDegisti` `{alan}`i boşaltmıyor")
        if not re.search(r"\bsonKotasyon\s*=\s*nil\b", g):
            hatalar.append("P2 `pazarDegisti` eski kotasyonu düşürmüyor (`sonKotasyon = nil`)")
        for alan in ("marjMetni", "kaldirac", "onerilenYon", "sembol"):
            if re.search(rf"\b{alan}\s*=(?!=)", g):
                hatalar.append(f"P3 `pazarDegisti` pazardan bağımsız `{alan}`e yazıyor (pilot korur)")
    if len(re.findall(r"\bpazarDegisti\(\)", t)) != 2:   # tanım + didSet çağrısı
        hatalar.append("P1 `pazarDegisti()` didSet dışında da çağrılıyor ya da hiç çağrılmıyor")

    # P4 · P5
    if re.search(r"\b_sembol\b", t) or len(re.findall(r"^\s*(?:private\(set\)\s+)?var sembol\b", t, re.M)) != 1:
        hatalar.append("P4 `SKTerminalDurumu`da ikinci / saklı sembol alanı")
    for p in sorted(TER.glob("*.swift")):
        s = yorumsuz(p.read_text(encoding="utf-8"))
        n = len(re.findall(r"\b(?:durum|d)\.sembol\s*=(?!=)", s))
        beklenen = YAZANLAR.get(p.name, 0)
        if n != beklenen:
            hatalar.append(f"P4 {p.name}: `.sembol =` yazımı {n} (beklenen {beklenen}) — yeni yazan bu nöbete girer")
        if p.name != TDUR.name and re.search(r"\.sembol\s*=(?!=)[^\n]*\n[^\n]*\b(?:tp|sl|trail)Metni\s*=\s*\"\"", s):
            hatalar.append(f"P5 {p.name}: pazar sıfırlaması yazımın yanına kopyalanmış (tek kapı `pazarDegisti`)")

    if hatalar:
        for h in hatalar:
            print(f"🔴 terminal_pazar: {h}")
        return 1
    print(f"✅ terminal_pazar: 5 kural · P1 kapı (değişimde) · P2 3 alan + kotasyon boşalır · P3 3 alan kalır · "
          f"P4 {sum(YAZANLAR.values())} yazan / {len(list(TER.glob('*.swift')))} dosya · P5 tek kapı")
    return 0


if __name__ == "__main__":
    sys.exit(main())
