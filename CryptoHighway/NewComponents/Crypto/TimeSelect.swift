//
//  TimeSelect.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 13.03.2026.
//

import SwiftUI

struct TimeSelect: View {
    @Binding var selectedTime: String
    @Binding var isLineChart: Bool
    @State private var selectedIntervals: Set<String> = [
       "1s", "1m", "1h", "1D", "1W", "ALL"
    ]
    var body: some View {
        HStack {
            TimeButtons(intervals: $selectedIntervals, selectedTime: $selectedTime)

            Spacer()

            Button {
                isLineChart.toggle()
            } label: {
                Image("chart-line")
                    .resizable()
                    .frame(width: normalizeWidth(16), height: normalizeWidth(16))
            }
        }
    }
}

