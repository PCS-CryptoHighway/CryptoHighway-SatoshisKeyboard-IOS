#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — X292: kök değişimi yalnız cross-dissolve ile gelir, köşeden büyümez (TF 2017 öncesi, 2026-11-15)

X279-b (`43d0868f`) ana akışta onardı: `UIView.transition(with: window …)` animasyon bloğunun içinde çıplak
`window.rootViewController = …` yeni kökün ilk yerleşimini de anime ediyordu — ekran ≈ 0,2 sn sol üst köşeden büyüyerek
geliyordu (`X256-kare/x279/sonra/montaj-1-gecis-60hz.png`). Aynı kalıp `AppCoordinator`da dört yerde daha vardı: giriş
akışı (`startAuthFlow`), zorla güncelleme (`showForceUpdateGate`), çevrimdışı perde (`showNoInternetView`) ve geri yükleme
(`restorePreviousView`). Aynı rol → aynı onarım. `x279_acilis_alinti_guard` G yasası `startMainFlow`u çiviler; bu nöbet
kardeşidir ve kalıbı uygulamanın her yerinde yasaklar.

  G1 GENEL — `CryptoHighway/**/*.swift` içindeki her `UIView.transition(` çağrısının `animations: {` kapanışında
     `rootViewController =` ataması YALNIZ `UIView.performWithoutAnimation { … }` bloğunun içinde durur (çıplak atama 🔴).
  G2 BEŞ GEÇİŞ — `AppCoordinator`daki beş kök geçişi (giriş · zorla güncelleme · çevrimdışı perde · geri yükleme · ana akış)
     kendi işlevinde TEK `UIView.transition(with: window, duration: 0.35, options: .transitionCrossDissolve, animations: {`
     taşır ve kök o geçişte `UIView.performWithoutAnimation { window.rootViewController = <kök> }` ile yazılır. Süre ve
     seçenek aynen (yalnız animasyon bağlamı değişti).
  V1 VAKUM — kaynaklar okunur; hiç `UIView.transition(` bulunamazsa ya da okunamayan dosya = 🔴.

Kapsam dışı (bilerek): `UIView.transition` DIŞINDA düz atanan kökler (DEBUG vitrinleri, splash, `SKSunumPenceresi`, `FPSCounterHUD`,
`SKOrsPaneli`) ve `SceneDelegate.reloadApp` (kök geçişten ÖNCE yazılır, `animations: nil`).

Koşum: python3 tools/numbers/x292_kok_gecis_guard.py · Mutasyon: `x292_kok_gecis_mutasyon.py` (SK_X292_KOK=<kopya>).
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X292_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
KOORD = UYG / "Coordinators" / "AppCoordinator.swift"

# işlev imzası → geçişte yazılan kök
BES_GECIS = [
    ("giriş akışı", "private func startAuthFlow(resumeProfile: Bool = false)", "hosting"),
    ("zorla güncelleme", "private func showForceUpdateGate()", "hosting"),
    ("çevrimdışı perde", "private func showNoInternetView()", "hosting"),
    ("geri yükleme", "private func restorePreviousView()", "savedVC"),
    ("ana akış", "private func startMainFlow()", "hosting"),
]


def yorumsuz(s: str) -> str:
    return "\n".join(satir.split("//")[0] for satir in s.split("\n"))


def blok(s: str, bas: int) -> tuple[int, int]:
    i = s.find("{", bas)
    if i < 0:
        return -1, -1
    d = 0
    for j in range(i, len(s)):
        if s[j] == "{":
            d += 1
        elif s[j] == "}":
            d -= 1
            if d == 0:
                return i, j + 1
    return -1, -1


def islev(s: str, imza: str) -> str:
    i = s.find(imza)
    if i < 0:
        return ""
    a, b = blok(s, i)
    return s[a:b] if a >= 0 else ""


