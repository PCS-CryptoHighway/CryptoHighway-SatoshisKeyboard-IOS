#!/usr/bin/env python3
"""X232 PRO ARAMA / LİSTE SATIRI FİYATI — mutasyon koşusu (2026-11-14) · tools/numbers/x232_pro_liste_fiyat_guard.py

`CryptoHighway` Swift dosyalarının GEÇİCİ kopyası bozulur; nöbet `SK_X232_KOK=<kopya>` ile koşar ve beklenen yasayla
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
NOBET = KOK / "tools/numbers/x232_pro_liste_fiyat_guard.py"
SAT = "CryptoHighway/View/Main/Pro/CryptoTickerRow.swift"
VM = "CryptoHighway/ViewModel/MarketViewModel.swift"
VIT = "CryptoHighway/View/Main/Pro/SKProListeVitrini.swift"
KAB = "CryptoHighway/SK/Kabuk/SKKokKabuk.swift"
FIYAT = "                        Text(verbatim: SKSayi.fiyat(f, dil: AppLocale.paraDili))\n"
KOSUL = ("        guard let f = depo.tickers[ticker.symbol]?.price, f > 0,\n"
         "              depo.taze(ticker.symbol, simdi: simdi) else { return nil }\n")

MUTANTLAR = [
    # F · fiyat kaynağı
    ("M1 etiketsiz CoinGecko fiyatı geri gelir", SAT, FIYAT, "                        Text(ticker.lastPrice)\n", "F"),
    ("M2 boş hâl yerine ham lastPrice", SAT, "                        Text(verbatim: \"—\")\n",
     "                        Text(verbatim: \"—\")\n                        Text(ticker.lastPrice)\n", "F"),
    ("M3 tazelik denetlenmez", SAT, KOSUL,
     "        guard let f = depo.tickers[ticker.symbol]?.price, f > 0 else { return nil }\n", "F"),
    ("M4 sıfır fiyat ayıklanmaz", SAT, KOSUL,
     "        guard let f = depo.tickers[ticker.symbol]?.price,\n              depo.taze(ticker.symbol, simdi: simdi) else { return nil }\n", "F"),
    ("M5 fiyat biçimsiz (ham Double)", SAT, FIYAT, "                        Text(verbatim: String(f))\n", "F"),
    ("M6 depo yerine sabit kaynak", SAT, "    @ObservedObject private var depo = PriceStore.shared\n",
     "    @ObservedObject private var depo = PriceStoreYedek.shared\n", "F"),
    ("M7 currentPrice satıra döner", SAT, FIYAT,
     "                        Text(verbatim: SKSayi.fiyat(f, dil: AppLocale.paraDili))\n                        Text(verbatim: String(ticker.currentPrice))\n", "F"),
    # M · model
    ("M8 fetchAllTickers CoinGecko fiyatını taşır", VM, "                        lastPrice: \"\",\n",
     "                        lastPrice: String(ticker.currentPrice),\n", "M"),
    ("M9 liste fiyatı depoya yazılır", VM, "    func fetchAllTickers() {\n",
     "    func fetchAllTickers() {\n        PriceStore.shared.updateWithTickers(allTickers)\n", "M"),
    # T · tazelik saati + boş hâl
    ("M10 tazelik saati dinlenmez", SAT, "        .onReceive(depo.tazelikTiki) { simdi = $0.timeIntervalSince1970 }\n", "", "T"),
    ("M11 boş hâl «0»", SAT, "                        Text(verbatim: \"—\")\n", "                        Text(verbatim: \"0\")\n", "T"),
    ("M12 boş hâl erişilebilirliği yeni söz", SAT, "Text(AppLocale.t(\"sk.rozet.cevrimdisi\"))",
     "Text(verbatim: \"No price\")", "T"),
    # D · vitrin DEBUG
    ("M13 vitrin dosyası DEBUG'suz", VIT, "#if DEBUG\nimport SwiftUI\n", "import SwiftUI\n#if DEBUG\n#endif\n", "D"),
    ("M14 kabuk çağrısı DEBUG dışında", KAB, "        .onChange(of: dunya) { _, _ in dunyaYanEtkileri() }\n",
     "        .overlay { if SKProListeVitrini.acik { SKProListeVitrini() } }\n        .onChange(of: dunya) { _, _ in dunyaYanEtkileri() }\n", "D"),
    # S · işaret (GEREK-0137)
    ("M17 ProSearchView beyanı kalkar", "CryptoHighway/View/Main/Pro/ProSearchView.swift",
     "            TradingDisclaimerFooter()\n                .padding(.bottom, normalizeHeight(16))\n", "", "S"),
    ("M18 vitrin beyanı kalkar", VIT, "            TradingDisclaimerFooter()\n                .padding(.bottom, normalizeHeight(16))\n", "", "S"),
    ("M19 ProView beyanı kalkar", "CryptoHighway/View/Main/Pro/ProView.swift",
     "                    TradingDisclaimerFooter()\n", "", "S"),
    ("M20 yeni işaretsiz host doğar", "CryptoHighway/View/RootView.swift", "import SwiftUI\n",
     "import SwiftUI\nstruct X232YeniHost: View { let t: Ticker24h; var body: some View { CryptoTickerRow(ticker: t) } }\n", "S"),
    # V1
    ("M15 satır dosyası yok", SAT, None, None, "V1"),
    ("M16 canliFiyat adı değişir", SAT, "    private var canliFiyat: Double? {\n", "    private var fiyat: Double? {\n", "V1"),
]

KONTROLLER = [
    ("K1 yorumda eski kaynak", SAT, FIYAT, "                        // eski: Text(ticker.lastPrice)\n" + FIYAT),
    ("K2 PriceStore içinde updateWithTickers tanımı", "CryptoHighway/ViewModel/MarketVM/PriceStore.swift",
     "    func updateWithTickers(_ list: [Ticker24h]) {\n",
     "    func updateWithTickers(_ list: [Ticker24h]) {\n        // kendi içinde: self.updateWithTickers(list) yorumda\n"),
]


def kos(kok: Path) -> int:
    env = dict(os.environ, SK_X232_KOK=str(kok))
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
    with tempfile.TemporaryDirectory(prefix="x232-mut-") as t:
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
    print(f"X232 mutasyon: {ok}/{toplam}")
    return 0 if ok == toplam else 1


if __name__ == "__main__":
    raise SystemExit(main())
