#!/usr/bin/env python3
"""X227 YEDEK FİYAT KİPİ — mutasyon koşusu (2026-11-14) · tools/numbers/x227_yedek_fiyat_guard.py

`CryptoHighway` Swift dosyalarının GEÇİCİ kopyası bozulur; nöbet `SK_X227_KOK=<kopya>` ile koşar ve beklenen yasayla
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
NOBET = KOK / "tools/numbers/x227_yedek_fiyat_guard.py"
YED = "CryptoHighway/ViewModel/MarketVM/YedekFiyat.swift"
DEP = "CryptoHighway/ViewModel/MarketVM/PriceStore.swift"
YOK = "CryptoHighway/Service/RealTime/PriceTickService.swift"
VM = "CryptoHighway/ViewModel/MarketViewModel.swift"
PRO = "CryptoHighway/View/Main/Terminal/CryptoView.swift"
SRV = "CryptoHighway/Service/BackendService/MarketService.swift"

MUTANTLAR = [
    # D · davranış (swiftc)
    ("M1 eski rozet: fiyat varsa LIVE (soket kuralı)", YED, "        if lastPrice > 0 && fiyatTaze { return .canli }\n",
     "        if lastPrice > 0 { return .canli }\n", "D"),
    ("M2 sessiz sembol OFFLINE yerine LIVE", YED, "        if lastPrice > 0 && akisCanli { return .sonIslem }\n",
     "        if lastPrice > 0 && akisCanli { return .canli }\n", "D"),
    ("M3 yedek WS tazeyken de yazar", YED, "        guard CanliOncelik.yanitYazar(sonCanliAn: sonCanliAn, simdi: simdi) else { return false }\n", "", "D"),
    ("M4 ölçüm yaşı denetlenmez", YED, "        guard olcumTaze(o, simdi: simdi) else { return false }\n", "", "D"),
    ("M5 eski ölçüm geri sarar", YED, "        if let an = sonFiyatAn, o.asOf / 1000 <= an { return false }\n", "", "D"),
    ("M6 sınır bayat sayılır", YED, "return max(0, simdi * 1000 - o.asOf) <= Double(o.tazeMs)", "return max(0, simdi * 1000 - o.asOf) < Double(o.tazeMs)", "D"),
    ("M7 tazelik saniye/ms karışık", YED, "return max(0, simdi - an) * 1000 <= Double(esikMs)", "return max(0, simdi - an) <= Double(esikMs)", "D"),
    ("M8 Foundation dışı içe aktarma", YED, "import Foundation\n", "import Foundation\nimport SwiftUI\n", "D"),
    # C · CoinGecko fiyatı
    ("M9 tick yine /market/tickers'tan fiyat yazar", YOK, "                MarketService.shared.getPrices(bearerToken: token)\n",
     "                MarketService.shared.getTickers(bearerToken: token)\n", "C"),
    ("M10 yüzde yolu fiyatı da yazar", YOK, "                PriceStore.shared.applyYuzdeler(yigin, simdi: simdi)\n",
     "                PriceStore.shared.applyYuzdeler(yigin, simdi: simdi)\n                for t in response.data { PriceStore.shared.updatePrice(symbol: t.symbol, price: t.currentPrice, pct: 0) }\n", "C"),
    ("M11 applyYuzdeler fiyat yazar", DEP, "                next[g.symbol]?.changePercent = pct\n",
     "                next[g.symbol]?.changePercent = pct\n                putInto(&next, symbol: g.symbol, price: 0, pct: g.pct)\n", "C"),
    ("M12 loadTickerStats CoinGecko fiyatını lastPrice'a yazar", VM, "                    self.dayChange = ticker.priceChange24h ?? 0\n",
     "                    if PriceStore.shared.yanitYazar(symbol) { self.lastPrice = ticker.currentPrice }\n                    self.dayChange = ticker.priceChange24h ?? 0\n", "C"),
    ("M13 başka dosyadan manualUpdate", VM, "                    self.dayChange = ticker.priceChange24h ?? 0\n",
     "                    PriceStore.shared.manualUpdate(symbol: symbol + \"USDT\", price: ticker.high24h ?? 0)\n                    self.dayChange = ticker.priceChange24h ?? 0\n", "C"),
    # R · rozet
    ("M14 rozet soket bağlılığına döner", PRO, "        switch YedekFiyat.rozet(",
     "        if marketVM.lastPrice > 0 && realTimeVM.isSocketConnected { return .canli }\n        switch YedekFiyat.rozet(", "R"),
    ("M15 rozete tazelik verilmez", PRO, "fiyatTaze: marketVM.fiyatTaze,", "fiyatTaze: marketVM.lastPrice > 0,", "R"),
    ("M16 tazelik saati dinlenmez", VM, "        PriceStore.shared.tazelikTiki\n            .sink { [weak self] _ in\n                self?.tazelikYaz()\n                self?.acilisYasiniYokla()\n            }\n            .store(in: &listenerCancellables)\n", "", "R"),
    ("M17 applyYedek kapısız", DEP, "                guard YedekFiyat.yazar(o, sonCanliAn: canliAn[sym], sonFiyatAn: fiyatAn[sym], simdi: simdi) else { continue }\n", "", "R"),
    ("M18 yedek anı yerel saatten (asOf değil)", DEP, "                fiyatAn[sym] = o.asOf / 1000\n", "                fiyatAn[sym] = simdi\n", "R"),
    ("M19 WS fiyat anı yazılmaz", DEP, "                    self.fiyatAn[base] = simdi\n", "", "R"),
    ("M20 coin eşiği kaydedilmez", DEP, "                esikMs[sym] = o.tazeMs\n", "", "R"),
    ("M21 yanıt modeli olcum çözmez", SRV, "    let olcum: [String: YedekFiyat.Olcum]?\n", "", "R"),
    # V1
    ("M22 YedekFiyat yok", YED, None, None, "V1"),
]

KONTROLLER = [
    ("K1 yorumda eski rozet kuralı", PRO, "        switch YedekFiyat.rozet(",
     "        // eski: if marketVM.lastPrice > 0 && realTimeVM.isSocketConnected { return .canli }\n        switch YedekFiyat.rozet("),
    ("K2 yorumda getTickers fiyat yazımı (tick içinde)", YOK, "                PriceStore.shared.applyYedek(olcum)\n",
     "                // eskiden: MarketService.shared.getTickers(bearerToken:) → store.applyBatch\n                PriceStore.shared.applyYedek(olcum)\n"),
]


def kos(kok: Path) -> int:
    env = dict(os.environ, SK_X227_KOK=str(kok))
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
    s = p.read_text(encoding="utf-8")
    if s.count(eski) != 1:
        return False
    p.write_text(s.replace(eski, yeni), encoding="utf-8")
    return True


def main() -> int:
    ok, toplam = 0, len(MUTANTLAR) + len(KONTROLLER) + 1
    with tempfile.TemporaryDirectory(prefix="x227-mut-") as t:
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
    print(f"{'✅' if ok == toplam else '🔴'} x227_yedek_fiyat mutasyon {ok}/{toplam}")
    return 0 if ok == toplam else 1


raise SystemExit(main())
