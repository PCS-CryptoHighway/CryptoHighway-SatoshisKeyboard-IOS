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
  T  KADEME — `CryptoView` ağacı kademeli kurulur ve kademeler arasında ana thread GERÇEKTEN boşa düşer. Ölçüm
     (`X256-kare/deney3…7`, probe): `DispatchQueue.main.async` atlamalı turlar ardışık koşuyordu → kesintisiz meşgul aralık
     375–445 ms; içerik ilk turdayken o tur 255–335 ms, yalnız kabukken 103–122 ms. Yasa: `@State private var kademe = 0`;
     `kademeIlerlet()` atlamayı `SKBosta.calistir {` ile yapar (`async` değil) ve `zeminHazir` (3) / `altHazir` (son) bayraklarını
     YALNIZ orada, birer kez açar; `if kademe >= 1 {` iki blok (başlık + coin kartı · fiyat kartı), `if kademe >= 2 {` aksiyonlar +
     şeritler (X344: üst çubuk + ray kademe bloklarının DIŞINDA, 0. kademede — `x344_chrome_kademe_guard`); `FocusChamberEnvironment(phase:` yalnız `if zeminHazir` dalında, yer tutucu `Color.rdlDerinlik`; defter `Section`
     ve beyan `if altHazir` içinde; kuruluş `kademeBasladi` ile bir kez başlar. `SKBosta`: run loop `beforeWaiting`/`afterWaiting`
     gözcüsü, uyku ≥ `enAzUyku`, en geç `enGec`. `proGrafikHazir` (263 Ö1) aynen.
  L  TEMBEL YIĞIN — fiyat kartı, aksiyonlar ve şeritler `LazyVStack`in DIŞINDA. Ölçüm (`X256-kare/deney6`, katman sayacı): kart
     `LazyVStack` satırıyken ekranda bir rakam yuvarlandığı her karede kartın gradyan kenarı yeniden boyanıyordu (12 sn'de 482
     kez, 193 ms/s); düz `VStack`te 0. `CryptoView.swift`teki hiçbir `LazyVStack(` bloğu `CoinValue(` / `aksiyonPaneli` /
     `KeyNetworkSerit(` taşımaz; sabitlenen defter `Section`ı bir `LazyVStack(spacing: 0, pinnedViews: [.sectionHeaders])` içindedir.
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
BOSTA = UYG / "Components" / "Common" / "SKBosta.swift"
BEKLENEN_ISILTI = {DEGER: 3, KART: 1, TUCCAR: 1}
BEKLENEN_KATMAN = {DEGER: 3, KART: 2, TUCCAR: 1}   # K · numericText fiyat/değişim rakamları
SAYAC: dict[str, int] = {"isilti": 0, "katman": 0, "swift": 0, "kademe": 0, "lazy": 0}   # yeşil satırın ölçülmüş nicelikleri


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
        SAYAC["isilti"] += k
        if k != n:
            yasa["G"].append(f"{p.name}: `.skTikIsiltisi(` {k} kez ({n} olmalı)")
    for p in UYG.rglob("*.swift"):
        if "Test" in p.parts:
            continue
        SAYAC["swift"] += 1
        t = kodsuz(p.read_text(encoding="utf-8", errors="ignore"))
        for m in re.finditer(r"\.shadow\(color:\s*([^\n]*?[fF]lash[^\n]*?)\)", t):
            yasa["G"].append(f"{p.relative_to(UYG)}: tik ile değişen renkli gölge `{m.group(0)[:90]}`")
    # K · tik başına yuvarlanan fiyat rakamı kendi katmanında: numericText + animation(value: <fiyat>) çiftinin ardı
    for p, n in BEKLENEN_KATMAN.items():
        t = kodsuz(dosyalar.get(p, ""))
        if not t:
            continue
        k = t.count(".skKendiKatmani()")
        SAYAC["katman"] += k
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


def blok(t: str, bas: int) -> str:
    """`bas` konumundaki `{`'den eşleşen `}`'e kadar gövde (dize ve satır sonu yorumu içindeki ayraçlar sayılmaz)."""
    i = t.index("{", bas)
    derinlik, k, n = 0, i, len(t)
    while k < n:
        c = t[k]
        if c == '"':
            k += 1
            while k < n and t[k] != '"':
                k += 2 if t[k] == "\\" else 1
        elif c == "/" and t[k:k + 2] == "//":
            while k < n and t[k] != "\n":
                k += 1
        elif c == "{":
            derinlik += 1
        elif c == "}":
            derinlik -= 1
            if derinlik == 0:
                return t[i + 1:k]
        k += 1
    return t[i + 1:]


