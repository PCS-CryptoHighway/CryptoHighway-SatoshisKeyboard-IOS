#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — X67 `ws_tek_soket_x67_guard` tek soket / devir kurallarını gerçekten görüyor mu

Her mutant bir kuralı bozar; nöbet onunla ölmek zorundadır (çıkış 1). `CryptoHighway/` GEÇİCİ kopyada
bozulur, nöbet `SK_TRAIN_KOK=<kopya>` ile koşar. Depoya YAZILMAZ. (Bu dosya nöbet değildir.)
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/ws_tek_soket_x67_guard.py"
S = "CryptoHighway/Service/RealTime/RealTimeService.swift"
A = "CryptoHighway/ViewModel/AuthViewModel.swift"
PL = "CryptoHighway/Components/CryptoMarket/Positions/PositionsList.swift"
VM = "CryptoHighway/ViewModel/RealTimeViewModel.swift"
TAM = "CryptoHighway/NewComponents/Common/TopNavigatorBar.swift"
KOM = "CryptoHighway/NewComponents/Activity/HeaderView.swift"
SER = "CryptoHighway/SK/Kabuk/SKDevirSeridi.swift"
KAB = "CryptoHighway/SK/Kabuk/SKKabuk.swift"
UB = "CryptoHighway/SK/Kabuk/SKUstBar.swift"
TRL = "CryptoHighway/Localization/tr.lproj/Localizable.strings"

MUTANTLAR = [
    ("M1 bayrak yok", S, "    private var oturumDevredildi = false {", "    private var oturumDevredildiX = false {"),
    ("M2 sessionReplaced bayrağı kurmaz", S, "                    self.oturumDevredildi = true       // X67", "                    // X67"),
    ("M3 connectInternal kapısı yok", S, "        guard !oturumDevredildi else { return }\n", ""),
    ("M4 kapı ağ guard'ından sonra", S,
     "        guard !oturumDevredildi else { return }\n        #if DEBUG\n        // X233 — ölçüm anahtarı (`-sk_ws_kapali`): istemci soketi açılmaz, Server akışı ve REST yedeği sürer.\n        guard !SKWSKapatmaAnahtari.acik else { return }\n        #endif\n        guard NetworkMonitor.shared.isConnected else {\n            return\n        }\n",
     "        #if DEBUG\n        // X233 — ölçüm anahtarı (`-sk_ws_kapali`): istemci soketi açılmaz, Server akışı ve REST yedeği sürer.\n        guard !SKWSKapatmaAnahtari.acik else { return }\n        #endif\n        guard NetworkMonitor.shared.isConnected else {\n            return\n        }\n        guard !oturumDevredildi else { return }\n"),
    ("M5 connect her çağrıda devralır", S, "            if devral { self.oturumDevredildi = false }", "            self.oturumDevredildi = false"),
    ("M6 connect kapısı yok", S,
     "            guard !self.oturumDevredildi else {\n                #if DEBUG\n                print(\"🟡 WS connect() SKIPPED — oturum devredildi\")\n                #endif\n                return\n            }\n", ""),
    ("M7 çıkış bayrağı temizlemez", S, "            self.oturumDevredildi = false   // X67 — çıkış", "            // X67 — çıkış"),
    ("M8 elle yeniden bağlan temizlemez", S, "            self.oturumDevredildi = false   // X67 — elle", "            // X67 — elle"),
    ("M9 ağ gözcüsü bayrağı siler", S, "                    if self.wasConnectedBeforeNetworkLoss && self.task == nil {",
     "                    if self.wasConnectedBeforeNetworkLoss && self.task == nil {\n                        self.oturumDevredildi = false"),
    ("M10 hata dalında yetim soket", S, "        task?.cancel(with: .goingAway, reason: nil)   // X67 — yetim soket yok\n", ""),
    ("M11 ağsız dalda yetim soket", S, "            task?.cancel(with: .goingAway, reason: nil)\n            task = nil", "            task = nil"),
    ("M12 ikinci soket üreticisi", S, "    private func closeInternal(", "    private func ikinciSoket(_ r: URLRequest) { _ = session.webSocketTask(with: r) }\n\n    private func closeInternal("),
    ("M13 ekran devralır", PL, "RealTimeCenter.shared.connect()", "RealTimeCenter.shared.connect(devral: true)"),
    ("M14 giriş devralmaz", A, "RealTimeCenter.shared.connect(devral: true)", "RealTimeCenter.shared.connect()"),
    ("M15 merkez devral'ı iletmez", S, "{ service.connect(devral: devral) }", "{ service.connect() }"),
    ("M16 ikinci servis kurucusu", A, "                // X67 — giriş", "                let _y = RealTimeService(tokenProvider: { \"\" }); _ = _y\n                // X67 — giriş"),
    ("M17 sessionReplaced dışında da kurulur", S, "    private func onPlanaGeldi() {\n        kuyrukOnKosulu()",
     "    private func onPlanaGeldi() {\n        kuyrukOnKosulu()\n        oturumDevredildi = true"),
    # ── üç devralma yolu: şerit dokunuşu · ön plan · çıkış ──
    ("M18 ön plan devralmaz", S, "        if oturumDevredildi {\n            oturumDevredildi = false\n            isUserInitiatedClose = false\n        }\n", ""),
    ("M19 ön plan çıkışı da geri açar", S, "        if oturumDevredildi {\n            oturumDevredildi = false\n            isUserInitiatedClose = false\n        }\n",
     "        if oturumDevredildi {\n            oturumDevredildi = false\n        }\n        isUserInitiatedClose = false\n"),
    ("M20 tam bar dokunuşu devralmaz", TAM, "        if realTimeVM.oturumDevredildi && !realTimeVM.isSocketConnected {\n            RealTimeCenter.shared.connect(devral: true)\n            return\n        }\n", ""),
    ("M21 kompakt bar her dokunuşta devralır", KOM, "            if realTimeVM.oturumDevredildi && !realTimeVM.isSocketConnected {\n                RealTimeCenter.shared.connect(devral: true)\n                return\n            }\n",
     "            RealTimeCenter.shared.connect(devral: true)\n"),
    ("M22 SK şeridi devralmaz", SER, "RealTimeCenter.shared.connect(devral: true)", "RealTimeCenter.shared.connect()"),
    ("M23 SK camı şeridi çizmez", KAB, "            SKDevirSeridi()\n", ""),
    ("M24 servis devri yayınlamaz", S, "didSet { if oldValue != oturumDevredildi { devredildiPublisher.send(oturumDevredildi) } }", "didSet { }"),
    ("M25 VM devre abone değil", VM, "                self?.oturumDevredildi = devredildi\n", ""),
    ("M26 TR anahtar yok", TRL, '"nav.offline.elsewhere" = "BAŞKA CİHAZDA AÇIK — DOKUN, BURADA OYNA";\n', ""),
    ("M27 tam bar devirde «BAĞLANIYOR» der", TAM, 'Text(AppLocale.t("nav.offline.elsewhere"))', 'Text(AppLocale.t("nav.offline.reconnecting"))'),
    ("M28 kulak devri duymaz", KOM, 'realTimeVM.oturumDevredildi ? AppLocale.t("a11y.header.elsewhere") : ', ""),
    ("M29 SK özeti bayrağı taşımaz", UB, "            devredildi: realTimeVM.oturumDevredildi\n", "            devredildi: false\n"),
    ("M30 SK şeridi bağlıyken de çıkar", SER, "if depo.ozet.devredildi && !depo.ozet.bagli {", "if depo.ozet.devredildi {"),
    ("M31 SK noktası «dokun» okur", UB, 'o.devredildi ? AppLocale.t("activity.live.elsewhere")', 'o.devredildi ? AppLocale.t("a11y.header.elsewhere")'),
    ("M32 EN şerit «AÇIK»sız", "CryptoHighway/Localization/en.lproj/Localizable.strings",
     '"nav.offline.elsewhere" = "OPEN ON ANOTHER DEVICE — TAP TO PLAY HERE";', '"nav.offline.elsewhere" = "ON ANOTHER DEVICE — TAP TO PLAY HERE";'),
]


