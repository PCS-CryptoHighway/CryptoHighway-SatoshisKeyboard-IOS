#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — X293: SK kabuğunda Item Terminal'e ilk girişteki uyanış töreni yığının ÜSTÜNDE çizilir (TF 2017 öncesi, 2026-11-15)

X279 kapıdaki perdeyi varsayılan açılıştan kaldırdı; tören artık Item Terminal'e ilk girişte `NewTerminalView` ›
`.overlay(AwakeningHost())` ile oynar. O bindirme itilen ekranın içindedir; SK alt kapsülü yığının üstünde durur ve tören
sırasında görünür kalıyordu (`X256-kare/x279/sonra/montaj-6-iki-giris-tr.png` 12–15. sn). Onarım: SK kabuğunda kapıdaki
perdenin yolu (ayrı pencere, `windowLevel = .normal + 1`) ilk girişte de kullanılır; Classic'te bindirme aynen.

  P1 PENCERE YOLU — `AwakeningHost.onAppear`, `AwakeningGate.hasAwakenedThisLaunch = true` satırından SONRA ve `show = true`
     satırından ÖNCE `if SKKabukSecimi.ortak.mod == .sk, AwakeningPenceresi.ac() { return }` der (tek çağrı; uygulamada başka
     `AwakeningPenceresi.ac()` çağrısı yok).
  P2 PERDE — `enum AwakeningPenceresi` `@MainActor`; `UIWindow(windowScene:` · `windowLevel = .normal + 1` · saydam zemin ·
     kök `AwakeningOverlay(bitti:` ve `bitti` pencereyi gizleyip bırakır; `pencere == nil` korumasıyla iki perde açılmaz.
     Kapı penceresiyle (`AppCoordinator.uyanisiKapidaBaslat`) aynı seviye: ikisi de `.normal + 1`.
  P3 CLASSIC — `AwakeningHost` gövdesi `if show { AwakeningOverlay() }` bindirmesini korur (Classic + sahne bulunamazsa geri dönüş).
  V1 VAKUM — kaynaklar okunur; okunamayan = 🔴.

Tören süresi, metni, atlama, ses ve «açılış başına bir kez» kapısı `x279_acilis_alinti_guard` T yasasında çivili.

Koşum: python3 tools/numbers/x293_toren_pencere_guard.py · Mutasyon: `x293_toren_pencere_mutasyon.py` (SK_X293_KOK=<kopya>).
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X293_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
PERDE = UYG / "NewComponents" / "Pulse" / "LivingGlassLayer.swift"
KOORD = UYG / "Coordinators" / "AppCoordinator.swift"


def oku(p: Path, yasa: dict[str, list[str]]) -> str:
    try:
        return p.read_text(encoding="utf-8")
    except OSError as e:
        yasa["V1"].append(f"{p.relative_to(KOK)} okunamadı: {e}")
        return ""


def yorumsuz(s: str) -> str:
    return "\n".join(satir.split("//")[0] for satir in s.split("\n"))


def blok(s: str, bas: int) -> str:
    i = s.find("{", bas)
    if i < 0:
        return ""
    d = 0
    for j in range(i, len(s)):
        if s[j] == "{":
            d += 1
        elif s[j] == "}":
            d -= 1
            if d == 0:
                return s[i:j + 1]
    return ""


def islev(s: str, imza: str) -> str:
    i = s.find(imza)
    return blok(s, i) if i >= 0 else ""


