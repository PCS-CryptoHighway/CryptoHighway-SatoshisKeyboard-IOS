#!/usr/bin/env python3
"""X272 GRAFİK AÇILIŞINDA SON DEĞER ETİKETİ — mutasyon koşusu (2026-11-15) · tools/numbers/x272_etiket_acilis_guard.py

`CryptoHighway` Swift dosyalarının GEÇİCİ kopyası bozulur; nöbet `SK_X272_KOK=<kopya>` ile koşar ve beklenen yasayla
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
NOBET = KOK / "tools/numbers/x272_etiket_acilis_guard.py"
M = "CryptoHighway/ViewModel/MarketViewModel.swift"
P = "CryptoHighway/View/Main/Terminal/CryptoView.swift"
D = "CryptoHighway/View/Main/Pro/CoinDetailView.swift"
F = "CryptoHighway/SK/Terminal/SKFiyatGrafigi.swift"
T = "CryptoHighway/SK/Train/SKTrainGrafigi.swift"
A = "CryptoHighway/SK/Arena/X272Ornek.swift"

PRO_SOLUK = ",\n                sonDegerSolukHex: marketVM.canliTikUygulandi ? nil : SKGrafikCanlilikKatmani.solukRenk\n"
DETAY_SOLUK = ",\n                                    sonDegerSolukHex: marketVM.canliTikUygulandi ? nil : SKGrafikCanlilikKatmani.solukRenk\n"
ETKIN = "            .onChange(of: etkin) { _, e in if e, canliTikUygulandi { canliTikUygulandi = false } }\n"
TIK_TRUE = "        if karar != .yok, !canliTikUygulandi { canliTikUygulandi = true }\n"

MUTANTLAR = [
    # A1 · Pro modeli
    ("M1 bayrak true doğar", M, "@Published private(set) var canliTikUygulandi = false\n",
     "@Published private(set) var canliTikUygulandi = true\n", "A1"),
    ("M2 start bayrağı düşürmez", M, "        self.candles = []\n        // X272: yeni yükleme — gelen geçmişin son noktası canlı değil, ilk tike dek etiket soluk.\n"
     "        if canliTikUygulandi { canliTikUygulandi = false }\n", "        self.candles = []\n", "A1"),
    ("M3 yanıt bayrağı düşürmez", M, "                if self.canliTikUygulandi { self.canliTikUygulandi = false }\n", "", "A1"),
    ("M4 tik bayrağı kaldırmaz", M, "        if !canliTikUygulandi { canliTikUygulandi = true }\n", "", "A1"),
    ("M5 bayrak yanıtla true olur", M, "                if self.canliTikUygulandi { self.canliTikUygulandi = false }\n",
     "                self.canliTikUygulandi = true\n", "A1"),
    # A2 · Pro çağrıları
    ("M6 Pro soluk vermez", P, PRO_SOLUK, "\n", "A2"),
    ("M7 Pro ters koşul", P, "sonDegerSolukHex: marketVM.canliTikUygulandi ? nil : SKGrafikCanlilikKatmani.solukRenk",
     "sonDegerSolukHex: marketVM.canliTikUygulandi ? SKGrafikCanlilikKatmani.solukRenk : nil", "A2"),
    ("M8 coin ayrıntısı soluk vermez", D, DETAY_SOLUK, "\n", "A2"),
    # R1 · rol taraması (yeni yüzey)
    ("M9 yeni TradingChart yüzeyi etiketsiz", A, "", "import SwiftUI\nstruct X272Ornek: View {\n    var body: some View {\n"
     "        TradingChart(candles: [], symbol: \"BTC\", interval: \"1m\", dil: AppLocale.paraDili)\n    }\n}\n", "R1"),
    # B1 · SK sarmalayıcıları
    ("M10 Terminal görünürlükte sıfırlamaz", F, ETKIN, "", "B1"),
    ("M11 Train görünürlükte sıfırlamaz", T, ETKIN, "", "B1"),
    ("M12 Terminal ilk yüklemede sıfırlamaz", F, "            if yukluSembol != sembol, canliTikUygulandi { canliTikUygulandi = false }\n", "", "B1"),
    ("M13 Train ilk yüklemede sıfırlamaz", T, "            if yukluAnahtar != anahtar, canliTikUygulandi { canliTikUygulandi = false }\n", "", "B1"),
    ("M14 Terminal tik kaldırmaz", F, TIK_TRUE, "", "B1"),
    ("M15 Train tik kaldırmaz", T, TIK_TRUE, "", "B1"),
    ("M16 Train .yok da kaldırır", T, TIK_TRUE, "        if !canliTikUygulandi { canliTikUygulandi = true }\n", "B1"),
    ("M17 Terminal çağrısı bayrak vermez", F, "                                                                            canliTikUygulandi: canliTikUygulandi)\n",
     "                                                                            canliTikUygulandi: true)\n", "B1"),
    ("M18 Train çağrısı bayrak vermez", T, "                                                                            canliTikUygulandi: canliTikUygulandi)\n",
     "                                                                            canliTikUygulandi: true)\n", "B1"),
    # S1 · saf kural
    ("M19 kural bayrağı yok sayar", T, "        return sonIslem || !canliTikUygulandi || (perp && canliMark == nil)\n",
     "        return sonIslem || (perp && canliMark == nil)\n", "S1"),
    ("M20 OFFLINE'da da soluk", T, "        guard !cevrimdisi else { return false }\n        return sonIslem || !canliTikUygulandi",
     "        guard !cevrimdisi else { return true }\n        return sonIslem || !canliTikUygulandi", "S1"),
    ("M21 bayrak ters", T, "        return sonIslem || !canliTikUygulandi || (perp && canliMark == nil)\n",
     "        return sonIslem || canliTikUygulandi || (perp && canliMark == nil)\n", "S1"),
    # P1 · perf
    ("M22 modele saniyelik saat", M, "    private var cancellables = Set<AnyCancellable>()\n",
     "    private var cancellables = Set<AnyCancellable>()\n    private let x272Saat = Timer.publish(every: 1, on: .main, in: .common)\n", "P1"),
    ("M23 tik sonrası gecikmeli yazım", F, TIK_TRUE,
     "        DispatchQueue.main.asyncAfter(deadline: .now() + 1) { canliTikUygulandi = true }\n" + TIK_TRUE, "P1"),
    # V1
    ("M24 model dosyası yok", M, None, None, "V1"),
    ("M25 applyTickToCandles adı değişir", M, "private func applyTickToCandles(", "private func tikiUygula(", "V1"),
]

KONTROLLER = [
    ("K1 yorumda Timer", M, "    private var cancellables = Set<AnyCancellable>()\n",
     "    private var cancellables = Set<AnyCancellable>()\n    // eski: Timer.publish(every: 1) yoktu\n"),
    ("K2 yorumlu TradingChart örneği", A, "", "// TradingChart(candles: [], symbol: \"BTC\", interval: \"1m\")\n"),
]


def kos(kok: Path) -> int:
    env = dict(os.environ, SK_X272_KOK=str(kok))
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
    with tempfile.TemporaryDirectory(prefix="x272-mut-") as t:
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
