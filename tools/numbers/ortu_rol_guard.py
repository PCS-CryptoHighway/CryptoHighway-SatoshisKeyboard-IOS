#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""ortu_rol_guard — X127-2 (X95 siyah rol notu, dilim 2/5, orkestra kabulü): sayfanın ARKASINI örten renk TEMA ROLÜDÜR.

Önce: 19 yer çekmece, ⓘ sayfası, modal ve tören kartının arkasına sabit siyah örtü çiziyordu (`Color.black.opacity(α)` /
`Color.colorBlack.opacity(α)`). Simple/Focus'ta beyaz sayfa gri perdeye dönüyordu: çekmece #A9A9A9, ⓘ #A0A0A0 (X95-SIYAH-kare).
Pro birebir: `rdlOrtu` Pro'da varlık kataloğunun `colorBlack`'i (`kartZemini` emsali); α çağrı yerinde kalır.
Dayanak (KARAR 16): AI Automation L260 [00:25:10] eski renk sızıntısı taranır · L243 [01:03:11] stil tarifi tek dosyada.

  O1  `Color.rdlOrtu`: Pro → `.colorBlack`, öteki temalar → `Color(hex: TemaYonetici.palet.ortu)`.
  O2  Palet: `SKPalet.ortu` var; 9 tema; Pro ve koyu temalar 000000 (bugünkü); açık temalarda (zemin FFFFFF) `ortu` = zemin,
      yani örtü açık sayfayı grileştirmez (M0 `.sheet`/`.drawer` açıkta `rgba(255,255,255,.72)`).
  O3  Örtü satırları token'la yazar: notun 19 satırı + deneme bitiş sinemasının zemini (X127-4, orkestra kararı: yazının
      arkasındaki zemin örtüdür) = 20 SATIR; her dosyada `Color.rdlOrtu` taşıyan satır beklenen sayıda; başka dosyada örtü yok.
  O4  Çivi: rol YALNIZ palet üzerinden okunur — `palet.ortu` kodda tek yerde, `rdlOrtu` tanımında.
  O5  Perde (7) siyah kalır: tam ekran tören / sinematik sahne SATIRI yerinde ve siyah (satır düzeyi: aynı dosyada örtü
      satırı olabilir — `SKDenemeToreni` 188 perde, 331 örtü).
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
C = KOK / "CryptoHighway"
RENK = C / "Extensions&Enums/Color.swift"
TEMA = C / "Extensions&Enums/SKTema.swift"

ORTU = {
    "Components/Animations/AchievementCelebrationOverlay.swift": 1,
    "Components/Animations/ForgeAnimationOverlay.swift": 1,
    "Components/Animations/ItemDropPopup.swift": 1,
    "Components/Animations/MarketAttackOverlay.swift": 1,
    "Components/Animations/PurchaseAscensionHost.swift": 1,
    "Components/DojoReturn/DojoReturnCardHost.swift": 1,
    "Components/FounderPeak/FounderPeakCardHost.swift": 1,
    "Components/Identity/DoctrineInvestitureHost.swift": 1,
    "Components/Identity/IdentityClaimSheet.swift": 1,
    "Components/Identity/SetCompletionHost.swift": 1,
    "Components/MainTab/SideMenuView.swift": 1,
    "Components/MainTab/StreakGuardPrePrompt.swift": 1,
    "Components/Settings/NotificationsSettingsView.swift": 1,
    "NewComponents/Pulse/LivingGlassLayer.swift": 1,
    "SK/Bilgi/SKBilgiSayfasi.swift": 1,
    "SK/Kabuk/SKCekmece.swift": 1,
    "SK/Kabuk/SKYeniKabukKarti.swift": 1,
    "SK/Train/Kalip/SKKalipBolge.swift": 1,
    "SK/Train/Kalip/SKKalipKabulRet.swift": 1,
    "SK/Rehber/SKDenemeToreni.swift": 1,
}
PERDE = {
    "Components/Identity/IdentityRevealHost.swift": r"^\s*Color\.black\s*$",
    "Components/LFAGame/LFAOmegatsuResultHost.swift": r"^\s*Color\.black\s*$",
    "Components/Signal/OnegetsuOverlay.swift": r"\.fill\(Color\.black\)",
    "Components/Tutorial/CoachmarkEngine.swift": r"Rectangle\(\)\.fill\(Color\.black\.opacity\(0\.9\)\)",
    "NewComponents/Common/ReaderLoadingView.swift": r"^\s*Color\.black\s*$",
    "SK/Paket/SKSandik.swift": r"Color\.black\.opacity\(0\.90\)",
    "SK/Rehber/SKDenemeToreni.swift": r"Color\.black\.opacity\(0\.92\)\.ignoresSafeArea\(\)",
}
KOYU = {"000000"}


