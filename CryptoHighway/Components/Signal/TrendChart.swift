//
//  TrendChart.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 2.12.2025.
//

import SwiftUI

struct TrendChart: View {
    @EnvironmentObject var signalVM: SignalViewModel
    var body: some View {
        ZStack(alignment: .center) {
            Image("signalArrow")
            let amount = signalVM.signalData?.trendValue ?? 0
            CenterZeroBar(
                width: normalizeWidth(180),
                height: normalizeHeight(20),
                amount: abs(amount),
                direction: amount >= 0 ? .right : .left
            )
            .padding(.bottom, normalizeHeight(20))
            Image("arrowValues")
        }
        .padding(.top, normalizeHeight(24))
    }
}

#Preview {
    TrendChart()
}
