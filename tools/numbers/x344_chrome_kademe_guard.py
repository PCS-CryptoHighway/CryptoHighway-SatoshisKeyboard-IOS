#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — X344: üst çubuk + ray KADEMELENMEZ (TF 2017 öncesi, 2026-11-16)

Ölçüm (`TF-2017-kanit/x344-kare/OLCUM.md`, kare kare ekran kaydı, SK-ork-2017): Pro sekmesinin süreçteki İLK açılışında
SK üst çubuğu + ray birkaç kare boyunca YOK çiziliyordu (aday 79c36e7e). Kök: X256'nın kademeli kuruluşu
(`CryptoView`, `kademe` 0→4) çubuğu + rayı 1. kademeye koymuştu; SK'de Pro kökünde çubuk + ray içeriğin başıdır
(`skCubukIcerikte`: kabuk inset koymaz), Classic'te aynı rol `HeaderView`. Onarım: chrome kademe bloklarının DIŞINDA
(0. kademe), kademelenen yalnız içerik (X333 `LFAGame` · `StreakHubView` emsali, `c0829229`).

  P  PRO — `CryptoView.swift`: `SKCamCubuk(dunya: .pro, etkinCip: "PRO")` ve `HeaderView(avatarUrl:` birer kez; ikisi de
     kaydırma kabının içinde, tepe işaretinden (`.id(Self.sayfaTepesi)`) SONRA ve ilk `if kademe >= 1 {` bloğundan ÖNCE;
     onları saran hiçbir blok kademe / hazır bayrağına (`kademe` · `zeminHazir` · `altHazir` · `proGrafikHazir`) bağlı değil;
     çubuk `if skCubukIcerikte {`, Classic şeridi `if !skKabukIcinde {` dalında. İçerik kademeli KALIR (X256'nın kazanımı):
     ilk `if kademe >= 1 {` bloğu sayfa başlığını (`sk.pro.baslik`) ve `ProCoinCard(`ı taşır, chrome taşımaz.
  R  ROL — bütün uygulama: hiçbir chrome çağrısı (`SKCamCubuk(` · `SKUstBar(` · `SKRaySatiri(` · `HeaderView(` ·
     `LFAYapiskanIcerik(`) `kademe`ye bağlı bir `if` bloğunun içinde değil (kademeli kuruluşun her yüzeyi: bugün
     `CryptoView` · `Settings`; X333 inince `LFAGame` · `StreakHubView` · `LFAPlayView`).
  V1 VAKUM — kaynak okunur; taranan chrome çağrısı ya da `kademe` koşullu dosya sayısı 0 ise = 🔴 (ölçmeyen tarama yeşil sayılmaz).

Koşum: python3 tools/numbers/x344_chrome_kademe_guard.py · Mutasyon: `x344_chrome_kademe_mutasyon.py` (SK_X344_KOK=<kopya>).
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X344_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
PRO = UYG / "View" / "Main" / "Terminal" / "CryptoView.swift"
CHROME = re.compile(r"(?<![A-Za-z0-9_])(SKCamCubuk|SKUstBar|SKRaySatiri|HeaderView|LFAYapiskanIcerik)\(")
KADEME_IF = re.compile(r"\bif\b[^{]*\bkademe\b")
PRO_BAYRAK_IF = re.compile(r"\bif\b[^{]*\b(kademe|zeminHazir|altHazir|proGrafikHazir)\b")
SAYAC = {"chrome": 0, "kademeli": 0, "swift": 0}


def bloklar(t: str) -> list[tuple[int, int, str]]:
    """Kaynaktaki her `{ … }` bloğu: (açılış, kapanış, başlık). Dize, çok satırlı dize, `//` ve `/* */` yorumu içindeki
    ayraçlar sayılmaz; dize içi `\\( … )` ara değerinin içi de atlanır. Başlık = `{`in bulunduğu satırın o ana dek olan kısmı."""
    cikti: list[tuple[int, int, str]] = []
    yigin: list[int] = []
    k, n = 0, len(t)

    def dize_atla(k: int) -> int:
        uclu = t.startswith('"""', k)
        k += 3 if uclu else 1
        while k < n:
            if t[k] == "\\":
                if t.startswith("\\(", k):
                    k += 2
                    derinlik = 1
                    while k < n and derinlik:
                        if t[k] == '"':
                            k = dize_atla(k)
                            continue
                        derinlik += t[k] == "("
                        derinlik -= t[k] == ")"
                        k += 1
                    continue
                k += 2
                continue
            if uclu and t.startswith('"""', k):
                return k + 3
            if not uclu and (t[k] == '"' or t[k] == "\n"):
                return k + 1
            k += 1
        return k

    while k < n:
        c = t[k]
        if c == '"':
            k = dize_atla(k)
            continue
        if c == "/" and t.startswith("//", k):
            while k < n and t[k] != "\n":
                k += 1
            continue
        if c == "/" and t.startswith("/*", k):
            s = t.find("*/", k + 2)
            k = n if s < 0 else s + 2
            continue
        if c == "{":
            yigin.append(k)
        elif c == "}" and yigin:
            a = yigin.pop()
            satir_basi = t.rfind("\n", 0, a) + 1
            cikti.append((a, k, t[satir_basi:a].strip()))
        k += 1
    return cikti


def yorumsuz_konumlar(t: str, desen: re.Pattern[str]) -> list[re.Match[str]]:
    """Desenin, satırı `//` ile başlamayan (kod) satırlardaki eşleşmeleri."""
    cikti = []
    for m in desen.finditer(t):
        satir_basi = t.rfind("\n", 0, m.start()) + 1
        if "//" in t[satir_basi:m.start()]:
            continue
        cikti.append(m)
    return cikti


def saranlar(bl: list[tuple[int, int, str]], konum: int) -> list[str]:
    return [b for a, s, b in bl if a < konum < s]


def satir_no(t: str, konum: int) -> int:
    return t.count("\n", 0, konum) + 1


def pro(yasa: dict[str, list[str]]) -> None:
    try:
        t = PRO.read_text(encoding="utf-8")
    except OSError as e:
        yasa["V1"].append(f"okunamadı: {PRO} ({e})")
        return
    bl = bloklar(t)
    cubuk = yorumsuz_konumlar(t, re.compile(re.escape('SKCamCubuk(dunya: .pro, etkinCip: "PRO")')))
    serit = yorumsuz_konumlar(t, re.compile(r"(?<![A-Za-z0-9_])HeaderView\(avatarUrl:"))
    tepe = t.find("Color.clear.frame(height: 1).id(Self.sayfaTepesi)")
    k1 = [m.start() for m in yorumsuz_konumlar(t, re.compile(r"if kademe >= 1 \{"))]
    if len(cubuk) != 1:
        yasa["P"].append(f'CryptoView `SKCamCubuk(dunya: .pro, etkinCip: "PRO")` {len(cubuk)} kez (1 olmalı)')
    if len(serit) != 1:
        yasa["P"].append(f"CryptoView `HeaderView(avatarUrl:` {len(serit)} kez (1 olmalı)")
    if tepe < 0:
        yasa["P"].append("CryptoView tepe işareti `Color.clear.frame(height: 1).id(Self.sayfaTepesi)` yok")
    if len(k1) != 2:
        yasa["P"].append(f"CryptoView `if kademe >= 1 {{` {len(k1)} blok (2 olmalı: başlık + coin kartı · fiyat kartı)")
    for ad, liste, dal in (("SKCamCubuk", cubuk, "if skCubukIcerikte {"), ("HeaderView", serit, "if !skKabukIcinde {")):
        for m in liste:
            zincir = saranlar(bl, m.start())
            no = satir_no(t, m.start())
            for b in zincir:
                if PRO_BAYRAK_IF.search(b + " {"):
                    yasa["P"].append(f"CryptoView:{no} `{ad}` kademe / hazır bayrağına bağlı blokta (`{b[:60]}`) — chrome 0. kademede olmalı")
            if not any(b.startswith("ScrollView(") for b in zincir):
                yasa["P"].append(f"CryptoView:{no} `{ad}` kaydırma kabının içinde değil")
            if not any(b + " {" == dal for b in zincir):
                yasa["P"].append(f"CryptoView:{no} `{ad}` `{dal}` dalında değil")
            if tepe >= 0 and m.start() < tepe:
                yasa["P"].append(f"CryptoView:{no} `{ad}` tepe işaretinden önce (işaret ilk çocuk kalır)")
            if k1 and m.start() > k1[0]:
                yasa["P"].append(f"CryptoView:{no} `{ad}` ilk `if kademe >= 1 {{` bloğundan sonra (chrome içeriğin başıdır)")
    if k1:
        govde = next((t[a + 1:s] for a, s, b in bl if a == t.index("{", k1[0])), "")
        if "ProCoinCard(" not in govde or '"sk.pro.baslik"' not in govde:
            yasa["P"].append("CryptoView ilk `if kademe >= 1 {` bloğu başlık (`sk.pro.baslik`) + `ProCoinCard(` taşımıyor (içerik kademeli kalır: X256)")


def rol(yasa: dict[str, list[str]]) -> None:
    for p in sorted(UYG.rglob("*.swift")):
        if "Test" in p.parts:
            continue
        SAYAC["swift"] += 1
        try:
            t = p.read_text(encoding="utf-8")
        except (OSError, UnicodeDecodeError) as e:
            yasa["V1"].append(f"okunamadı: {p} ({e})")
            continue
        cagri = yorumsuz_konumlar(t, CHROME)
        SAYAC["chrome"] += len(cagri)
        if not yorumsuz_konumlar(t, KADEME_IF):
            continue
        SAYAC["kademeli"] += 1
        if not cagri:
            continue
        bl = bloklar(t)
        for m in cagri:
            for b in saranlar(bl, m.start()):
                if KADEME_IF.search(b + " {"):
                    yasa["R"].append(f"{p.relative_to(UYG)}:{satir_no(t, m.start())} `{m.group(1)}(` kademeli blokta (`{b[:60]}`) — "
                                     "üst çubuk + ray ilk karede çizilir, kademelenmez")


def main() -> int:
    yasa: dict[str, list[str]] = {"P": [], "R": [], "V1": []}
    pro(yasa)
    rol(yasa)
    if SAYAC["chrome"] == 0 or SAYAC["kademeli"] == 0:
        yasa["V1"].append(f"tarama boş: chrome çağrısı {SAYAC['chrome']} · `kademe` koşullu dosya {SAYAC['kademeli']} (ölçmeyen tarama)")
    kirmizi = {k: v for k, v in yasa.items() if v}
    if kirmizi:
        print("🔴 x344_chrome_kademe:")
        for k, v in kirmizi.items():
            for s in v:
                print(f"   {k}  {s}")
        return 1
    print(f"✅ x344_chrome_kademe: P Pro üst çubuğu + ray 0. kademede (SK `SKCamCubuk` · Classic `HeaderView`: kademe bloklarının dışında, "
          f"tepe işaretinden sonra, içerikten önce; başlık + coin kartı 1. kademede kalır) · "
          f"R {SAYAC['swift']} Swift dosyasında {SAYAC['chrome']} chrome çağrısı tarandı, `kademe` koşullu {SAYAC['kademeli']} dosyada kademeye bağlı chrome 0")
    return 0


if __name__ == "__main__":
    sys.exit(main())
