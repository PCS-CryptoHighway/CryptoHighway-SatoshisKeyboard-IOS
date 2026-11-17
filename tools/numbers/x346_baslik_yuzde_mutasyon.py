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
PRO_EKRAN = "CryptoHighway/View/Main/Terminal/CryptoView.swift"
MANIP = "CryptoHighway/SK/Ekranlar/Manipulation/SKManipPiyasaKarti.swift"
BILET = "CryptoHighway/SK/Ekranlar/Manipulation/SKManipBileti.swift"
TPSL = "CryptoHighway/Components/CryptoMarket/TpSlPosition.swift"
CANLI_FIYAT = "CryptoHighway/Components/Common/LivePriceText.swift"
EMIR = "CryptoHighway/NewComponents/Terminal/LongShortSheet/LongShortSheet.swift"
LIMIT = "CryptoHighway/Components/CryptoMarket/LeverageLimitMarket.swift"
GERCEK_ZAMAN = "CryptoHighway/ViewModel/RealTimeViewModel.swift"
YENI_OKUYUCU = "CryptoHighway/Components/CryptoMarket/X346MutantBaslik.swift"

OKUYUCU = '''import SwiftUI
struct X346MutantBaslik: View {
    @EnvironmentObject var marketVM: MarketViewModel
    var body: some View { Text(formattedPnl(marketVM.dayChangePct, dil: AppLocale.paraDili)) }
}
'''

