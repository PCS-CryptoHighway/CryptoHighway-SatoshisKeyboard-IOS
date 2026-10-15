#!/usr/bin/env python3
"""MUTASYON SINAVI — grafik_yukleme_guard.py (sk-grafik-sembol, 2026-10-08).

Her mutasyon kaynağın BELLEKTEKİ kopyasını bozar (dosyaya yazılmaz) ve
`denetle()` beklenen yasadan kırmızı vermelidir; bozulmamış kaynak yeşil.
"""
from __future__ import annotations

import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import grafik_yukleme_guard as g  # noqa: E402

TC = g.TC.read_text(encoding="utf-8")
FG = g.FG.read_text(encoding="utf-8")
LOC = {d: p.read_text(encoding="utf-8") for d, p in g.LOC.items()}


def bir(s: str, a: str, b: str) -> str:
    if s.count(a) != 1:
        raise SystemExit(f"🔴 ÇAPA kayıp: {a[:60]!r} ({s.count(a)} kez)")
    return s.replace(a, b)


MUTASYONLAR = [
    ("M1 biçimleyici yine kurulumda", "G1", lambda tc, fg, loc: (bir(
        tc, "options.localization = LocalizationOptions(locale: SKEksenJS.yerel(dil))",
        "options.localization = SKEksenJS.yerellestirme(hane: hane, dil: dil)"), fg, loc)),
    ("M2 yükleme ekseni kurmaz", "G2", lambda tc, fg, loc: (bir(
        tc, "            eksenUygula(hane: bekleyenHane, dil: dil)\n", ""), fg, loc)),
    ("M3 düşüş sessiz (gövde boş)", "G3", lambda tc, fg, loc: (bir(
        tc, "DispatchQueue.main.async { [cizimHatasi] in cizimHatasi?() }", ""), fg, loc)),
    ("M4 SK grafiği geri çağrıyı bağlamaz", "G3", lambda tc, fg, loc: (tc, bir(
        fg, ",\n                         cizimHatasi: { cizimYok = true },", ","), loc)),
    ("M5 mum yokken boş zemin", "G4", lambda tc, fg, loc: (tc, bir(
        fg, '            return AppLocale.t("sk.terminal.grafik.bekliyor", value: "Loading the chart…")\n',
        "            return nil\n"), loc)),
    ("M6 TR anahtarı yok", "G4", lambda tc, fg, loc: (tc, fg, {**loc, "tr": bir(
        loc["tr"], '"sk.terminal.grafik.cizimYok" = "GRAFİK ÇEVRİMDIŞI · canlı fiyat üstte";\n', "")})),
]


def main() -> int:
    temel = g.denetle(TC, FG, LOC)
    if temel:
        print(f"🔴 bozulmamış kaynak kırmızı: {temel}")
        return 1
    dusen = 0
    for ad, yasa, f in MUTASYONLAR:
        s = g.denetle(*f(TC, FG, LOC))
        if any(x.startswith(yasa) for x in s):
            print(f"✅ {ad} → KIRMIZI ({yasa})")
        else:
            dusen += 1
            print(f"🔴 {ad} → yakalanmadı ({s})")
    print(f"── {len(MUTASYONLAR) - dusen}/{len(MUTASYONLAR)} mutasyon kırmızı · bozulmamış kaynak YEŞİL")
    return 1 if dusen else 0


if __name__ == "__main__":
    raise SystemExit(main())
