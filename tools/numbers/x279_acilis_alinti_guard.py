#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
NÖBET — X279: açılıştaki alıntı töreni kapıda yalnız açılış hedefi Item Terminal iken (TF 2017 öncesi, 2026-11-15)

Hüküm (`TF-2017-kanit/hukum-x279-acilis-alinti.md`, orkestra b194c933): `12a237e0` (2026-11-11) uyanış törenini kapıya
taşıdı ama koşul koymadı — `startMainFlow` içindeki `if !uyanisAcik { uyanisiKapidaBaslat() }` HER açılışta koşuyor,
oyuncu 4 sn video + ≈ 5,5 sn alıntı bekliyordu. Resmi 1.3'te, M0'da ve prototipte açılışta alıntı yok; tören yalnız
`NewTerminalView` › `AwakeningHost` (Item Terminal'e ilk giriş, açılış başına bir kez).

  K  KAPI — `startMainFlow`da `uyanisiKapidaBaslat()` TEK yerde ve yalnız `if !uyanisAcik, hedefItemTerminal {` koşuluyla
     çağrılır (dosyada başka çağrı yok; koşulsuz ya da `if !uyanisAcik {` biçimi kırmızı).
  H  HEDEF — `let hedefItemTerminal = classicTerminalIstegi || Self.yolArgumaniItemTerminal` ve bu satır
     `classicTerminalIstegi = false` sıfırlamasından ÖNCE. `yolArgumaniItemTerminal`: argüman okuması `#if DEBUG` içinde
     (`-sk_yol` + `SKYol(rawValue:) == .itemTerminal`), `#endif`ten sonra `return false` — Release'te her zaman `false`.
  T  TÖREN — eksiltme yok: `NewTerminalView` gövdesinde `.overlay(AwakeningHost())` bir kez; `AwakeningHost.onAppear`
     `!AwakeningGate.hasAwakenedThisLaunch` + `EffectsSettings.celebrationsOn` kapısıyla `show = true` der ve bayrağı
     kaldırır (açılış başına bir kez); kapı penceresi de aynı bayrağı okur ve kaldırır (`uyanisiKapidaBaslat`). Tören
     süresi ve metni aynen: `dwell = 0.55 + Double(mantra.count) * step + 1.1`, `AppLocale.t("lfa.mantra.base")`, atlama
     `Button { finish(skipped: true) }`, harfler geçen süreden (`yanan(ctx.date)`).
  Y  YOL — `SKYol.itemTerminal` `router.navigateToTerminal(.item)` yürütür ve SK'de bu `.newTerminal` iter: törenin
     Item Terminal'e ilk girişte oynayacağı yol yerinde.
  G  GEÇİŞ — kabuk kökü `startMainFlow`da yalnız cross-dissolve ile gelir: `UIView.transition(with: window, duration: 0.35,
     options: .transitionCrossDissolve, animations: {` içinde kök `UIView.performWithoutAnimation { window.rootViewController =
     hosting }` ile yazılır. Ölçüm (`X256-kare/x279/sonra/montaj-1-gecis-60hz.png`): çıplak atama yeni kökün ilk yerleşimini de
     anime ediyordu — kabuk ≈ 0,2 sn sol üst köşeden büyüyerek geliyordu; perde kalkınca (X279) varsayılan açılışta göz önünde.
  V1 VAKUM — kaynaklar okunur; okunamayan = 🔴.

Koşum: python3 tools/numbers/x279_acilis_alinti_guard.py · Mutasyon: `x279_acilis_alinti_mutasyon.py` (SK_X279_KOK=<kopya>).
"""
from __future__ import annotations

import os
import re
import sys
from pathlib import Path

KOK = Path(os.environ.get("SK_X279_KOK") or Path(__file__).resolve().parents[2])
UYG = KOK / "CryptoHighway"
KOORD = UYG / "Coordinators" / "AppCoordinator.swift"
PERDE = UYG / "NewComponents" / "Pulse" / "LivingGlassLayer.swift"
TERMINAL = UYG / "View" / "Main" / "Terminal" / "NewTerminalView.swift"
YOL = UYG / "SK" / "Kabuk" / "SKYol.swift"
ROUTER = UYG / "Routing" / "MainFlowRouter.swift"
SAYAC: dict[str, int] = {"cagri": 0, "host": 0, "kapi": 0, "gecis": 0}   # yeşil satırın ölçülmüş nicelikleri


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
    yasa: dict[str, list[str]] = {k: [] for k in ("K", "H", "T", "Y", "G", "V1")}
    koord = yorumsuz(oku(KOORD, yasa))
    perde = yorumsuz(oku(PERDE, yasa))
    terminal = yorumsuz(oku(TERMINAL, yasa))
    yol = yorumsuz(oku(YOL, yasa))
    router = yorumsuz(oku(ROUTER, yasa))

    # ── K · kapı ──────────────────────────────────────────────────────────
    smf = islev(koord, "private func startMainFlow()")
    cagri = len(re.findall(r"\buyanisiKapidaBaslat\(\)", koord)) - len(re.findall(r"func uyanisiKapidaBaslat\(\)", koord))
    SAYAC["cagri"] = cagri
    if cagri != 1 or smf.count("uyanisiKapidaBaslat()") != 1:
        yasa["K"].append(f"`uyanisiKapidaBaslat()` çağrısı {cagri} (yalnız `startMainFlow`da 1 olmalı)")
    if not re.search(r"if !uyanisAcik, hedefItemTerminal \{ uyanisiKapidaBaslat\(\) \}", smf):
        yasa["K"].append("kapıdaki tören `if !uyanisAcik, hedefItemTerminal { uyanisiKapidaBaslat() }` koşulunda değil")
    else:
        SAYAC["kapi"] += 1

    # ── H · hedef ─────────────────────────────────────────────────────────
    a = smf.find("let hedefItemTerminal = classicTerminalIstegi || Self.yolArgumaniItemTerminal")
    b = smf.find("classicTerminalIstegi = false")
    if a < 0:
        yasa["H"].append("`hedefItemTerminal = classicTerminalIstegi || Self.yolArgumaniItemTerminal` yok")
    elif not (0 <= a < b):
        yasa["H"].append("`hedefItemTerminal`, `classicTerminalIstegi = false` sıfırlamasından önce yakalanmıyor")
    if smf.count("hedefItemTerminal") != 2:
        yasa["H"].append("`hedefItemTerminal` `startMainFlow`da tanım + kapı dışında da geçiyor ya da eksik")
    arg = islev(koord, "private static var yolArgumaniItemTerminal: Bool")
    if not re.fullmatch(r"\{\s*#if DEBUG\s*let a = ProcessInfo\.processInfo\.arguments\s*"
                        r"if let ix = a\.firstIndex\(of: \"-sk_yol\"\), ix \+ 1 < a\.count \{\s*"
                        r"return SKYol\(rawValue: a\[ix \+ 1\]\) == \.itemTerminal\s*\}\s*#endif\s*return false\s*\}", arg):
        yasa["H"].append("`yolArgumaniItemTerminal` DEBUG içinde `-sk_yol` + `.itemTerminal` okuyup Release'te `false` dönmüyor")

    # ── T · tören ─────────────────────────────────────────────────────────
    SAYAC["host"] = len(re.findall(r"\.overlay\(AwakeningHost\(\)\)", terminal))
    if SAYAC["host"] != 1:
        yasa["T"].append(f"`NewTerminalView`da `.overlay(AwakeningHost())` {SAYAC['host']} kez (1 olmalı)")
    host = islev(perde, "struct AwakeningHost: View")
    if not re.search(r"\.onAppear \{\s*guard !AwakeningGate\.hasAwakenedThisLaunch,\s*EffectsSettings\.celebrationsOn\s*else \{ return \}\s*"
                     r"AwakeningGate\.hasAwakenedThisLaunch = true\s*"
                     r"(?:if SKKabukSecimi\.ortak\.mod == \.sk, AwakeningPenceresi\.ac\(\) \{ return \}\s*)?"   # X293: SK'de pencere yolu
                     r"show = true\s*\}", host):
        yasa["T"].append("`AwakeningHost.onAppear` açılış başına bir kez kapısıyla (`AwakeningGate` + `celebrationsOn`) `show = true` demiyor")
    if "if show { AwakeningOverlay() }" not in host:
        yasa["T"].append("`AwakeningHost` `if show { AwakeningOverlay() }` çizmiyor")
    kapi = islev(koord, "private func uyanisiKapidaBaslat()")
    if not re.search(r"guard uyanisPenceresi == nil, !AwakeningGate\.hasAwakenedThisLaunch,\s*EffectsSettings\.celebrationsOn,", kapi) \
            or "AwakeningGate.hasAwakenedThisLaunch = true" not in kapi:
        yasa["T"].append("kapı penceresi `AwakeningGate` bayrağını okuyup kaldırmıyor (tören iki kez oynar)")
    if "let dwell = 0.55 + Double(mantra.count) * step + 1.1" not in perde:
        yasa["T"].append("tören süresi `0.55 + harf × adım + 1.1` değil")
    if 'private let mantra = Array(AppLocale.t("lfa.mantra.base"))' not in perde:
        yasa["T"].append("tören metni `lfa.mantra.base` değil")
    if "Button { finish(skipped: true) } label: {" not in perde:
        yasa["T"].append("törenin atlama düğmesi yok")
    if "let litCount = yanan(ctx.date)" not in perde:
        yasa["T"].append("harfler geçen süreden (`yanan(ctx.date)`) hesaplanmıyor")

    # ── Y · yol ───────────────────────────────────────────────────────────
    if not re.search(r"case \.itemTerminal:\s*router\.navigateToTerminal\(\.item\)", yol):
        yasa["Y"].append("`SKYol.itemTerminal` `router.navigateToTerminal(.item)` yürütmüyor")
    nav = islev(router, "func navigateToTerminal(_ tab: TerminalTab)")
    if "if activePath.last != .newTerminal { activePath.append(.newTerminal) }" not in nav:
        yasa["Y"].append("SK'de `navigateToTerminal` `.newTerminal` itmiyor")

    # ── G · geçiş ─────────────────────────────────────────────────────────
    SAYAC["gecis"] = len(re.findall(
        r"UIView\.transition\(\s*with: window,\s*duration: 0\.35,\s*options: \.transitionCrossDissolve,\s*animations: \{\s*"
        r"UIView\.performWithoutAnimation \{\s*window\.rootViewController = hosting\s*\}\s*\},", smf))
    if SAYAC["gecis"] != 1:
        yasa["G"].append("kabuk kökü `UIView.transition(… .transitionCrossDissolve …)` içinde `UIView.performWithoutAnimation { … }` ile yazılmıyor")
    if smf.count("window.rootViewController = hosting") != 1:
        yasa["G"].append(f"`startMainFlow`da kök ataması {smf.count('window.rootViewController = hosting')} kez (1 olmalı)")

    kirmizi = {k: v for k, v in yasa.items() if v}
    if kirmizi:
        for k, v in kirmizi.items():
            for m in v:
                print(f"🔴 X279 {k}: {m}")
        return 1
    print(f"✅ X279 açılış alıntısı: kapıda {SAYAC['cagri']} çağrı, {SAYAC['kapi']} koşul (`hedefItemTerminal`) · "
          f"Item Terminal'de {SAYAC['host']} `AwakeningHost` · tören süresi ve metni aynen · "
          f"kök geçişi {SAYAC['gecis']} yerde yalnız cross-dissolve")
    return 0


if __name__ == "__main__":
    sys.exit(main())
