#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — `surekli_kare_guard`

Her mutasyon KENDİ yasasını kırmalı; kontroller yeşil kalmalı.
⚠ Mutasyon YORUMA yazılmaz — nöbet yorumu ayıklar, yeşil kalır ve sınav
  "nöbet kör" der. Nöbet haklı, SINAV yanlış olur.

Koşum:  python3 tools/numbers/surekli_kare_mutasyon.py
Karne:  reports/surekli-kare/karne.txt
"""

from __future__ import annotations

import subprocess
import sys
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/surekli_kare_guard.py"
KARNE = KOK / "reports/surekli-kare/karne.txt"

TAVANLI = KOK / "CryptoHighway/View/Main/Pro/MatrixRainView.swift"
DONGU = KOK / "CryptoHighway/Extensions&Enums/View+Shimmer.swift"

MUTASYONLAR = [
    (
        "M1 · S1 — tavan sökülür, çıplak `.animation` kalır",
        "S1", TAVANLI,
        "TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in",
        "TimelineView(.animation) { timeline in",
        "KIRMIZI",
    ),
    (
        "M2 · S1 — tavan yerine anlamsız bir argüman konur",
        "S1", TAVANLI,
        "TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in",
        "TimelineView(.animation()) { timeline in",
        "KIRMIZI",
    ),
    (
        # 🔴 ÇAPA ÖLÇÜLDÜ, UYDURULMADI: ilk yazımda `autoreverses: false`
        #    yazmıştım ve 0 eşleşme döndü — dosyada duran metin
        #    `autoreverses: bounce`. Uydurma çapa, sınavı sessizce atlatır.
        "M3 · S2 — döngü DURUYOR ama kapı sökülmemiş (kontrol)",
        "—", DONGU,
        ".repeatForever(autoreverses: bounce)",
        ".repeatForever(autoreverses: !bounce)",
        "YESIL",
    ),
    (
        "KONTROL-1 · `.countdown` bu yasanın konusu değil",
        "—", TAVANLI,
        "TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in",
        "SKSayacTakvimi(.countdown(secondsLeft: 3)) { timeline in",
        "YESIL",
    ),
    (
        "KONTROL-2 · tavan DEĞERİ değişir, kapı yine var",
        "—", TAVANLI,
        "TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in",
        "TimelineView(.animation(minimumInterval: 1.0 / 24.0)) { timeline in",
        "YESIL",
    ),
]


def nobet_kos() -> int:
    return subprocess.run([sys.executable, str(NOBET)],
                          capture_output=True, text=True, cwd=str(KOK)).returncode


def kapi_sok(metin: str) -> str:
    """S2 için GERÇEK sökme: dosyadaki her yaşam döngüsü kapısını adlandır."""
    # 🔴 İLK YAZIM HİÇBİR ŞEY YAPMIYORDU: `k.replace(".","_")…` yalnız
    #    nokta/parantez/iki nokta İÇEREN kelimeleri bozuyordu; `onDisappear`,
    #    `isActive`, `scenePhase`, `AnyCancellable` hiçbirini taşımıyor → aynen
    #    geri dönüyorlardı. Mutasyon NO-OP'tu ve "nöbet kör" sandım.
    #    NÖBET HAKLIYDI, SINAV YANLIŞTI ([[feedback_mutasyon_yesil_kalirsa]]).
    #    Artık her anahtar, şeklinden bağımsız olarak BOZULUR.
    for k in ("onDisappear", ".task {", ".task(", "cancel()", "AnyCancellable",
              "paused:", "isActive", "scenePhase"):
        # Önek YETMEZ (`zZonDisappear` hâlâ `onDisappear` içerir);
        # anahtarın İÇİ kırılır.
        metin = metin.replace(k, k[:2] + "zZ" + k[2:])
    return metin


def main() -> int:
    yedek = {p: p.read_text(encoding="utf-8") for p in (TAVANLI, DONGU)}
    satirlar: list[str] = []

    m0 = nobet_kos()
    satirlar.append(f"M0 (dokunulmamış ağaç)                       çıkış {m0}   "
                    f"{'✓ YESIL' if m0 == 0 else '🔴 BEKLENEN YESIL DEĞİL'}")
    if m0 != 0:
        satirlar.append("🔴 M0 kırmızı — mutasyon sınavı ANLAMSIZ, durduruldu.")
        KARNE.parent.mkdir(parents=True, exist_ok=True)
        KARNE.write_text("\n".join(satirlar) + "\n", encoding="utf-8")
        print("\n".join(satirlar))
        return 1

    hata = 0
    try:
        for ad, yasa, yol, ara, yerine, beklenen in MUTASYONLAR:
            for p, metin in yedek.items():
                p.write_text(metin, encoding="utf-8")
            metin = yedek[yol]
            if metin.count(ara) != 1:
                satirlar.append(f"{ad:<46} 🔴 ÇAPA TUTMADI ({metin.count(ara)} eşleşme)")
                hata = 1
                continue
            yol.write_text(metin.replace(ara, yerine, 1), encoding="utf-8")
            gercek = "KIRMIZI" if nobet_kos() else "YESIL"
            iyi = gercek == beklenen
            hata |= 0 if iyi else 1
            satirlar.append(f"{ad:<46} [{yasa}] beklenen {beklenen:<7} "
                            f"gerçek {gercek:<7} {'✓' if iyi else '🔴'}")

        # M4 — S2'nin GERÇEK sınavı: kapıları dosyadan sil
        for p, metin in yedek.items():
            p.write_text(metin, encoding="utf-8")
        DONGU.write_text(kapi_sok(yedek[DONGU]), encoding="utf-8")
        gercek = "KIRMIZI" if nobet_kos() else "YESIL"
        iyi = gercek == "KIRMIZI"
        hata |= 0 if iyi else 1
        satirlar.append(f"{'M4 · S2 — kapılar GERÇEKTEN sökülür':<46} "
                        f"[S2] beklenen KIRMIZI gerçek {gercek:<7} {'✓' if iyi else '🔴'}")
    finally:
        for p, metin in yedek.items():
            p.write_text(metin, encoding="utf-8")

    geri = nobet_kos()
    satirlar.append(f"GERİ ALINDI                                  çıkış {geri}   "
                    f"{'✓ YESIL' if geri == 0 else '🔴 AĞAÇ KİRLİ KALDI'}")
    hata |= 0 if geri == 0 else 1

    KARNE.parent.mkdir(parents=True, exist_ok=True)
    KARNE.write_text("\n".join(satirlar) + "\n", encoding="utf-8")
    print("\n".join(satirlar))
    print(f"\nkarne → {KARNE.relative_to(KOK)}")
    return hata


# ⚠ KEŞİF DESENİNİ TAŞIMAZ — kaynağı yazıp geri koyar; suite'e nöbet diye
#    girerse öteki nöbetlerin okuduğu ağacı oyar. Kuyruk bilerek iki parça.
_kod = main()
sys.exit(_kod)