def bloklar(t: str, baslik: str) -> list[str]:
    return [blok(t, m.start()) for m in re.finditer(re.escape(baslik), t)]


def tur(yasa: dict[str, list[str]], pro: str, bosta: str) -> None:
    if not pro:
        return
    t = kodsuz(pro)
    for bayrak in ("zeminHazir", "altHazir", "proGrafikHazir"):
        if f"@State private var {bayrak} = false" not in t:
            yasa["T"].append(f"CryptoView `{bayrak}` bayrağı yok")
    if "@State private var kademe = 0" not in t:
        yasa["T"].append("CryptoView `@State private var kademe = 0` yok")
    ilerlet = bloklar(t, "private func kademeIlerlet()")
    govde = ilerlet[0] if ilerlet else ""
    if not govde:
        yasa["T"].append("CryptoView `kademeIlerlet()` yok")
    else:
        if "SKBosta.calistir {" not in govde:
            yasa["T"].append("CryptoView `kademeIlerlet` atlamayı `SKBosta.calistir {` ile yapmıyor (turlar ardışık koşar)")
        if "DispatchQueue.main.async" in govde:
            yasa["T"].append("CryptoView `kademeIlerlet` içinde `DispatchQueue.main.async` (uyku beklemeyen atlama)")
        if "if kademe == 3 { zeminHazir = true }" not in govde:
            yasa["T"].append("CryptoView ortam 3. kademede açılmıyor (`if kademe == 3 { zeminHazir = true }`)")
        if "if kademe == Self.sonKademe { altHazir = true }" not in govde:
            yasa["T"].append("CryptoView defter son kademede açılmıyor (`if kademe == Self.sonKademe { altHazir = true }`)")
    if "private static let sonKademe = 4" not in t:
        yasa["T"].append("CryptoView `private static let sonKademe = 4` yok")
    for bayrak in ("zeminHazir", "altHazir"):
        n = len(re.findall(rf"\b{bayrak}\s*=\s*true", t))
        if n != 1:
            yasa["T"].append(f"CryptoView `{bayrak} = true` {n} kez yazılıyor (yalnız `kademeIlerlet` içinde, 1 kez)")
        elif not re.search(rf"\b{bayrak}\s*=\s*true", govde):
            yasa["T"].append(f"CryptoView `{bayrak} = true` `kademeIlerlet` dışında yazılıyor")
    if "if !kademeBasladi { kademeBasladi = true; kademeIlerlet() }" not in t:
        yasa["T"].append("CryptoView kademeli kuruluş bir kez başlamıyor (`if !kademeBasladi { kademeBasladi = true; kademeIlerlet() }`)")
    k1 = bloklar(t, "if kademe >= 1 {")
    k2 = bloklar(t, "if kademe >= 2 {")
    SAYAC["kademe"] = len(k1) + len(k2)
    # X344 — üst çubuk + ray (`SKCamCubuk` · Classic `HeaderView`) kademelenmez; yeri `x344_chrome_kademe_guard`da ölçülür.
    if len(k1) != 2 or "ProCoinCard(" not in k1[0] or "SKCamCubuk(" in k1[0] or "CoinValue(" not in k1[1]:
        yasa["T"].append("CryptoView `if kademe >= 1 {` iki blok değil ya da içerik yerinde değil (1: ProCoinCard, SKCamCubuk YOK · 2: CoinValue)")
    if len(k2) != 1 or "aksiyonPaneli" not in k2[0] or "MarketProvenanceLine()" not in k2[0] or "KeyNetworkSerit(" not in k2[0]:
        yasa["T"].append("CryptoView `if kademe >= 2 {` bloğu aksiyonlar + şeritleri taşımıyor")
    satirlar = t.splitlines()
    for i, l in enumerate(satirlar):
        if "FocusChamberEnvironment(phase:" in l:
            onceki = "\n".join(satirlar[max(0, i - 3):i])
            if "if zeminHazir" not in onceki:
                yasa["T"].append(f"CryptoView:{i + 1} ortam `if zeminHazir` dalında değil")
        if "TradingDisclaimerFooter()" in l and "if altHazir {" not in "\n".join(satirlar[max(0, i - 2):i]):
            yasa["T"].append(f"CryptoView:{i + 1} beyan `if altHazir` içinde değil")
    if "Color.rdlDerinlik" not in t:
        yasa["T"].append("CryptoView ilk tur yer tutucusu `Color.rdlDerinlik` yok")
    m = re.search(r"if altHazir \{\s*\n(?:.*\n){0,3}?\s*Section \{", t)
    if not m:
        yasa["T"].append("CryptoView defter `Section` `if altHazir` içinde değil")
    # SKBosta — gerçek uyku gözcüsü
    if bosta:
        b = kodsuz(bosta)
        for parca, ad in (("CFRunLoopActivity.beforeWaiting.rawValue | CFRunLoopActivity.afterWaiting.rawValue", "run loop gözcüsü"),
                          ("} else if kutu.uykuBasi > 0, simdi - kutu.uykuBasi >= enAzUyku {", "uyku eşiği"),
                          ("static let enAzUyku: CFTimeInterval = 0.005", "`enAzUyku` 5 ms"),
                          ("DispatchQueue.main.asyncAfter(deadline: .now() + enGec) { kos() }", "en geç koşu"),
                          ("guard !kutu.bitti else { return }", "tek koşu")):
            if parca not in b:
                yasa["T"].append(f"SKBosta: {ad} yok (`{parca[:60]}`)")
    # L · tembel yığın
    lazy = bloklar(t, "LazyVStack(")
    SAYAC["lazy"] = len(lazy)
    for g in lazy:
        for yasak in ("CoinValue(", "aksiyonPaneli", "KeyNetworkSerit("):
            if yasak in g:
                yasa["L"].append(f"CryptoView bir `LazyVStack(` bloğu `{yasak}` taşıyor (her animasyon karesinde yeniden boyama)")
    pinli = bloklar(t, "LazyVStack(spacing: 0, pinnedViews: [.sectionHeaders])")
    if len(pinli) != 1 or "Section {" not in pinli[0]:
        yasa["L"].append("CryptoView sabitlenen defter `Section`ı tek bir `LazyVStack(spacing: 0, pinnedViews: [.sectionHeaders])` içinde değil")


