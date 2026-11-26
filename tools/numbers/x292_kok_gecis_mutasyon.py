#!/usr/bin/env python3
"""X292 KÖK GEÇİŞİ — mutasyon koşusu (2026-11-15) · tools/numbers/x292_kok_gecis_guard.py

`CryptoHighway`nin GEÇİCİ kopyası bozulur; nöbet `SK_X292_KOK=<kopya>` ile koşar ve beklenen yasayla KIRMIZI olmalı.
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
NOBET = KOK / "tools/numbers/x292_kok_gecis_guard.py"
KOORD = "CryptoHighway/Coordinators/AppCoordinator.swift"
SAHNE = "CryptoHighway/SceneDelegate.swift"


MUTANTLAR = [
    ('M1 zorla güncelleme kökü yine çıplak (köşeden büyür)', KOORD, '                // X292 · aynı onarım (X279-b): kök animasyon bağlamının DIŞINDA yazılır — yalnız cross-dissolve, köşeden büyüme yok.\n                UIView.performWithoutAnimation {\n                    window.rootViewController = hosting\n                }\n            },\n            completion: nil\n        )\n    }\n\n    private func observePhaseAndRoute() {',
     '                // X292 · aynı onarım (X279-b): kök animasyon bağlamının DIŞINDA yazılır — yalnız cross-dissolve, köşeden büyüme yok.\n                window.rootViewController = hosting\n            },\n            completion: nil\n        )\n    }\n\n    private func observePhaseAndRoute() {', 'G1'),
    ('M2 çevrimdışı perde kökü yine çıplak', KOORD, '                // X292 · aynı onarım (X279-b): kök animasyon bağlamının DIŞINDA yazılır — yalnız cross-dissolve, köşeden büyüme yok.\n                UIView.performWithoutAnimation {\n                    window.rootViewController = hosting\n                }\n            },\n            completion: nil\n        )\n    }\n    \n    private func restorePreviousView() {',
     '                // X292 · aynı onarım (X279-b): kök animasyon bağlamının DIŞINDA yazılır — yalnız cross-dissolve, köşeden büyüme yok.\n                window.rootViewController = hosting\n            },\n            completion: nil\n        )\n    }\n    \n    private func restorePreviousView() {', 'G1'),
    ('M3 geri yükleme kökü yine çıplak', KOORD, '                // X292 · aynı onarım (X279-b): kök animasyon bağlamının DIŞINDA yazılır — yalnız cross-dissolve, köşeden büyüme yok.\n                UIView.performWithoutAnimation {\n                    window.rootViewController = savedVC\n                }\n',
     '                // X292 · aynı onarım (X279-b): kök animasyon bağlamının DIŞINDA yazılır — yalnız cross-dissolve, köşeden büyüme yok.\n                window.rootViewController = savedVC\n', 'G1'),
    ('M4 giriş akışı kökü yine çıplak', KOORD, '                // X292 · aynı onarım (X279-b): kök animasyon bağlamının DIŞINDA yazılır — yalnız cross-dissolve, köşeden büyüme yok.\n                UIView.performWithoutAnimation {\n                    window.rootViewController = hosting\n                }\n            },\n            completion: nil\n        )\n    }\n\n    private func startMainFlow() {',
     '                // X292 · aynı onarım (X279-b): kök animasyon bağlamının DIŞINDA yazılır — yalnız cross-dissolve, köşeden büyüme yok.\n                window.rootViewController = hosting\n            },\n            completion: nil\n        )\n    }\n\n    private func startMainFlow() {', 'G1'),
    ('M5 ana akış kökü yine çıplak (X279-b geri alınır)', KOORD, '                UIView.performWithoutAnimation {\n                    window.rootViewController = hosting  // Direkt hosting controller\n                }\n',
     '                window.rootViewController = hosting  // Direkt hosting controller\n', 'G1'),
    ('M6 geri yükleme geçişi flip olur', KOORD, '        isShowingNoInternet = false\n        // #461: perde kalktı — yoklama döngüsü biter (ağa artık sorulmaz).\n        cevrimdisiYoklama.durdur()\n\n        UIView.transition(\n            with: window,\n            duration: 0.35,\n            options: .transitionCrossDissolve,',
     '        isShowingNoInternet = false\n        // #461: perde kalktı — yoklama döngüsü biter (ağa artık sorulmaz).\n        cevrimdisiYoklama.durdur()\n\n        UIView.transition(\n            with: window,\n            duration: 0.35,\n            options: .transitionFlipFromLeft,', 'G2'),
    ('M7 zorla güncelleme geçişi kısalır', KOORD, '        UIView.transition(\n            with: window,\n            duration: 0.35,\n            options: .transitionCrossDissolve,\n            animations: {\n                // X292 · aynı onarım (X279-b): kök animasyon bağlamının DIŞINDA yazılır — yalnız cross-dissolve, köşeden büyüme yok.\n                UIView.performWithoutAnimation {\n                    window.rootViewController = hosting\n                }\n            },\n            completion: nil\n        )\n    }\n\n    private func observePhaseAndRoute() {',
     '        UIView.transition(\n            with: window,\n            duration: 0.1,\n            options: .transitionCrossDissolve,\n            animations: {\n                // X292 · aynı onarım (X279-b): kök animasyon bağlamının DIŞINDA yazılır — yalnız cross-dissolve, köşeden büyüme yok.\n                UIView.performWithoutAnimation {\n                    window.rootViewController = hosting\n                }\n            },\n            completion: nil\n        )\n    }\n\n    private func observePhaseAndRoute() {', 'G2'),
    ('M8 yeni dosyada yeni çıplak kök geçişi doğar', SAHNE, '            UIView.transition(\n                with: window,\n                duration: 0.3,\n                options: .transitionCrossDissolve,\n                animations: nil,',
     '            UIView.transition(\n                with: window,\n                duration: 0.3,\n                options: .transitionCrossDissolve,\n                animations: { window.rootViewController = window.rootViewController },', 'G1'),
    ('M9 sarmalayıcı adı bozulur (sarılmamış sayılmalı)', KOORD, '                // X292 · aynı onarım (X279-b): kök animasyon bağlamının DIŞINDA yazılır — yalnız cross-dissolve, köşeden büyüme yok.\n                UIView.performWithoutAnimation {\n                    window.rootViewController = savedVC\n                }\n',
     '                // X292 · aynı onarım (X279-b): kök animasyon bağlamının DIŞINDA yazılır — yalnız cross-dissolve, köşeden büyüme yok.\n                UIView.performWithAnimation {\n                    window.rootViewController = savedVC\n                }\n', 'G1'),
    ('KONTROL yorum satırı', KOORD, '    private func checkAndNavigate() {\n',
     '    private func checkAndNavigate() {\n        // kontrol\n', None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X292_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=600)
    return p.returncode, (p.stdout + p.stderr).strip()


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-x292-mut-") as d:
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
                ok = k != 0 and any(l.strip().startswith(f"🔴 X292 {beklenen}:") for l in c.splitlines())
            tamam += ok
            print(f"{'✅' if ok else '🔴'} {ad} → exit={k} {('(' + beklenen + ')') if beklenen else '(kontrol)'} {son}")
    print(f"TOPLAM {tamam}/{len(MUTANTLAR)}")
    return 0 if tamam == len(MUTANTLAR) else 1


if __name__ == "__main__":
    raise SystemExit(main())
