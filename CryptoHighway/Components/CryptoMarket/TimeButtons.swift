//
//  TimeButtons.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 16.09.2025.
//

import SwiftUI

// GRAFIK-ARALIGI-ETIKETI-SAF:BAS
/// Grafik aralık tuşunun ETİKETİ (sunucuya giden aralık değişmez). EN kasa konvansiyonu: gün altı küçük
/// (`1m` · `1h`), gün ve üstü BÜYÜK (`1D` · `1W`). TR (KARAR 58 d · Brif KUYRUK-549): süre birimi
/// SN · DK · SA · GÜN, tek harf yok; Train emsali `SKTrainZaman.aralik` (`15DK` · `1SA`). `7D` → TR `7GÜN`
/// (sunucunun gerçeği), ay `AY`. Tanınmayan biçim olduğu gibi kalır (uydurma çeviri yok). TR Onay 215 ✅.
/// Nöbet: `tools/i18n/tr_zaman_birimi_guard.py`.
enum GrafikAraligiEtiketi {
    static func displayLabel(for interval: String, tr: Bool) -> String {
        if !tr {
            switch interval {
            case "7D": return "1W"
            default: return interval
            }
        }
        if interval == "7D" { return "7GÜN" }
        guard let birim = interval.last, let n = Int(interval.dropLast()) else { return interval }
        switch birim {
        case "m": return "\(n)DK"
        case "h": return "\(n)SA"
        case "D": return "\(n)GÜN"
        case "M": return "\(n)AY"
        default: return interval
        }
    }
}
// GRAFIK-ARALIGI-ETIKETI-SAF:SON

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

    /// Display labels: 1s → "Time", ALL → "All", aralıklar `GrafikAraligiEtiketi` (EN 7D → "1W"; TR 1DK · 1SA · 1GÜN).
    /// Görsel tur 2 — kasa konvansiyonu: intraday küçük (1m), gün ve üstü
    /// BÜYÜK (1D, 1W); "1w" ailedeki tek küçük-kasa jetondu. Server hâlâ "7D"
    /// alır, yalnız kullanıcı yüzü değişir. "Time"/"All" String parametreli
    /// Text'te lokalize olmuyordu → NSLocalizedString (anahtarlar mevcut:
    /// "Time"="Süre", "All"="Tümü").
    private func displayLabel(for interval: String) -> String {
        switch interval {
        case "1s": return AppLocale.t("Time")
        case "ALL": return AppLocale.t("All")
        default: return GrafikAraligiEtiketi.displayLabel(for: interval, tr: AppLocale.paraDili == .tr)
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
                                .padding(.vertical, normalizeHeight(2))
                                .padding(.horizontal, normalizeWidth(6))
                                .background(
                                    RoundedRectangle(cornerRadius: normalize(6))
                                        .foregroundStyle(selectedTime == time ? accent.opacity(0.14) : .clear)
                                )
                                // X305 (TF 2017): seçili olmayan çipin zemini `.clear` — dokunulamaz; dokunma alanı yalnız
                                // yazının kutusuydu (EN «All» 11,7 × 12,3 pt, XCUITest ağacı). Çizilen çipin tamamı dokunulur.
                                .contentShape(RoundedRectangle(cornerRadius: normalize(6)))
                                .foregroundStyle(selectedTime == time ? accent : Color.rdlSolukIkincil)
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
        Color.rdlDerinlik.ignoresSafeArea()
        TimeButtons(intervals: $intervals, selectedTime: $selectedTime)
            .padding(.leading, normalizeWidth(16))
            .padding(.trailing, normalizeWidth(64))
            .padding(.top, normalizeHeight(32))
    }
}