def kos(td: Path) -> int:
    env = {**os.environ, "SK_TRAIN_KOK": str(td)}
    return subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env).returncode


def main() -> int:
    kotu = 0
    with tempfile.TemporaryDirectory() as t:
        td = Path(t)
        shutil.copytree(KOK / "CryptoHighway", td / "CryptoHighway",
                        ignore=shutil.ignore_patterns("*.xcassets", "*.png", "*.jpg", "*.lottie", "*.json", "*.ttf", "*.otf"))
        r = kos(td)
        print(f"{'✅' if r == 0 else '🔴'} kontrol (bozulmamış kopya) → çıkış {r}")
        kotu += r != 0
        for ad, dosya, eski, yeni in MUTANTLAR:
            p = td / dosya
            asil = p.read_text(encoding="utf-8")
            if asil.count(eski) != 1:
                print(f"🔴 {ad}: ÇAPA {asil.count(eski)} (1 olmalı)")
                kotu += 1
                continue
            try:
                p.write_text(asil.replace(eski, yeni, 1), encoding="utf-8")
                r = kos(td)
            finally:
                p.write_text(asil, encoding="utf-8")
            print(f"{'✅' if r == 1 else '🔴'} {ad} → çıkış {r}")
            kotu += r != 1
    print(f"{'✅' if kotu == 0 else '🔴'} MUTASYON {len(MUTANTLAR) + 1 - kotu}/{len(MUTANTLAR) + 1}")
    return 1 if kotu else 0


if __name__ == "__main__":
    raise SystemExit(main())
