#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — zamana-yayma kurulumu (P06-PLAN §3 I-P06a) nöbeti gerçekten görüyor mu

Her mutant bir yasayı bozar (sabit · seçim · OFFLINE · hesap · gövde · grafik · ortak ad · sözlük);
`sk_yayma_kurulum_p06a_guard` onunla ölmek zorundadır (çıkış 1). Kaynak ağacın GEÇİCİ kopyası
(`sk_train_mutasyon.kopya`) bozulur, nöbet `SK_TRAIN_KOK=<kopya>` ile koşar. Depoya YAZILMAZ.
"""
from __future__ import annotations

import os
import subprocess
import sys
import tempfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from sk_train_mutasyon import kopya  # noqa: E402

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/sk_yayma_kurulum_p06a_guard.py"
KAL = "CryptoHighway/SK/Train/Kalip/SKKalipZamanaYayma.swift"
PAR = "CryptoHighway/SK/Train/SKP06Parcalari.swift"
GRA = "CryptoHighway/SK/Train/SKTrainGrafigi.swift"
TCH = "CryptoHighway/NewComponents/Crypto/TradingChart.swift"
TR = "CryptoHighway/Localization/tr.lproj/Localizable.strings"

MUTANTLAR = [
    ("M1 TUTARLAR okunmuyor", KAL, 'liste("TUTARLAR")', 'liste("TUTARLARX")'),
    ("M2 sembol listesi gömülü", KAL, "k.semboller.map { y in", '["BTCUSDT"].map { y in'),
    ("M3 seçim varsayılanlı", KAL, "@State private var secim: SKIkiPlan?\n", "@State private var secim: SKIkiPlan? = .spread\n"),
    ("M4 seçimsiz kilit yok", KAL, '        if secim == nil { return AppLocale.t("sk.train.yayma.secimYok", value: "Pick the plan you would commit to.") }\n', ""),
    ("M5 OFFLINE kilidi yok", KAL, '        if durum != .canli { return AppLocale.t("sk.train.yayma.cevrimdisi", value: "OFFLINE: no live price, START waits.") }\n', ""),
    ("M6 START kilide bağlı değil", KAL, "acik: kilitSebebi(durum) == nil && !mesgul,", "acik: !mesgul,"),
    ("M7 özet istemcide hesaplar", KAL, 'SKKotasyonSatiri(etiket: SKIkiPlan.spread.ad, deger: "—")', 'SKKotasyonSatiri(etiket: SKIkiPlan.spread.ad, deger: "\\(Double(tutar ?? 0) / Double(parca ?? 1))")'),
    ("M8 gövde alanı eksik", KAL, '            "aralik": .metin(aralik ?? k.varsayilanAralik),\n', ""),
    ("M9 kurulum grafiği 40 mum", KAL, "mumSayisi: k.kurulumMumSayisi)", "mumSayisi: 40)"),
    ("M10 koşu grafiği mum", PAR, "noktalar: parcalar, seri: .cizgi)", "noktalar: parcalar, seri: .mum)"),
    ("M11 TradingChart çizgi alan kurar", TCH, "cizgiSerisi = lightweightCharts.addLineSeries(", "cizgiSerisi = nil; _ = lightweightCharts.addLineSeries("),
    ("M12 Train grafiği varsayılanı çizgi", GRA, "var seri: Seri = .mum\n", "var seri: Seri = .cizgi\n"),
    ("M13 Train grafiği varsayılan sayı", GRA, "var mumSayisi: Int = SKTrainGrafigi.mumSayisi\n", "var mumSayisi: Int = 24\n"),
    ("M14 tip adı P06'ya gömülü", PAR, "struct SKIkiPlanTablosu: View {", "struct SKP06Tablosu: View {"),
    ("M15 rol rengi takas", PAR, "case .now: return .rdlMenekse", "case .now: return .rdlVeri"),
    ("M16 TR anahtarı eksik", TR, '"sk.train.yayma.baslat" = ', '"sk.train.yayma.baslatX" = '),
]


def kos(td: Path) -> int:
    env = {**os.environ, "SK_TRAIN_KOK": str(td)}
    return subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env).returncode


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
