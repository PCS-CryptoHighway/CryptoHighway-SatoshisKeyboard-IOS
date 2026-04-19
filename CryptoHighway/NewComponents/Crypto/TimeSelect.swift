//
//  TimeSelect.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 13.03.2026.
//

import SwiftUI

struct TimeSelect: View {
    @Binding var selectedTime: String
    @State private var selectedIntervals: Set<String> = [
       "1s", "1m", "1h", "1D", "7D", "1M", "ALL"
    ]
    var body: some View {
        HStack {
            TimeButtons(intervals: $selectedIntervals, selectedTime: $selectedTime)
            Spacer()
        }
    }
}
