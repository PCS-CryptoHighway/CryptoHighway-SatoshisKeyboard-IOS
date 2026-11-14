#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — X256: Pro (Classic) ekranı — ilk açılış takılması ve sürekli çizim yükü (TF 2017 öncesi, 2026-11-14)

Ölçüm (`X256-kare/once/once-tr-*.trace`, Debug sim SK-x256): Pro'nun süreçteki ilk açılışı 375 / 415 ms Microhang;
Pro açıkken ana thread 386 / 330 ms/s, bunun 7119/9259 ms'si yazılımla çizim (`argb32_shade_axial` gradyan ·
`argb32_image_mark` · `vSepConvolve` bulanıklık). Kök: fiyat tikinin ışıltısı `.shadow(color: renk.opacity(k·tickFlash))`
— gölgenin rengi her karede değişince kart katmanı (gradyan zemin + metin + bulanıklık) her karede yeniden çiziliyordu;
tik ≤ 4 Hz, sönme 0,45 sn → hiç bitmiyordu.

  G  IŞILTI — `CoinValue` (3) · `ProCoinCard` (1) · `TerminalMerchantsCard` (1) tik ışıltısını yalnız `skTikIsiltisi(`
     ile yazar; uygulamada `tickFlash`/`flash` ile çarpılan RENKLİ `.shadow(color:` yok (rol taraması, bütün ağaç).
     `SKTikIsiltisi.body`: gölge SABİT (`renk.opacity(guc)`, `radius: yaricap`), sönme `.opacity(flash)` ile.
  K  KATMAN — tik başına yuvarlanan rakam (`.contentTransition(.numericText())` + `.animation(_, value: price|change|…)`) hemen
     ardından `.skKendiKatmani()` (`drawingGroup`): `CoinValue` 3 · `ProCoinCard` 2 · `TerminalMerchantsCard` 1 — kart her karede
     yeniden çizilmez.
  T  TUR — `CryptoView` ağacı üç tura bölünür: `zeminHazir` / `altHazir` `@State` bayrakları; `FocusChamberEnvironment(phase:`
     yalnız `if zeminHazir` dalında, yer tutucu `Color.rdlDerinlik`; her bayrak `DispatchQueue.main.async` ile bir kez `true`;
     defter `Section` `if altHazir` içinde. `proGrafikHazir` (263 Ö1) aynen.
  D  ÇÖZME — `CoinIconView` görseli ana thread dışında açar (`.backgroundDecode()`).
  İ  İSKELE — ölçüm iskelesi `-sk_x256_sekme` hiçbir Swift dosyasında yok (yalnız ölçüm ağacında yaşar, commit'e girmez).
  V1 VAKUM — kaynaklar okunur; okunamayan = 🔴.

Koşum: python3 tools/numbers/x256_pro_perf_guard.py · Mutasyon: `x256_pro_perf_mutasyon.py` (SK_X256_KOK=<kopya>).
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X256_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
ISILTI = UYG / "Components" / "Common" / "SKTikIsiltisi.swift"
DEGER = UYG / "NewComponents" / "Crypto" / "CoinValue.swift"
KART = UYG / "NewComponents" / "Crypto" / "ProCoinCard.swift"
TUCCAR = UYG / "NewComponents" / "Terminal" / "TerminalMerchantsCard.swift"
PRO = UYG / "View" / "Main" / "Terminal" / "CryptoView.swift"
IKON = UYG / "NewComponents" / "Crypto" / "CoinIconView.swift"
BEKLENEN_ISILTI = {DEGER: 3, KART: 1, TUCCAR: 1}
BEKLENEN_KATMAN = {DEGER: 3, KART: 2, TUCCAR: 1}   # K · numericText fiyat/değişim rakamları


def oku(p: Path, yasa: dict[str, list[str]]) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except OSError as e:
        yasa["V1"].append(f"okunamadı: {p} ({e})")
        return ""


def kodsuz(t: str) -> str:
    """Yorum satırları düşer (`//`), kod kalır."""
    return "\n".join(l for l in t.splitlines() if not l.strip().startswith("//"))


def isilti(yasa: dict[str, list[str]], dosyalar: dict[Path, str], isilti_kaynagi: str) -> None:
    for p, n in BEKLENEN_ISILTI.items():
        t = kodsuz(dosyalar.get(p, ""))
        if not t:
            continue
        k = t.count(".skTikIsiltisi(")
        if k != n:
            yasa["G"].append(f"{p.name}: `.skTikIsiltisi(` {k} kez ({n} olmalı)")
    for p in UYG.rglob("*.swift"):
        if "Test" in p.parts:
            continue
        t = kodsuz(p.read_text(encoding="utf-8", errors="ignore"))
        for m in re.finditer(r"\.shadow\(color:\s*([^\n]*?[fF]lash[^\n]*?)\)", t):
            yasa["G"].append(f"{p.relative_to(UYG)}: tik ile değişen renkli gölge `{m.group(0)[:90]}`")
    # K · tik başına yuvarlanan fiyat rakamı kendi katmanında: numericText + animation(value: <fiyat>) çiftinin ardı
    for p, n in BEKLENEN_KATMAN.items():
        t = kodsuz(dosyalar.get(p, ""))
        if not t:
            continue
        k = t.count(".skKendiKatmani()")
        if k != n:
            yasa["K"].append(f"{p.name}: `.skKendiKatmani()` {k} kez ({n} olmalı)")
        satirlar = t.splitlines()
        for i, l in enumerate(satirlar):
            if ".contentTransition(.numericText())" not in l:
                continue
            blok = "\n".join(satirlar[i:i + 6])
            if re.search(r"value:\s*(price|lastPrice|dayChangePct|change|changePct)\b", blok) and ".skKendiKatmani()" not in blok:
                yasa["K"].append(f"{p.name}:{i + 1} tik rakamı kendi katmanında değil")
    if isilti_kaynagi:
        g = kodsuz(isilti_kaynagi)
        if ".shadow(color: renk.opacity(guc), radius: yaricap)" not in g:
            yasa["G"].append("SKTikIsiltisi: gölge sabit değil (`renk.opacity(guc)`, `radius: yaricap` olmalı)")
        if ".opacity(flash)" not in g:
            yasa["G"].append("SKTikIsiltisi: sönme `.opacity(flash)` ile değil")
        if re.search(r"opacity\([^)]*flash[^)]*\*", g) or "guc * flash" in g or "flash * guc" in g:
            yasa["G"].append("SKTikIsiltisi: gölge alfası flash ile çarpılıyor (her kare yeniden çizim)")


def tur(yasa: dict[str, list[str]], pro: str) -> None:
    if not pro:
        return
    t = kodsuz(pro)
    for bayrak in ("zeminHazir", "altHazir", "proGrafikHazir"):
        if f"@State private var {bayrak} = false" not in t:
            yasa["T"].append(f"CryptoView `{bayrak}` bayrağı yok")
        if bayrak != "proGrafikHazir" and f"DispatchQueue.main.async {{ {bayrak} = true }}" not in t:
            yasa["T"].append(f"CryptoView `{bayrak}` bir sonraki turda açılmıyor (`DispatchQueue.main.async {{ {bayrak} = true }}`)")
    satirlar = t.splitlines()
    for i, l in enumerate(satirlar):
        if "FocusChamberEnvironment(phase:" in l:
            onceki = "\n".join(satirlar[max(0, i - 3):i])
            if "if zeminHazir" not in onceki:
                yasa["T"].append(f"CryptoView:{i + 1} ortam `if zeminHazir` dalında değil")
    if "Color.rdlDerinlik" not in t:
        yasa["T"].append("CryptoView ilk tur yer tutucusu `Color.rdlDerinlik` yok")
    m = re.search(r"if altHazir \{\s*\n(?:.*\n){0,3}?\s*Section \{", t)
    if not m:
        yasa["T"].append("CryptoView defter `Section` `if altHazir` içinde değil")


def cozme(yasa: dict[str, list[str]], ikon: str) -> None:
    if ikon and ".backgroundDecode()" not in kodsuz(ikon):
        yasa["D"].append("CoinIconView `.backgroundDecode()` yok (görsel ana thread'de çözülür)")


def iskele(yasa: dict[str, list[str]]) -> None:
    for p in UYG.rglob("*.swift"):
        if "-sk_x256_sekme" in p.read_text(encoding="utf-8", errors="ignore"):
            yasa["İ"].append(f"{p.relative_to(UYG)}: ölçüm iskelesi `-sk_x256_sekme` repoda")


def main() -> int:
    yasa: dict[str, list[str]] = {"G": [], "K": [], "T": [], "D": [], "İ": [], "V1": []}
    dosyalar = {p: oku(p, yasa) for p in (DEGER, KART, TUCCAR)}
    isilti_kaynagi = oku(ISILTI, yasa)
    pro = oku(PRO, yasa)
    ikon = oku(IKON, yasa)
    isilti(yasa, dosyalar, isilti_kaynagi)
    tur(yasa, pro)
    cozme(yasa, ikon)
    iskele(yasa)
    kirmizi = {k: v for k, v in yasa.items() if v}
    if kirmizi:
        print("🔴 x256_pro_perf:")
        for k, v in kirmizi.items():
            for s in v:
                print(f"   {k}  {s}")
        return 1
    print("✅ x256_pro_perf: G tik ışıltısı sabit gölge + opaklık (CoinValue 3 · ProCoinCard 1 · TerminalMerchantsCard 1; renkli flash gölgesi 0) · "
          "T Pro ağacı üç tur (zeminHazir · altHazir · proGrafikHazir, ortam yalnız zeminHazir'da, yer tutucu rdlDerinlik) · "
          "K yuvarlanan rakam kendi katmanında (3 · 2 · 1) · D CoinIconView arka planda çözer · İ ölçüm iskelesi repoda yok")
    return 0


if __name__ == "__main__":
    sys.exit(main())
