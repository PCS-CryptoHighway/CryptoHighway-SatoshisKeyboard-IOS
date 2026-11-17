"""X379 DOKTRİNLİ ZEMİN — mutasyon koşusu (2026-11-17) · tools/perf/x379_doktrin_zemin_guard.py

`FocusChamberEnvironment.swift`in GEÇİCİ kopyası bozulur; nöbet `SK_X379_KOK=<kopya>` ile koşar ve beklenen yasayla
KIRMIZI olmalı. KONTROL yeşil kalır. Depoya YAZILMAZ. Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/perf/x379_doktrin_zemin_guard.py"
FCE = "CryptoHighway/Components/LFAGame/FocusChamberEnvironment.swift"

MUTANTLAR = [
    ("M1 kök geri: nefes yine SwiftUI repeatForever", "        if nefesT0 == nil { nefesT0 = simdi }\n",
     "        if nefesT0 == nil { nefesT0 = simdi }\n        withAnimation(.easeInOut(duration: 3.4).repeatForever(autoreverses: true)) { tuvalMinY += 0 }\n", "K"),
    ("M2 animasyonsuz tüketici hep 1 (dururken de ışıma tepede)", "private var breath: CGFloat { nefesT0 == nil ? 0 : 1 }",
     "private var breath: CGFloat { 1 }", "K"),
    ("M3 kapı düşer (Hareketi Azalt / Düşük Güç'te de kurulur)", "        guard AmbientGate.legacyLoopAllowed else { return }\n        guard activeWorn",
     "        guard activeWorn", "D"),
    ("M4 süren sürücü her çağrıda yeniden başlar (faz sıçrar)", "if nefesT0 == nil { nefesT0 = simdi }", "nefesT0 = simdi", "D"),
    ("M5 şimşek her doktrinde", 'if activeWorn?.rawValue == "tempest", simsekT0 == nil { simsekT0 = simdi }',
     "if simsekT0 == nil { simsekT0 = simdi }", "D"),
    ("M6 durunca an sıfırlanmaz", "withTransaction(t) { nefesT0 = nil; simsekT0 = nil;", "withTransaction(t) { simsekT0 = nil;", "D"),
    ("M7 nefes bacağı 3.4 → 3.0 (periyot değişir)", "static let nefesSure: Double = 3.4", "static let nefesSure: Double = 3.0", "E"),
    ("M8 eğri doğrusal", "a.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)",
     "a.timingFunction = CAMediaTimingFunction(name: .linear)", "E"),
    ("M9 geri dönüş yok (testere)", "        a.autoreverses = true\n", "", "E"),
    ("M10 faz t0'dan değil (her kurulumda baştan)", "a.beginTime = katman.convertTime(t0, from: nil)", "a.beginTime = 0", "E"),
    ("M11 nefes 20 fps'e seyreltilir", "        a.isRemovedOnCompletion = false\n        return a",
     "        a.isRemovedOnCompletion = false\n        a.preferredFrameRateRange = CAFrameRateRange(minimum: 10, maximum: 20, preferred: 20)\n        return a", "E"),
    ("M12 amblem nefes genliği 0.05 → 0.04", "let nefesGenlik: CGFloat = 0.05 / 0.97", "let nefesGenlik: CGFloat = 0.04 / 0.97", "U"),
    ("M13 amblem durgun ölçeğine nefes karışır", "let olcek = (0.97 + 0.06 * intensity) / 0.97", "let olcek = (0.97 + 0.05 + 0.06 * intensity) / 0.97", "U"),
    ("M14 zerre rengi nefesle atar (eskisinde sabitti)", '''            l.add(FCENefes.animasyon("position.y",''',
     '''            l.add(FCENefes.animasyon("opacity", from: 0.6, to: 1.0, sure: FCENefes.nefesSure, t0: t0, katman: l), forKey: "x")
            l.add(FCENefes.animasyon("position.y",''', "U"),
    ("M15 zerre yükselişi normalize(24 + 26·i) → normalize(30 + 26·i)", "let yukselis = normalize(24 + 26 * intensity)",
     "let yukselis = normalize(30 + 26 * intensity)", "U"),
    ("M16 ışıma formülü kayar", "cfg.accent.opacity((0.10 + 0.22 * energy) * (0.7 + 0.3 * breath))",
     "cfg.accent.opacity((0.10 + 0.22 * energy) * (0.8 + 0.2 * breath))", "U"),
    ("M17 amblem ölçeği yine SwiftUI .scaleEffect", "                .position(x: w * 0.5, y: emblemY ?? h * 0.34)   // X60-548: hero merkezi; yoksa V24 arka duvar\n                .shadow(color: cfg.accent.opacity(0.3 * energy)",
     "                .scaleEffect(olcek)\n                .position(x: w * 0.5, y: emblemY ?? h * 0.34)   // X60-548: hero merkezi; yoksa V24 arka duvar\n                .shadow(color: cfg.accent.opacity(0.3 * energy)", "S"),
    ("M18 öne dönüşte zerre nefesi kurulmaz", "queue: .main) { [weak self] _ in self?.kur() }", "queue: .main) { _ in }", "Y"),
    ("M19 pencereye girişte amblem nefesi kurulmaz", "        if window != nil { donusuKur(from: anlikAci()) }\n        nefesiKur()\n",
     "        if window != nil { donusuKur(from: anlikAci()) }\n", "Y"),
    ("M20 zerre: eklemeden önce sökülmez (çift ekleme)", "            l.removeAnimation(forKey: FCENefes.anahtar)\n", "", "Y"),
    ("M21 zerre köprüsü enerjiyi de enterpole eder (renk geçişi değişir)",
     "    var animatableData: CGFloat {\n        get { intensity }\n        set { intensity = newValue }\n    }",
     "    var animatableData: AnimatablePair<CGFloat, CGFloat> {\n        get { AnimatablePair(intensity, 0) }\n        set { intensity = newValue.first }\n    }", "Y"),
    ("KONTROL yorum satırı", "enum FCENefes {", "// kontrol\nenum FCENefes {", None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X379_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=120)
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-x379-mut-") as d:
        kopya = Path(d)
        (kopya / FCE).parent.mkdir(parents=True)
        shutil.copy2(KOK / FCE, kopya / FCE)
        k, c = kos(kopya)
        print(f"M0 temiz kopya exit={k}  {c.splitlines()[-1][:110] if c else ''}")
        if k != 0:
            print(c)
            return 1
        p = kopya / FCE
        t = p.read_text(encoding="utf-8")
        for ad, eski, yeni, beklenen in MUTANTLAR:
            if t.count(eski) != 1:
                print(f"🔴 {ad}: çapa {t.count(eski)} kez")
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
            print(f"{'✅' if ok else '🔴'} {ad} → exit={k} {('(' + beklenen + ')') if beklenen else '(kontrol)'} {son.strip()}")
    print(f"TOPLAM {tamam}/{len(MUTANTLAR)}")
    return 0 if tamam == len(MUTANTLAR) else 1


raise SystemExit(main())
