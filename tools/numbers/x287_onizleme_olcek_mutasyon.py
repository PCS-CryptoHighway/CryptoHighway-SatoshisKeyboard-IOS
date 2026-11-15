#!/usr/bin/env python3
"""X287 GEÇERSİZ ÖNİZLEME ÇİZGİSİ ÖLÇEĞİ AÇMAZ — mutasyon koşusu (2026-11-15) · tools/numbers/x287_onizleme_olcek_guard.py

`CryptoHighway` Swift dosyalarının GEÇİCİ kopyası bozulur; nöbet `SK_X287O_KOK=<kopya>` ile koşar ve beklenen yasayla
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
NOBET = KOK / "tools/numbers/x287_onizleme_olcek_guard.py"
F = "CryptoHighway/SK/Terminal/SKFiyatGrafigi.swift"
K = "CryptoHighway/SK/Terminal/SKTerminalKoku.swift"
C = "CryptoHighway/NewComponents/Crypto/TradingChart.swift"
T = "CryptoHighway/SK/Train/SKTrainGrafigi.swift"

MUTANTLAR = [
    ("M1 taraf ters", F, "return taraf == .ustunde ? fiyat > canli : fiyat < canli", "return taraf == .ustunde ? fiyat < canli : fiyat > canli", "S1"),
    ("M2 eşit fiyat geçerli", F, "return taraf == .ustunde ? fiyat > canli : fiyat < canli", "return taraf == .ustunde ? fiyat >= canli : fiyat <= canli", "S1"),
    ("M3 sıfır fiyat geçerli", F, "        guard fiyat.isFinite, fiyat > 0 else { return false }\n", "", "S1"),
    ("M4 bayrağı ezer", F, "        guard bayrak, let taraf, let canli,", "        guard let taraf, let canli,", "S1"),
    ("M5 canlı yokken düşürür", F, "canli.isFinite, canli > 0 else { return bayrak }", "canli.isFinite, canli > 0 else { return false }", "S1"),
    ("M6 grafik ham çizgileri verir", F, "fiyatCizgileri: olcekliCizgiler,", "fiyatCizgileri: cizgiler,", "B1"),
    ("M7 canlı yerine ilk mum", F, "        let canli = mumlar.last?.close\n", "        let canli = mumlar.first?.close\n", "B1"),
    ("M8 TP tarafı ters", K, "gecerliTaraf: d.secilenYon == .long ? .ustunde : .altinda))", "gecerliTaraf: d.secilenYon == .long ? .altinda : .ustunde))", "B2"),
    ("M9 SL kuralsız", K, ",\n                                    gecerliTaraf: d.secilenYon == .long ? .altinda : .ustunde))", "))", "B2"),
    ("M10 LIQ ölçeğe girer", K, "baslik: AppLocale.t(\"sk.m3.piyasa.grafik.liq\", value: \"LIQ\"), olcegeGirer: false))", "baslik: AppLocale.t(\"sk.m3.piyasa.grafik.liq\", value: \"LIQ\")))", "K1"),
    ("M11 ölçek bütün çizgilerle", C, "olcegiKapsa(istenen.filter(\\.olcegeGirer).map(\\.fiyat))", "olcegiKapsa(istenen.map(\\.fiyat))", "K1"),
    ("M12 Train çizgisi kural taşır", T, "    @State private var mumlar: [Candle] = []\n", "    @State private var mumlar: [Candle] = []\n    private let x287Cizgi = SKFiyatCizgisi(id: \"x\", fiyat: 1, renkHex: \"#fff\", stil: .duz, baslik: \"\", gecerliTaraf: .ustunde)\n", "K1"),
    ("M13 Koku dosyası yok", K, None, None, "V1"),
]

KONTROLLER = [
    ("K1 yorumda ham çizgi", F, "    private var olcekliCizgiler: [SKFiyatCizgisi] {\n",
     "    // eski: fiyatCizgileri: cizgiler\n    private var olcekliCizgiler: [SKFiyatCizgisi] {\n"),
]


def kos(kok: Path) -> int:
    env = dict(os.environ, SK_X287O_KOK=str(kok))
    return subprocess.run([sys.executable, str(NOBET)], env=env, capture_output=True, text=True, timeout=900).returncode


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
    if eski == "":
        if p.exists():
            return False
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text(yeni, encoding="utf-8")
        return True
    s = p.read_text(encoding="utf-8")
    if s.count(eski) != 1:
        return False
    p.write_text(s.replace(eski, yeni), encoding="utf-8")
    return True


def main() -> int:
    ok, toplam = 0, len(MUTANTLAR) + len(KONTROLLER) + 1
    with tempfile.TemporaryDirectory(prefix="x287o-mut-") as t:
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
