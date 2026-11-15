#!/usr/bin/env python3
"""X289 KABUK KÜÇÜK ONARIMLARI (2026-11-15, TF 2017 öncesi) · mutasyon: x289_kabuk_mutasyon.py

Kökler: `TF-2017-kanit/AYRISTIRMA-SAHIPSIZ-KABUK-TRAIN-2026-11-15.md` (B63 · B58 · B32 · B29 · B43) + DERSLER KARAR 161
(g) (h). Her kalem kendi harfiyle:

  Z  ZİL ROZETİ ÇUBUĞUN İÇİNDE (B63) — `SKUstBar.zilDugmesi`: rozet M0'ın 24'lük glif kutusuna bağlı (glif 16 +
     `.padding(normalize(4))`, M0 `px-1 py-1` + `h-4 w-4`), 44'lük dokunma kutusuna değil; kaydırma M0'ınki
     (`-right-0.5 -top-0.5` = 2 pt: `.offset(x: normalizeWidth(2), y: -normalize(2))`). Rozet `.overlay` zincirde
     44'lük `.frame`den ÖNCE; 44 hedef + `contentShape` + `skAyakIzi(24)` arkasından aynen (`ustbar_sigma_guard` S1).
     «9+»/«99+» (X261) aynen: `RozetSayisi.metin(depo.ozet.okunmamis, tavan: 99)`. Aynı rol: çubuktaki HİÇBİR
     `.overlay(alignment: .topTrailing)` 44'lük kutudan sonra takılmaz (sohbet tuşunun M0'da rozeti yok).
     Geometri (çıkarım): çubuk 48 · 44 kutu tepesi 2 · 24 kutu tepesi 12 · rozet tepesi 12 − 2 = 10 pt İÇERİDE
     (eski: 2 − 5 = −3, çubuğun 3 pt dışında).
  V1 ÖLÇÜLEBİLİRLİK — dosyalar okunur, çıpalar bulunur; değilse ⚪ (çıkış 2).

Kök: `SK_X289_KOK` (mutasyon kopyası) yoksa depo kökü.
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X289_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
USTBAR = UYG / "SK" / "Kabuk" / "SKUstBar.swift"
YASALAR = ("Z", "V1")


def yorumsuz(s: str) -> str:
    out, i, n, dize = [], 0, len(s), False
    while i < n:
        c = s[i]
        if dize:
            out.append(c)
            if c == "\\" and i + 1 < n:
                out.append(s[i + 1]); i += 2; continue
            if c in '"\n':
                dize = False
            i += 1
        elif c == '"':
            dize = True; out.append(c); i += 1
        elif s.startswith("//", i):
            j = s.find("\n", i); j = n if j < 0 else j
            out.append(" " * (j - i)); i = j
        elif s.startswith("/*", i):
            j = s.find("*/", i + 2); j = n if j < 0 else j + 2
            out.append(re.sub(r"[^\n]", " ", s[i:j])); i = j
        else:
            out.append(c); i += 1
    return "".join(out)


def govde(t: str, imza: str, bas: int = 0) -> tuple[int, str] | None:
    i = t.find(imza, bas)
    if i < 0:
        return None
    j = t.find("{", i)
    d = 0
    for k in range(j, len(t)):
        if t[k] == "{":
            d += 1
        elif t[k] == "}":
            d -= 1
            if d == 0:
                return i, t[j:k + 1]
    return None


def oku(p: Path, yasa: dict) -> str:
    try:
        return yorumsuz(p.read_text(encoding="utf-8"))
    except OSError as e:
        yasa["V1"].append(f"{p.relative_to(KOK)} okunamadı: {e}")
        return ""


HEDEF44 = ".frame(width: RDLOlcu.dokunmaTabani, height: RDLOlcu.dokunmaTabani)"


def zil(yasa: dict) -> None:
    t = oku(USTBAR, yasa)
    if not t:
        return
    g = govde(t, "private var zilDugmesi: some View {")
    r = govde(t, "private var zilRozeti: some View {")
    if g is None or r is None:
        yasa["V1"].append("`SKUstBar.zilDugmesi` / `zilRozeti` bulunamadı")
        return
    z, rz = g[1], r[1]
    o = z.find(".overlay(alignment: .topTrailing) { zilRozeti }")
    f = z.find(HEDEF44)
    p = z.find(".padding(normalize(4))")
    gl = z.find(".frame(width: normalize(16), height: normalize(16))")
    if o < 0:
        yasa["Z"].append("zil rozeti (`zilRozeti`) zile köşe bindirmesi olarak takılmıyor")
        o = len(z)
    if f < 0:
        yasa["Z"].append("zilin 44'lük dokunma hedefi yok (HIG 44, `hedef_alani_guard`)")
        f = len(z)
    if o > f:
        yasa["Z"].append("rozet 44'lük dokunma kutusuna bağlı (overlay 44 `.frame`den sonra) — çubuğun üstünden taşar")
    if p < 0 or gl < 0 or not (gl < p < o):
        yasa["Z"].append("rozet M0'ın 24'lük glif kutusuna bağlı değil (glif 16 → `.padding(normalize(4))` → overlay)")
    if ".offset(x: normalizeWidth(2), y: -normalize(2))" not in rz:
        yasa["Z"].append("rozet kaydırması M0'ın 2 pt'si değil (`-right-0.5 -top-0.5`)")
    if len(re.findall(r"\.offset\(", rz)) != 1:
        yasa["Z"].append("rozette eski / ikinci kaydırma kaldı")
    if not re.search(re.escape(HEDEF44) + r"\s*\.contentShape\(Rectangle\(\)\)\s*\.skAyakIzi\(24\)", z[f:]):
        yasa["Z"].append("44 hedef + `contentShape` + `skAyakIzi(24)` zinciri bozuldu (HIG 44, M0 ayak izi)")
    if "Text(verbatim: RozetSayisi.metin(depo.ozet.okunmamis, tavan: 99))" not in rz:
        yasa["Z"].append("zil sayısı X261 tavanıyla (`RozetSayisi.metin(…, tavan: 99)`) yazılmıyor")
    if "if depo.ozet.okunmamis > 0 {" not in rz:
        yasa["Z"].append("okunmamış yokken de rozet çiziliyor")
    # aynı rol: çubuğun hiçbir köşe rozeti 44'lük kutudan sonra takılmaz
    s = govde(t, "struct SKUstBar: View")
    if s:
        for m in re.finditer(r"\.overlay\(alignment: \.topTrailing\)", s[1]):
            bas = s[1].rfind("label: {", 0, m.start())
            if bas >= 0 and "dokunmaTabani" in s[1][bas:m.start()]:
                satir = t[:s[0]].count("\n") + s[1][:m.start()].count("\n") + 1
                yasa["Z"].append(f"SKUstBar.swift:{satir} köşe rozeti 44'lük dokunma kutusuna bağlı (aynı rol)")


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in YASALAR}
    zil(yasa)

    print("X289 KABUK KÜÇÜK ONARIMLARI")
    for k in YASALAR:
        print(f"  {'✅' if not yasa[k] else ('⚪' if k == 'V1' else '🔴')} {k}")
        for b in yasa[k]:
            print(f"      · {b}")
    if yasa["V1"]:
        print("⚪ ÖLÇÜLEMEDİ — yeşil sayılmaz")
        return 2
    if any(yasa[k] for k in YASALAR):
        print("🔴 KIRMIZI")
        return 1
    print("✅ yeşil · zil rozeti M0 glif kutusunda (çubuğun içinde)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
