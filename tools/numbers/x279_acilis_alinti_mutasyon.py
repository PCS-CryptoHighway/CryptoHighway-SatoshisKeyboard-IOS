#!/usr/bin/env python3
"""X279 AÇILIŞ ALINTISI — mutasyon koşusu (2026-11-15) · tools/numbers/x279_acilis_alinti_guard.py

`CryptoHighway`nin GEÇİCİ kopyası bozulur; nöbet `SK_X279_KOK=<kopya>` ile koşar ve beklenen yasayla KIRMIZI olmalı.
KONTROL yeşil kalır. Depoya YAZILMAZ. Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x279_acilis_alinti_guard.py"
KOORD = "CryptoHighway/Coordinators/AppCoordinator.swift"
PERDE = "CryptoHighway/NewComponents/Pulse/LivingGlassLayer.swift"
TERMINAL = "CryptoHighway/View/Main/Terminal/NewTerminalView.swift"
YOL = "CryptoHighway/SK/Kabuk/SKYol.swift"
ROUTER = "CryptoHighway/Routing/MainFlowRouter.swift"

MUTANTLAR = [
    ("M1 tören yine her açılışta kapıda oynar", KOORD, "        if !uyanisAcik, hedefItemTerminal { uyanisiKapidaBaslat() }",
     "        if !uyanisAcik { uyanisiKapidaBaslat() }", "K"),
    ("M2 koşul tersine döner", KOORD, "        if !uyanisAcik, hedefItemTerminal { uyanisiKapidaBaslat() }",
     "        if !uyanisAcik, !hedefItemTerminal { uyanisiKapidaBaslat() }", "K"),
    ("M3 kapıda ikinci, koşulsuz çağrı doğar", KOORD, "    private func checkAndNavigate() {\n        if isVideoFinished && isDataFetchFinished {\n",
     "    private func checkAndNavigate() {\n        if isVideoFinished && isDataFetchFinished {\n            uyanisiKapidaBaslat()\n", "K"),
    ("M4 hedef istek sıfırlandıktan SONRA okunur", KOORD,
     "        let hedefItemTerminal = classicTerminalIstegi || Self.yolArgumaniItemTerminal\n        if classicTerminalIstegi {\n            classicTerminalIstegi = false\n            router.navigateToTerminal(.signal)\n        }\n",
     "        if classicTerminalIstegi {\n            classicTerminalIstegi = false\n            router.navigateToTerminal(.signal)\n        }\n        let hedefItemTerminal = classicTerminalIstegi || Self.yolArgumaniItemTerminal\n", "H"),
    ("M5 hedef her zaman doğru sayılır", KOORD, "let hedefItemTerminal = classicTerminalIstegi || Self.yolArgumaniItemTerminal",
     "let hedefItemTerminal = true", "H"),
    ("M6 kare argümanı Release'te de okunur", KOORD,
     "        #if DEBUG\n        let a = ProcessInfo.processInfo.arguments\n        if let ix = a.firstIndex(of: \"-sk_yol\"), ix + 1 < a.count {\n            return SKYol(rawValue: a[ix + 1]) == .itemTerminal\n        }\n        #endif\n        return false",
     "        let a = ProcessInfo.processInfo.arguments\n        if let ix = a.firstIndex(of: \"-sk_yol\"), ix + 1 < a.count {\n            return SKYol(rawValue: a[ix + 1]) == .itemTerminal\n        }\n        return false", "H"),
    ("M7 argüman her yolu Item Terminal sayar", KOORD, "            return SKYol(rawValue: a[ix + 1]) == .itemTerminal",
     "            return SKYol(rawValue: a[ix + 1]) != nil", "H"),
    ("M8 Item Terminal'den tören sökülür (eksiltme)", TERMINAL, "        .overlay(AwakeningHost())\n", "", "T"),
    ("M9 tören her Terminal girişinde oynar", PERDE, "            guard !AwakeningGate.hasAwakenedThisLaunch,\n                  EffectsSettings.celebrationsOn\n            else { return }\n            AwakeningGate.hasAwakenedThisLaunch = true\n            show = true",
     "            guard EffectsSettings.celebrationsOn\n            else { return }\n            AwakeningGate.hasAwakenedThisLaunch = true\n            show = true", "T"),
    ("M10 kapı penceresi bayrağı kaldırmaz (tören iki kez)", KOORD, "        AwakeningGate.hasAwakenedThisLaunch = true\n        let perde = UIWindow(windowScene: sahne)",
     "        let perde = UIWindow(windowScene: sahne)", "T"),
    ("M11 tören süresi kısalır", PERDE, "let dwell = 0.55 + Double(mantra.count) * step + 1.1", "let dwell = 0.55 + Double(mantra.count) * step", "T"),
    ("M12 atlama düğmesi kalkar", PERDE, "Button { finish(skipped: true) } label: {", "Button { } label: {", "T"),
    ("M13 çekmece satırı Item Terminal'i açmaz", YOL, "        case .itemTerminal:   router.navigateToTerminal(.item)",
     "        case .itemTerminal:   router.skPushActivity()", "Y"),
    ("M14 SK'de Item Terminal itilmez", ROUTER, "            if activePath.last != .newTerminal { activePath.append(.newTerminal) }\n            return",
     "            return", "Y"),
    ("M15 kök yine animasyon bloğunda çıplak yazılır (köşeden büyüme)", KOORD,
     "                UIView.performWithoutAnimation {\n                    window.rootViewController = hosting  // Direkt hosting controller\n                }\n",
     "                window.rootViewController = hosting  // Direkt hosting controller\n", "G"),
    ("M16 geçiş cross-dissolve olmaktan çıkar", KOORD,
     "            duration: 0.35,\n            options: .transitionCrossDissolve,\n            animations: {\n                // X279 · kök",
     "            duration: 0.35,\n            options: .transitionFlipFromLeft,\n            animations: {\n                // X279 · kök", "G"),
    ("KONTROL yorum satırı", KOORD, "    private func checkAndNavigate() {\n", "    private func checkAndNavigate() {\n        // kontrol\n", None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X279_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=600)
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-x279-mut-") as d:
        kopya = Path(d)
        shutil.copytree(KOK / "CryptoHighway", kopya / "CryptoHighway",
                        ignore=shutil.ignore_patterns("*.xcassets", "*.png", "*.json", "*.ttf", "*.otf", "*.strings", "*.mp4", "*.mp3", "*.wav"))
        k, c = kos(kopya)
        print(f"M0 temiz kopya exit={k}  {c.splitlines()[-1][:110] if c else ''}")
        if k != 0:
            print(c)
            return 1
        for ad, dosya, eski, yeni, beklenen in MUTANTLAR:
            p = kopya / dosya
            t = p.read_text(encoding="utf-8")
            if eski not in t:
                print(f"🔴 {ad}: çapa yok ({dosya})")
                continue
            p.write_text(t.replace(eski, yeni, 1), encoding="utf-8")
            k, c = kos(kopya)
            p.write_text(t, encoding="utf-8")
            son = c.splitlines()[-1][:100] if c else ""
            if beklenen is None:
                ok = k == 0
            else:
                ok = k != 0 and any(l.strip().startswith(f"🔴 X279 {beklenen}:") for l in c.splitlines())
            tamam += ok
            print(f"{'✅' if ok else '🔴'} {ad} → exit={k} {('(' + beklenen + ')') if beklenen else '(kontrol)'} {son}")
    print(f"TOPLAM {tamam}/{len(MUTANTLAR)}")
    return 0 if tamam == len(MUTANTLAR) else 1


if __name__ == "__main__":
    raise SystemExit(main())
