#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — X362: itilen Activity'nin süreçteki İLK açılışı tek turda kurulmaz (TF 2017 öncesi, 2026-11-17)

Ölçüm (`TF-2017-kanit/x362-activity-ilk-acilis/`, xctrace Time Profiler + Hangs, simülatör dokunuşu, a11y sorgusu yok):
aday 5cedb065 Release'te ilk Activity itmesi Hang 3 / 3 (642 · 465 · 613 ms; kesintisiz 670 · 472 · 504 ms), Debug'da
Microhang. Pay tek bir görünümde değil: bütün sayfanın ağacı (ilk kez görülen tipler — `swift_conformsToProtocol` 137–245
ms, metadata 249–391 ms), bütün sayfanın yerleşimi (274–330 ms) ve CA commit aynı turdaydı; uygulama kodunun kendi payı
küçük (en pahalı gövde ≤ 36 ms). Onarım X256 / X277 / X333 emsali: içerik kademeli kurulur, kademeler arasında ana thread
GERÇEKTEN boşa düşer (`SKBosta`).

  K  KADEME — `ActivityView`: `@State private var kademe = 0` · `private static let sonKademe = 5` · `kademeIlerlet()`
     atlamayı `SKBosta.calistir {` ile yapar (`DispatchQueue.main.async` değil), `guard kademe < Self.sonKademe` ile durur;
     sayaç YALNIZ orada artar (`kademe += 1` bir kez, başka atama yok); kuruluş `kademeBasladi` ile bir kez başlar
     (`if !kademeBasladi { kademeBasladi = true; kademeIlerlet() }`, sayfanın `.onAppear`ında).
  B  BLOKLAR — tam iki `if kademe >= 1 {` (Classic sade: Item Terminal rayı · SK: gömülü `Signal(`), tam üç
     `if kademe >= 2 {` (sade kalanı · SK selam · SK TRUE MIND), tam bir hero kapısı
     `if kademe >= (sadeClassic ? 1 : 2) {` (X471: iki düzenin PAYLAŞTIĞI tek hero — sade 1., bütün 2. kademe), tam bir `>= 3` (teçhizat · rozetler · anahtar şeridi ·
     PnL), tam bir `>= 4` (LFA kalbi), tam bir `>= 5` (beyan) + `if showExtraModules && !sadeClassic && kademe >= 5 {`
     (`ActivityExtrasNavSection`). Ölçümle bölündü: kıvrımın altı tek kademede 510 ms (Debug, yük ≈ 1 340); hero + TRUE
     MIND + teçhizat aynı turda 445 ms (Release, yük 1 465).
  C  CHROME KADEMELENMEZ (X333 dersi) — `HeaderView(` (SK'de üst çubuk + ray bunun içinde) · `FocusChamberEnvironment(` ·
     `IdentityAmbientTint(` · `LFASlashOverlay(` · ⓘ satırı (`CoachmarkReplayButton(screen: .activity)` SK dalı) hiçbir
     kademe bloğunun İÇİNDE değil.
  E  EKSİLTME YOK — sayfanın bütün parçaları yerinde (yorumsuz geçiş sayısı): `Signal(` 1 · `CharacterHeroCard()` 1 (X471: iki düzen tek hero'yu paylaşır) ·
     `TrueMindCard()` 1 · `LFAEquipmentSection()` 1 · `LFABadgeSection()` 1 · `KeyNetworkSerit(` 1 ·
     `ActivityExtrasPnlCard()` 2 · `InstantComboView()` 1 · `ActivityExtrasNavSection()` 1 · `TradingDisclaimerFooter()` 1 ·
     `IdentityHailStrip()` 1 · `DailyReturnActivityCard()` 2 · `QuestStripView()` 2 · `CryptoMarketActivityCard()` 2.
  Ç  ÇIPA + TUR — `trueMindCipasinaKay(proxy)` yalnız kademe bitmişken (`if kademe >= Self.sonKademe`) ya da
     `.onChange(of: kademe)` içinde `guard k >= Self.sonKademe`; `coachmark.startIfNeeded(.activity)` YALNIZ `turuBaslat()`
     içinde ve orası `guard kademe >= Self.sonKademe` taşır (hedefler 2. kademede doğar).
  P  PERDE YOK (X345 · X348) — dosyada `triggerNavLoading` · `extendLoading` · `isLoadingDestination` · `ProgressView(` yok.
  V  VAKUM — kaynaklar okunur, gövdeler bulunur; bulunamayan = 🔴.

Koşum: python3 tools/numbers/x362_activity_acilis_guard.py · Mutasyon: `x362_activity_acilis_mutasyon.py`
(SK_X362_KOK=<kopya>).
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X362_KOK") or Path(__file__).resolve().parents[2])
ACT = KOK / "CryptoHighway" / "View" / "Main" / "Activity" / "ActivityView.swift"
BOSTA = KOK / "CryptoHighway" / "Components" / "Common" / "SKBosta.swift"

BEKLENEN = {"Signal(": 1, "CharacterHeroCard()": 1, "TrueMindCard()": 1, "LFAEquipmentSection()": 1,
            "LFABadgeSection()": 1, "KeyNetworkSerit(": 1, "ActivityExtrasPnlCard()": 2, "InstantComboView()": 1,
            "ActivityExtrasNavSection()": 1, "TradingDisclaimerFooter()": 1, "IdentityHailStrip()": 1,
            "DailyReturnActivityCard()": 2, "QuestStripView()": 2, "CryptoMarketActivityCard()": 2}
K2_ICERIK = ("IdentityHailStrip()", "TrueMindCard()")
K3_ICERIK = ("LFAEquipmentSection()", "LFABadgeSection()", "KeyNetworkSerit(")
CHROME = ("HeaderView(", "FocusChamberEnvironment(", "IdentityAmbientTint()", "LFASlashOverlay()")


def icinde_(t: str, parca: str, bl: list[tuple[int, int]]) -> bool:
    return parca in t and all(any(b <= m.start() <= e for b, e in bl) for m in re.finditer(re.escape(parca), t))


def yorumsuz(m: str) -> str:
    m = re.sub(r"/\*.*?\*/", lambda x: re.sub(r"[^\n]", " ", x.group(0)), m, flags=re.S)
    return re.sub(r"//[^\n]*", lambda x: " " * len(x.group(0)), m)


def blok_sonu(t: str, i: int) -> int:
    """`t[i]` = '{' → eşi '}' konumu."""
    d = 0
    for j in range(i, len(t)):
        if t[j] == "{":
            d += 1
        elif t[j] == "}":
            d -= 1
            if d == 0:
                return j
    return -1


def bloklar(t: str, bas: str) -> list[tuple[int, int]]:
    out = []
    for m in re.finditer(re.escape(bas), t):
        i = t.find("{", m.start())
        out.append((i, blok_sonu(t, i)))
    return out


def govde(t: str, imza: str) -> str | None:
    m = re.search(imza, t)
    if not m:
        return None
    i = t.find("{", m.end() - 1)
    return t[i:blok_sonu(t, i) + 1] if i >= 0 else None


def main() -> int:
    for p in (ACT, BOSTA):
        if not p.is_file():
            print(f"V 🔴 VAKUM: {p.relative_to(KOK)} yok — bu nöbet ÖLÇMÜYOR.")
            return 1
    t = yorumsuz(ACT.read_text(encoding="utf-8"))
    duz = re.sub(r"\s+", " ", t)
    ih: list[str] = []

    # K
    for parca in ("@State private var kademe = 0", "@State private var kademeBasladi = false",
                  "private static let sonKademe = 5",
                  "private func kademeIlerlet() { guard kademe < Self.sonKademe else { return } SKBosta.calistir { kademe += 1 kademeIlerlet() } }",
                  "if !kademeBasladi { kademeBasladi = true; kademeIlerlet() }"):
        if parca not in duz:
            ih.append(f"K kademe çekirdeği eksik: `{parca[:80]}`")
    if len(re.findall(r"\bkademe\s*(\+=|-=|=(?!=))", t)) != 2:   # `= 0` bildirimi + `+= 1`
        ih.append("K `kademe` başka yerde de yazılıyor (yalnız bildirim + `kademeIlerlet` içindeki `+= 1`).")
    if "DispatchQueue.main.async" in (govde(t, r"private func kademeIlerlet\(\)") or ""):
        ih.append("K kademe atlaması `DispatchQueue.main.async` — turlar ardışık koşar, tek takılma sayılır.")
    if "if !kademeBasladi { kademeBasladi = true; kademeIlerlet() }" not in re.sub(r"\s+", " ", t[t.find('router.pageTitle = "ACTIVITY"') - 400:t.find('router.pageTitle = "ACTIVITY"') + 400]):
        ih.append("K kuruluş sayfanın `.onAppear`ında (başlık yazımının yanında) başlamıyor.")

    # B
    k1 = bloklar(t, "if kademe >= 1 {")
    k2 = bloklar(t, "if kademe >= 2 {")
    k3 = bloklar(t, "if kademe >= 3 {")
    k4 = bloklar(t, "if kademe >= 4 {")
    k5 = bloklar(t, "if kademe >= 5 {")
    nav = bloklar(t, "if showExtraModules && !sadeClassic && kademe >= 5 {")
    hk = bloklar(t, "if kademe >= (sadeClassic ? 1 : 2) {")   # X471 tek hero kapısı
    if len(hk) != 1 or any(e < 0 for _, e in hk) or not icinde_(t, "CharacterHeroCard()", hk):
        ih.append(f"B hero kapısı `if kademe >= (sadeClassic ? 1 : 2) {{` {len(hk)} (1) ya da hero onun içinde değil (X471).")
    if len(k1) != 2 or len(k2) != 3 or len(k3) != 1 or len(k4) != 1 or len(k5) != 1 or len(nav) != 1 \
            or any(e < 0 for _, e in k1 + k2 + k3 + k4 + k5 + nav):
        ih.append(f"B kademe blokları: `>= 1` {len(k1)} (2) · `>= 2` {len(k2)} (3) · `>= 3` {len(k3)} (1) · "
                  f"`>= 4` {len(k4)} (1) · `>= 5` {len(k5)} (1) · nav kapısı {len(nav)} (1).")
    def icinde(parca: str, bl: list[tuple[int, int]]) -> bool:
        return all(any(b <= m.start() <= e for b, e in bl) for m in re.finditer(re.escape(parca), t)) and parca in t
    if not icinde("Signal(", k1):
        ih.append("B gömülü `Signal(` 1. kademede değil.")
    for p in K2_ICERIK:
        if not icinde(p, k2):
            ih.append(f"B `{p}` 2. kademede değil.")
    for p in K3_ICERIK:
        if not icinde(p, k3):
            ih.append(f"B `{p}` 3. kademede değil.")
    if not icinde("InstantComboView()", k4):
        ih.append("B `InstantComboView()` 4. kademede değil.")
    if not icinde("TradingDisclaimerFooter()", k5):
        ih.append("B `TradingDisclaimerFooter()` 5. kademede değil.")
    if not icinde("ActivityExtrasNavSection()", nav):
        ih.append("B `ActivityExtrasNavSection()` kademe kapısının dışında.")

    # C
    for p in CHROME:
        for m in re.finditer(re.escape(p), t):
            if any(b <= m.start() <= e for b, e in k1 + k2 + k3 + k4 + k5 + nav):
                ih.append(f"C chrome `{p}` bir kademe bloğunun içinde — ilk karede yok çizilir (X333).")
    rep = [m.start() for m in re.finditer(r"CoachmarkReplayButton\(screen: \.activity\)", t)]
    if not rep or not any(not any(b <= r <= e for b, e in k1 + k2 + k3 + k4 + k5) for r in rep):
        ih.append("C SK ⓘ satırı (`CoachmarkReplayButton(screen: .activity)`) kademe dışında değil.")

    # E
    for p, n in BEKLENEN.items():
        if t.count(p) != n:
            ih.append(f"E `{p}` {t.count(p)} kez ({n}) — kademe bir kart düşürerek hızlanamaz.")

    # Ç
    for m in re.finditer(r"trueMindCipasinaKay\(proxy\)", t):
        once = re.sub(r"\s+", " ", t[max(0, m.start() - 120):m.start()])
        if not (once.rstrip().endswith("if kademe >= Self.sonKademe {") or "guard k >= Self.sonKademe else { return }" in once):
            ih.append("Ç `trueMindCipasinaKay(proxy)` kademe bitmeden çağrılabiliyor (çıpanın kartı 2. kademede).")
    tur = govde(t, r"private func turuBaslat\(\)") or ""
    if "guard kademe >= Self.sonKademe" not in tur or "coachmark.startIfNeeded(.activity)" not in tur:
        ih.append("Ç `turuBaslat()` kademe kapısı taşımıyor.")
    if t.count("coachmark.startIfNeeded(.activity)") != 1:
        ih.append(f"Ç `coachmark.startIfNeeded(.activity)` {t.count('coachmark.startIfNeeded(.activity)')} kez (yalnız `turuBaslat`).")

    # P
    for y in ("triggerNavLoading", "extendLoading", "isLoadingDestination", "ProgressView("):
        if y in t:
            ih.append(f"P `{y}` — bekleme göstergesi / perde geri geldi (X345 · X348).")

    if ih:
        for s in ih:
            print(s)
        print(f"🔴 X362 ACTIVITY İLK AÇILIŞ: {len(ih)} ihlal.")
        return 1
    print(f"✅ X362 ACTIVITY İLK AÇILIŞ: kademe blokları {len(k1)} × `>= 1` + {len(k2)} × `>= 2` + {len(k3)} × `>= 3` + "
          f"{len(k4)} × `>= 4` + {len(k5)} × `>= 5` + {len(nav)} nav kapısı (`SKBosta`) · {len(K2_ICERIK) + len(K3_ICERIK)} kart "
          f"2 – 3. kademede · {len(CHROME)} chrome "
          f"ilk karede · {len(BEKLENEN)} parça eksiksiz · "
          f"çıpa + tur kademe bitince · perde yok")
    return 0


if __name__ == "__main__":
    sys.exit(main())
