#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — X321 · G19 kalanı: yapışık LFA kartının zemini saat bandını da örter (TF 2017 son doğrulama, 2026-11-16)

Ölçüm (`TF-2017-kanit/son-dogrulama-7629847f/tr/13b-streak-kaydirma`, `13d-lfa-techizat-kaydirma`; x311 «sonra»
`g19-tr-streak-yapisik` aynı): kart yapışınca kartın ÜSTÜNDE, saat bandının altında kayan içerik görünüyor (Streak'te
«1» rakamının tepesi + kart kenar çizgileri, LFA Teçhizatı'nda soluk halka).
Kök: x311'in `DoctrineBarTint` zemini başlığın KENDİ çerçevesinde bitiyordu (kartın 12 pt üst payı dahil). Başlık
saat bandının altına yapışır; bandı örten `SKSaatSeridi` (SK/Kabuk/SKKabuk.swift) alt %20'sinde (`dolu` 0,8)
saydamlaşır → bandın alt şeridinden kayan içerik görünür.

  Z  ZEMİN TEPEYE — `LFAYapiskanIcerik` başlığı `.background(alignment: .bottom) { if yapisikMi { DoctrineBarTint()
     .frame(height: max(0, olcu.kartAlt)) } }`: yapışıkken zemin kartın alt kenarından (global `kartAlt`) ekranın
     tepesine uzar; dinlenmede zemin yok. Yeni renk yok (yalnız `DoctrineBarTint`), yeni `@State` / ölçüm yok
     (`kartAlt` x311'in kutusu; gövde yalnız `yapisikMi` değişince kurulur → kaydırmada her karede yazım yok).
  O  ÖNKOŞUL — `SKSaatSeridi` bandı hâlâ tepeden örter (`.ignoresSafeArea(edges: .top)`, `dolu` < 1 → zemin şart) ·
     yapışkan kartlı kaydırmalı sayfaların HEPSİ bu kalıbı kullanır: `LFAYapiskanIcerik(mod:` 4 yer (Streak `.hub` ·
     LFA Teçhizatı `.equipment` · LFA Laser `.laser` · Tutorials `.information`) ve `LFAModeStickyHeader(` kalıp
     dışında yalnız kaydırılmayan iki yer (LFA Rank tablosu üstü sabit, LFA Core `.lintel`).
  V1 VAKUM — kaynaklar okunur; okunamayan = 🔴/ÖLÇÜLEMEDİ.

Koşum: python3 tools/numbers/x321_yapiskan_bant_guard.py · Mutasyon: `x321_yapiskan_bant_mutasyon.py` (SK_X321_KOK=<kopya>).
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X321_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
KART = UYG / "Components" / "LFAGame" / "LFAPairSelectCard.swift"
KABUK = UYG / "SK" / "Kabuk" / "SKKabuk.swift"
KULLANAN = {
    UYG / "View" / "Main" / "Streak" / "StreakHubView.swift": ".hub",
    UYG / "View" / "Main" / "Game" / "LFAGame.swift": ".equipment",
    UYG / "View" / "Main" / "Game" / "LFALaserView.swift": ".laser",
    UYG / "View" / "Main" / "Tutorials" / "TutorialHubView.swift": ".information",
}
SABIT_BASLIK = {
    UYG / "View" / "Main" / "LeaderBoard" / "LeaderBoard.swift": "LFAModeStickyHeader(currentMode: .rank)",
    UYG / "View" / "Main" / "Game" / "LFAPlayView.swift": "LFAModeStickyHeader(currentMode: .core, chrome: .lintel)",
}


def yorumsuz(s: str) -> str:
    return "\n".join(re.sub(r"\s*//.*$", "", l) for l in s.split("\n"))


def oku(p: Path, yasa: dict[str, list[str]]) -> str:
    try:
        return yorumsuz(p.read_text(encoding="utf-8"))
    except OSError as e:
        yasa["V1"].append(f"okunamadı: {p.relative_to(KOK)} ({e})")
        return ""


def main() -> int:
    yasa: dict[str, list[str]] = {"Z": [], "O": [], "V1": []}
    dm = None
    kart = oku(KART, yasa)
    if kart:
        i = kart.find("struct LFAYapiskanIcerik<")
        j = kart.find("final class LFAYapiskanOlcu", i)
        g = kart[i:j] if i >= 0 and j > i else ""
        if not g:
            yasa["V1"].append("`LFAYapiskanIcerik` gövdesi bulunamadı")
        else:
            if not re.search(r"LFAModeStickyHeader\(currentMode: mod\)\s*\.onGeometryChange\(for: CGFloat\.self\) \{ \$0\.frame\(in: \.global\)\.maxY \} "
                             r"action: \{ olcu\.kartAlt = \$0; durumuTazele\(\) \}\s*"
                             r"\.background\(alignment: \.bottom\) \{\s*if yapisikMi \{\s*DoctrineBarTint\(\)\s*"
                             r"\.frame\(height: max\(0, olcu\.kartAlt\)\)\s*\}\s*\}", g):
                yasa["Z"].append("yapışık kartın zemini alt kenardan ekranın tepesine (`kartAlt`) uzamıyor — saat bandının "
                                 "saydam alt şeridinden kayan içerik görünür")
            if len(re.findall(r"DoctrineBarTint\(\)", g)) != 1:
                yasa["Z"].append("kalıpta tek zemin (`DoctrineBarTint`) yok ya da ikinci zemin var")
            if sorted(re.findall(r"@State private var (\w+)", g)) != ["olcu", "yapisikMi"]:
                yasa["Z"].append("yeni `@State` doğdu (kaydırmada her kare yazım riski; x311 kuralı)")
    kb = oku(KABUK, yasa)
    if kb:
        i = kb.find("private struct SKSaatSeridi: View {")
        s = kb[i:kb.find("\n}\n", i)] if i >= 0 else ""
        dm = re.search(r"static let dolu: Double = ([0-9.]+)", s)
        if not s or ".ignoresSafeArea(edges: .top)" not in s or not dm:
            yasa["O"].append("`SKSaatSeridi` bulunamadı ya da bandı tepeden örtmüyor")
        elif float(dm.group(1)) >= 1:
            yasa["O"].append(f"`SKSaatSeridi.dolu` {dm.group(1)} — bant tam opak; bu nöbetin ölçtüğü kök değişti, yeniden ölç")
    for p, mod in KULLANAN.items():
        t = oku(p, yasa)
        if t and f"LFAYapiskanIcerik(mod: {mod})" not in t:
            yasa["O"].append(f"{p.name}: yapışkan kart `LFAYapiskanIcerik(mod: {mod})` kalıbıyla çizilmiyor")
    sayi = 0
    for p in UYG.rglob("*.swift"):
        try:
            t = yorumsuz(p.read_text(encoding="utf-8"))
        except OSError:
            continue
        for m in re.finditer(r"LFAModeStickyHeader\([^)]*\)", t):
            sayi += 1
            if p == KART and m.group(0) == "LFAModeStickyHeader(currentMode: mod)":
                continue
            if SABIT_BASLIK.get(p) == m.group(0):
                continue
            yasa["O"].append(f"{p.relative_to(KOK)}: kalıp dışı yapışkan kart `{m.group(0)}` (zemin bandı örtmez)")
    if sayi < 3:
        yasa["V1"].append(f"`LFAModeStickyHeader(` yalnız {sayi} yerde (tarama boş?)")
    kirmizi = {k: v for k, v in yasa.items() if v}
    if kirmizi:
        print("🔴 x321_yapiskan_bant:")
        for k, v in kirmizi.items():
            for s in v:
                print(f"   {k}  {s}")
        return 1
    print(f"✅ x321_yapiskan_bant: Z yapışık kart zemini ekranın tepesine uzar (tek DoctrineBarTint, yeni @State yok) · "
          f"O saat şeridi alt %{round((1 - float(dm.group(1))) * 100) if dm else '?'} saydam · kalıp 4/4 sayfa · {sayi} kart taraması")
    return 0


if __name__ == "__main__":
    sys.exit(main())