OKUYUCU_SIFIR = '''import SwiftUI
struct X352MutantYuzde: View {
    let oran: Double?
    var body: some View { Text(verbatim: SKPiyasaBicim.oranYuzde(oran ?? 0, dil: AppLocale.paraDili)) }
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
    ("M14 sembol değişince ticker bayrağı kalır", MVM, "        tickerYuzdeGeldi = false\n        tickerTutarGeldi = false\n        cgReferans = nil\n",
     "        tickerTutarGeldi = false\n        cgReferans = nil\n", "Z"),
    ("M15 Pro liste bilinmeyeni \"0\" yazar", MVM, 'ticker.priceChangePercentage24h.map { String($0) } ?? "",',
     "String(ticker.priceChangePercentage24h ?? 0),", "S"),
    ("M16 Pro liste satırı .nan'ı yeşil çizer", SATIR,
     "yuzde24.isFinite ? skYonRengi(SKSayi.yuzdeYonu(yuzde24, hane: 2), kar: Color.rdlKazancCH, zarar: Color.rdlZararCH) : Color.rdlSoluk",
     "skYonRengi(SKSayi.yuzdeYonu(yuzde24, hane: 2), kar: Color.rdlKazancCH, zarar: Color.rdlZararCH)", "S"),
    ("M17 istatistik 1 sa bilinmeyeni 0", STATVM, "self.change1h = ticker.priceChangePercentage1h\n",
     "self.change1h = ticker.priceChangePercentage1h ?? 0\n", "S"),
    ("M18 istatistik 6 sa 0 yazar", STATVM, "self.change6h = nil", "self.change6h = 0", "S"),
    ("M19 istatistik tipi Double", STATVM, "@Published var change24h: Double?\n", "@Published var change24h: Double = 0\n", "S"),
    ("M20 kart nil'i sıfır basar", STATKART, 'let metin = value.map { SKSayi.yuzde($0, dil: AppLocale.paraDili) } ?? "—"',
     "let metin = value.map { SKSayi.yuzde($0, dil: AppLocale.paraDili) } ?? SKSayi.yuzde(0, dil: AppLocale.paraDili)", "S"),
    ("M21 CoinDetail kapısız", DETAY, "marketVM.gun24Binance ? marketVM.dayChangePctBilinen : statsVM.change24h",
     "marketVM.gun24Binance ? marketVM.dayChangePct : statsVM.change24h", "S"),
    ("M22 CoinValue «—%» yön renginde", DEGER, ".foregroundStyle(yuzdeRengi)\n", ".foregroundStyle(Color.rdlKazancCH)\n", "S"),
    ("M23 ikinci kapısız ?? 0 yazarı", MVM, "self.day24High = ticker.high24h ?? 0",
     "self.day24High = ticker.high24h ?? 0; self.dayChangePct = ticker.priceChangePercentage24h ?? 0", "S"),
    # X353 — P: kartın kapıyı okuduğu satırlar
    ("M24 Pro kartı rengi kapıyı okumaz (fiyat 0 iken «—» yön renginde)", KART, "        guard yuzdeBilinen else { return .rdlSoluk }\n", "", "P"),
    ("M25 Pro kartı kapısı fiyata bakmaz", KART, "{ degisimBilinen && price > 0 }", "{ degisimBilinen }", "P"),
    ("M26 Pro kartı metni kapısız", KART, 'guard yuzdeBilinen else { return "—" }', 'guard price > 0 else { return "—" }', "P"),
    # X381 · Onay 292 Kalem 1 (HÜKÜM A): ters çevrildi — sıfırı yön renginde (camgöbeği) basan eski hâl artık kusur.
    ("M27 sıfır görünen yüzde camgöbeği (X353 hâli)", KART, "return skYonRengi(SKSayi.yuzdeYonu(dayChangePct), kar: Color.brandCyan, zarar: Color.brandRed.opacity(0.85))",
     "return dayChangePct < 0 ? Color.brandRed.opacity(0.85) : Color.brandCyan", "P"),
    # X353 — Z: sembol değişimi
    ("M28 fiyat eski coinde kalır (X353 kusuru)", MVM, "        if lastPrice != g.fiyat { lastPrice = g.fiyat }\n", "", "Z"),
    ("M29 saf işleve eski fiyat verilir", MVM, "sembolGecisi(depoFiyati: depo.tickers[yeni]?.price,", "sembolGecisi(depoFiyati: depo.tickers[yeni]?.price ?? lastPrice,", "Z"),
    ("M30 start semboleGec çağırmaz", MVM, "        if self.symbol != cleanSymbol { self.semboleGec(cleanSymbol) }\n", "", "Z"),
    ("M31 fiyat çekilir ama bağlanmaz", MVM, "        if gun24Binance != g.binance { gun24Binance = g.binance }\n        degisimiCanliyaBagla()\n",
     "        if gun24Binance != g.binance { gun24Binance = g.binance }\n", "Z"),
    ("M32 eski coinin 24 sa yükseği kalır", MVM, "        if day24High != 0 { day24High = 0 }\n", "", "Z"),
    ("M33 eski coinin referansı kalır", MVM, "        gun24Referans = g.referans\n", "", "Z"),
    ("M59 depodaki yüzde yerine eski yüzde kalır", MVM, "        depodanYuzde = g.depodanYuzde\n", "", "Z"),
    ("M34 yeni fiyat yazarı (ticker fiyatı)", MVM, "self.day24Vol = ticker.totalVolume ?? 0", "self.day24Vol = ticker.totalVolume ?? 0; self.lastPrice = ticker.currentPrice", "Z"),
    ("M35 tutar kapısı hep açık", MVM, "gelenYuzdeVar: tickerTutarGeldi) ? dayChange : nil", "gelenYuzdeVar: true) ? dayChange : nil", "Z"),
    ("M36 ticker tutar bayrağı yazılmaz", MVM, "                    self.tickerTutarGeldi = ticker.priceChange24h != nil\n", "", "Z"),
    ("M37 CoinValue 0 = «—» (eski karışıklık)", DEGER, 'changePct.map { SKSayi.yuzde($0, dil: AppLocale.paraDili) } ?? "—" }',
     'changePct == 0 ? "—" : SKSayi.yuzde(changePct ?? 0, dil: AppLocale.paraDili) }', "Z"),
    ("M38 CoinValue tipi Double", DEGER, "    let changePct: Double?\n", "    let changePct: Double\n", "Z"),
    ("M39 Pro CoinValue yüzdesi kapısız", PRO_EKRAN, "changePct: marketVM.dayChangePctBilinen,", "changePct: marketVM.dayChangePct,", "Z"),
    ("M40 CoinDetail tutarı kapısız", DETAY, ": marketVM.dayChangeTutarBilinen,", ": marketVM.dayChange,", "Z"),
    # X351 — K: istatistik kartı
    ("M41 alış oranı varsayılan 0.5", STATVM, "@Published var buyRatio: Double?\n", "@Published var buyRatio: Double? = 0.5\n", "K"),
    ("M42 5 dk hacme 0 yazılır", STATVM, "                    self.change5m = nil\n", "                    self.change5m = nil\n                    self.vol5m = 0\n", "K"),
    ("M43 kart hacmi sıfır basar", STATKART, 'Text(vol5m.map(formatShort) ?? "—")', "Text(formatShort(vol5m ?? 0))", "K"),
    ("M44 kart net hacmi sıfır basar", STATKART, 'Text(netVol.map(formatShort) ?? "—")', "Text(formatShort(netVol ?? 0))", "K"),
    ("M45 kart işlem adedini sıfır basar", STATKART, 'Text(travers24h.map(formatCount) ?? "—")', "Text(formatCount(travers24h ?? 0))", "K"),
    ("M46 oran çubuğu yarı dolu basar", STATKART, '(ratio.map { SKSayi.sayi($0 * 100, hane: 1, dil: AppLocale.paraDili) + "% " } ?? "— ")',
     '(SKSayi.sayi((ratio ?? 0.5) * 100, hane: 1, dil: AppLocale.paraDili) + "% ")', "K"),
    ("M47 bilinmeyen oran yön renginde", STATKART, "ratio == nil ? Color.rdlSoluk : (isBuy ? Color.rdlKazancCH : Color.rdlZararCH)",
     "(isBuy ? Color.rdlKazancCH : Color.rdlZararCH)", "K"),
    ("M48 bilinmeyen hacim yeşil", STATKART,
     "    private func changeColor(_ value: Double?) -> Color {\n        skYonRengi(value.map { skGovdeYonu(formatShort($0)) } ?? 0, kar: Color.rdlKazancCH, zarar: Color.rdlZararCH)",
     "    private func changeColor(_ value: Double?) -> Color {\n        (value ?? 0) >= 0 ? Color.rdlKazancCH : Color.rdlZararCH", "K"),
    ("M49 kart tipi Int", STATKART, "    let travers24h: Int?\n", "    let travers24h: Int\n", "K"),
    # X352 — M: aynı kalıp
    ("M50 Manipülasyon 5 dk «0%» (eski kusur)", MANIP, 'detay.map { SKPiyasaBicim.oranYuzde($0.change5m, dil: AppLocale.paraDili) } ?? "—"',
     "SKPiyasaBicim.oranYuzde(detay?.change5m ?? 0, dil: AppLocale.paraDili)", "M"),
    ("M51 Manipülasyon 5 dk rengi sıfırdan", MANIP, "detay.map { skPiyasaOranRengi($0.change5m) } ?? Color.rdlSoluk", "skPiyasaOranRengi(detay?.change5m ?? 0)", "M"),
    ("M52 bilet kapanış kârı sıfır basar", BILET, 'p.pnlUsd.map { SKStrikeBicim.isaretliDolar($0, dil: AppLocale.paraDili) } ?? "—"',
     "SKStrikeBicim.isaretliDolar(p.pnlUsd ?? 0, dil: AppLocale.paraDili)", "M"),
    ("M53 bilet açık kârı sıfır basar", BILET, "let pnl = p.unrealizedUsd   //", "let pnl: Double? = p.unrealizedUsd ?? 0   //", "M"),
    ("M54 TP/SL odası sıfır basar", TPSL, 'guard let pct = band.stopLossRoomPct else { return "—" }', "let pct = band.stopLossRoomPct ?? 0", "M"),
    ("M55 Pro liste hacmi «0» basar", SATIR, 'ticker.quoteVolume.isEmpty ? "—" : formatToShortNumber(', "formatToShortNumber(", "M"),
    ("M56 Pro liste hacmine 0 yazılır", MVM, 'quoteVolume: ticker.totalVolume.map { String($0) } ?? ""', "quoteVolume: String(ticker.totalVolume ?? 0)", "M"),
    ("M57 canlı fiyat «$0,00» basar", CANLI_FIYAT, "if let price = data?.price, price > 0 {", "let price = data?.price ?? 0\n        if price >= 0 {", "M"),
    ("M58 yeni yüzde ?? 0 okuyucusu", None, None, OKUYUCU_SIFIR, "M"),
    ("M60 emir sayfası fiyat satırı «$0.00»", EMIR, 'Text(marketVM.lastPrice > 0 ? "$\\(formattedPrice(marketVM.lastPrice, dil: AppLocale.paraDili))" : "—")',
     'Text("$\\(formattedPrice(marketVM.lastPrice, dil: AppLocale.paraDili))")', "M"),
    ("M61 limit yer tutucusu «0.00»", LIMIT, 'marketVM.lastPrice > 0 ? formattedPrice(marketVM.lastPrice, dil: AppLocale.paraDili) : "—",',
     '"\\(formattedPrice(marketVM.lastPrice, dil: AppLocale.paraDili))",', "M"),
    ("M62 uPnL kapısı hep açık", GERCEK_ZAMAN, "let bilinen = sonEquity != nil\n", "let bilinen = true\n", "M"),
    ("M63 uPnL çubuğu kapıyı okumaz", PRO_EKRAN, 'let pnlString = !bilinen ? "—"\n            : (pnl > 0', 'let pnlString = false ? "—"\n            : (pnl > 0', "M"),
    ("M64 uPnL «—» yön renginde", PRO_EKRAN, "let pnlColor: Color = !bilinen || yon == 0 ? Color.rdlSoluk :", "let pnlColor: Color = yon == 0 ? Color.rdlSoluk :", "M"),
    ("M65 ikinci uPnL kapı yazarı", GERCEK_ZAMAN, "        let pnl = sonEquity?.unrealizedPnl ?? 0\n", "        let pnl = sonEquity?.unrealizedPnl ?? 0\n        unrealizedPnlBilinen = true\n", "M"),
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
