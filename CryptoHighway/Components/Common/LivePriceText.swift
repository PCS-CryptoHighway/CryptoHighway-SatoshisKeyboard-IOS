//
//  LivePriceText.swift
//  CryptoHighway
//
//  🗄 ÖLÜ AİLE MÜHÜRÜ (MÜHÜR 2026-08-22, kalem PK-compliance-09)
//     — CANLI ÇAĞRI SIFIR, kusur GERÇEK ama ULAŞILAMAZ.
//
//  KUSUR NEYDİ / NASIL GÖRÜNÜYORDU: bir denetim kalemi "SearchAndFavoritesSheet
//  CANLI BTC/ETH/SOL fiyatlarını çıplak `$` ile listeliyor ve hiçbir SIMULATED
//  işareti taşımıyor" dedi (Apple 3.1.5(a)) ve rozetin bu bileşene inmesini
//  istedi. Ölçüm iddianın gövdesini DOĞRULADI, YÜZEYİNİ çürüttü: rozet
//  gerçekten yok — ama "CANLI" yanlış. `LivePriceText(` TÜM ağaçta tam DÖRT
//  yerden çağrılıyor ve DÖRDÜ DE tek bir ÖLÜ köke iniyor:
//
//      FavoritesRowContainer  → SearchAndFavoritesSheet  → Market.swift:130
//      CoinAction             → MarketBottomControls     → Market.swift:74
//      SelectableTickerPicker → FavoritesCoinsAndSearch  → Market.swift:235
//      PriceLineChart         → MarketChartSection       → Market.swift:242
//
//  `Market(` ise tüm ağaçta TEK kez doğuyor: Market.swift'in KENDİ #Preview'ı.
//  O dosya 2026-08-14'ten beri `🗄 ÖLÜ YÜZEY MÜHÜRÜ — üretimde SIFIR çağrı`
//  taşıyor. Yani bu bileşeni bugün hiçbir oyuncu görmüyor: GEREK-0065 gereği
//  ulaşılamayan yoldaki kusur canlı ihlal değildir, ve ulaşılamayan kodu
//  kanıtsız değiştirmek bu programın kuralına aykırıdır — o yüzden rozet
//  BUGÜN EKLENMEDİ, gerçek MÜHÜRLENDİ (feedback_transform_dont_delete).
//
//  ⚠ DİRİLİŞ ŞARTI — Market.swift'in başındaki ÜÇ şarta DÖRDÜNCÜSÜ:
//  Market canlanmadan ÖNCE yukarıdaki dört yaprağın her biri KENDİ simüle
//  işaretini taşımalı. Emsal NewComponents/Crypto/CoinValue.swift: `$` fiyatın
//  bitişiğinde düz `Text("SIMULATED")` (anahtar gerekmez, ibare EN kalır).
//  🔴 "Host kapsıyor" varsayımı BURADA GEÇERSİZDİR: SearchAndFavoritesSheet bir
//  `.sheet`tir; Market'in `TradingDisclaimerFooter()`ı modalın ARKASINDA kalır,
//  oyuncu sheet açıkken onu göremez.
//
//  Bu mühür TAHMİN DEĞİL, ÖLÇÜM: tools/numbers/simulated_kapsam_guard.py'nin
//  "AİLE KÖKÜ ÖLÜ" bölümü aynı iki sayıyı her koşuda yeniden sayar — beşinci
//  bir çağrı yeri doğarsa ya da kök canlanırsa nöbet KIRMIZI yanar. Mühür
//  sessizce çürüyemez.
//

import SwiftUI

struct LivePriceText: View {
    let symbol: String
    var font: Font = .dmSans(normalize(14), weight: .bold)
    var forcedColor: Color? = nil

    // Global Store'u dinliyoruz
    @ObservedObject private var store = PriceStore.shared

    private var normalizedSymbol: String {
        let uppercased = symbol.uppercased()
        if uppercased.hasSuffix("USDT") {
            return uppercased
        } else {
            return "\(uppercased)USDT"
        }
    }

    var body: some View {
        let data = store.tickers[normalizedSymbol]
        let price = data?.price ?? 0
        let direction = data?.direction ?? .neutral

        Text("$\(formattedPrice(price))")
            .font(font)
            .foregroundStyle(forcedColor ?? color(for: direction))
            //            .id(price)
            .transition(.opacity.animation(.easeInOut(duration: 0.2)))
    }

    private func color(for direction: PriceDirection) -> Color {
        switch direction {
        case .up: return .colorPrimary1  // Yeşil
        case .down: return .colorError  // Kırmızı
        case .neutral: return .colorTextDark  // Beyaz
        }
    }
}
