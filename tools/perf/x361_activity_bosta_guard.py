#!/usr/bin/env python3
"""X361 · ACTIVITY BOŞTAYKEN KARE BAŞINA SwiftUI İŞİ YOK (TF 2017 son doğrulama V3 · Parça H · 2026-11-17)

═══ KAPATILAN KUSUR (ölçüldü) ══════════════════════════════════════════
İtilen Activity ekranı 60 sn dokunulmadan beklerken ana iş parçacığı aday 5cedb065'te 69–91 ms/s (eski aday 79c36e7e
47–65). İz ayrıştırması (`TF-2017-kanit/x361-activity-bosta/`): ekranın TEK kare sürücüsü hero halkasının nefesiydi —
`AmbientBreath { breath in Circle().strokeBorder(renk.opacity(0.10 + (breath − 0.5) × 0.10), lineWidth: 3) }`, yani
20 fps `TimelineView(.animation)`: her karede içerik gövdesi + `normalize` → `Normalize.computeUsableSize` (sahne
taraması) + zamanın grafiğe yayılması (`ViewGraph.beginNextUpdate` → `propagate_dirty`, ev sahibine geçersizleme →
`layoutSubviews`). Aynı ekran hero kartı kapalıyken (`-sk_k4 hero`) 11 ms/s ve ekran bağlantısı karesi 0. Sayaçlar kök
değil (aday izinde `SKSayacTakvimi` gövdesi ≤ 1 ms / 43 sn). Halkanın içeriği YALNIZ opaklık → 543-b katman kipi:
`AmbientNabiz` `.cember` (Core Animation opaklığı; kare başına SwiftUI gövdesi 0).

═══ YASALAR ════════════════════════════════════════════════════════════
H  Hero halkası (`CharacterHeroCard.swift`): dosyada `AmbientBreath(` YOK; TEK `AmbientNabiz(screenKey:
   "activity.heroRing", renk: isPrestige ? Color.brandGold : accent, bicim: .cember(cizgi: 3, dip: 0.05, tepe: 0.15),
   cap: normalize(120))` ve ardından `.allowsHitTesting(false)`.
G  Görünüm AYNI (sayıyla): halkanın uçları eski formülle aynı — `dip + (tepe − dip) × f` ile `0.10 + (f − 0.5) × 0.10`
   f ∈ [0, 1] (1001 örnek) 1e-12 içinde eşit; dinlenme (f = 0,5) 0.10; çizgi 3 pt; dış çap normalize(120) (kenara yaslı).
C  `.cember` sözleşmesi (`Utils/AmbientNabiz.swift`): Bicim'de `case cember(cizgi: CGFloat, dip: Double, tepe: Double)`;
   dinlenme `(Float(dip + (tepe - dip) * 0.5), 1)` (ölçek 1); boyada çizgili (dolgu yok, `lineWidth = cizgi`); yol
   `bounds.insetBy(dx: cizgi / 2, dy: cizgi / 2)` (strokeBorder: çizgi çerçevenin içinde); animasyon dalı yalnız
   `opacity` dip → tepe (dalda `transform.scale` yok). Kapı / faz / ≤ 20 fps / `AmbientGate` ortak gövdeden
   (`rozet_nabiz_543b_guard` R2 – R4 çiviler).
A  AYNI TÜR — Activity ekranının dosyaları (`View/Main/Activity/*.swift`, `NewComponents/Activity/*.swift`): kare başına
   SwiftUI sürücüsü YOK — `AmbientBreath(`, `TimelineView(.animation`, `TimelineView(.periodic`, `TimelineView(.everyMinute`
   0. Sayaçlar yalnız `SKSayacTakvimi` (kadans takvimi; X347 yaprakları) üzerinden.
Y0 VAKUM: dosyalar / gövdeler bulunur, Activity dosya sayısı ≥ 10; bulunamazsa kırmızı.
Yorumlar maskelenir. `SK_X361_KOK=<kök>` ile `CryptoHighway` başka kökten okunur (mutasyon koşusu).
Çıkış: 0 yeşil · 1 kırmızı.
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
CH = Path(os.environ.get("SK_X361_KOK", str(KOK))) / "CryptoHighway"
HERO = CH / "NewComponents/Activity/CharacterHeroCard.swift"
NABIZ = CH / "Utils/AmbientNabiz.swift"
ACTIVITY_DIZINLERI = (CH / "View/Main/Activity", CH / "NewComponents/Activity")


def yorumsuz(metin: str) -> str:
    metin = re.sub(r"/\*.*?\*/", lambda m: re.sub(r"[^\n]", " ", m.group(0)), metin, flags=re.S)
    return re.sub(r"//[^\n]*", lambda m: " " * len(m.group(0)), metin)


def duz(s: str) -> str:
    return re.sub(r"\s+", " ", s).strip()


def govde(metin: str, bas: str) -> str | None:
    m = re.search(bas, metin)
    if not m:
        return None
    i = metin.find("{", m.end() - 1)
    if i < 0:
        return None
    d = 0
    for j in range(i, len(metin)):
        if metin[j] == "{":
            d += 1
        elif metin[j] == "}":
            d -= 1
            if d == 0:
                return metin[i:j + 1]
    return None


def main() -> int:
    for p in (HERO, NABIZ, *ACTIVITY_DIZINLERI):
        if not p.exists():
            print(f"Y0 🔴 VAKUM: {p} yok — bu nöbet ÖLÇMÜYOR.")
            return 1
    hero = duz(yorumsuz(HERO.read_text(encoding="utf-8")))
    nabiz_ham = yorumsuz(NABIZ.read_text(encoding="utf-8"))
    nabiz = duz(nabiz_ham)
    ih: list[str] = []

    # H
    if "AmbientBreath(" in hero:
        ih.append("H hero dosyasında `AmbientBreath(` var — halka yine 20 fps SwiftUI gövdesi.")
    cagri = ('AmbientNabiz(screenKey: "activity.heroRing", renk: isPrestige ? Color.brandGold : accent, '
             'bicim: .cember(cizgi: 3, dip: 0.05, tepe: 0.15), cap: normalize(120)) .allowsHitTesting(false)')
    if hero.count("AmbientNabiz(") != 1:
        ih.append(f"H hero dosyasında `AmbientNabiz(` {hero.count('AmbientNabiz(')} kez (tam 1).")
    if cagri not in hero:
        ih.append(f"H hero halkası çağrısı `{cagri}` değil (renk / uçlar / çizgi / çap / dokunuş).")

    # G — literal uçlar hero çağrısından okunur, eski formülle sayıyla karşılaştırılır.
    m = re.search(r"\.cember\(cizgi: ([\d.]+), dip: ([\d.]+), tepe: ([\d.]+)\), cap: normalize\(([\d.]+)\)", hero)
    if not m:
        ih.append("G hero `.cember(…)` uçları okunamadı.")
    else:
        cizgi, dip, tepe, cap = (float(x) for x in m.groups())
        sapma = max(abs((dip + (tepe - dip) * f) - (0.10 + (f - 0.5) * 0.10)) for f in (i / 1000 for i in range(1001)))
        if sapma > 1e-12:
            ih.append(f"G opaklık eğrisi eskisinden {sapma:.4f} sapıyor (eski 0.10 + (f − 0.5) × 0.10).")
        if abs((dip + (tepe - dip) * 0.5) - 0.10) > 1e-12:
            ih.append("G dinlenme opaklığı 0.10 değil (kapı kapalıyken eski hâl).")
        if cizgi != 3:
            ih.append(f"G çizgi {cizgi} pt (eski 3).")
        if cap != 120:
            ih.append(f"G dış çap normalize({cap:g}) (eski strokeBorder çerçevesi normalize(120)).")

    # C
    for parca, neden in (
        ("case cember(cizgi: CGFloat, dip: Double, tepe: Double)", "Bicim'de `.cember` yok"),
        ("case let .cember(_, dip, tepe): return (Float(dip + (tepe - dip) * 0.5), 1)", "dinlenme faz 0,5 / ölçek 1 değil"),
        ("case let .halka(cizgi, _), let .cember(cizgi, _, _): sekil.fillColor = nil sekil.strokeColor = renk.cgColor sekil.lineWidth = cizgi",
         "boyada `.cember` çizgili değil"),
        ("if case let .cember(cizgi, _, _) = bicim { sekil.path = UIBezierPath(ovalIn: bounds.insetBy(dx: cizgi / 2, dy: cizgi / 2)).cgPath }",
         "yol kenara yaslı değil (strokeBorder ≠ stroke)"),
    ):
        if parca not in nabiz:
            ih.append(f"C {neden}: `{parca[:90]}…` bulunamadı.")
    fabrika = nabiz[nabiz.find("static func nabizAnimasyonu"):] if "static func nabizAnimasyonu" in nabiz else ""
    dal = re.search(r"case let \.cember\(_, dip, tepe\):(.*?)(?=case |\} a\.duration)", fabrika)
    if not dal:
        ih.append("C animasyon dalı `.cember` bulunamadı.")
    else:
        d = dal.group(1)
        if 'CABasicAnimation(keyPath: "opacity") o.fromValue = dip o.toValue = tepe a = o' not in duz(d):
            ih.append("C `.cember` animasyonu opaklık dip → tepe değil.")
        if "transform.scale" in d or "CAAnimationGroup" in d:
            ih.append("C `.cember` animasyonunda ölçek var (eski halka ölçeksizdi).")

    # A
    yasaklar = ("AmbientBreath(", "TimelineView(.animation", "TimelineView(.periodic", "TimelineView(.everyMinute")
    dosyalar = sorted(p for dz in ACTIVITY_DIZINLERI for p in dz.glob("*.swift"))
    if len(dosyalar) < 10:
        print(f"Y0 🔴 VAKUM: Activity dosyası {len(dosyalar)} (≥ 10 beklenir).")
        return 1
    for p in dosyalar:
        t = duz(yorumsuz(p.read_text(encoding="utf-8")))
        for y in yasaklar:
            if y in t:
                ih.append(f"A {p.relative_to(CH)}: `{y}` — Activity'de kare başına SwiftUI sürücüsü.")

    if ih:
        for s in ih:
            print(s)
        print(f"🔴 X361 ACTIVITY BOŞTA: {len(ih)} ihlal.")
        return 1
    print(f"✅ X361 ACTIVITY BOŞTA: hero halkası katman kipinde (`.cember` 3 pt · 0.05 ↔ 0.15 · normalize(120), "
          f"eski eğriyle 1001 örnekte eşit) · `.cember` sözleşmesi (C) · Activity'nin {len(dosyalar)} dosyasında kare "
          f"başına SwiftUI sürücüsü 0 (A)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
