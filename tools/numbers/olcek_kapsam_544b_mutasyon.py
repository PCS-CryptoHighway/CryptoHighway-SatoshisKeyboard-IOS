#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — 544-b ölçek kapsamı nöbeti gerçekten görüyor mu

Her mutant bir kuralı bozar ya da ESKİ hâli (çizgisiz otomatik ölçek) geri getirir; `olcek_kapsam_544b_guard`
onunla ölmek zorundadır (çıkış 1). `CryptoHighway/` altındaki Swift dosyalarının GEÇİCİ kopyası bozulur, nöbet
`SK_OLCEK_KOK=<kopya>` ile koşar. Depoya YAZILMAZ. (Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.)
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/olcek_kapsam_544b_guard.py"
CH = "CryptoHighway/NewComponents/Crypto/TradingChart.swift"
TER = "CryptoHighway/SK/Terminal/SKFiyatGrafigi.swift"
TDUR = "CryptoHighway/SK/Terminal/SKTerminalDurumu.swift"
TKOK = "CryptoHighway/SK/Terminal/SKTerminalKoku.swift"

MUTANTLAR = [
    # ── K · davranış (jsc) ──
    ("M1 alt sınır kapsanmıyor", CH, '            + "r.priceRange.minValue=Math.min(r.priceRange.minValue,\\(aralik.alt));"\n', ""),
    ("M2 üst sınır kapsanmıyor", CH, '            + "r.priceRange.maxValue=Math.max(r.priceRange.maxValue,\\(aralik.ust));return r;}"',
     '            + "return r;}"'),
    ("M3 alt sınırda max (ters)", CH, "r.priceRange.minValue=Math.min(", "r.priceRange.minValue=Math.max("),
    ("M4 boş taban korunmuyor", CH, "var r=b();if(r===null||!r.priceRange)return r;", "var r=b();"),
    ("M5 özdeş işlev tabanı siler", CH, 'static let ozdes = "function(b){return b();}"', 'static let ozdes = "function(b){return null;}"'),
    ("M6 kenar payı silinir", CH, "Math.max(r.priceRange.maxValue,\\(aralik.ust));return r;}",
     "Math.max(r.priceRange.maxValue,\\(aralik.ust));delete r.margins;return r;}"),
    ("M7 sıfır fiyat geçer", CH, "fiyatlar.filter { $0.isFinite && $0 > 0 }\n        guard let alt", "fiyatlar.filter { $0.isFinite && $0 >= 0 }\n        guard let alt"),
    ("M8 sonsuz fiyat geçer", CH, "fiyatlar.filter { $0.isFinite && $0 > 0 }\n        guard let alt", "fiyatlar.filter { !$0.isNaN && $0 > 0 }\n        guard let alt"),
    ("M9 çizgisiz metin özdeş değil", CH, "        guard let aralik else { return ozdes }\n",
     '        guard let aralik else { return "function(b){var r=b();return r;}" }\n'),
    # ── S · kaynak ──
    ("M10 çağrı yok (eski)", CH, "            olcegiKapsa(istenen.filter(\\.olcegeGirer).map(\\.fiyat))\n", ""),
    ("M11 çizgisiz grafikte sağlayıcı kurulur", CH, "            if aralik == nil && olcekBetigi == nil { return }\n", ""),
    ("M12 aynı metin yeniden yazılır", CH, "            guard betik != olcekBetigi else { return }\n", ""),
    ("M13 bant katmanı haber almaz", CH, "            if let son = yaziliSonMum { sonMumuYenidenYaz(son) }\n            olcegiBildir()\n",
     "            if let son = yaziliSonMum { sonMumuYenidenYaz(son) }\n"),
    ("M14 mum serisi kapsanmaz", CH, "                opts.autoscaleInfoProvider = saglayici\n                mumSerisi.applyOptions(options: opts)",
     "                mumSerisi.applyOptions(options: opts)"),
    ("M15 alan serisi kapsanmaz", CH, "                opts.autoscaleInfoProvider = saglayici\n                series.applyOptions(options: opts)",
     "                series.applyOptions(options: opts)"),
    ("M16 prompt köprüsü", CH, "AutoscaleInfoProvider(.javaScript(betik))", "AutoscaleInfoProvider(.closure { $0 ?? AutoscaleInfo() })"),
    ("M17 saf blok paket türü", CH, "enum SKOlcekKapsami {\n", "enum SKOlcekKapsami {\n    typealias K = SeriesApi\n"),
    # ── S5 · pazar (d1, denetim K1) ──
    ("M19 form çizgisi her pazarda (eski)", TKOK, "        guard d.formSembolu == d.sembol else { return c }\n", ""),
    ("M20 TP yazımı pazarı not etmez", TDUR, 'var tpMetni = "" { didSet { formSembolu = sembol; if tpMetni != oldValue { bant.girdiDegisti() } } }', 'var tpMetni = "" { didSet { if tpMetni != oldValue { bant.girdiDegisti() } } }'),
    ("M21 SL yazımı pazarı not etmez", TDUR, 'var slMetni = "" { didSet { formSembolu = sembol; if slMetni != oldValue { bant.girdiDegisti() } } }', 'var slMetni = "" { didSet { if slMetni != oldValue { bant.girdiDegisti() } } }'),
    # ── S6 · pazar mumu (d1, K1 karesi) ──
    ("M22 mumlar her pazarda (eski)", TER, "private var mumlar: [Candle] { yukluSembol == sembol ? yuklenenMumlar : [] }",
     "private var mumlar: [Candle] { yuklenenMumlar }"),
    ("M23 çağrı süzülmemiş mumları alır", TER, "TradingChart(candles: mumlar, symbol: sembol,", "TradingChart(candles: yuklenenMumlar, symbol: sembol,"),
    # ── S7 · yeniden hesap (544-d, denetim D1) ──
    ("M24 yeniden hesap yok (eski: bant katmanı eski y)", CH, "            if let son = yaziliSonMum { sonMumuYenidenYaz(son) }\n", ""),
    ("M25 yeniden hesap bildirimden SONRA", CH,
     "            if let son = yaziliSonMum { sonMumuYenidenYaz(son) }\n            olcegiBildir()\n",
     "            olcegiBildir()\n            if let son = yaziliSonMum { sonMumuYenidenYaz(son) }\n"),
    ("M26 updateLast mumu kaydetmez (eski mum geri yazılır)", CH, "            yaziliSonMum = candle\n", ""),
    ("M27 setData son mumu kaydetmez", CH, "            yaziliSonMum = candles.last\n", ""),
    ("M28 alan serisine uydurma değer", CH, "value: son.close))\n            mumSerisi?.update(bar: Self.mumVerisi(son))",
     "value: son.open))\n            mumSerisi?.update(bar: Self.mumVerisi(son))"),
    # Çapa yalnız mum satırı: ardına çizgi serisi satırı eklendi (sonMumuYenidenYaz), `}`e bağlı çapa koptu.
    ("M29 mum serisi yeniden yazılmaz", CH, "            mumSerisi?.update(bar: Self.mumVerisi(son))\n", ""),
    ("M30 yeniden hesap setData ile (zoom sıfırlanır)", CH,
     "            series?.update(bar: AreaData(time: .utc(timestamp: son.openTime + tzOffset), value: son.close))\n",
     "            setData(candles: [son])\n"),
    ("M31 yeniden hesap elle ölçeği sıfırlar", CH, "            if let son = yaziliSonMum { sonMumuYenidenYaz(son) }\n",
     "            if let son = yaziliSonMum { sonMumuYenidenYaz(son) }\n"
     "            anaSeri?.priceScale().applyOptions(options: PriceScaleOptions(autoScale: true))\n"),
    ("M32 üçüncü yerde bayat mum kaydı", CH, "            coordinator.lastCandle = candles.last\n",
     "            coordinator.lastCandle = candles.last\n            coordinator.yaziliSonMum = coordinator.lastCandle\n"),
    ("M18 sağlayıcı Terminal'de", TER, "import SwiftUI\n", "import SwiftUI\n// x\nlet _sk544b = \"autoscaleInfoProvider\".count\n"),
]


def kos(td: Path) -> int:
    env = {**os.environ, "SK_OLCEK_KOK": str(td)}
    return subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env).returncode


def main() -> int:
    kotu = 0
    with tempfile.TemporaryDirectory() as t:
        td = Path(t)
        for p in (KOK / "CryptoHighway").rglob("*.swift"):
            h = td / p.relative_to(KOK)
            h.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(p, h)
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
