#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — `on_plan_guard` (Blok 529, 2026-10-27)
Her mutasyon KENDİ yasasını kırmalı (KIRMIZI); "Y" işaretli olanlar yorum
mutasyonudur ve YEŞİL kalmalı (yorum kodu taklit eder, nöbet yorumu söker).
Dokunulmamış ve geri alınmış ağaç yeşil.
Koşum:  python3 tools/numbers/on_plan_mutasyon.py
Karne:  reports/on-plan/karne.txt
"""
from __future__ import annotations

import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/on_plan_guard.py"
KARNE = KOK / "reports/on-plan/karne.txt"
A = KOK / "CryptoHighway"
DUEL = A / "SK/Arena/SKArenaDuelEkrani.swift"
ARCADE = A / "SK/Ekranlar/Arcade/SKArcadeKoku.swift"
MERGE = A / "SK/MergeFall/SKMergeFallEkrani.swift"
NOTIF = A / "Components/Settings/NotificationsSettingsView.swift"
ACC = A / "View/Main/Profile/ProfileSubViews/AccountInfo.swift"
LASER = A / "SK/Lfk/SKLaserEkrani.swift"
COINS = A / "SK/Coin/SKCoinsGovdesi.swift"
KLAVYE = A / "SK/Klavye/SKKlavyeKademeGorunumu.swift"
NEFES = A / "Utils/AmbientBreath.swift"
CARAVAN = A / "View/Main/Terminal/TerminalCaravanView.swift"
SUNUM = A / "SK/Sunum/SKSunumPaneli.swift"
COIN_SERVIS = A / "SK/Coin/SKCoinServisi.swift"
STREAK = A / "SK/Ekranlar/SKStreakKoku.swift"

BECOME = "        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in\n"

# (ad, yasa, dosya, çapa, yerine, beklenen kırmızı mı)
MUTASYONLAR = [
    ("M1 · O1 — Arena düello scenePhase okur", "O1", DUEL,
     "    @State private var gorunur = false\n",
     "    @State private var gorunur = false\n    @Environment(\\.scenePhase) private var scenePhase\n", True),
    ("M2 · O1 — DEBUG günlüğü scenePhase okur", "O1", SUNUM,
     "    @Environment(\\.accessibilityReduceMotion) private var hareketAzalt\n",
     "    @Environment(\\.accessibilityReduceMotion) private var hareketAzalt\n    @Environment(\\.scenePhase) private var sahne\n", True),
    ("M3 · Y — yorumdaki scenePhase sayılmaz", "Y", DUEL,
     "    @State private var gorunur = false\n",
     "    @State private var gorunur = false\n    // eski: @Environment(\\.scenePhase) private var scenePhase\n", False),
    ("M4 · O2 — Arcade öne gelişte görünmezken de sorar", "O2", ARCADE,
     "            if gorunur { Task { await servis.yenile() } }", "            Task { await servis.yenile() }", True),
    ("M5 · O2 — MergeFall görünürlüğü düşmez", "O2", MERGE,
     "        .onDisappear { gorunur = false }\n", "", True),
    ("M6 · O2 — Bildirimler onChange(scenePhase)'e döner", "O1", NOTIF,
     BECOME + "            if gorunur {\n",
     "        .onChange(of: scenePhase) { _, newPhase in\n            if newPhase == .active {\n", True),
    ("M7 · O2 — Hesap öne gelişte tazelemez", "O2", ACC,
     "            dogrulamaDurumunuTazele()\n        }\n    }\n", "        }\n    }\n", True),
    ("M8 · O3 — Laser koşusu arka planda sürer", "O3", LASER,
     "            if gorunur { vm.kapat() }", "            _ = gorunur", True),
    ("M9 · O4 — Coins döngüsü önde mi sormaz", "O4", COINS,
     "            while !Task.isCancelled, onde {", "            while !Task.isCancelled {", True),
    ("M10 · O4 — Klavye onde hep doğar", "O4", KLAVYE,
     "    @State private var onde = UIApplication.shared.applicationState == .active\n",
     "    @State private var onde = true\n", True),
    ("M11 · O4 — AmbientBreath kapısı önü sormaz", "O4", NEFES,
     "            && onde\n", "\n", True),
    ("M12 · O4 — Caravan öne gelişte açılmaz", "O4", CARAVAN,
     "                onde = true\n", "                _ = 0\n", True),
    # Blok 529-d1 — denetim düzeltmeleri.
    ("M13 · O5 — Bildirim öne gelişte autosave'i ezer", "O5", NOTIF,
     "                    if saveDebounce == nil && kayit.kayitGovdesi(ekran: ekranHali) == nil {\n",
     "                    if true {\n", True),
    ("M14 · O5 — Bildirim yalnız debounce'a bakar", "O5", NOTIF,
     "if saveDebounce == nil && kayit.kayitGovdesi(ekran: ekranHali) == nil {",
     "if saveDebounce == nil {", True),
    ("M15 · O6 — Coins iptali OFFLINE yazar", "O6", COIN_SERVIS,
     "            if Task.isCancelled || error is CancellationError { return }\n", "", True),
    ("M16 · O6 — Coins döngüsü listeyi yeniden yüklemez", "O6", COINS,
     "                if servis.hal != .hazir {\n                    await servis.yukle()\n",
     "                if false {\n                    await servis.yukle()\n", True),
    ("M17 · O6 — Coins aralığı 10 sn'ye döner", "O6", COINS,
     "    static let aralik: Double = 30\n", "    static let aralik: Double = 10\n", True),
    ("M18 · O4 — Caravan görünürlük kapısı düşer", "O4", CARAVAN,
     "        gorunur\n            && onde\n", "        onde\n", True),
    ("M19 · O4 — Caravan Timer struct'a döner (tik ateşlemez)", "O4", CARAVAN,
     "    @State private var refreshTimer = Timer.publish", "    private let refreshTimer = Timer.publish", True),
    ("M20 · O4 — Caravan görünürlüğü hiç düşmez", "O4", CARAVAN,
     "            .onDisappear { gorunur = false }\n", "", True),
    ("M21 · O4 — AmbientBreath görünürlük kapısı düşer", "O4", NEFES,
     "            && gorunur\n", "\n", True),
    ("M22 · O7 — Streak öne gelişte izni okumaz", "O7", STREAK,
     "                    bildirimIzni = await izin.authorizationStatus\n                }\n            }\n",
     "                    _ = await izin.authorizationStatus\n                }\n            }\n", True),
]


def nobet_kos() -> int:
    return subprocess.run([sys.executable, str(NOBET)], capture_output=True).returncode


def main() -> int:
    dosyalar = sorted({m[2] for m in MUTASYONLAR})
    yedek = {p: p.read_text(encoding="utf-8") for p in dosyalar}
    satirlar: list[str] = []
    m0 = nobet_kos()
    satirlar.append(f"M0 (dokunulmamış ağaç)                          çıkış {m0}   {'✓ YESIL' if m0 == 0 else '🔴'}")
    if m0 != 0:
        satirlar.append("🔴 M0 kırmızı — sınav anlamsız, durduruldu.")
        print("\n".join(satirlar))
        return 1
    hata = 0
    try:
        for ad, yasa, yol, ara, yerine, kirmizi_beklenir in MUTASYONLAR:
            for p, metin in yedek.items():
                p.write_text(metin, encoding="utf-8")
            metin = yedek[yol]
            if metin.count(ara) != 1:
                satirlar.append(f"{ad:<50} 🔴 ÇAPA TUTMADI ({metin.count(ara)} eşleşme)")
                hata = 1
                continue
            yol.write_text(metin.replace(ara, yerine, 1), encoding="utf-8")
            kirmizi = nobet_kos() != 0
            dogru = kirmizi == kirmizi_beklenir
            hata |= 0 if dogru else 1
            bek = "KIRMIZI" if kirmizi_beklenir else "YESIL"
            ger = "KIRMIZI" if kirmizi else "YESIL"
            satirlar.append(f"{ad:<50} [{yasa}] beklenen {bek} gerçek {ger} {'✓' if dogru else '🔴'}")
    finally:
        for p, metin in yedek.items():
            p.write_text(metin, encoding="utf-8")
    geri = nobet_kos()
    satirlar.append(f"GERİ ALINDI                                     çıkış {geri}   {'✓ YESIL' if geri == 0 else '🔴 AĞAÇ KİRLİ'}")
    hata |= 0 if geri == 0 else 1
    KARNE.parent.mkdir(parents=True, exist_ok=True)
    KARNE.write_text("\n".join(satirlar) + "\n", encoding="utf-8")
    print("\n".join(satirlar))
    return hata


if __name__ == "__main__":
    raise SystemExit(main())
