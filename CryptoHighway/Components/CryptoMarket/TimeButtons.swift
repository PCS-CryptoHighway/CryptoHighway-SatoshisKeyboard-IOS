//
//  TimeButtons.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 16.09.2025.
//

import SwiftUI

struct TimeButtons: View {
    @Binding var intervals: Set<String>
    @Binding var selectedTime: String
    var moreAction: (() -> Void)? = nil
    var onAnyTap: () -> Void = {}

    // Doktrin-accent: seçili zaman chip'i kuşanılan doktrinin rengine bürünür.
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    private var accent: Color { IdentitySet(rawValue: wornRaw)?.accent ?? .brandTunes500 }

    // 🔴 ELLE YAZILMIŞ SIRA KALDIRILDI (2026-09-15, zincir sınaması).
    //    Eski dizi 15 aralık sayıyordu; sunucu bunların yalnız 7'sini
    //    tanıyor. `5m` · `15m` · `30m` · `2h` · `4h` · `6h` · `12h` · `1W`
    //    sunucuda KARŞILIKSIZ ve sessizce 1 günlük grafiğe düşüyordu.
    //    Tek kaynak: `MarketIntervals.bilinen`.
    private let order = MarketIntervals.bilinen

    /// Display labels: 1s → "Time", 7D → "1W", ALL → "All", others keep their value.
    /// Görsel tur 2 — kasa konvansiyonu: intraday küçük (1m), gün ve üstü
    /// BÜYÜK (1D, 1W); "1w" ailedeki tek küçük-kasa jetondu. Server hâlâ "7D"
    /// alır, yalnız kullanıcı yüzü değişir. "Time"/"All" String parametreli
    /// Text'te lokalize olmuyordu → NSLocalizedString (anahtarlar mevcut:
    /// "Time"="Süre", "All"="Tümü").
    private func displayLabel(for interval: String) -> String {
        switch interval {
        case "1s": return AppLocale.t("Time")
        case "7D": return "1W"
        case "ALL": return AppLocale.t("All")
        default: return interval
        }
    }

    private var visible: [String] {
        // ⚠ Eski varsayılan `4h` içeriyordu — sunucunun BİLMEDİĞİ bir aralık.
        //   Yani hiçbir ekran bir şey seçmese bile beş düğmeden biri yalandı.
        let chosen = intervals.isEmpty ? MarketIntervals.varsayilan : intervals
        return order.filter { chosen.contains($0) }
    }

    var body: some View {
        HStack(spacing: 0) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 0) {
                    ForEach(visible, id: \.self) { time in
                        // B · SEÇİM — zaman aralığı.
                        Button {
                            SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
                            selectedTime = time
                            onAnyTap()
                        } label: {
                            Text(displayLabel(for: time))
                                .font(.inter(normalize(11), weight: selectedTime == time ? .semibold : .regular))
                                .padding(.vertical, normalizeHeight(3))
                                .padding(.horizontal, normalizeWidth(6))
                                .background(
                                    RoundedRectangle(cornerRadius: normalize(6))
                                        .foregroundStyle(selectedTime == time ? accent.opacity(0.14) : .clear)
                                )
                                .foregroundStyle(selectedTime == time ? accent : .colorTextMutedDark2)
                        }
                        .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven
                    }
                }
            }

            Spacer()
        }
    }
}

#Preview {
    @Previewable @State var intervals: Set<String> = ["1m","1h","4h","1D"]
    @Previewable @State var selectedTime: String = "1s"
    ZStack{
        Color.colorTabBar.ignoresSafeArea()
        TimeButtons(intervals: $intervals, selectedTime: $selectedTime)
            .padding(.leading, normalizeWidth(16))
            .padding(.trailing, normalizeWidth(100))
            .padding(.top, normalizeHeight(30))
    }
}
