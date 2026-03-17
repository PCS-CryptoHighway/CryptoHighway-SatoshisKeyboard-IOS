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
       "1s", "1m", "1h","4h","1W","1D"
    ]
    var body: some View {
        HStack{
            Text("Int.")
                .font(.inter(normalize(11), weight: .regular))
                .foregroundStyle(.colorTextDark)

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