def cagri_sonu(s: str, ac: int) -> int:
    """`UIView.transition(` açılış parantezinden kapanışına."""
    d = 0
    for j in range(ac, len(s)):
        if s[j] == "(":
            d += 1
        elif s[j] == ")":
            d -= 1
            if d == 0:
                return j + 1
    return len(s)


def ciplak_atamalar(animasyon: str) -> int:
    """`performWithoutAnimation` bloklarını söker; geriye kalan `rootViewController =` sayısı."""
    kalan = animasyon
    while True:
        i = kalan.find("UIView.performWithoutAnimation")
        if i < 0:
            break
        a, b = blok(kalan, i)
        if a < 0:
            break
        kalan = kalan[:i] + kalan[b:]
    return len(re.findall(r"rootViewController\s*=(?!=)", kalan))


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in ("G1", "G2", "V1")}
    gecis_sayisi = 0
    sarili = 0

    # ── G1 · genel ────────────────────────────────────────────────────────
    dosyalar = sorted(UYG.rglob("*.swift"))
    if not dosyalar:
        yasa["V1"].append(f"{UYG} altında Swift dosyası yok")
    for p in dosyalar:
        try:
            s = yorumsuz(p.read_text(encoding="utf-8"))
        except (OSError, UnicodeDecodeError) as e:
            yasa["V1"].append(f"{p.relative_to(KOK)} okunamadı: {e}")
            continue
        for m in re.finditer(r"UIView\.transition\(", s):
            gecis_sayisi += 1
            son = cagri_sonu(s, m.end() - 1)
            cagri = s[m.start():son]
            k = cagri.find("animations: {")
            if k < 0:
                continue
            a, b = blok(cagri, k)
            anim = cagri[a:b]
            n = ciplak_atamalar(anim)
            if n:
                satir = s[:m.start()].count("\n") + 1
                yasa["G1"].append(f"{p.relative_to(KOK)}:{satir} — `UIView.transition` animasyon bloğunda {n} çıplak "
                                  f"`rootViewController =` (köşeden büyür; `UIView.performWithoutAnimation {{ … }}` içine al)")
            elif "rootViewController" in anim:
                sarili += 1
    if gecis_sayisi == 0:
        yasa["V1"].append("hiç `UIView.transition(` bulunamadı (tarama boş)")

    # ── G2 · beş geçiş ────────────────────────────────────────────────────
    try:
        koord = yorumsuz(KOORD.read_text(encoding="utf-8"))
    except OSError as e:
        yasa["V1"].append(f"{KOORD.relative_to(KOK)} okunamadı: {e}")
        koord = ""
    for ad, imza, kok in BES_GECIS:
        f = islev(koord, imza)
        if not f:
            yasa["G2"].append(f"{ad}: `{imza}` bulunamadı")
            continue
        desen = (r"UIView\.transition\(\s*with: window,\s*duration: 0\.35,\s*options: \.transitionCrossDissolve,\s*animations: \{\s*"
                 r"UIView\.performWithoutAnimation \{\s*window\.rootViewController = " + re.escape(kok) + r"\s*\}\s*\},")
        n = len(re.findall(desen, f))
        if n != 1 or f.count("UIView.transition(") != 1:
            yasa["G2"].append(f"{ad}: kök `UIView.transition(… 0.35 · .transitionCrossDissolve …)` içinde "
                              f"`UIView.performWithoutAnimation {{ window.rootViewController = {kok} }}` ile yazılmıyor")

    kirmizi = {k: v for k, v in yasa.items() if v}
    if kirmizi:
        for k, v in kirmizi.items():
            for m in v:
                print(f"🔴 X292 {k}: {m}")
        return 1
    print(f"✅ X292 kök geçişi: {gecis_sayisi} `UIView.transition` tarandı, kök yazan {sarili} geçişin hepsi "
          f"`performWithoutAnimation` içinde · AppCoordinator'da {len(BES_GECIS)} geçiş yalnız cross-dissolve (0,35 sn)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
