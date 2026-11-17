"""X361 ACTIVITY BOŞTA — mutasyon koşusu (2026-11-17) · tools/perf/x361_activity_bosta_guard.py

`CryptoHighway`nin GEÇİCİ kopyası bozulur; nöbet `SK_X361_KOK=<kopya>` ile koşar ve beklenen yasayla KIRMIZI olmalı.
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
NOBET = KOK / "tools/perf/x361_activity_bosta_guard.py"
C = "CryptoHighway/"
HERO = C + "NewComponents/Activity/CharacterHeroCard.swift"
NABIZ = C + "Utils/AmbientNabiz.swift"
ACT = C + "View/Main/Activity/ActivityView.swift"
GOREV = C + "NewComponents/Activity/QuestStripView.swift"
FCE = C + "Components/LFAGame/FocusChamberEnvironment.swift"
SIGNAL = C + "View/Main/Signal/Signal.swift"
KOC = C + "Components/Tutorial/CoachmarkEngine.swift"

HALKA = ('                    AmbientNabiz(screenKey: "activity.heroRing",\n'
         '                                 renk: isPrestige ? Color.brandGold : accent,\n'
         '                                 bicim: .cember(cizgi: 3, dip: 0.05, tepe: 0.15),\n'
         '                                 cap: normalize(120))\n'
         '                        .allowsHitTesting(false)\n')
ESKI_NEFES = ('                    AmbientBreath(screenKey: "activity.heroRing") { breath in\n'
              '                        Circle()\n'
              '                            .strokeBorder((isPrestige ? Color.brandGold : accent).opacity(0.10 + (breath - 0.5) * 0.10), lineWidth: 3)\n'
              '                            .frame(width: normalize(120), height: normalize(120))\n'
              '                            .allowsHitTesting(false)\n'
              '                    }\n')

MUTANTLAR = [
    ("M1 hero halkası yine 20 fps AmbientBreath gövdesi (kök geri)", HERO, HALKA, ESKI_NEFES, "H"),
    ("M2 dip ucu kayar (0.05 → 0.08: görünüm değişir)", HERO, "dip: 0.05, tepe: 0.15", "dip: 0.08, tepe: 0.15", "G"),
    ("M3 tepe ucu kayar (0.15 → 0.20)", HERO, "dip: 0.05, tepe: 0.15", "dip: 0.05, tepe: 0.20", "G"),
    ("M4 çizgi 3 → 2 pt", HERO, ".cember(cizgi: 3,", ".cember(cizgi: 2,", "G"),
    ("M5 dış çap normalize(117) (stroke ortalı sanılır)", HERO, "cap: normalize(120))", "cap: normalize(117))", "G"),
    ("M6 halka dokunuş alır", HERO, "                        .allowsHitTesting(false)\n", "", "H"),
    ("M7 prestij altını düşer (renk hep accent)", HERO, "renk: isPrestige ? Color.brandGold : accent,", "renk: accent,", "H"),
    ("M8 `.cember` dinlenmesi ölçekli", NABIZ, "case let .cember(_, dip, tepe): return (Float(dip + (tepe - dip) * 0.5), 1)",
     "case let .cember(_, dip, tepe): return (Float(dip + (tepe - dip) * 0.5), 1.05)", "C"),
    ("M9 `.cember` yolu ortalı (strokeBorder değil stroke)", NABIZ, "bounds.insetBy(dx: cizgi / 2, dy: cizgi / 2)", "bounds", "C"),
    ("M10 `.cember` animasyonu 1 → 0 (halka eğrisi)", NABIZ,
     "            let o = CABasicAnimation(keyPath: \"opacity\")\n            o.fromValue = dip\n            o.toValue = tepe\n            a = o\n        }",
     "            let o = CABasicAnimation(keyPath: \"opacity\")\n            o.fromValue = 1.0\n            o.toValue = 0.0\n            a = o\n        }", "C"),
    ("M11 `.cember` animasyonuna ölçek eklenir", NABIZ,
     "            o.fromValue = dip\n            o.toValue = tepe\n            a = o\n        }",
     "            o.fromValue = dip\n            o.toValue = tepe\n            let b = CABasicAnimation(keyPath: \"transform.scale\")\n            b.fromValue = 1.0\n            a = o\n        }", "C"),
    ("M12 `.cember` dolgulu boyanır", NABIZ, "case let .halka(cizgi, _), let .cember(cizgi, _, _):",
     "case let .halka(cizgi, _):", "C"),
    ("M13 Activity sayfasına 20 fps nefes eklenir (aynı tür)", ACT, "            LFASlashOverlay()\n",
     "            LFASlashOverlay()\n            AmbientBreath(screenKey: \"activity.extra\") { _ in Color.clear }\n", "A"),
    ("M14 Görev şeridi sayacı periyodik TimelineView (aynı tür)", GOREV,
     "SKSayacTakvimi(.countdown(deadline: DayClock.nextResetUTC())) { context in",
     "TimelineView(.periodic(from: .now, by: 1)) { context in", "A"),
    ("M15 Activity sayfasına animasyon takvimi (aynı tür)", ACT, "            LFASlashOverlay()\n",
     "            LFASlashOverlay()\n            TimelineView(.animation) { _ in Color.clear }\n", "A"),
    # P · güç / ayar gözlemi (denetim tur 17 madde 1)
    ("M16 güç bildirimi dinlenmez (Düşük Güç'te halka atmaya devam eder)", NABIZ,
     "                dusukGuc = ProcessInfo.processInfo.isLowPowerModeEnabled\n", "", "P"),
    ("M17 kapı gözlenen güç durumunu okumaz", NABIZ, "            && !dusukGuc\n", "", "P"),
    ("M18 kapı gözlenen ayarı okumaz", NABIZ, "            && ambientAyari\n", "", "P"),
    # A · denetim tur 17 madde 2 kaçış mutantları (E1–E4) + gömülü kapsam + istisna sayısı
    ("M19 satır kırık TimelineView (E1)", ACT, "            LFASlashOverlay()\n",
     "            LFASlashOverlay()\n            TimelineView(\n                .animation(minimumInterval: 0.05)) { _ in Color.clear }\n", "A"),
    ("M20 AnimationTimelineSchedule tipiyle (E2)", GOREV, "    var body: some View {\n",
     "    private let x = AnimationTimelineSchedule(minimumInterval: 0.05)\n    var body: some View {\n", "A"),
    ("M21 hero'da repeatForever (E3)", HERO, "    private var avatar: some View {\n",
     "    private func nabizKur() { withAnimation(.easeInOut.repeatForever()) { } }\n    private var avatar: some View {\n", "A"),
    ("M22 Timer.publish (E4)", HERO, "    private var avatar: some View {\n",
     "    private let saat = Timer.publish(every: 0.05, on: .main, in: .common)\n    private var avatar: some View {\n", "A"),
    ("M23 gömülü Signal'de 20 fps takvim", SIGNAL, "struct Signal: View {",
     "private let sx = 1\nstruct Signal: View {\n    private func t() -> some View { TimelineView(.animation) { _ in Color.clear } }", "A"),
    ("M24 dünya zemininde dördüncü repeatForever (istisna büyür)", FCE,
     "        withAnimation(.easeInOut(duration: 5.0).repeatForever(autoreverses: true)) { drift = 1 }\n",
     "        withAnimation(.easeInOut(duration: 5.0).repeatForever(autoreverses: true)) { drift = 1 }\n        withAnimation(.linear.repeatForever()) { flash = 1 }\n", "A"),
    ("M25 coachmark nabzı kalkar (istisna kapandı, liste bayat)", KOC,
     ".easeInOut(duration: 1.2).repeatForever(autoreverses: true)", ".easeInOut(duration: 1.2)", "A"),
    ("KONTROL yorum satırı", HERO, "    private var avatar: some View {", "    // kontrol\n    private var avatar: some View {", None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X361_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=300)
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-x361-mut-") as d:
        kopya = Path(d)
        for dz in ("View/Main/Activity", "NewComponents/Activity", "Utils", "View/Main/Signal", "Components",
                   "NewComponents/Common"):
            shutil.copytree(KOK / C / dz, kopya / C / dz, ignore=shutil.ignore_patterns("*.png", "*.json"))
        k, c = kos(kopya)
        print(f"M0 temiz kopya exit={k}  {c.splitlines()[-1][:110] if c else ''}")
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
    print(f"TOPLAM {tamam}/{len(MUTANTLAR)}")
    return 0 if tamam == len(MUTANTLAR) else 1


raise SystemExit(main())
