#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — `cizim_adi_guard`

M0 yeşil bir nöbet, HİÇBİR ŞEY ölçmüyor da olabilir. Her mutasyon KENDİ
yasasını kırmalı; kontroller yeşil kalmalı. Derlenmeyen mutasyon kanıt
değildir — burada Swift derlenmiyor, o yüzden her mutasyon GERÇEK Swift
sözdizimiyle yazılır ve nöbetin okuduğu desene birebir dokunur.

⚠ MUTASYON YORUMA YAZILMAZ. Bu oturumda bir kez oldu: sahte ihlali bir
  yorum satırına yazdım, nöbet yorumu ayıklıyordu, yeşil kaldı ve ben
  "nöbet kör" sandım. Nöbet haklıydı, SINAV yanlıştı.

Koşum:  python3 tools/numbers/cizim_adi_mutasyon.py
Karne:  reports/cizim-adi/karne.txt
"""

from __future__ import annotations

import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/cizim_adi_guard.py"
HEDEF = KOK / "CryptoHighway/NewComponents/Crypto/ProActionPanel.swift"
KARNE = KOK / "reports/cizim-adi/karne.txt"

# (ad, yasa, arama, yerine, beklenen) — beklenen: "KIRMIZI" | "YESIL"
MUTASYONLAR = [
    (
        "M1 · takma ad gradyana geri sokulur",
        "C1",
        "                        .init(color: Color.brandRed.opacity(0.26), location: 0.00),",
        "                        .init(color: mutasyonKirmizi.opacity(0.26), location: 0.00),",
        "KIRMIZI",
    ),
    (
        "M2 · takma ad `colors:` listesinin içinde",
        "C1",
        """                LinearGradient(
                    stops: [""",
        """                LinearGradient(
                    colors: [mutasyonKirmizi, Color.brandGreen],
                    startPoint: .leading, endPoint: .trailing
                )
            )
            .overlay(zoneSaclari)
    }

    private var mutasyonYedek: some View {
        RoundedRectangle(cornerRadius: 12)
            .fill(
                LinearGradient(
                    stops: [""",
        "KIRMIZI",
    ),
    (
        "KONTROL-1 · kanon adı açıkça yazılır (dürüst gradyan)",
        "C1",
        "                        .init(color: Color.brandGreen.opacity(0.26), location: 1.00),",
        "                        .init(color: Color.brandGreen.opacity(0.24), location: 1.00),",
        "YESIL",
    ),
    (
        "KONTROL-2 · takma ad bildirilir ama gradyanda KULLANILMAZ",
        "C1",
        "struct ProActionPanel: View {",
        "struct ProActionPanel: View {\n    private let mutasyonKirmizi = Color.brandRed",
        "YESIL",
    ),
]

# M1/M2 bir takma ad BİLDİRİMİ ister; yoksa nöbetin görecek bir şeyi olmaz
# ve mutasyon "yeşil kaldı" derdi — bu bir KAÇAK olurdu, kusur değil.
BILDIRIM = ("struct ProActionPanel: View {",
            "struct ProActionPanel: View {\n    private let mutasyonKirmizi = Color.brandRed")


def nobet_kos() -> int:
    return subprocess.run([sys.executable, str(NOBET)],
                          capture_output=True, text=True, cwd=str(KOK)).returncode


def main() -> int:
    orijinal = HEDEF.read_text(encoding="utf-8")
    satirlar: list[str] = []

    m0 = nobet_kos()
    satirlar.append(f"M0 (dokunulmamış ağaç)            çıkış {m0}   "
                    f"{'✓ YESIL' if m0 == 0 else '🔴 BEKLENEN YESIL DEĞİL'}")
    if m0 != 0:
        satirlar.append("🔴 M0 kırmızı — mutasyon sınavı ANLAMSIZ, durduruldu.")
        KARNE.parent.mkdir(parents=True, exist_ok=True)
        KARNE.write_text("\n".join(satirlar) + "\n", encoding="utf-8")
        print("\n".join(satirlar))
        return 1

    hata = 0
    try:
        for ad, yasa, ara, yerine, beklenen in MUTASYONLAR:
            metin = orijinal
            if beklenen == "KIRMIZI":
                assert metin.count(BILDIRIM[0]) == 1, f"{ad}: bildirim çapası"
                metin = metin.replace(*BILDIRIM, 1)
            if metin.count(ara) != 1:
                satirlar.append(f"{ad:<34} 🔴 ÇAPA TUTMADI ({metin.count(ara)} eşleşme)")
                hata = 1
                continue
            HEDEF.write_text(metin.replace(ara, yerine, 1), encoding="utf-8")
            cikis = nobet_kos()
            gercek = "KIRMIZI" if cikis else "YESIL"
            iyi = gercek == beklenen
            hata |= 0 if iyi else 1
            satirlar.append(f"{ad:<34} [{yasa}] beklenen {beklenen:<7} "
                            f"gerçek {gercek:<7} {'✓' if iyi else '🔴'}")
    finally:
        HEDEF.write_text(orijinal, encoding="utf-8")

    geri = nobet_kos()
    satirlar.append(f"GERİ ALINDI                       çıkış {geri}   "
                    f"{'✓ YESIL' if geri == 0 else '🔴 AĞAÇ KİRLİ KALDI'}")
    hata |= 0 if geri == 0 else 1

    KARNE.parent.mkdir(parents=True, exist_ok=True)
    KARNE.write_text("\n".join(satirlar) + "\n", encoding="utf-8")
    print("\n".join(satirlar))
    print(f"\nkarne → {KARNE.relative_to(KOK)}")
    return hata


# ⚠ KEŞİF DESENİNİ TAŞIMAZ. `tools/nobetler.sh` nöbetleri MEKANİK olarak
#    tanır; bu betik kaynağı YAZIP geri koyduğu için suite paralel girerse
#    öteki nöbetlerin okuduğu ağacı oyar (ölçülmüş: TestFlight 347 kapısı).
#    Bu yüzden kuyruk bilerek iki parça.
_kod = main()
sys.exit(_kod)
