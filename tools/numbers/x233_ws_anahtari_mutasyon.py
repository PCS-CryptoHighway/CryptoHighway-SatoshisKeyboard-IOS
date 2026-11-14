#!/usr/bin/env python3
"""X233 İSTEMCİ WS KAPATMA ANAHTARI — mutasyon koşusu (2026-11-14) · tools/numbers/x233_ws_anahtari_guard.py

`CryptoHighway` Swift dosyalarının ve paylaşılan şemanın GEÇİCİ kopyası bozulur; nöbet `SK_X233_KOK=<kopya>` ile
koşar ve beklenen yasayla KIRMIZI (V1 için ÖLÇÜLEMEDİ) olmalı. KONTROL'ler yeşil kalır. Depoya YAZILMAZ. Bu dosya
nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x233_ws_anahtari_guard.py"
ANA = "CryptoHighway/Service/RealTime/SKWSKapatmaAnahtari.swift"
SRV = "CryptoHighway/Service/RealTime/RealTimeService.swift"
SEMA = "CryptoHighway.xcodeproj/xcshareddata/xcschemes/CryptoHighway.xcscheme"
KAPI = ("        #if DEBUG\n        // X233 — ölçüm anahtarı (`-sk_ws_kapali`): istemci soketi açılmaz, Server akışı ve REST yedeği sürer.\n"
        "        guard !SKWSKapatmaAnahtari.acik else { return }\n        #endif\n")
KAPI_CIPLAK = "        guard !SKWSKapatmaAnahtari.acik else { return }\n"

MUTANTLAR = [
    # A1 · dosya DEBUG
    ("M1 dosyanın #if DEBUG'u kalkar", ANA, "#if DEBUG\nimport Foundation\n", "import Foundation\n", "A1"),
    ("M2 #endif enum'dan önce kapanır (enum Release'te)", ANA, "#if DEBUG\nimport Foundation\n",
     "#if DEBUG\nimport Foundation\n#endif\n", "A1"),
    # A2 · her geçiş DEBUG
    ("M3 kapı #if DEBUG dışına çıkar", SRV, KAPI, KAPI_CIPLAK, "A2"),
    ("M4 kapı #if !DEBUG içinde", SRV, KAPI, KAPI.replace("#if DEBUG", "#if !DEBUG"), "A2"),
    ("M5 kapı #else dalında", SRV, KAPI, KAPI.replace("        guard !SKWS", "        #else\n        guard !SKWS"), "A2"),
    ("M6 başka dosyada DEBUG'suz okuma", "CryptoHighway/ViewModel/MarketVM/PriceStore.swift", "import Foundation\n",
     "import Foundation\nlet x233Sizinti = ProcessInfo.processInfo.arguments.contains(\"-sk_ws_kapali\")\n", "A2"),
    # A3 · kapı yeri
    ("M7 kapı yok", SRV, KAPI, "", "A3"),
    ("M8 kapı soket görevinden sonra", SRV, KAPI, "", "A3+"),
    ("M9 kapı CONNECTING yayınından sonra", SRV, KAPI, "", "A3c"),
    ("M10 kapı dönmeden geçer", SRV, "guard !SKWSKapatmaAnahtari.acik else { return }",
     "if SKWSKapatmaAnahtari.acik { print(\"x\") }", "A3"),
    # A4 · kalıcı değil
    ("M11 anahtar UserDefaults'tan", ANA, "    static var acik: Bool { ProcessInfo.processInfo.arguments.contains(\"-sk_ws_kapali\") }\n",
     "    static var acik: Bool { UserDefaults.standard.bool(forKey: \"-sk_ws_kapali\") }\n", "A4"),
    ("M12 anahtar ortam değişkeninden de", ANA, "    static var acik: Bool { ProcessInfo.processInfo.arguments.contains(\"-sk_ws_kapali\") }\n",
     "    static var acik: Bool { ProcessInfo.processInfo.arguments.contains(\"-sk_ws_kapali\") || ProcessInfo.processInfo.environment[\"-sk_ws_kapali\"] != nil }\n", "A4"),
    ("M13 şema argümanı açık", SEMA, "      </BuildableProductRunnable>\n   </LaunchAction>",
     "      </BuildableProductRunnable>\n      <CommandLineArguments>\n         <CommandLineArgument\n            argument = \"-sk_ws_kapali\"\n            isEnabled = \"YES\">\n         </CommandLineArgument>\n      </CommandLineArguments>\n   </LaunchAction>", "A4"),
    # V1
    ("M14 anahtar dosyası yok", ANA, None, None, "V1"),
    ("M15 connectInternal yok", SRV, "    private func connectInternal() {", "    private func baglanIc() {", "V1"),
]

KONTROLLER = [
    ("K1 yorumda DEBUG'suz anahtar", SRV, KAPI, KAPI + "        // eski: guard !SKWSKapatmaAnahtari.acik else { return }\n"),
    ("K2 şemada kapalı argüman", SEMA, "      </BuildableProductRunnable>\n   </LaunchAction>",
     "      </BuildableProductRunnable>\n      <CommandLineArguments>\n         <CommandLineArgument\n            argument = \"-sk_ws_kapali\"\n            isEnabled = \"NO\">\n         </CommandLineArgument>\n      </CommandLineArguments>\n   </LaunchAction>"),
]


def kos(kok: Path) -> int:
    env = dict(os.environ, SK_X233_KOK=str(kok))
    return subprocess.run([sys.executable, str(NOBET)], env=env, capture_output=True, text=True, timeout=300).returncode


def kopya(hedef: Path) -> None:
    for p in (KOK / "CryptoHighway").rglob("*.swift"):
        q = hedef / p.relative_to(KOK)
        q.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(p, q)
    s = KOK / SEMA
    (hedef / SEMA).parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(s, hedef / SEMA)


def bozul(kok: Path, dosya: str, eski, yeni, beklenen: str) -> bool:
    p = kok / dosya
    if eski is None:
        p.unlink()
        return True
    s = p.read_text(encoding="utf-8")
    if s.count(eski) != 1:
        return False
    s = s.replace(eski, yeni)
    if beklenen in ("A3+", "A3c"):
        # kapıyı (DEBUG blokuyla) soket görevinin / CONNECTING yayınının ARDINA taşı
        hedef = "                    self.task = t\n" if beklenen == "A3+" else "        statePublisher.send(.connecting)\n"
        if s.count(hedef) != 1:
            return False
        s = s.replace(hedef, hedef + KAPI)
    p.write_text(s, encoding="utf-8")
    return True


def main() -> int:
    ok, toplam = 0, len(MUTANTLAR) + len(KONTROLLER) + 1
    with tempfile.TemporaryDirectory(prefix="x233-mut-") as t:
        temiz = Path(t) / "temiz"
        kopya(temiz)
        rc = kos(temiz)
        print(f"  {'✓' if rc == 0 else '✕'} K0 temiz kopya yeşil (rc={rc})", flush=True)
        ok += rc == 0
        for ad, dosya, eski, yeni, beklenen in MUTANTLAR:
            d = Path(t) / ad.split()[0]
            shutil.copytree(temiz, d)
            if not bozul(d, dosya, eski, yeni, beklenen):
                print(f"  ✕ {ad}: çapa bulunamadı", flush=True)
                continue
            rc = kos(d)
            istenen = 2 if beklenen == "V1" else 1
            print(f"  {'✓' if rc == istenen else '✕'} {ad} → {beklenen} (rc={rc}, beklenen {istenen})", flush=True)
            ok += rc == istenen
            shutil.rmtree(d, ignore_errors=True)
        for ad, dosya, eski, yeni in KONTROLLER:
            d = Path(t) / ad.split()[0]
            shutil.copytree(temiz, d)
            if not bozul(d, dosya, eski, yeni, "K"):
                print(f"  ✕ {ad}: çapa bulunamadı", flush=True)
                continue
            rc = kos(d)
            print(f"  {'✓' if rc == 0 else '✕'} {ad} yeşil kalır (rc={rc})", flush=True)
            ok += rc == 0
            shutil.rmtree(d, ignore_errors=True)
    print(f"X233 mutasyon: {ok}/{toplam}")
    return 0 if ok == toplam else 1


if __name__ == "__main__":
    raise SystemExit(main())
