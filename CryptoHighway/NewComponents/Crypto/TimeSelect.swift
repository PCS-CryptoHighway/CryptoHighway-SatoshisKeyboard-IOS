//
//  TimeSelect.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 13.03.2026.
//

import SwiftUI

struct TimeSelect: View {
    @Binding var selectedTime: String
    /// 2026-05-03 — User direktifi: 5 sekmeli set.
    ///   Time(1s) — Redis tick history (son 10 dk, her 30s tick)
    ///   1m       — Redis tick history (son 2 saat, her 30s tick)
    ///   1D       — CoinGecko 1 day
    ///   1w (7D)  — CoinGecko 7 day
    ///   All      — CoinGecko max
    /// Display label "7D" → "1w" TimeButtons.displayLabel'da map'lenir.
    @State private var selectedIntervals: Set<String> = [
        "1s", "1m", "1D", "7D", "ALL"
    ]
    var body: some View {
        HStack {
            TimeButtons(intervals: $selectedIntervals, selectedTime: $selectedTime)
            Spacer()
        }
    }
}
