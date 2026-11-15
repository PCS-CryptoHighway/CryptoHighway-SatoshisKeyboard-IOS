#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""MUTASYON SINAVI — `sk_tf2015_serit_kart_guard` (TF 2015 T4–T6). Kaynak ağacın GEÇİCİ kopyası bozulur, nöbet
`SK_TRAIN_KOK=<kopya>` ile koşar; depoya yazılmaz. (Nöbet değildir: kuyruğu `raise SystemExit`.)"""
from __future__ import annotations

import os
import subprocess
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from sk_train_mutasyon import kopya  # noqa: E402

NOBET = Path(__file__).with_name("sk_tf2015_serit_kart_guard.py")
T = "CryptoHighway/SK/Train/"
SER, OYN, GRF, KART, KOK_ = T + "SKTurDurumu.swift", T + "SKDersOynatici.swift", T + "SKTrainGrafigi.swift", T + "SKDersKarti.swift", T + "SKTrainKoku.swift"

MUTANTLAR = [
    ("A1 şerit yine turun aralığı (P02 1M)", SER, "aralik: grafikAraligi ?? tur.aralik,", "aralik: tur.aralik,"),
    ("A2 eski yalnız-P04 dalı", SER, "aralik: grafikAraligi ?? tur.aralik,",
     "aralik: kalip == .bolge ? (grafikAraligi ?? tur.aralik) : tur.aralik,"),
    ("A3 oynatıcı yalnız IV geçirir", OYN, "grafikAraligi: SKTrainGrafikSunum.seritAraligi(ders.kart.kalip, ders.sabitler),",
     "grafikAraligi: SKTrainGrafikSunum.aralik(ders.sabitler),"),
    ("A4 sinyal-seferi IV grubundan düşer", GRF, "case .tpSlTur, .sinyalSeferi, .cagri, .bolge:",
     "case .tpSlTur, .cagri, .bolge:"),
    ("A6 rejim segmenti sabite zorlanır", GRF, "        case .rejim, .zamanaYayma, .likidite, .ikili, .bilinmeyen:",
     "        case .rejim:\n            return aralik(sabitler)\n        case .zamanaYayma, .likidite, .ikili, .bilinmeyen:"),
    ("A5 tasfiye MUM_ARALIK (1m)", GRF, 'sabitler["ATR_ARALIK"]', 'sabitler["MUM_ARALIK"]'),
    ("S1 sayaç yine 0", SER, 'n = s == 0 ? "—" : "\\(s)"', 'n = "\\(s)"'),
    ("K1 kart tuşu yine START", KART, "SKAksiyonTusu(etiket: kart.oyuncuDurumu.girisTusu, bicim: .birincil, basildi: ac)",
     'SKAksiyonTusu(etiket: AppLocale.t("sk.train.eylem.basla", value: "START"), bicim: .birincil, basildi: ac)'),
    ("K2 devam tuşu START", KART, 'case .devam: return AppLocale.t("daily.return.cta.continue", value: "CONTINUE")',
     'case .devam: return AppLocale.t("sk.train.eylem.basla", value: "START")'),
    ("K5 biten ders yine START (S15)", KART, 'case .bitti: return AppLocale.t("sk.train.p14.kosu.karneOk", value: "SCORECARD →")',
     'case .bitti: return AppLocale.t("sk.train.eylem.basla", value: "START")'),
    ("K6 kart karne sözünü elle yazar", KART, "SKAksiyonTusu(etiket: kart.oyuncuDurumu.girisTusu, bicim: .birincil, basildi: ac)",
     'SKAksiyonTusu(etiket: kart.oyuncuDurumu == .bitti ? AppLocale.t("sk.train.p14.kosu.karneOk", value: "SCORECARD →") : kart.oyuncuDurumu.girisTusu, bicim: .birincil, basildi: ac)'),
    ("K3 kök kendi sözünü yazar", KOK_, "if let durum = d.oyuncuDurumu.durumSozu {",
     'if let durum = (d.oyuncuDurumu == .devam ? AppLocale.t("sk.train.durum.acik", value: "OPEN") : d.oyuncuDurumu.durumSozu) {'),
    ("K4 kart rozeti ayrı söz", KART, 'SKRozet(metin: SKTrainOyuncuDurumu.devam.durumSozu ?? "—"',
     'SKRozet(metin: AppLocale.t("sk.train.durum.acik", value: "OPEN")'),
]


def kos(td: Path) -> int:
    return subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True,
                          env={**os.environ, "SK_TRAIN_KOK": str(td)}).returncode


def main() -> int:
    kotu = 0
    with tempfile.TemporaryDirectory() as t:
        td = Path(t)
        kopya(td)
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
