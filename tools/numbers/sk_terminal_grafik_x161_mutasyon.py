#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MUTASYON SINAVI — X161 (Terminal 1m grafiği: yeniden okunan geçmiş istek sürerken gelen tikin dakikasını silmez)

Her mutant bir kuralı bozar ya da ESKİ hâli (17ca8332: hizasız nokta, yanıt hep aynen, `şimdi − openTime < 60`) geri
getirir; `sk_terminal_grafik_x161_guard` onunla ölmek zorundadır (çıkış 1). Davranış mutantı DERLENMELİ: «probe
derlenmedi» ile ölen mutant sayılmaz. İki dosyanın GEÇİCİ kopyası bozulur, nöbet `SK_TRAIN_KOK=<kopya>` ile koşar.
Depoya YAZILMAZ. (Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.)
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/sk_terminal_grafik_x161_guard.py"
GRA = "CryptoHighway/SK/Train/SKTrainGrafigi.swift"
TER = "CryptoHighway/SK/Terminal/SKFiyatGrafigi.swift"

MUTANTLAR = [
    # ── G · sarmalayıcı ──
    ("M1 eski hâl: dolu yanıt hep yazılır", TER,
     "            if yukluSembol != sembol { yuklenenMumlar = yeni }\n",
     "            if !yeni.isEmpty || yukluSembol != sembol { yuklenenMumlar = yeni }\n"),
    ("M2 aynı piyasada birleştirme yok", TER,
     "                yuklenenMumlar = SKTrainGrafikSunum.gecmisBirlestir(yerel: yuklenenMumlar.map(SKTrainGrafikSunum.Mum.init(candle:)),\n"
     "                                                                   yeni: yeni.map(SKTrainGrafikSunum.Mum.init(candle:)),\n"
     "                                                                   n: SKFiyatGrafikSunum.pencere).map(Candle.init(sunum:))\n",
     "                yuklenenMumlar = yeni\n"),
    ("M3 boş yanıt mumları siler", TER, "            else if !yeni.isEmpty {\n", "            else if true {\n"),
    ("M4 birleştirme penceresi tik tavanından farklı", TER,
     "n: SKFiyatGrafikSunum.pencere).map(Candle.init(sunum:))", "n: 40).map(Candle.init(sunum:))"),
    ("M5 tik güncellemesi son mumu yazmaz", TER,
     "        case .guncelle(let m):\n            yuklenenMumlar[yuklenenMumlar.count - 1] = Candle(sunum: m)\n",
     "        case .guncelle:\n            break\n"),
    ("M6 tik penceresi ayrı sayı", TER,
     "            if yuklenenMumlar.count > SKFiyatGrafikSunum.pencere {\n", "            if yuklenenMumlar.count > 400 {\n"),
    # ── D · davranış (Terminal saf bloğu) ──
    ("M7 eski hâl: nokta dilime oturmaz (açılış tikin anı)", TER,
     "            let bas = floor(an / aralikSn) * aralikSn\n            if let son = sonuc.last",
     "            let bas = an\n            if let son = sonuc.last"),
    ("M8 aynı dilimde ikinci nokta düşer", TER, "                guard son.acilis == bas else { continue }\n",
     "                guard son.acilis == bas, false else { continue }\n"),
    ("M9 bozuk nokta geçer", TER, "            guard n.count >= 2, n[0].isFinite, n[1].isFinite, n[0] > 0, n[1] > 0 else { continue }\n",
     "            guard n.count >= 2 else { continue }\n"),
    ("M10 pencere 401", TER, "    static let pencere = 400\n", "    static let pencere = 401\n"),
    ("M11 geçmiş yokken tik çizilmez", TER,
     "            return .yeniMum(Mum(acilis: bas, open: fiyat, high: fiyat, low: fiyat, close: fiyat,\n"
     "                                hacim: 0, kapanis: bas + aralikSn - 0.001))\n",
     "            _ = bas\n            return .yok\n"),
    ("M12 saat kayması tiki düşürür", TER, "simdi: max(simdi, son.acilis), aralikSn: aralikSn)",
     "simdi: simdi, aralikSn: aralikSn)"),
    ("M13 bozuk fiyat geçer", TER, "        guard fiyat.isFinite, fiyat > 0, simdi.isFinite else { return .yok }\n", ""),
    # ── T · tek kopya ──
    ("M14 Terminal kendi birleştirmesini yazar", TER, "    static let pencere = 400\n",
     "    static let pencere = 400\n    static func gecmisBirlestir(yerel: [Mum], yeni: [Mum], n: Int) -> [Mum] { yeni }\n"),
    ("M15 eski hâl: Terminal kendi tik kuralı (şimdi − açılış < 60)", TER,
     "        return SKTrainGrafikSunum.tik(son: son, fiyat: fiyat, simdi: max(simdi, son.acilis), aralikSn: aralikSn)\n",
     "        return simdi - son.acilis < 60 ? .guncelle(Mum(acilis: son.acilis, open: son.open, high: max(son.high, fiyat),\n"
     "            low: min(son.low, fiyat), close: fiyat, hacim: 0, kapanis: son.kapanis)) : .yeniMum(Mum(acilis: simdi,\n"
     "            open: fiyat, high: fiyat, low: fiyat, close: fiyat, hacim: 0, kapanis: simdi))\n"),
    ("M16 Train dönüştürücüsü ikinci kopya", GRA,
     "    private static func sunumMumu(_ c: Candle) -> SKTrainGrafikSunum.Mum { SKTrainGrafikSunum.Mum(candle: c) }",
     "    private static func sunumMumu(_ c: Candle) -> SKTrainGrafikSunum.Mum {\n        SKTrainGrafikSunum.Mum(acilis: c.openTime, open: c.open, high: c.high, low: c.low, close: c.close, hacim: c.volume, kapanis: c.closeTime)\n    }"),
    ("M16b Terminal kendi dönüştürücüsü", TER, "// TERMINAL-GRAFIK-SAF:SON\n",
     "// TERMINAL-GRAFIK-SAF:SON\nextension Candle {\n    init(sunum m: SKTrainGrafikSunum.Mum, _ x: Int = 0) { self.init(sunum: m) }\n}\nprivate func sunumMumu(_ c: Candle) -> SKTrainGrafikSunum.Mum { SKTrainGrafikSunum.Mum(candle: c) }\n"),
    ("M16c Terminal Train görünümünü anar", TER, "SKFiyatGrafikSunum.dilimle(yanit.data).map(Candle.init(sunum:))",
     "SKFiyatGrafikSunum.dilimle(yanit.data).map(Candle.init(sunum:)); _ = SKTrainGrafigi.self"),
    # ── D · ortak kural gerçekten koşuyor (Train bloğu) ──
    ("M17 ortak birleştirme: kapanış yanıtın", GRA, "low: min(sonYeni.low, y.low), close: y.close,",
     "low: min(sonYeni.low, y.low), close: sonYeni.close,"),
    ("M18 ortak birleştirme: tikin dakikası eklenmez", GRA, "        birlesik += ek\n", ""),
    ("M19 ortak tik: fitil güncellenmez", GRA,
     "            return .guncelle(Mum(acilis: son.acilis, open: son.open, high: max(son.high, fiyat),",
     "            return .guncelle(Mum(acilis: son.acilis, open: son.open, high: son.high,"),
    # ── D · KARAR 159 (X231): klines satırı süzgeci ──
    ("X231 sırasız / aynı açılışlı satır düşmez", TER, "            if let son = sonuc.last, m.acilis <= son.acilis { continue }\n", ""),
    ("X231 bozuk hacim süzülmez", TER, "hacim: r.hacim, kapanisMs: r.kapanisMs) else { continue }", "hacim: abs(r.hacim), kapanisMs: r.kapanisMs) else { continue }"),
]


def kos(td: Path) -> tuple[int, str]:
    env = {**os.environ, "SK_TRAIN_KOK": str(td)}
    r = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env)
    return r.returncode, r.stdout


def main() -> int:
    kotu = 0
    with tempfile.TemporaryDirectory() as t:
        td = Path(t)
        for rel in (GRA, TER):
            (td / rel).parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(KOK / rel, td / rel)
        r, _ = kos(td)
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
                r, cikti = kos(td)
            finally:
                p.write_text(asil, encoding="utf-8")
            if "probe derlenmedi" in cikti:
                print(f"🔴 {ad}: mutant DERLENMEDİ (ölü sayılmaz)")
                kotu += 1
                continue
            print(f"{'✅' if r == 1 else '🔴'} {ad} → çıkış {r}")
            kotu += r != 1
    print(f"{'✅' if kotu == 0 else '🔴'} MUTASYON {len(MUTANTLAR) + 1 - kotu}/{len(MUTANTLAR) + 1}")
    return 1 if kotu else 0


if __name__ == "__main__":
    raise SystemExit(main())