def kod(p: Path) -> str:
    return "\n".join(re.sub(r"\s*//.*$", "", s) for s in p.read_text(encoding="utf-8").split("\n"))


def main() -> int:
    yollar = [RENK, TEMA] + [C / f for f in ORTU] + [C / f for f in PERDE]
    eksik = [str(p.relative_to(C)) for p in yollar if not p.exists()]
    if eksik:
        print("🔴 VAKUM: dosya yok: " + ", ".join(eksik))
        return 1
    r, t = kod(RENK), kod(TEMA)
    h: list[str] = []

    if not re.search(r"static var rdlOrtu: Color \{\s*TemaYonetici\.ortak\.etkinTema == \.pro \? \.colorBlack : "
                     r"Color\(hex: TemaYonetici\.palet\.ortu\)\s*\}", r):
        h.append("O1 `rdlOrtu` Pro'da `.colorBlack`, ötekilerde `palet.ortu` değil")

    if not re.search(r"struct SKPalet \{[^}]*\blet ortu: String", t):
        h.append("O2 `SKPalet.ortu` alanı yok")
    paletler = re.findall(r'case \.(\w+):\s*return SKPalet\(([^)]*)\)', t, re.S)
    if len(paletler) < 9:
        h.append(f"O2 palet okunamadı ({len(paletler)} tema)")
    acik = 0
    for tema, govde in paletler:
        z = re.search(r'zemin: "([0-9A-Fa-f]{6})"', govde)
        o = re.search(r'ortu: "([0-9A-Fa-f]{6})"', govde)
        if not z or not o:
            h.append(f"O2 {tema}: zemin/ortu okunamadı")
            continue
        zemin, ortu = z.group(1).upper(), o.group(1).upper()
        if zemin == "FFFFFF":
            acik += 1
            if ortu != zemin:
                h.append(f"O2 {tema}: açık tema örtüsü {ortu} ≠ zemin {zemin} (sayfa grileşir)")
        elif ortu not in KOYU:
            h.append(f"O2 {tema}: koyu tema örtüsü {ortu} ≠ 000000 (bugünkü değer)")
    if paletler and acik < 2:
        h.append(f"O2 açık tema sayısı {acik} (< 2: Simple + Focus)")

    toplam = 0
    for p in C.rglob("*.swift"):
        f = str(p.relative_to(C))
        if p == RENK:
            continue
        k = sum(1 for s in kod(p).split("\n") if re.search(r"Color\.rdlOrtu\b", s))
        toplam += k
        if k != ORTU.get(f, 0):
            h.append(f"O3 {f}: `Color.rdlOrtu` {k} satırda (beklenen {ORTU.get(f, 0)})")
    if toplam != sum(ORTU.values()):
        h.append(f"O3 toplam {toplam} satır ≠ {sum(ORTU.values())}")

    okuyan = []
    for p in C.rglob("*.swift"):
        k = kod(p).count("palet.ortu")
        if k and not (p == RENK and k == 1):
            okuyan.append(f"{p.relative_to(C)}×{k}")
    if okuyan or "palet.ortu" not in r:
        h.append("O4 `palet.ortu` yalnız `rdlOrtu` tanımında okunmalı: " + (", ".join(okuyan) or "tanımda yok"))

    for f, desen in PERDE.items():
        g = kod(C / f)
        if not re.search(desen, g, re.M):
            h.append(f"O5 {f}: perde satırı yerinde değil ya da örtü rolüne göçmüş (siyah kalır)")

    if h:
        print(f"🔴 ortu_rol_guard — {len(h)} ihlal")
        for x in h:
            print("  🔴 " + x)
        return 1
    print(f"✅ ortu_rol_guard — token Pro birebir · {len(paletler)} tema ({acik} açık: örtü = zemin) · "
          f"{toplam} örtü yeri rolde · palet tek kapıdan · perde {len(PERDE)} siyah · 5 yasa")
    return 0


if __name__ == "__main__":
    sys.exit(main())
