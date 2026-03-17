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
    
    private let order = ["1s","1m","5m","15m","30m","1h","2h","4h","6h","12h","1D","1W","1M"]
    
    private var visible: [String] {
        let chosen = intervals.isEmpty ? Set(["1s","1m","1h","4h","1D"]) : intervals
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
                                .font(.inter(normalize(11), weight: .regular))
                                .padding(.vertical, normalizeHeight(3))
                                .padding(.horizontal, normalizeWidth(6))
                                .background(
                                    RoundedRectangle(cornerRadius: normalize(6))
                                        .foregroundStyle(selectedTime == time ? .brand.opacity(0.1) : .clear)
                                )
                                .foregroundStyle(selectedTime == time ? .brandTunes500 : .colorTextMutedDark2)
                               
                        }
                    }
                    Button(action: moreAction) {
                        HStack {
                            Text("More")
                                .font(.inter(normalize(11), weight: .regular))
                                .foregroundStyle(.colorTextDark.opacity(0.4))
                        }
                        .fixedSize(horizontal: true, vertical: false)
                    }
                    .padding(.vertical, normalizeHeight(6))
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
