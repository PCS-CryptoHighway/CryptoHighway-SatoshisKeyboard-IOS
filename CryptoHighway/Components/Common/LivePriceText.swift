//
//  LivePriceText.swift · CryptoHighway
//
//  ✅ CANLI (2026-09-14) — `Market` ekranı gezinme grafiğine girince bu
//  bileşen ve dört yaprağı da oyuncuya ulaşır oldu:
//
//      FavoritesRowContainer  → SearchAndFavoritesSheet
//      CoinAction             → MarketBottomControls
//      SelectableTickerPicker → FavoritesCoinsAndSearch
//      PriceLineChart         → MarketChartSection
//
//  🔴 VE 2026-08-22'DE YAZILAN ŞART TAM OLARAK BU TURDA KAPANDI. O kayıt
//  şunu istiyordu: *"Market canlanmadan ÖNCE dört yaprağın her biri KENDİ
//  simüle rozetini taşımalı"* (Apple 3.1.5(a)). Dördü de taşıyor:
//    · CandleStickGraph        → `.simulatedChartWatermark()`
//    · CoinAction              → fiyatın yanında SIMULATED çipi
//    · SelectableTickerPicker  → şerit başına tek mühür (satır 8 punto)
//    · SearchAndFavoritesSheet → liste başına tek mühür
//  `simulated_kapsam_guard` mandalı 14 → 10 sıkıldı. Tarihçe DURUM.md 21.124.
//
//  ⚠ Bu bileşenin KENDİSİ hâlâ rozet TAŞIMAZ ve bu bilinçli: rozet YAPRAĞIN
//    bağlamına aittir (dar şeritte kelime sığmaz, geniş listede tek başlık
//    yeter). Paylaşılan bir rozet, nöbetin deyişiyle "HERKESİ temiz görür".
//
//  Created by Mahmut Özkan.
//
import SwiftUI

struct LivePriceText: View {
    let symbol: String
    var font: Font = .inter(normalize(14), weight: .bold)
    var forcedColor: Color? = nil
    /// X420 Ş1: ölçü kopyası — canlı rakam yerine temsilî dizge (`CoinValue.olcuDizgesi`: her rakam «0», ayraçlar aynen).
    /// Yalnız hane / ayraç sayısı değişince değişir; çağıran gizler ve doğal enini ölçer (`CoinAction`).
    var olcu: Bool = false

    // Global Store'u dinliyoruz
    @ObservedObject private var store = PriceStore.shared

    private var normalizedSymbol: String {
        let uppercased = symbol.buyukHarf(.kod)
        if uppercased.hasSuffix("USDT") {
            return uppercased
        } else {
            return "\(uppercased)USDT"
        }
    }

    var body: some View {
        let data = store.tickers[normalizedSymbol]
        let direction = data?.direction ?? .neutral

        // X352: depoda fiyat yoksa «—» soluk (eskiden `?? 0` ile «$0,00» basılıyordu: Piyasa başlığı + arama satırı;
        // `CryptoTickerRow`un bilinmeyen fiyat kalıbı). Bilinen fiyatın çizimi aynı.
        if let price = data?.price, price > 0 {
            Text(olcu ? CoinValue.olcuDizgesi("$\(formattedPrice(price, dil: AppLocale.paraDili))") : "$\(formattedPrice(price, dil: AppLocale.paraDili))")
                .font(font)
                .foregroundStyle(forcedColor ?? color(for: direction))
                //            .id(price)
                .transition(.opacity.animation(.easeInOut(duration: 0.2)))
        } else {
            Text(verbatim: "—")
                .font(font)
                .foregroundStyle(Color.rdlSoluk)
        }
    }

    private func color(for direction: PriceDirection) -> Color {
        switch direction {
        case .up: return Color.rdlKazancCH  // Yeşil
        case .down: return Color.rdlZararCH  // Kırmızı
        case .neutral: return Color.rdlMetin  // Beyaz
        }
    }
}
