#!/usr/bin/env python3
"""X442 CLASSIC ÇEKMECE GİRİŞİ — TF 2017 son tarama 7 (2026-11-20) · mutasyon: x442_classic_cekmece_mutasyon.py

Kaynak: sk-orkestra #442 · `TF-2017-kanit/son-tarama-7-409c11ef/tr/t3-classic-activity-cekmece-acilmadi.png`.
Tarama 7 Classic'te çekmeceyi seçili Activity sekmesine tekrar dokunarak ve LFA'da kaydırarak aradı, bulamadı;
SK'ya dönüşün tek yolu çekmecenin tepesindeki MOD anahtarı (plan §0.3 «anahtar üç yerde»). Classic'te çekmecenin
giriş yolu ÜST ŞERİTTİR (bugünkü CH kabuğu birebir): Activity › `HeaderView(compact: false)` → `TopNavigatorBar`
→ `Button(action: handleTap)` → `openSidebar()` → `MainTabView` `showSidebar = true` → `SideMenuView` →
`SKKabukAnahtari`. Alt çubuktaki «Activity» sekmesinin etiketi `.main`'dir (ikinci dokunuş sayfayı tepeye alır,
A11); `.activity` → `showSidebar` dalı bugün ölü sekmedir. Bu nöbet o zincirin her halkasını tutar: biri koparsa
Release'de Classic'ten SK'ya dönüş yolu kalmaz.

  C1 ÜST ŞERİT DÜĞMEDİR — `TopNavigatorBar.body` `Button(action: handleTap) { content }`; `handleTap` devir
     istisnasından sonra `openSidebar()` çağırır.
  C2 ACTIVITY ÜST ŞERİDİ ÇİZER — `HeaderView` Classic'te (`!skKabukIcinde`) `compact` değilse `TopNavigatorBar()`;
     `ActivityView` `HeaderView(` … `compact: false` kurar.
  C3 KÖK ÇEKMECEYİ AÇAR — `MainTabView` `.environment(\\.openSidebar, { showSidebar = true })` ve
     `SideMenuView(isShowing: $showSidebar)`.
  C4 ÇEKMECEDE MOD ANAHTARI — `SideMenuView` `SKKabukAnahtari(` çizer.
  V1 ÖLÇÜLEBİLİRLİK — dosyalar okunur; değilse ⚪ (çıkış 2).

Kök: `SK_X442_KOK` (mutasyon kopyası) yoksa depo kökü.
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X442_KOK") or Path(__file__).resolve().parents[2])
TNB = "CryptoHighway/NewComponents/Common/TopNavigatorBar.swift"
HDR = "CryptoHighway/NewComponents/Activity/HeaderView.swift"
ACT = "CryptoHighway/View/Main/Activity/ActivityView.swift"
MTV = "CryptoHighway/View/MainTabView.swift"
SMV = "CryptoHighway/Components/MainTab/SideMenuView.swift"

YASALAR = ["C1", "C2", "C3", "C4", "V1"]


def oku(yol: str, yasa: dict[str, list[str]]) -> str:
    p = KOK / yol
    try:
        return p.read_text(encoding="utf-8")
    except OSError:
        yasa["V1"].append(f"{yol} okunamadı")
        return ""


def govde(t: str, imza: str, kap: str = "") -> str:
    """`kap` bloğunun İÇİNDE `imza`dan başlayan ilk süslü parantez bloğu (yorum/dize ayrımı yok — çapalar sade)."""
    if kap:
        # Üst düzey tipin kapsamı: bildirimden sütun 0'daki ilk `}` satırına (dize/yorumdaki süslüler sayılmaz).
        a = t.find(kap)
        if a < 0:
            return ""
        b = t.find("\n}\n", a)
        t = t[a:b + 3] if b >= 0 else t[a:]
    i = t.find(imza)
    if i < 0:
        return ""
    j = t.find("{", i)
    if j < 0:
        return ""
    d = 0
    for k in range(j, len(t)):
        if t[k] == "{":
            d += 1
        elif t[k] == "}":
            d -= 1
            if d == 0:
                return t[j:k + 1]
    return ""


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in YASALAR}
    tnb, hdr, act, mtv, smv = (oku(y, yasa) for y in (TNB, HDR, ACT, MTV, SMV))
    if yasa["V1"]:
        return rapor(yasa)

    # C1
    body = govde(tnb, "\n    var body: some View", "struct TopNavigatorBar: View")
    if not body:
        yasa["V1"].append("TopNavigatorBar.body bulunamadı")
    elif not re.search(r"Button\(action: handleTap\)\s*\{\s*content\s*\}", body):
        yasa["C1"].append("TopNavigatorBar: şerit `Button(action: handleTap) { content }` değil — dokunuş çekmeceye gitmez")
    tap = govde(tnb, "private func handleTap()", "struct TopNavigatorBar: View")
    if not tap:
        yasa["C1"].append("TopNavigatorBar: `handleTap` yok")
    else:
        satirlar = [s.strip() for s in tap.splitlines() if s.strip() and not s.strip().startswith("//")]
        if len(satirlar) < 2 or satirlar[-2] != "openSidebar()":
            yasa["C1"].append("TopNavigatorBar.handleTap: son iş `openSidebar()` değil")
        if tap.count("return") > 1:
            yasa["C1"].append("TopNavigatorBar.handleTap: devir dışında erken çıkış var")

    # C2
    hb = govde(hdr, "\n    var body: some View", "struct HeaderView: View")
    if not re.search(r"if !skKabukIcinde \{.*?if compact \{\s*compactBody\s*\} else \{\s*TopNavigatorBar\(\)\s*\}", hb, re.S):
        yasa["C2"].append("HeaderView: Classic'te tam başlık `TopNavigatorBar()` çizmiyor")
    if not re.search(r"HeaderView\(\s*avatarUrl:[^)]*compact: false\s*\)", act):
        yasa["C2"].append("ActivityView: `HeaderView(… compact: false)` yok — Classic Activity'de üst şerit çizilmez")

    # C3
    if ".environment(\\.openSidebar, { showSidebar = true })" not in mtv:
        yasa["C3"].append("MainTabView: `openSidebar` ortamı `showSidebar = true` değil")
    if "SideMenuView(isShowing: $showSidebar)" not in mtv:
        yasa["C3"].append("MainTabView: `SideMenuView(isShowing: $showSidebar)` yok")

    # C4
    if "SKKabukAnahtari(" not in smv:
        yasa["C4"].append("SideMenuView: MOD anahtarı (`SKKabukAnahtari`) yok — Classic'ten SK'ya dönüş kalmaz")

    return rapor(yasa)


def rapor(yasa: dict[str, list[str]]) -> int:
    print("X442 CLASSIC ÇEKMECE GİRİŞİ (TF 2017 son tarama 7)")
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
    print("✅ yeşil · Classic Activity üst şeridi çekmeceyi açar · çekmecede MOD anahtarı")
    return 0


if __name__ == "__main__":
    sys.exit(main())