def main() -> int:
    yasa: dict[str, list[str]] = {k: [] for k in ("P1", "P2", "P3", "V1")}
    perde = yorumsuz(oku(PERDE, yasa))
    koord = yorumsuz(oku(KOORD, yasa))

    # ── P1 · pencere yolu ─────────────────────────────────────────────────
    host = islev(perde, "struct AwakeningHost: View")
    if not re.search(r"\.onAppear \{\s*guard !AwakeningGate\.hasAwakenedThisLaunch,\s*EffectsSettings\.celebrationsOn\s*else \{ return \}\s*"
                     r"AwakeningGate\.hasAwakenedThisLaunch = true\s*"
                     r"if SKKabukSecimi\.ortak\.mod == \.sk, AwakeningPenceresi\.ac\(\) \{ return \}\s*"
                     r"show = true\s*\}", host):
        yasa["P1"].append("`AwakeningHost.onAppear` SK kabuğunda bayraktan sonra, `show = true`dan önce "
                          "`if SKKabukSecimi.ortak.mod == .sk, AwakeningPenceresi.ac() { return }` demiyor (tören kapsülün altında kalır)")
    cagri = 0
    for p in sorted(UYG.rglob("*.swift")):
        try:
            cagri += len(re.findall(r"\bAwakeningPenceresi\.ac\(\)", yorumsuz(p.read_text(encoding="utf-8"))))
        except (OSError, UnicodeDecodeError) as e:
            yasa["V1"].append(f"{p.relative_to(KOK)} okunamadı: {e}")
    if cagri != 1:
        yasa["P1"].append(f"`AwakeningPenceresi.ac()` uygulamada {cagri} kez çağrılıyor (yalnız `AwakeningHost`ta 1 olmalı)")

    # ── P2 · perde penceresi ──────────────────────────────────────────────
    i = perde.find("enum AwakeningPenceresi")
    pen = blok(perde, i) if i >= 0 else ""
    if not pen or not re.search(r"@MainActor\s*enum AwakeningPenceresi", perde):
        yasa["P2"].append("`@MainActor enum AwakeningPenceresi` yok")
    else:
        ac = islev(pen, "static func ac() -> Bool")
        for parca, neden in [
            ("guard pencere == nil,", "iki perde açılabilir (`pencere == nil` koruması yok)"),
            ("let perde = UIWindow(windowScene: sahne)", "perde ayrı `UIWindow(windowScene:)` değil"),
            ("perde.windowLevel = .normal + 1", "perde ana pencerenin ÜSTÜNDE değil (`windowLevel = .normal + 1`)"),
            ("perde.backgroundColor = .clear", "perde zemini saydam değil"),
            ("kok.view.backgroundColor = .clear", "perde kökü saydam değil"),
            ("perde.rootViewController = kok", "perde kökü yazılmıyor"),
            ("perde.isHidden = false", "perde gösterilmiyor"),
            ("pencere = perde", "perde tutulmuyor (hemen düşer)"),
            ("return true", "başarı dönmüyor"),
        ]:
            if parca not in ac:
                yasa["P2"].append(neden)
        # X403 (Onay 294 · 1.a): kök `.skMetinBoyuSiniri()` taşır (AX1 sınırı; `x403_metin_boyu` S4 çiviler).
        if not re.search(r"UIHostingController\(rootView: AwakeningOverlay\(bitti: \{\s*pencere\?\.isHidden = true\s*pencere = nil\s*\}\)(?:\.skMetinBoyuSiniri\(\))?\)", ac):
            yasa["P2"].append("perde kökü `AwakeningOverlay(bitti:)` değil ya da bitişte pencere gizlenip bırakılmıyor")
    kapi = islev(koord, "private func uyanisiKapidaBaslat()")
    if "perde.windowLevel = .normal + 1" not in kapi:
        yasa["P2"].append("kapı penceresi (`uyanisiKapidaBaslat`) `.normal + 1` değil — iki perde aynı seviyede değil")

    # ── P3 · Classic ──────────────────────────────────────────────────────
    if not re.search(r"var body: some View \{\s*ZStack \{\s*if show \{ AwakeningOverlay\(\) \}\s*\}", host):
        yasa["P3"].append("`AwakeningHost` gövdesi `ZStack { if show { AwakeningOverlay() } }` bindirmesini korumuyor (Classic töreni kaybolur)")

    kirmizi = {k: v for k, v in yasa.items() if v}
    if kirmizi:
        for k, v in kirmizi.items():
            for m in v:
                print(f"🔴 X293 {k}: {m}")
        return 1
    print(f"✅ X293 tören penceresi: SK'de Item Terminal ilk girişi {cagri} çağrıyla ayrı pencerede (`.normal + 1`, kapıyla aynı) · "
          f"Classic'te bindirme aynen")
    return 0


if __name__ == "__main__":
    sys.exit(main())
