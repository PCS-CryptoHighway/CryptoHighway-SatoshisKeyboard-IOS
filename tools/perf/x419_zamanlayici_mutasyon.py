"""X419 ZAMANLAYICI ÖMRÜ — mutasyon koşusu (2026-11-19) · tools/perf/x419_zamanlayici_guard.py

`CryptoHighway`nin GEÇİCİ kopyası bozulur; nöbet `SK_X419_KOK=<kopya>` ile koşar ve beklenen yasayla KIRMIZI olmalı.
KONTROL'ler yeşil kalır. Depoya YAZILMAZ. Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/perf/x419_zamanlayici_guard.py"
C = "CryptoHighway/"
NAV = C + "NewComponents/Common/TopNavigatorBar.swift"
DRH = C + "Components/DailyReturn/DailyReturnSceneHost.swift"
LFA = C + "View/Main/Game/LFAPlayView.swift"
VE = C + "View/Auth/VerifyEmail.swift"
FPV = C + "View/Auth/ForgotPassword/ForgotPasswordVerify.swift"
PRB = C + "Service/Core/SKSunucuKesfiProbu.swift"
KRV = C + "View/Main/Terminal/TerminalCaravanView.swift"
AUO = C + "View/Auth/AuthOptions.swift"
PS = C + "ViewModel/MarketVM/PriceStore.swift"

TP = "Timer.publish(every: 15, on: .main, in: .common).autoconnect()"

MUTANTLAR = [
    ("M1 TopNavigatorBar bakiye tiki düz `let` (X419 kökü geri)", NAV, "@State private var refreshTimer =", "private let refreshTimer =", "Z1"),
    ("M2 TopNavigatorBar «x dk önce» tiki düz `let`", NAV, "@State private var nowTimer =", "private let nowTimer =", "Z1"),
    ("M3 DailyReturn gün devri yine `body` içi satır içi", DRH, ".onReceive(gunDevriTiki)",
     ".onReceive(Timer.publish(every: 60, on: .main, in: .common).autoconnect())", "Z1"),
    ("M4 LFA koç tiki düz `let` (W8 hoist geri)", LFA, "@State private var coachTimer =", "private let coachTimer =", "Z1"),
    ("M5 LFA APS tiki düz `let`", LFA, "@State private var apsTimer =", "private let apsTimer =", "Z1"),
    ("M6 VerifyEmail sayacı düz `let`", VE, "@State private var ticker =", "private let ticker =", "Z1"),
    ("M7 ForgotPasswordVerify sayacı düz `let` (çok satırlı)", FPV, "@State private var ticker =", "private let ticker =", "Z1"),
    ("M8 keşif probu tiki düz `let`", PRB, "@State private var saat =", "private let saat =", "Z1"),
    ("M9 Caravan emsali geri bozulur", KRV, "@State private var refreshTimer =", "private let refreshTimer =", "Z1"),
    ("M10 `@State` düşer, düz `var` kalır", NAV, "@State private var refreshTimer =", "private var refreshTimer =", "Z1"),
    ("M11 `@State` yalnız yorumda", NAV, "@State private var refreshTimer = " + TP,
     "private let refreshTimer = " + TP + " // @State", "Z1"),
    ("M12 `@State` yalnız dize içinde", NAV, "@State private var refreshTimer = " + TP,
     "private let x419d = \"@State static\"; private let refreshTimer = " + TP, "Z1"),
    ("M13 hesaplanan özellik her okumada yeni yayıncı", NAV, "    var body: some View {\n",
     "    private var t2: Publishers.Autoconnect<Timer.TimerPublisher> { " + TP + " }\n    var body: some View {\n", "Z1"),
    ("M14 örnek yöntemi yayıncı kurar", NAV, "    var body: some View {\n",
     "    private func t3() -> Publishers.Autoconnect<Timer.TimerPublisher> { " + TP + " }\n    var body: some View {\n", "Z1"),
    ("M15 kapanışla kurulan düz `let`", NAV, "    var body: some View {\n",
     "    private let t4 = { " + TP + " }()\n    var body: some View {\n", "Z1"),
    ("M16 iki satıra bölünmüş düz `let`", NAV, "    var body: some View {\n",
     "    private let t5 =\n        Timer.publish(every: 15, on: .main, in: .common)\n            .autoconnect()\n    var body: some View {\n", "Z1"),
    ("M17 `ViewModifier` gövdesinde satır içi", NAV, "struct TopNavigatorBar: View {",
     "private struct X419Mod: ViewModifier {\n    func body(content: Content) -> some View { content.onReceive(" + TP + ") { _ in } }\n}\n\nstruct TopNavigatorBar: View {", "Z1"),
    ("M18 görünüm `extension`ında satır içi", NAV, "struct TopNavigatorBar: View {",
     "extension TopNavigatorBar {\n    var x419: some View { Color.clear.onReceive(" + TP + ") { _ in } }\n}\n\nstruct TopNavigatorBar: View {", "Z1"),
    ("M19 `@State` öznitelik satırı ayrı, sonra düz `let`e döner", NAV, "@State private var refreshTimer =",
     "@State private var x419s = 0\n    private let refreshTimer =", "Z1"),
    ("M20 `.onReceive` içinde satır içi (LFA)", LFA, ".onReceive(apsTimer)",
     ".onReceive(Timer.publish(every: 0.2, on: .main, in: .common).autoconnect())", "Z1"),
    # KONTROL — yeşil kalmalı
    ("K1 `@State` ayrı satırda (öznitelik satırı)", NAV, "@State private var refreshTimer =", "@State\n    private var refreshTimer =", None),
    ("K2 `static` fabrika (AuthOptions emsali) korunur", AUO, "    private static let rotationInterval",
     "    private static let x419paylasilan = " + TP + "\n    private static let rotationInterval", None),
    ("K3 ObservableObject sınıfında düz `let` kapsam dışı", PS, "    let tazelikTiki =", "    let x419k = " + TP + "\n    let tazelikTiki =", None),
    ("K4 görünümün iç sınıfında düz `let` kapsam dışı", NAV, "    var body: some View {\n",
     "    private final class X419Kutu { let t = " + TP + " }\n    var body: some View {\n", None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X419_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=300)
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-x419-mut-") as d:
        kopya = Path(d)
        shutil.copytree(KOK / C, kopya / C, ignore=shutil.ignore_patterns("*.png", "*.jpg", "*.json", "*.mp4",
                                                                       "*.mov", "*.ttf", "*.otf", "*.xcassets"))
        k, c = kos(kopya)
        print(f"M0 temiz kopya exit={k}  {c.splitlines()[-1][:120] if c else ''}")
        if k != 0:
            print(c)
            return 1
        for ad, dosya, eski, yeni, beklenen in MUTANTLAR:
            p = kopya / dosya
            t = p.read_text(encoding="utf-8")
            if t.count(eski) != 1:
                print(f"🔴 {ad}: çapa {t.count(eski)} kez ({dosya})")
                continue
            p.write_text(t.replace(eski, yeni, 1), encoding="utf-8")
            k, c = kos(kopya)
            p.write_text(t, encoding="utf-8")
            if beklenen is None:
                ok = k == 0
                son = c.splitlines()[-1][:100] if c else ""
            else:
                isabet = [l for l in c.splitlines() if l.strip().startswith(beklenen + " ")]
                ok = k != 0 and bool(isabet)
                son = (isabet[0] if isabet else (c.splitlines()[-1] if c else ""))[:120]
            tamam += ok
            print(f"{'✅' if ok else '🔴'} {ad} → exit={k} {('(' + beklenen + ')') if beklenen else '(kontrol)'} {son}")
        # Z0 vakum: boş ağaç "temiz" demez
        bos = kopya / "bos"
        (bos / "CryptoHighway").mkdir(parents=True)
        k, c = kos(bos)
        ok = k != 0 and "Z0" in c
        tamam += ok
        print(f"{'✅' if ok else '🔴'} M21 boş ağaç (Z0 vakum) → exit={k} {c.splitlines()[-1][:100] if c else ''}")
    toplam = len(MUTANTLAR) + 1
    print(f"TOPLAM {tamam}/{toplam}")
    return 0 if tamam == toplam else 1


raise SystemExit(main())
