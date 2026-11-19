#!/usr/bin/env python3
"""X358 · X359 · X360 + yüzde denetimi kalanları — mutasyon koşusu (2026-11-17) · tools/numbers/x358_piyasa_kalan_guard.py

Nöbetin okuduğu Swift ağacının GEÇİCİ kopyası bozulur; nöbet `SK_X358_KOK=<kopya>` ile koşar ve beklenen yasayla KIRMIZI
olmalı. B / E mutantlarının bir kısmı SAF kaynağı bozar: kırmızı swiftc altında KOŞAN vakadan gelir. KONTROL yeşil kalır.
Depoya YAZILMAZ. Bu dosya nöbet değildir: kuyruğu `raise SystemExit`.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

KOK = Path(__file__).resolve().parents[2]
NOBET = KOK / "tools/numbers/x358_piyasa_kalan_guard.py"
A = "CryptoHighway/"
LIMIT = A + "Components/CryptoMarket/LeverageLimitMarket.swift"
KONTROL = A + "Components/Market/MarketBottomControls.swift"
EMIR = A + "NewComponents/Terminal/LongShortSheet/LongShortSheet.swift"
MARKET = A + "View/Main/Market/Market.swift"
BOLUM = A + "Components/Market/MarketChartSection.swift"
LISTE = A + "Components/CryptoMarket/Positions/PositionsList.swift"
SAF = A + "NewComponents/Crypto/SK24SaatDegisim.swift"
MVM = A + "ViewModel/MarketViewModel.swift"
CUZDAN = A + "View/Main/Profile/ProfileSubViews/Wallet.swift"
PRO = A + "View/Main/Terminal/CryptoView.swift"
EKSEN = A + "NewComponents/Crypto/SKGrafikEksenBicimi.swift"
GRAFIK = A + "NewComponents/Crypto/TradingChart.swift"
EN = A + "Localization/en.lproj/Localizable.strings"
TR = A + "Localization/tr.lproj/Localizable.strings"
SES = A + "Components/CryptoMarket/SK24SaatSesEtiketi.swift"

MUTANTLAR = [
    # K — klavye hâli
    ("M1 önbellek boşken de «bilinen» (X358 kusuru)", LIMIT, "private var klavyeHaliBilinen: Bool { !lfaVM.badgeSlots.isEmpty }",
     "private var klavyeHaliBilinen: Bool { true }", "K"),
    ("M2 bilinmeyen hâl zarar kırmızısında", LIMIT, "        guard klavyeHaliBilinen else { return Color.rdlSoluk }   // X358: bilinmeyen hâl yön rengi almaz\n", "", "K"),
    ("M3 bilinmeyen hâl «KLAVYE YOK» der", LIMIT, "SKYuzeyDurumu(metin: klavyeBilinmeyenMetni)", 'Text(AppLocale.t("market.leverage.noKeyboard"))', "K"),
    ("M4 bilinmeyen hâlde tuşlar soluk", KONTROL, ".opacity(klavyeYok || klavyeHatali ? 0.4 : 1.0)", ".opacity(!lfaVM.isKeyboardEquipped ? 0.4 : 1.0)", "K"),
    ("M5 kuşan bağlantısı bilinmeyende görünür", KONTROL, "            if klavyeYok {\n", "            if !lfaVM.isKeyboardEquipped {\n", "K"),
    ("M6 «yok» önbellek boşken de doğru", KONTROL, "private var klavyeYok: Bool { !lfaVM.badgeSlots.isEmpty && !lfaVM.isKeyboardEquipped }",
     "private var klavyeYok: Bool { !lfaVM.isKeyboardEquipped }", "K"),
    ("M7 emir sayfası önbellek boşken «klavye yok» kartı", EMIR, "        !lfaVM.badgeSlots.isEmpty && !lfaVM.isKeyboardEquipped\n    }\n",
     "        !lfaVM.isKeyboardEquipped\n    }\n", "K"),
    ("M43 düşen istekte tuşlar parlak (tur 13 § 8)", KONTROL, ".opacity(klavyeYok || klavyeHatali ? 0.4 : 1.0)", ".opacity(klavyeYok ? 0.4 : 1.0)", "K"),
    ("M44 yeniden deneme yok", KONTROL, "                    lfaVM.fetchAllBadgeSlots()\n                    deneme += 1\n", "                    deneme += 1\n", "K"),
    ("M45 geri çekilme yok (sabit 1 sn — fırtına)", KONTROL, "IstekGeriCekilme.gecikme(deneme: deneme, sinirli: false, rastgele: Double.random(in: 0...1))", "1.0", "K"),
    ("M46 uçan istek varken de ister", KONTROL, "if lfaVM.badgeSlotsHali != nil, !lfaVM.badgeSlotsUcuyor {", "if lfaVM.badgeSlotsHali != nil {", "K"),
    ("M54 kalıcı hâlde de dener (hesap / kapalı)", KONTROL, "                if lfaVM.badgeSlotsHali == .hesap || lfaVM.badgeSlotsHali == .kapali { return }\n", "", "K"),
    ("M55 uçuş bayrağı kapanmaz", A + "ViewModel/LFAViewModel.swift", "                self?.badgeSlotsUcuyor = false\n", "", "K"),
    ("M47 Piyasa yoklaması görünürlüğe bağlı değil (tur 13 § 1)", MARKET, '        marketVM.ekranGorunur("piyasa", true)\n', "", "P"),
    ("M48 yoklama yalnız grafik isteğiyle (tur 13 § 1)", MVM, "guard isStarted || yoklamaGorunurlugu.acik else { return }", "guard isStarted else { return }", "P"),
    ("M49 görünürlük kapanmaz (swiftc)", SAF, "if gorunur { ekranlar.insert(ekran) } else { ekranlar.remove(ekran) }", "if gorunur { ekranlar.insert(ekran) }", "V"),
    ("M50 PnL boşaltma sahipsiz (tur 13 § 2, swiftc)", A + "Service/RealTime/SKPnlAbonelikSahibi.swift", "guard sahip == isteyen else { return false }", "", "U"),
    ("M51 boşaltma iki sıçrama (tur 13 § 2)", A + "Service/RealTime/RealTimeService.swift", "self.pnlAboneligiYaz(ids, sahip: sahip)   // X359: tek sıçrama",
     "self.subscribePnl(positionIds: ids, sahip: sahip)", "U"),
    ("M52 liste sahipsiz boşaltır", LISTE, "RealTimeCenter.shared.service.pnlAboneliginiBirak(sahip: pnlSahibi)", "RealTimeCenter.shared.service.updatePnlPositions([])", "U"),
    ("M53 çapa blok yorumla geçer (tur 13 § 10)", MARKET, '        marketVM.ekranGorunur("piyasa", true)\n', '        /* marketVM.ekranGorunur("piyasa", true) */\n', "P"),
    ("M58 aralık etiketi yeniden literal (TR'de İngilizce, tur 13 delta § 7)", A + "View/Main/Pro/CoinStatsCard.swift",
     'changeItem(label: AppLocale.t("coin.stats.change1h"), value: change1h, kalici: degisimKaynaksiz)', 'changeItem(label: "1h", value: change1h, kalici: degisimKaynaksiz)', "S"),
    ("M59 TR etiket büyük harf (rol kuralı)", A + "Localization/tr.lproj/Localizable.strings", '"coin.stats.change6h" = "6sa";', '"coin.stats.change6h" = "6SA";', "S"),
    ("M60 arka planda da yeniden ister (tur 13 delta § 4)", KONTROL, "                guard UIApplication.shared.applicationState == .active else { continue }\n", "", "K"),
    ("M61 dönüşte sembol denetimi yok (tur 13 delta D1)", MARKET, "        if kademeBasladi, SKPiyasaSembolu.donusteBaslar(", "        if false, SKPiyasaSembolu.donusteBaslar(", "P"),
    ("M62 dönüşte Pro sembolüyle başlar", MARKET, 'marketVM.start(symbol: "\\(vm.selectedSymbol)USDT", interval: vm.selectedTime, sahip: "piyasa")',
     'marketVM.start(symbol: "\\(marketVM.sembol)USDT", interval: vm.selectedTime, sahip: "piyasa")', "P"),
    ("M63 sembol karşılaştırması eksiz değil (swiftc)", SAF, "static func donusteBaslar(model: String, ekran: String) -> Bool { temiz(model) != temiz(ekran) }",
     "static func donusteBaslar(model: String, ekran: String) -> Bool { model != ekran }", "D"),
    ("M64 her zaman yeniden başlar (gereksiz istek, swiftc)", SAF, "{ temiz(model) != temiz(ekran) }", "{ true }", "D"),
    # P — Piyasa sahibi
    ("M8 Piyasa kapanınca kesmez (tur 10 delta 2)", MARKET, '        marketVM.stop(sahip: "piyasa")\n', "", "P"),
    ("M9 Piyasa çıplak stop (Pro isteğini keser)", MARKET, 'marketVM.stop(sahip: "piyasa")', "marketVM.stop()", "P"),
    ("M10 Piyasa bölümü sahipsiz kurulur", MARKET, ',\n                    // X354 sahiplik yolu: ekrandan çıkınca yalnız kendi isteğini keser (`handleOnDisappear`)\n                    sahip: "piyasa"\n', "\n", "P"),
    ("M11 bölüm sahibi iletmez", BOLUM, "            forceRefresh: true,\n            sahip: sahip\n", "            forceRefresh: true\n", "P"),
    # U — PnL temizliği
    ("M12 Piyasa sahipsiz boşaltmayı geri getirir (X359)", MARKET, '        marketVM.ekranGorunur("piyasa", false)',
     '        marketVM.ekranGorunur("piyasa", false)\n        RealTimeCenter.shared.service.updatePnlPositions([])', "U"),
    ("M13 liste aboneliği sahipsiz yazar", LISTE, "RealTimeCenter.shared.subscribePnl(positionIds: ids, sahip: pnlSahibi)",
     "RealTimeCenter.shared.subscribePnl(positionIds: ids)", "U"),
    # B — bırakılan açılış
    ("M14 bırakınca referans canlı fiyattan (swiftc)", SAF, "sembolGecisi(depoFiyati: canli, depoAcilisi: nil, depoYuzdesi: depoYuzdesi)",
     "sembolGecisi(depoFiyati: canli, depoAcilisi: canli, depoYuzdesi: depoYuzdesi)", "B"),
    ("M15 bırakınca depo yüzdesi süzülmez (NaN)", SAF, "        sembolGecisi(depoFiyati: canli, depoAcilisi: nil, depoYuzdesi: depoYuzdesi)\n",
     "        SembolGecisi(fiyat: canli, referans: nil, depodanYuzde: depoYuzdesi)\n", "B"),
    ("M16 başlık kendi yaşlanan CoinGecko referansına düşer (tur 10 delta 1)", MVM, "        gun24Referans = b.referans\n", "        gun24Referans = cgReferans\n", "B"),
    ("M17 başlık depodaki yüzdeyi okumaz", MVM, "acilisBirakilinca(canli: lastPrice, depoYuzdesi: PriceStore.shared.tickers[symbol]?.changePercent)",
     "acilisBirakilinca(canli: lastPrice, depoYuzdesi: nil)", "B"),
    # F — emir fiyatı
    ("M18 fiyat «—» iken gönderilir (tur 10 delta 4)", EMIR, "            .disabled(marketFiyatBekleniyor)\n", "", "F"),
    ("M38 LIMIT de kapanır (tur 13 § 4)", EMIR, "selectedOrderType == .market && !fiyatBilinen", "!fiyatBilinen", "F"),
    ("M39 kapalı tuş konuşmaz", EMIR, "            if marketFiyatBekleniyor {\n", "            if false {\n", "F"),
    ("M40 Piyasa Short / Long fiyatsız MARKET yollar", KONTROL, "yonKapali: fiyatBekleniyor", "yonKapali: false", "F"),
    ("M56 fiyat kapısı Harvest'i de kapatır (tur 13 delta § 3)", KONTROL, ".disabled(isLoading || klavyeYok || klavyeBilinmiyor)",
     ".disabled(isLoading || klavyeYok || klavyeBilinmiyor || fiyatBekleniyor)", "F"),
    ("M57 Long kapısız", A + "Components/CryptoMarket/ActionButton.swift", "                        .frame(maxWidth: .infinity, alignment: .trailing)\n                }\n                .disabled(yonKapali)\n",
     "                        .frame(maxWidth: .infinity, alignment: .trailing)\n                }\n", "F"),
    ("M41 Piyasa fiyat kapısı beslenmez", MARKET, "fiyatBilinen: marketVM.lastPrice > 0,", "fiyatBilinen: true,", "F"),
    ("M19 fiyat kapısı hep açık", EMIR, "private var fiyatBilinen: Bool { marketVM.lastPrice > 0 }", "private var fiyatBilinen: Bool { true }", "F"),
    # W — uPnL
    ("M20 cüzdan kartı bilinmeyeni «$0,00» basar (tur 10 delta 5)", CUZDAN, '                let pnlString = !bilinen ? "—"\n                    : (pnl > 0',
     "                let pnlString = (pnl > 0", "W"),
    ("M21 Pro realize sayfası rengi kapısız", "CryptoHighway/View/Main/Terminal/SKKapatOnaySayfasi.swift", "        let pnlColor: Color = !bilinen || yon == 0 ? Color.rdlSoluk : (yon > 0 ? Color.rdlKazancCH : Color.rdlZararCH)",
     "        let pnlColor: Color = yon == 0 ? Color.rdlSoluk : (yon > 0 ? Color.rdlKazancCH : Color.rdlZararCH)", "W"),
    # X381: cüzdan rengi tek kuraldan (`skYonRengi`); mutant ham tutara döner.
    ("M42 cüzdan rengi ham tutardan («$0.00» kırmızı, tur 13 § 5)", CUZDAN, "!bilinen ? Color.rdlSoluk : skYonRengi(yon, kar: Color.rdlKazancCH, zarar: Color.rdlZararCH)",
     "!bilinen || pnl == 0 ? Color.rdlSoluk : (pnl >= 0 ? Color.rdlKazancCH : Color.rdlZararCH)", "W"),
    ("M42b cüzdan bilinmeyeni yön renginde (kapı kalktı)", CUZDAN, "!bilinen ? Color.rdlSoluk : skYonRengi(yon, kar: Color.rdlKazancCH, zarar: Color.rdlZararCH)",
     "skYonRengi(yon, kar: Color.rdlKazancCH, zarar: Color.rdlZararCH)", "W"),
    ("M42c cüzdan tek kuraldan kopar (Pro çubuğunun yerel üçlüsü)", CUZDAN, "!bilinen ? Color.rdlSoluk : skYonRengi(yon, kar: Color.rdlKazancCH, zarar: Color.rdlZararCH)",
     "!bilinen || yon == 0 ? Color.rdlSoluk : (yon > 0 ? Color.rdlKazancCH : Color.rdlZararCH)", "W"),
    # E — eksen
    ("M22 saat döngüsü sabit değil (12 saatlik bölge «09:34», swiftc)", EKSEN, "        c.hourCycle = .zeroToTwentyThree\n", "", "E"),
    ("M23 gün + ay yerelsiz (cihaz dili, swiftc)", EKSEN, "Date.FormatStyle.dateTime.day().month(.abbreviated).locale(yerel(kimlik))", "Date.FormatStyle.dateTime.day().month(.abbreviated)", "E"),
    ("M24 eksen kimliği TradingChart'tan ayrışır (en-GB «16 Nov», swiftc)", GRAFIK, 'dil == .tr ? "tr-TR" : "en-US"', 'dil == .tr ? "tr-TR" : "en-GB"', "E"),
    ("M33 eksen etiketi Text(_:format:) (cihaz yereli ezer — cihazda ölçüldü)", A + "Components/CryptoMarket/CandleStickGraph.swift",
     "AxisValueLabel { Text(verbatim: xLabelFormat.format(d)).fixedSize() }", "AxisValueLabel { Text(d, format: xLabelFormat) }", "E"),
    ("M34 inceleme notu cihaz biçiminde", A + "Components/CryptoMarket/CandleStickGraph.swift",
     "Text(verbatim: SKGrafikEksenBicimi.notTarihi(SKEksenJS.yerel(AppLocale.paraDili)).format(h.day))",
     "Text(h.day, format: .dateTime.day().month(.twoDigits).year())", "E"),
    ("M35 not tarihi yerelsiz (swiftc)", EKSEN, "Date.FormatStyle.dateTime.day().month(.twoDigits).year().locale(yerel(kimlik))",
     "Date.FormatStyle.dateTime.day().month(.twoDigits).year()", "E"),
    # S — ses etiketi
    ("M25 EN baytı Onay dışı", EN, '"market.change24h.waiting.a11y" = "Waiting for 24h change";', '"market.change24h.waiting.a11y" = "Waiting for the 24h change";', "S"),
    ("M26 TR baytı Onay dışı", TR, '"market.change24h.waiting.a11y" = "24 saatlik değişim bekleniyor";', '"market.change24h.waiting.a11y" = "24 sa değişim bekleniyor";', "S"),
    ("M27 eşya bağlamı (kalıcı) etiket alır", A + "View/Main/Pro/CoinDetailView.swift", "yuzdeBekleniyor: !isItemContext", "yuzdeBekleniyor: true", "S"),
    ("M36 eşya bağlamı «24sa» kalıcı «—»su etiket alır (tur 13 § 7)", A + "View/Main/Pro/CoinDetailView.swift", "degisim24Bekleniyor: !isItemContext", "degisim24Bekleniyor: true", "S"),
    ("M37 eşya bağlamı başka coinin yüzdesi (tur 13 § 7)", A + "View/Main/Pro/CoinDetailView.swift", "change24h: isItemContext ? nil : (marketVM.gun24Binance ? marketVM.dayChangePctBilinen : statsVM.change24h)",
     "change24h: marketVM.gun24Binance ? marketVM.dayChangePctBilinen : statsVM.change24h", "S"),
    ("M28 CoinStatsCard 5m (kaynaksız) etiket alır", A + "View/Main/Pro/CoinStatsCard.swift", 'changeItem(label: AppLocale.t("coin.stats.change5m"), value: change5m, kalici: true)',
     'changeItem(label: AppLocale.t("coin.stats.change5m"), value: change5m, bekleyenSes: true, kalici: true)', "S"),
    ("M29 tutar + yüzde iki etiket", A + "NewComponents/Crypto/CoinValue.swift", "                        .accessibilityHidden(change == nil && (yuzdeKalici || (changePct == nil && yuzdeBekleniyor)))\n", "", "S"),
    ("M30 Pro başlık kartı etiketi yanlış kapı", A + "NewComponents/Crypto/ProCoinCard.swift", ".sk24SaatSesi(changeText, bekleniyor: !yuzdeBilinen)",
     ".sk24SaatSesi(changeText, bekleniyor: false)", "S"),
    ("M31 yardımcı bekleyen hâlde anahtarı vermez", SES, 'bekleniyor ? Text(AppLocale.t("market.change24h.waiting.a11y")) : Text(verbatim: gorunen)',
     'Text(verbatim: gorunen)', "S"),
    ("M32 liste satırı yüzdesi etiketsiz", A + "View/Main/Pro/CryptoTickerRow.swift",
     "                    .sk24SaatSesi(SKSayi.yuzde(yuzde24, dil: AppLocale.paraDili, hane: 2), bekleniyor: !yuzde24.isFinite)\n", "", "S"),
    ("KONTROL yorum satırı", SAF, "// MARK: - X358 · bırakılan açılış", "// MARK: - X358 · bırakılan açılış (kontrol)", None),
]


def kos(kok: Path) -> tuple[int, str]:
    env = dict(os.environ, SK_X358_KOK=str(kok))
    p = subprocess.run([sys.executable, str(NOBET)], capture_output=True, text=True, env=env, timeout=600)
    return p.returncode, p.stdout.strip()


def secili(dizin: str, adlar: list[str]) -> list[str]:
    return [a for a in adlar if not os.path.isdir(os.path.join(dizin, a)) and not a.endswith((".swift", ".strings"))]


def main() -> int:
    tamam = 0
    with tempfile.TemporaryDirectory(prefix="sk-x358-mut-") as d:
        kopya = Path(d)
        shutil.copytree(KOK / "CryptoHighway", kopya / "CryptoHighway", ignore=secili)
        k, c = kos(kopya)
        print(f"M0 temiz kopya exit={k}  {c.splitlines()[-1][:110] if c else ''}")
        if k != 0:
            print(c)
            return 1
        for ad, dosya, eski, yeni, beklenen in MUTANTLAR:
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
