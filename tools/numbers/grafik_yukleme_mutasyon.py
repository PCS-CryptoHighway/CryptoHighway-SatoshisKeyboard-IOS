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
TG = g.TG.read_text(encoding="utf-8")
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
        fg, "\n                         cizimHatasi: { cizimYok = true },", ""), loc)),
    ("M5 mum yokken boş zemin", "G4", lambda tc, fg, loc: (tc, bir(
        fg, '            return AppLocale.t("sk.terminal.grafik.bekliyor", value: "Loading the chart…")\n',
        "            return nil\n"), loc)),
    ("M6 TR anahtarı yok", "G4", lambda tc, fg, loc: (tc, fg, {**loc, "tr": bir(
        loc["tr"], '"sk.terminal.grafik.cizimYok" = "GRAFİK ÇEVRİMDIŞI · canlı fiyat üstte";\n', "")})),
    # ── G5 (X381 denetim 2): mum var ≠ çizildi ──
    ("M7 koordinatör ilk çizimi bildirmez", "G5", lambda tc, fg, loc: (bir(
        tc, "boyaninca { [weak self] in self?.ilkCizim?() }", ""), fg, loc)),
    ("M7b bildirim boyamayı beklemez (yazım anında)", "G5", lambda tc, fg, loc: (bir(
        tc, "boyaninca { [weak self] in self?.ilkCizim?() }", "DispatchQueue.main.async { [weak self] in self?.ilkCizim?() }"), fg, loc)),
    ("M7c boyama betiği kare beklemez", "G5", lambda tc, fg, loc: (bir(
        tc, "requestAnimationFrame(() => requestAnimationFrame(r))", "r()"), fg, loc)),
    ("M7d betik düşünce bildirim yutulur", "G5", lambda tc, fg, loc: (bir(
        tc, "{ _ in bitti() }", "{ r in if case .success = r { bitti() } }"), fg, loc)),
    ("M8 bildirim boş seride de gider", "G5", lambda tc, fg, loc: (bir(
        tc, "if isLoaded, !candles.isEmpty, !ilkCizimBildirildi {", "if isLoaded, !ilkCizimBildirildi {"), fg, loc)),
    ("M9 bildirim motor yüklenmeden gider", "G5", lambda tc, fg, loc: (bir(
        tc, "if isLoaded, !candles.isEmpty, !ilkCizimBildirildi {", "if !candles.isEmpty, !ilkCizimBildirildi {"), fg, loc)),
    ("M10 kurulum geri çağrıyı koordinatöre vermez", "G5", lambda tc, fg, loc: (bir(
        tc, "        context.coordinator.ilkCizim = ilkCizim\n", ""), fg, loc)),
    ("M11 güncelleme geri çağrıyı koordinatöre vermez", "G5", lambda tc, fg, loc: (bir(
        tc, "        coordinator.ilkCizim = ilkCizim\n", ""), fg, loc)),
    ("M12 Terminal grafiği ilk çizimi bağlamaz", "G5", lambda tc, fg, loc: (tc, bir(
        fg, "\n                         ilkCizim: { cizildi = true },", ""), loc)),
    ("M13 Terminal grafiği çizilmiş doğar", "G5", lambda tc, fg, loc: (tc, bir(
        fg, "@State private var cizildi = false", "@State private var cizildi = true"), loc)),
    ("M14 Terminal katmanı hep çizildi sanar", "G5", lambda tc, fg, loc: (tc, bir(
        fg, "cizildi: cizildi, cevrimdisi", "cizildi: true, cevrimdisi"), loc)),
    ("M15 katman yalnız mum yokken bekliyor der (eski hâl)", "G5", lambda tc, fg, loc: (tc, bir(
        fg, "if !mumVar || !cizildi {", "if !mumVar {"), loc)),
    ("M16 katmanda çizildi varsayılanı var", "G5", lambda tc, fg, loc: (tc, bir(
        fg, "    let cizildi: Bool\n", "    var cizildi: Bool = true\n"), loc)),
    ("M17 Train grafiği ilk çizimi bağlamaz", "G5", lambda tc, fg, loc: (tc, fg, loc, bir(
        TG, "\n                         ilkCizim: { cizildi = true },", ""))),
    ("M18 Train katmanı hep çizildi sanar", "G5", lambda tc, fg, loc: (tc, fg, loc, bir(
        TG, "cizimYok: cizimYok, cizildi: cizildi,", "cizimYok: cizimYok, cizildi: true,"))),
]


def main() -> int:
    temel = g.denetle(TC, FG, LOC, TG)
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