def cozme(yasa: dict[str, list[str]], ikon: str) -> None:
    if ikon and ".backgroundDecode()" not in kodsuz(ikon):
        yasa["D"].append("CoinIconView `.backgroundDecode()` yok (görsel ana thread'de çözülür)")


def iskele(yasa: dict[str, list[str]]) -> None:
    for p in UYG.rglob("*.swift"):
        if "-sk_x256_sekme" in p.read_text(encoding="utf-8", errors="ignore"):
            yasa["İ"].append(f"{p.relative_to(UYG)}: ölçüm iskelesi `-sk_x256_sekme` repoda")


def main() -> int:
    yasa: dict[str, list[str]] = {"G": [], "K": [], "T": [], "L": [], "D": [], "İ": [], "V1": []}
    dosyalar = {p: oku(p, yasa) for p in (DEGER, KART, TUCCAR)}
    isilti_kaynagi = oku(ISILTI, yasa)
    pro = oku(PRO, yasa)
    ikon = oku(IKON, yasa)
    bosta = oku(BOSTA, yasa)
    isilti(yasa, dosyalar, isilti_kaynagi)
    tur(yasa, pro, bosta)
    cozme(yasa, ikon)
    iskele(yasa)
    kirmizi = {k: v for k, v in yasa.items() if v}
    if kirmizi:
        print("🔴 x256_pro_perf:")
        for k, v in kirmizi.items():
            for s in v:
                print(f"   {k}  {s}")
        return 1
    print(f"✅ x256_pro_perf: G tik ışıltısı sabit gölge + opaklık ({SAYAC['isilti']} çağrı: CoinValue 3 · ProCoinCard 1 · TerminalMerchantsCard 1; "
          f"{SAYAC['swift']} Swift dosyasında renkli flash gölgesi 0) · "
          f"T Pro ağacı kademeli (kademe 0→4, {SAYAC['kademe']} kademe bloğu, atlama SKBosta: gerçek uyku; ortam 3 · defter + beyan son; yer tutucu rdlDerinlik) · "
          f"L fiyat kartı + aksiyonlar tembel yığının dışında ({SAYAC['lazy']} LazyVStack bloğu tarandı; yalnız sabitlenen defter) · "
          f"K yuvarlanan rakam kendi katmanında ({SAYAC['katman']} çağrı: 3 · 2 · 1) · D CoinIconView arka planda çözer · İ ölçüm iskelesi repoda yok")
    return 0


if __name__ == "__main__":
    sys.exit(main())
