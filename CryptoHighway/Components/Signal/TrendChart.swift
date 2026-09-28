//
//  TrendChart.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 2.12.2025.
//

import SwiftUI

struct TrendChart: View {
    var trendValue: Double = 0.5
    var body: some View {
        ZStack(alignment: .center) {
            Image("signalArrow")
            CenterZeroBar(
                width: normalizeWidth(321),
                height: normalizeHeight(3),
                amount: abs(trendValue),
                direction: trendValue >= 0 ? .right : .left
            )
            HStack(spacing: normalizeWidth(64)){
                Text("-1,0")
                Text("-0,5")
                Text("0    ")
                Text("0,5")
                Text("1,0")
                   
            }
            .font(.inter(normalize(9), weight: .bold))
            .foregroundStyle(.colorTextDark.opacity(0.6))
            .padding(.top, normalizeHeight(40))
        }
    }
}

#Preview {
    ZStack{
        Color.rdlDerinlik.ignoresSafeArea()
        TrendChart()
    }
    
}
