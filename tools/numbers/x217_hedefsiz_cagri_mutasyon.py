#!/usr/bin/env python3
"""X217 HEDEFSİZ POZİSYON ÇAĞRISI — mutasyon koşusu (2026-11-13) · tools/numbers/x217_hedefsiz_cagri_guard.py

`CryptoHighway`nin GEÇİCİ kopyasındaki Swift dosyaları bozulur; nöbet `SK_X217_KOK=<kopya>` ile koşar ve
beklenen yasayla KIRMIZI (V1 için ÖLÇÜLEMEDİ) olmalı. KONTROL'ler yeşil kalır. Depoya YAZILMAZ.
Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x217_hedefsiz_cagri_guard.py"
POZ = "CryptoHighway/ViewModel/PositionsViewModel.swift"
MAR = "CryptoHighway/View/Main/Market/Market.swift"
ACT = "CryptoHighway/View/Main/Activity/ActivityView.swift"
TER = "CryptoHighway/View/Main/Terminal/CryptoView.swift"

HASAT = "                    userVM.getUserWallet(forceRefresh: true)\n                }\n            }\n"
NAV = "    @EnvironmentObject var router: MainFlowRouter\n    // W8 (F4.2/6)"
TER_OPEN = '        positionsVM.refreshPositions(\n            targetStatus: "OPEN",\n            mode: "MARKET",\n            forceRefresh: isForced\n        )\n'

MUTANTLAR = [
    ("M1 hasat sonrası hedefsiz çağrı geri gelir (tek satır)", MAR, HASAT,
     "                    positionsVM.refreshPositions(forceRefresh: true)\n" + HASAT, "H1"),
    ("M2 Activity'de hedefsiz `.task` geri gelir", ACT, NAV,
     "    @EnvironmentObject var router: MainFlowRouter\n    @EnvironmentObject var positionsVM: PositionsViewModel\n"
     "    func x217() { positionsVM.refreshPositions(forceRefresh: true) }\n    // W8 (F4.2/6)", "H1"),
    ("M3 çok satırlı çağrı hedefini kaybeder", TER, TER_OPEN,
     '        positionsVM.refreshPositions(\n            mode: "MARKET",\n            forceRefresh: isForced\n        )\n', "H1"),
    ("M4 hedefsiz loadMorePositions", TER, TER_OPEN, TER_OPEN + "        positionsVM.loadMorePositions(mode: \"MARKET\")\n", "H1"),
    ("M5 argümansız refreshPositions()", MAR, HASAT, "                    positionsVM.refreshPositions()\n" + HASAT, "H1"),
    ("M6 hasat başarıda yayın yapmaz", POZ,
     "                case .finished:\n                    NotificationCenter.default.post(name: .gameActionPerformed, object: nil)\n",
     "                case .finished:\n", "H2"),
    ("M7 dinleyici CLOSED'ı yenilemez", POZ,
     '                self?.refreshPositions(targetStatus: "CLOSED", mode: "MARKET", forceRefresh: true)\n            }\n            .store(in: &cancellables)\n    }\n\n    // MARK: - Client-Side',
     '            }\n            .store(in: &cancellables)\n    }\n\n    // MARK: - Client-Side', "H2"),
    ("M8 dinleyici önbelleği boşaltmaz", POZ,
     "                self?.repository.invalidateAll()\n                self?.refreshPositions(targetStatus: \"OPEN\", mode: \"MARKET\"",
     "                self?.refreshPositions(targetStatus: \"OPEN\", mode: \"MARKET\"", "H2"),
    ("M9 dinleyici OPEN'ı zorlamaz", POZ,
     'self?.refreshPositions(targetStatus: "OPEN", mode: "MARKET", forceRefresh: true)',
     'self?.refreshPositions(targetStatus: "OPEN", mode: "MARKET", forceRefresh: false)', "H2"),
    ("M10 kökün guard'ı değişir (kural yeniden düşünülmeli)", POZ,
     "        onSuccess: (() -> Void)? = nil\n    ) {\n        guard let status = targetStatus else { return }\n\n        // Re-entrancy",
     "        onSuccess: (() -> Void)? = nil\n    ) {\n        let status = targetStatus ?? \"OPEN\"\n\n        // Re-entrancy", "V1"),
    ("M11 kaynak yok (kök boş)", None, None, None, "V1"),
]

KONTROLLER = [
    ("K1 yorumdaki hedefsiz çağrı sayılmaz", MAR, HASAT,
     "                    // positionsVM.refreshPositions(forceRefresh: true)\n" + HASAT),
    ("K2 dizedeki hedefsiz çağrı sayılmaz", MAR, HASAT,
     '                    _ = "refreshPositions(forceRefresh: true)"\n' + HASAT),
    ("K3 hedef değişkenle, ayrı satırda", MAR, HASAT,
     '                    let st = "OPEN"\n                    positionsVM.refreshPositions(\n                        targetStatus: st,\n'
     '                        forceRefresh: true\n                    )\n' + HASAT),
]


def kos(kok: Path) -> int:
    env = dict(os.environ, SK_X217_KOK=str(kok))
    return subprocess.run([sys.executable, str(NOBET)], env=env, capture_output=True, text=True).returncode


def kopya(hedef: Path) -> None:
    for p in (KOK / "CryptoHighway").rglob("*.swift"):
        q = hedef / p.relative_to(KOK)
        q.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(p, q)


def bozul(kok: Path, dosya: str, eski: str, yeni: str) -> bool:
    p = kok / dosya
    s = p.read_text(encoding="utf-8")
    if s.count(eski) != 1:
        return False
    p.write_text(s.replace(eski, yeni), encoding="utf-8")
    return True


def main() -> int:
    ok = 0
    toplam = len(MUTANTLAR) + len(KONTROLLER) + 1
    with tempfile.TemporaryDirectory(prefix="x217-mut-") as t:
        temiz = Path(t) / "temiz"
        kopya(temiz)
        rc = kos(temiz)
        print(f"  {'✓' if rc == 0 else '✕'} K0 temiz kopya yeşil (rc={rc})")
        ok += rc == 0
        for ad, dosya, eski, yeni, beklenen in MUTANTLAR:
            d = Path(t) / ad.split()[0]
            if dosya is None:
                d.mkdir()
            else:
                shutil.copytree(temiz, d)
                if not bozul(d, dosya, eski, yeni):
                    print(f"  ✕ {ad}: çapa bulunamadı (mutasyon uygulanamadı)")
                    continue
            rc = kos(d)
            istenen = 2 if beklenen == "V1" else 1
            tuttu = rc == istenen
            print(f"  {'✓' if tuttu else '✕'} {ad} → {beklenen} (rc={rc}, beklenen {istenen})")
            ok += tuttu
        for ad, dosya, eski, yeni in KONTROLLER:
            d = Path(t) / ad.split()[0]
            shutil.copytree(temiz, d)
            if not bozul(d, dosya, eski, yeni):
                print(f"  ✕ {ad}: çapa bulunamadı")
                continue
            rc = kos(d)
            print(f"  {'✓' if rc == 0 else '✕'} {ad} yeşil kalır (rc={rc})")
            ok += rc == 0
    print(f"{'✅' if ok == toplam else '🔴'} x217_hedefsiz_cagri mutasyon {ok}/{toplam}")
    return 0 if ok == toplam else 1


raise SystemExit(main())
