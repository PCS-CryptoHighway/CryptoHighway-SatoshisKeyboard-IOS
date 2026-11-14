#!/usr/bin/env python3
"""X255 GRAFİK EKSENİ · FİLİGRAN · ETİKET BİNMESİ — mutasyon koşusu (2026-11-14) · tools/numbers/x255_grafik_eksen_guard.py

`CryptoHighway` Swift dosyalarının GEÇİCİ kopyası bozulur; nöbet `SK_X255_KOK=<kopya>` ile koşar ve beklenen yasayla
KIRMIZI (V1 için ÖLÇÜLEMEDİ) olmalı. KONTROL'ler yeşil kalır. Depoya YAZILMAZ. Bu dosya nöbet değildir: kuyruğu
`raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x255_grafik_eksen_guard.py"
G = "CryptoHighway/NewComponents/Crypto/TradingChart.swift"
W = "CryptoHighway/NewComponents/Crypto/SimulatedChartWatermark.swift"

MUTANTLAR = [
    # A1 · tek adım
    ("M0a log kipe dönüş", G, "            mode: SKEksenJS.logaritmikMi(aralik: interval) ? .logarithmic : .normal,", "            mode: .logarithmic,", "A1"),
    ("M0c «Tümü» de doğrusal", G, 'static func logaritmikMi(aralik: String) -> Bool { aralik == "ALL" }', 'static func logaritmikMi(aralik: String) -> Bool { false }', "A1"),
    ("M0d her süre log", G, 'static func logaritmikMi(aralik: String) -> Bool { aralik == "ALL" }', 'static func logaritmikMi(aralik: String) -> Bool { true }', "A1"),
    ("M0e aralık değişimi kipe ulaşmaz", G, "        coordinator.olcegiUygula(SKEksenJS.logaritmikMi(aralik: interval))\n", "", "A1"),
    ("M0f her güncellemede yazar", G, "            guard isLoaded, let chartRef, log != olcekLog else { return }", "            guard isLoaded, let chartRef else { return }", "A1"),
    ("M0b yler kipe bakmaz", G, "            (coordinator?.olcekLog == true", "            (false", "A1"),
    # W1 · filigran çizim alanında
    ("M1 fiyat ekseni düşülmez", W, "g.size.width - SimulatedChartWatermark.fiyatEkseniPayi", "g.size.width", "W1"),
    ("M2 saat şeridi düşülmez", W, "g.size.height - SimulatedChartWatermark.zamanEkseniPayi", "g.size.height", "W1"),
    ("M3 kırpılmaz", W, "                .frame(width: w, height: h)\n                .clipped()\n", "                .frame(width: w, height: h)\n", "W1"),
    ("M4 küçülmez", W, "                        .tracking(3)\n                        .lineLimit(1)\n                        .minimumScaleFactor(0.3)\n",
     "                        .tracking(3)\n                        .lineLimit(1)\n", "W1"),
    ("M5 pay dar", W, "static let fiyatEkseniPayi: CGFloat = 96", "static let fiyatEkseniPayi: CGFloat = 40", "W1"),
    ("M6 blok alanı aşar", W, "static let genislikOrani: CGFloat = 0.78", "static let genislikOrani: CGFloat = 1.0", "W1"),
    ("M7 bütün grafiğe ortalanır", W, "                .frame(width: w, height: h)\n                .clipped()\n",
     "                .frame(maxWidth: .infinity, maxHeight: .infinity)\n                .clipped()\n", "W1"),
    ("M8 saat payı dar", W, "static let zamanEkseniPayi: CGFloat = 32", "static let zamanEkseniPayi: CGFloat = 10", "W1"),
    # G1 · görünür aralıkta yeniden ölçüm
    ("M9 abone olunmaz", G, "            ts.subscribeVisibleLogicalRangeChange()\n", "", "G1"),
    ("M10 nesne tutulmaz", G, "            zamanOlcegi = ts\n", "", "G1"),
    ("M11 temsilci yok", G, "            ts.delegate = self\n", "", "G1"),
    ("M12 olay ölçtürmez", G, "onTimeScale timeScale: TimeScaleApi, parameters: LogicalRange?) { gorunurAralikDegisti(parameters) }",
     "onTimeScale timeScale: TimeScaleApi, parameters: LogicalRange?) {}", "G1"),
    ("M13 seyreltme yok", G, "            DispatchQueue.main.asyncAfter(deadline: .now() + SKEksenJS.kaydirmaOlcumAraligi) { [weak self] in",
     "            DispatchQueue.main.async { [weak self] in", "G1"),
    ("M14 aralık uzun", G, "static let kaydirmaOlcumAraligi: Double = 0.05", "static let kaydirmaOlcumAraligi: Double = 0.5", "G1"),
    ("M15 bekleme kilidi yok", G, "            guard !kaydirmaOlcumuBekliyor else { return }\n", "", "G1"),
    ("M16 ölçmez", G, "                self.kaydirmaOlcumuBekliyor = false\n                self.eksenGizlemeyiOlc()\n",
     "                self.kaydirmaOlcumuBekliyor = false\n", "G1"),
    # G2 · gizleme merkezi etiketin durduğu yer
    ("M21 merkez yine canlı fiyat", G, "            let canli = etiketMerkezi\n", "            let canli = yaziliSonMum?.close\n", "G2"),
    ("M22 görünür son okunmaz", G, "            if let aralik, aralik.to.isFinite { gorunurSon = Int(aralik.to.rounded(.down)) }\n", "", "G2"),
    ("M23 kaydırılmışken canlı yazar", G, "            if uctaMi, eksenGizle.oran > 0,", "            if eksenGizle.oran > 0,", "G2"),
    ("M24 son kapanış güncellenmez", G, "            if !kapanislar.isEmpty { kapanislar[kapanislar.count - 1] = candle.close }\n", "", "G2"),
    # P1 · perf
    ("M17 tikte ölçer", G, "            yaziliSonMum = candle\n", "            yaziliSonMum = candle\n            gorunurAralikDegisti()\n", "P1"),
    ("M18 filigrana saat", W, "import SwiftUI\n", "import SwiftUI\nlet x255Saat = Timer.publish(every: 1, on: .main, in: .common)\n", "P1"),
    # V1
    ("M19 filigran dosyası yok", W, None, None, "V1"),
    ("M20 aralık sabiti yok", G, "static let kaydirmaOlcumAraligi: Double = 0.05", "static let kaydirmaOlcumSuresi: Double = 0.05", "V1"),
]

KONTROLLER = [
    ("K1 yorumda Timer", W, "import SwiftUI\n", "import SwiftUI\n// eski: Timer.publish(every: 1) yoktu\n"),
    ("K2 yorumda tikte ölçüm", G, "            yaziliSonMum = candle\n", "            yaziliSonMum = candle\n            // gorunurAralikDegisti() burada DEĞİL\n"),
]


def kos(kok: Path) -> int:
    env = dict(os.environ, SK_X255_KOK=str(kok))
    return subprocess.run([sys.executable, str(NOBET)], env=env, capture_output=True, text=True, timeout=300).returncode


def kopya(hedef: Path) -> None:
    for p in (KOK / "CryptoHighway").rglob("*.swift"):
        q = hedef / p.relative_to(KOK)
        q.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(p, q)


def bozul(kok: Path, dosya: str, eski, yeni) -> bool:
    p = kok / dosya
    if eski is None:
        p.unlink()
        return True
    s = p.read_text(encoding="utf-8")
    if s.count(eski) != 1:
        return False
    p.write_text(s.replace(eski, yeni), encoding="utf-8")
    return True


def main() -> int:
    ok, toplam = 0, len(MUTANTLAR) + len(KONTROLLER) + 1
    with tempfile.TemporaryDirectory(prefix="x255-mut-") as t:
        temiz = Path(t) / "temiz"
        kopya(temiz)
        rc = kos(temiz)
        print(f"  {'✓' if rc == 0 else '✕'} K0 temiz kopya yeşil (rc={rc})", flush=True)
        ok += rc == 0
        for ad, dosya, eski, yeni, beklenen in MUTANTLAR:
            d = Path(t) / ad.split()[0]
            shutil.copytree(temiz, d)
            if not bozul(d, dosya, eski, yeni):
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
            if not bozul(d, dosya, eski, yeni):
                print(f"  ✕ {ad}: çapa bulunamadı", flush=True)
                continue
            rc = kos(d)
            print(f"  {'✓' if rc == 0 else '✕'} {ad} yeşil kalır (rc={rc})", flush=True)
            ok += rc == 0
            shutil.rmtree(d, ignore_errors=True)
    print(f"MUTASYON {ok}/{toplam}")
    return 0 if ok == toplam else 1


if __name__ == "__main__":
    raise SystemExit(main())
