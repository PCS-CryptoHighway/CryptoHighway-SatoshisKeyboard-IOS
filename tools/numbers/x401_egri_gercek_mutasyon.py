"""
`x401_egri_gercek_guard` mutasyon sınavı (#401).

Kaynağı GEÇİCİ bir kopyaya alır (çalışma ağacına yazmaz — eşzamanlı düzenleme kaybı dersi), her mutasyonu tek tek
uygular ve nöbetin KIRMIZI döndüğünü ölçer. Önce mutasyonsuz kopya YEŞİL olmalı; kontrol mutantı (yalnız yorum) YEŞİL
kalmalı. Çapa kaynakta tek değilse mutasyon «KURULAMADI» sayılır ve sınav kırmızıdır.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x401_egri_gercek_guard.py"
G = "CryptoHighway/Components/CryptoMarket/CandleStickGraph.swift"
P = "tools/numbers/x401_egri_gercek_probe.swift"
SON = None  # çapa yerine dosya sonuna ekle

MUTASYONLAR = [
    ("M1 eğri yine Catmull-Rom", G, "static let egri: InterpolationMethod = .monotone", "static let egri: InterpolationMethod = .catmullRom"),
    ("M2 eğri kardinal", G, "static let egri: InterpolationMethod = .monotone", "static let egri: InterpolationMethod = .cardinal"),
    ("M3 çizgi eğriyi tek kaynaktan okumaz", G,
     "        )\n        .interpolationMethod(PriceLineChart.egri)\n        .lineStyle(", "        )\n        .interpolationMethod(.monotone)\n        .lineStyle("),
    ("M4 alan çizgiden ayrı eğri", G,
     "        )\n        .interpolationMethod(PriceLineChart.egri)\n        .foregroundStyle(\n", "        )\n        .interpolationMethod(.linear)\n        .foregroundStyle(\n"),
    ("M5 alan eğrisiz (çizgiyle ayrışır)", G,
     "        )\n        .interpolationMethod(PriceLineChart.egri)\n        .foregroundStyle(\n", "        )\n        .foregroundStyle(\n"),
    ("M6 başka grafik taşan eğri kullanır", "CryptoHighway/Components/Market/MarketChartSection.swift", SON,
     "\n// mutant\nprivate let _x401 = 0 // .interpolationMethod(.catmullRom)\n"),
    ("M7 vaka: işaret denetimi yok (tepe/dip yumuşar)", P,
     "m[i] = d[i - 1] * d[i] <= 0 ? 0 : (d[i - 1] + d[i]) / 2", "m[i] = (d[i - 1] + d[i]) / 2"),
    ("M8 vaka: tekdüze yerine Catmull-Rom ölçülür", P,
     'vaka("V1 BTC 1m tekdüze eğri taşmaz", tasan(btc, tekduze(esit, btc, adim: 40)) == 0)',
     'vaka("V1 BTC 1m tekdüze eğri taşmaz", tasan(btc, catmullRom(btc, adim: 40)) == 0)'),
    ("M9 vaka derlenmez", P, "import Foundation\n", ""),
]
KONTROL = ("K yalnız yorum değişir", G, "/// #401 · «her şey gerçek»: fiyat", "/// #401 · «her şey gerçek» (yorum): fiyat")


def kos(kok: Path) -> int:
    return subprocess.run([sys.executable, str(kok / "tools/numbers/x401_egri_gercek_guard.py")],
                          env={**os.environ, "SK_X401_KOK": str(kok)},
                          stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=600).returncode


def uygula(kok: Path, rel: str, eski, yeni: str):
    p = kok / rel
    asil = p.read_text(encoding="utf-8")
    if eski is SON:
        p.write_text(asil + yeni, encoding="utf-8")
        return asil
    if asil.count(eski) != 1:
        return None
    p.write_text(asil.replace(eski, yeni), encoding="utf-8")
    return asil


def main() -> int:
    with tempfile.TemporaryDirectory() as g:
        gecici = Path(g)
        shutil.copytree(KOK / "CryptoHighway", gecici / "CryptoHighway",
                        ignore=shutil.ignore_patterns("*.xcassets", "*.png", "*.json", "*.ttf", "*.otf", "*.caf", "*.strings"))
        (gecici / "tools/numbers").mkdir(parents=True)
        for f in ("x401_egri_gercek_guard.py", "x401_egri_gercek_probe.swift"):
            shutil.copy2(KOK / "tools/numbers" / f, gecici / "tools/numbers" / f)
        if kos(gecici) != 0:
            print("🔴 MUTASYON SINAVI: mutasyonsuz kopya kırmızı — sınav geçersiz")
            return 1
        oldu, kalan = 0, []
        for ad, rel, eski, yeni in MUTASYONLAR:
            asil = uygula(gecici, rel, eski, yeni)
            if asil is None:
                kalan.append(f"{ad}: KURULAMADI (çapa tek değil)")
                continue
            try:
                if kos(gecici) == 1:
                    oldu += 1
                else:
                    kalan.append(f"{ad}: YAŞADI (nöbet yeşil kaldı)")
            finally:
                (gecici / rel).write_text(asil, encoding="utf-8")
        ad, rel, eski, yeni = KONTROL
        asil = uygula(gecici, rel, eski, yeni)
        if asil is None:
            kalan.append(f"{ad}: KURULAMADI")
        else:
            try:
                if kos(gecici) != 0:
                    kalan.append(f"{ad}: kontrol KIRMIZI (nöbet yorumla kırılıyor)")
            finally:
                (gecici / rel).write_text(asil, encoding="utf-8")
        if kalan:
            print(f"🔴 MUTASYON {oldu}/{len(MUTASYONLAR)}:")
            for k in kalan:
                print(f"   ✕ {k}")
            return 1
        print(f"✅ MUTASYON {oldu}/{len(MUTASYONLAR)} kırmızı + kontrol yeşil: her mutasyon x401_egri_gercek_guard'ı düşürdü")
        return 0


# Mutasyon betiği nöbet DEĞİLDİR: keşif deseni tek parça yazılmaz. Elle koşum:
#   python3 tools/numbers/x401_egri_gercek_mutasyon.py
if __name__ == '__main__':
    _kod = main()
    sys.exit(_kod)
