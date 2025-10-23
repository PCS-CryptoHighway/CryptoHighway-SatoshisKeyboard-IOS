//
//  TimeButtons.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 16.09.2025.
//

import SwiftUI

struct TimeButtons: View {
    @Binding var intervals: Set<String> // <-- seçili buton kümesi
    @Binding var selectedTime: String
    var moreAction: () -> Void = {}
    var onAnyTap: () -> Void = {}
    
    private let order = ["1s","1m","3m","5m","30m","1h","2h","6h","8h","12h","3d","1w","1M"]
    
    private var visible: [String] {
        let chosen = intervals.isEmpty ? Set(["1s","1m","3m","5m","30m"]) : intervals
        return order.filter { chosen.contains($0) }
    }
    
    var body: some View {
        HStack(spacing: 0) {
            ScrollView(.horizontal, showsIndicators: false){
                HStack(spacing: 0){
                    ForEach(visible, id: \.self) { time in
                        Button {
                            selectedTime = time
                            onAnyTap()
                        } label: {
                            Text(time)
                                .font(.dmSans(normalize(12), weight: .medium))
                                .foregroundStyle(selectedTime == time ? .colorTextDark : .colorTextMutedDark2)
                                .padding(.vertical, normalizeHeight(6))
                                .padding(.horizontal, normalizeWidth(10))
                        }
                    }
                }
            }
            .frame(width: normalizeWidth(220))
            
            Button(action: moreAction) {
                HStack {
                    Text("More")
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(.colorTextMutedDark2)
                    Image("CaretDownFill")
                        .resizable()
                        .renderingMode(.template)
                        .foregroundStyle(.colorTextMutedDark2)
                        .frame(width: normalizeWidth(16), height: normalizeWidth(16))
                }
                .fixedSize(horizontal: true, vertical: false)
            }
            .padding(.vertical, normalizeHeight(6))
//            .padding(.horizontal, normalizeWidth(10))
            Spacer()
        }
    }
}

#Preview {
    @Previewable @State var intervals: Set<String> = ["1s","1m","3m","5m", "30m"]
    @Previewable @State var selectedTime: String = "1s"
    TimeButtons(intervals: $intervals, selectedTime: $selectedTime)
        .padding(.leading, normalizeWidth(16))
        .padding(.trailing, normalizeWidth(100))
        .padding(.top, normalizeHeight(30))
}
