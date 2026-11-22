#!/usr/bin/env python3
"""X471 ACTIVITY TEK HERO — TF 2017 son tarama 11 (2026-11-22) · mutasyon: x471_activity_tek_hero_mutasyon.py

Kaynak: sk-orkestra #471 · `TF-2017-kanit/son-tarama-11-e738a53b/kayit/CryptoHighway-2026-11-22-20*.ips`.
Classic › Activity › «DAHASI ›» (sade düzen → bütün kartlar, `sadeAcik = true`) Debug'da `AmbientGate`
«KALICI İKİNCİ sürücü» assert'iyle düşüyordu. Ölçüm (`[AG471]` günlüğü, X471DahasiKare): `activity.heroRing`
1 → 2 → denetim 2; sade hero'nun `onDisappear`ı hiç gelmedi. Kök: `ActivityView` `if sadeClassic { … } else { … }`
dallarının İKİSİNDE de ayrı bir `CharacterHeroCard()` vardı → dal değişince ikinci hero kuruldu, nabız sürücüsü
(`AmbientNabiz(screenKey: "activity.heroRing")`) ekranda iki kez yaşadı (Release'te assert yok, iki canlı sürücü).
Düzeltme: hero TEK yapısal yerde, iki düzen onu paylaşır. Bu nöbet o tekilliği ve iki düzenin sırasını tutar.

  H1 TEK HERO — `ActivityView`de (yorumlar hariç) tam bir `CharacterHeroCard()`; depoda başka kurulum yok.
  H2 DAL DIŞINDA — hero `if kademe >= (sadeClassic ? 1 : 2) {` bloğunun içinde ve bu kapı ilk `if sadeClassic {`
     ile AYNI süslü derinlikte (sade/bütün dalının içinde değil).
  H3 SIRA — bütün düzen: `Signal(pageName: "Activity"` → `IdentityHailStrip()` → hero → `TrueMindCard()`;
     sade düzen: `IdentityLinesRail(` → hero → `DailyReturnActivityCard()` (kaynak sırası = ekran sırası).
  H4 SÜRÜCÜ TEK — `CharacterHeroCard.swift`te `screenKey: "activity.heroRing"` tam bir kez.
  H5 KAPI GEVŞEMEDİ — `AmbientGate` denetimi hâlâ `assert((activeKeys[key] ?? 0) <= 1` ve `register` denetimi
     kurar (çözüm assert'i kapatmak değil).
  V1 ÖLÇÜLEBİLİRLİK — dosyalar okunur; değilse ⚪ (çıkış 2).

Kök: `SK_X471_KOK` (mutasyon kopyası) yoksa depo kökü.
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X471_KOK") or Path(__file__).resolve().parents[2])
ACT = "CryptoHighway/View/Main/Activity/ActivityView.swift"
HERO = "CryptoHighway/NewComponents/Activity/CharacterHeroCard.swift"
AMB = "CryptoHighway/Utils/AmbientBreath.swift"
KAYNAK = "CryptoHighway"

YASALAR = ["H1", "H2", "H3", "H4", "H5", "V1"]
HERO_KUR = "CharacterHeroCard()"
KAPI = "if kademe >= (sadeClassic ? 1 : 2) {"


def oku(yol: str, yasa: dict[str, list[str]]) -> str:
    try:
        return (KOK / yol).read_text(encoding="utf-8")
    except OSError:
        yasa["V1"].append(f"{yol} okunamadı")
        return ""


def yorumsuz(t: str) -> str:
    """Satır yorumlarını (`//` sonrası) atar; dize içindeki `//` bu dosyalarda çapaları etkilemez."""
    return "\n".join(s.split("//", 1)[0] for s in t.splitlines())


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in YASALAR}
    act, hero, amb = (oku(y, yasa) for y in (ACT, HERO, AMB))
    if yasa["V1"]:
        return rapor(yasa)
    a = yorumsuz(act)

    # H1
    n = a.count(HERO_KUR)
    if n != 1:
        yasa["H1"].append(f"ActivityView'de {n} `CharacterHeroCard()` — ekran başına TEK hero (iki dal = iki nabız sürücüsü)")
    disarida = []
    kd = KOK / KAYNAK
    if kd.is_dir():
        for p in sorted(kd.rglob("*.swift")):
            rel = p.relative_to(KOK).as_posix()
            if rel in (ACT, HERO):
                continue
            try:
                if HERO_KUR in yorumsuz(p.read_text(encoding="utf-8")):
                    disarida.append(rel)
            except OSError:
                pass
    if disarida:
        yasa["H1"].append("CharacterHeroCard() başka yerde de kuruluyor: " + ", ".join(disarida))

    # H2
    h = a.find(HERO_KUR)
    k = a.rfind(KAPI, 0, h) if h >= 0 else -1
    if h < 0 or k < 0:
        yasa["H2"].append(f"hero `{KAPI}` bloğunda değil")
    else:
        ara = a[k + len(KAPI):h]
        if "}" in ara or "if sadeClassic" in ara or "} else {" in ara:
            yasa["H2"].append("hero ile kapı arasında blok kapanışı / dal var — hero yine bir düzen dalının içinde")
        i0 = a.find("if sadeClassic {")
        seg = a[i0:k] if 0 <= i0 < k else ""
        if not seg or seg.count("{") != seg.count("}"):
            yasa["H2"].append("hero kapısı ilk `if sadeClassic {` ile aynı derinlikte değil — hero bir düzen dalının içinde")

    # H3
    def sira(adlar: list[str], ne: str) -> None:
        konum = []
        for ad in adlar:
            i = a.find(ad)
            if i < 0:
                yasa["H3"].append(f"{ne}: `{ad}` yok")
                return
            konum.append(i)
        if konum != sorted(konum):
            yasa["H3"].append(f"{ne}: sıra bozuk ({' → '.join(adlar)})")
    sira(['Signal(pageName: "Activity"', "IdentityHailStrip()", HERO_KUR, "TrueMindCard()"], "bütün düzen")
    sira(["IdentityLinesRail(", HERO_KUR, "DailyReturnActivityCard()"], "sade düzen")

    # H4
    m = yorumsuz(hero).count('screenKey: "activity.heroRing"')
    if m != 1:
        yasa["H4"].append(f"CharacterHeroCard'da {m} `activity.heroRing` sürücüsü — tek olmalı")

    # H5
    b = yorumsuz(amb)
    if not re.search(r"assert\(\s*\(activeKeys\[key\] \?\? 0\) <= 1", b):
        yasa["H5"].append("AmbientGate denetimi `assert((activeKeys[key] ?? 0) <= 1` değil — kapı gevşetilmiş")
    reg = re.search(r"static func register\(_ key: String\) \{(.*?)\n    \}", b, re.S)
    if not reg or "auditPersistentDuplicate(key)" not in reg.group(1):
        yasa["H5"].append("AmbientGate.register ikinci kaydı denetlemiyor")

    return rapor(yasa)


def rapor(yasa: dict[str, list[str]]) -> int:
    print("X471 ACTIVITY TEK HERO (TF 2017 son tarama 11)")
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
    print("✅ yeşil · Activity'de tek hero, tek `activity.heroRing` sürücüsü · iki düzenin sırası aynen")
    return 0


if __name__ == "__main__":
    sys.exit(main())
