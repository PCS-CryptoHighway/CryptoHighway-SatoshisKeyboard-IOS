#!/usr/bin/env python3
"""X346 BAŞLIK YÜZDESİ — mutasyon koşusu (2026-11-16) · tools/numbers/x346_baslik_yuzde_guard.py

Nöbetin okuduğu Swift ağacının GEÇİCİ kopyası bozulur; nöbet `SK_X346_KOK=<kopya>` ile koşar ve beklenen yasayla
KIRMIZI olmalı. KONTROL yeşil kalır. Depoya YAZILMAZ. Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x346_baslik_yuzde_guard.py"
MARKET = "CryptoHighway/View/Main/Market/Market.swift"
EYLEM = "CryptoHighway/Components/CryptoMarket/CoinAction.swift"
KART = "CryptoHighway/NewComponents/Crypto/ProCoinCard.swift"
PRO = "CryptoHighway/View/Main/Pro/ProView.swift"
MVM = "CryptoHighway/ViewModel/MarketViewModel.swift"
DEGISIM = "CryptoHighway/NewComponents/Crypto/SK24SaatDegisim.swift"
STATVM = "CryptoHighway/ViewModel/CoinStatsViewModel.swift"
STATKART = "CryptoHighway/View/Main/Pro/CoinStatsCard.swift"
DETAY = "CryptoHighway/View/Main/Pro/CoinDetailView.swift"
SATIR = "CryptoHighway/View/Main/Pro/CryptoTickerRow.swift"
DEGER = "CryptoHighway/NewComponents/Crypto/CoinValue.swift"
YENI_OKUYUCU = "CryptoHighway/Components/CryptoMarket/X346MutantBaslik.swift"

OKUYUCU = '''import SwiftUI
struct X346MutantBaslik: View {
    @EnvironmentObject var marketVM: MarketViewModel
    var body: some View { Text(formattedPnl(marketVM.dayChangePct, dil: AppLocale.paraDili)) }
}
'''

MUTANTLAR = [
    ("M1 başlık kapısız (eski kusur)", MARKET,
     'pnl: marketVM.dayChangePctBilinen.map { formattedPnl($0, dil: AppLocale.paraDili) } ?? "—",',
     "pnl: formattedPnl(marketVM.dayChangePct, dil: AppLocale.paraDili),", "B"),
    ("M2 başlık bilinmeyende sıfır basar", MARKET, '{ formattedPnl($0, dil: AppLocale.paraDili) } ?? "—"',
     "{ formattedPnl($0, dil: AppLocale.paraDili) } ?? formattedPnl(0, dil: AppLocale.paraDili)", "B"),
    ("M3 «—» yeşil", EYLEM, 'pnl == "—" ? Color.rdlSoluk : ', "", "B"),
    ("M4 metin doğrudan yön rengi", EYLEM, ".foregroundStyle(pnlRengi)\n",
     '.foregroundStyle(pnl.hasPrefix("-") ? Color.brandRed : Color.brandGreen)\n', "B"),
    ("M5 zemin yön rengi", EYLEM, ".foregroundStyle(pnlRengi.opacity(0.15))", ".foregroundStyle(Color.brandGreen.opacity(0.15))", "B"),
    ("M6 yeni kapısız başlık okuyucusu", None, None, OKUYUCU, "B"),
    ("M7 Pro kartı varsayılan true", KART, "    let degisimBilinen: Bool\n", "    var degisimBilinen: Bool = true\n", "P"),
    ("M8 ProView kapıyı vermez", PRO, "                        degisimBilinen: marketVM.dayChangeBilinen,", "", "P"),
    ("M9 kapı hep sayı döner", MVM, "{ dayChangeBilinen ? dayChangePct : nil }", "{ dayChangePct }", "P"),
    ("M10 bilinen ticker'ı yok sayar (hep true)", DEGISIM, "        return gelenYuzdeVar\n", "        return true\n", "Y"),
    ("M11 canlı fiyatsız türer", DEGISIM, "if let referans, referans.isFinite, referans > 0, canli.isFinite, canli > 0 { return true }",
     "if let referans, referans.isFinite, referans > 0 { return true }", "Y"),
    ("M12 bağlayıcı kapıyı yazmaz", MVM, "        if bilinen != dayChangeBilinen { dayChangeBilinen = bilinen }\n", "", "Y"),
    ("M13 ticker kapıyı doğrudan true yazar", MVM,
     "self.tickerYuzdeGeldi = ticker.priceChangePercentage24h != nil", "self.dayChangeBilinen = true", "Y"),
    ("M14 sembol değişince ticker bayrağı kalır", MVM, "; self.tickerYuzdeGeldi = false", "", "Y"),
    ("M15 Pro liste bilinmeyeni \"0\" yazar", MVM, 'ticker.priceChangePercentage24h.map { String($0) } ?? "",',
     "String(ticker.priceChangePercentage24h ?? 0),", "S"),
    ("M16 Pro liste satırı .nan'ı yeşil çizer", SATIR,
     "yuzde24.isFinite ? (isPositive ? Color.green : Color.red) : Color.rdlSoluk", "isPositive ? Color.green : Color.red", "S"),
    ("M17 istatistik 1 sa bilinmeyeni 0", STATVM, "self.change1h = ticker.priceChangePercentage1h\n",
     "self.change1h = ticker.priceChangePercentage1h ?? 0\n", "S"),
    ("M18 istatistik 6 sa 0 yazar", STATVM, "self.change6h = nil", "self.change6h = 0", "S"),
    ("M19 istatistik tipi Double", STATVM, "@Published var change24h: Double?\n", "@Published var change24h: Double = 0\n", "S"),
    ("M20 kart nil'i sıfır basar", STATKART, '?? "—")', "?? SKSayi.yuzde(0, dil: AppLocale.paraDili))", "S"),
    ("M21 CoinDetail kapısız", DETAY, "marketVM.gun24Binance ? marketVM.dayChangePctBilinen : statsVM.change24h",
     "marketVM.gun24Binance ? marketVM.dayChangePct : statsVM.change24h", "S"),
    ("M22 CoinValue «—%» yön renginde", DEGER, ".foregroundStyle(yuzdeRengi)\n", ".foregroundStyle(changeColor)\n", "S"),
    ("M23 ikinci kapısız ?? 0 yazarı", MVM, "self.day24High = ticker.high24h ?? 0",
     "self.day24High = ticker.high24h ?? 0; self.dayChangePct = ticker.priceChangePercentage24h ?? 0", "S"),
    ("KONTROL yorum satırı", DEGISIM, "    /// X346 (KARAR 163 c+d): gösterilen yüzde GERÇEK mi",
     "    /// X346 · kontrol (KARAR 163 c+d): gösterilen yüzde GERÇEK mi", None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X346_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=600)
    return p.returncode, (p.stdout + p.stderr).strip()


def yalniz_swift(dizin: str, adlar: list[str]) -> list[str]:
    return [a for a in adlar if not os.path.isdir(os.path.join(dizin, a)) and not a.endswith(".swift")]


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-x346-mut-") as d:
        kopya = Path(d)
        shutil.copytree(KOK / "CryptoHighway", kopya / "CryptoHighway", ignore=yalniz_swift)
        k, c = kos(kopya)
        print(f"M0 temiz kopya exit={k}  {c.splitlines()[-1][:110] if c else ''}")
        if k != 0:
            print(c)
            return 1
        for ad, dosya, eski, yeni, beklenen in MUTANTLAR:
            if dosya is None:
                p = kopya / YENI_OKUYUCU
                p.write_text(yeni, encoding="utf-8")
                k, c = kos(kopya)
                p.unlink()
            else:
                p = kopya / dosya
                t = p.read_text(encoding="utf-8")
                if eski not in t:
                    print(f"🔴 {ad}: çapa yok ({dosya})")
                    continue
                p.write_text(t.replace(eski, yeni, 1), encoding="utf-8")
                k, c = kos(kopya)
                p.write_text(t, encoding="utf-8")
            son = c.splitlines()[-1][:100] if c else ""
            ok = (k == 0) if beklenen is None else (k != 0 and any(l.strip().startswith(beklenen + " ") for l in c.splitlines()))
            tamam += ok
            print(f"{'✅' if ok else '🔴'} {ad} → exit={k} {('(' + beklenen + ')') if beklenen else '(kontrol)'} {son}")
    print(f"TOPLAM {tamam}/{len(MUTANTLAR)}")
    return 0 if tamam == len(MUTANTLAR) else 1


if __name__ == "__main__":
    raise SystemExit(main())
