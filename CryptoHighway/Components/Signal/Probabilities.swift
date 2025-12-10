//
//  Probabilities.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 2.12.2025.
//

import SwiftUI

struct Probabilities: View {
    @EnvironmentObject var signalVM : SignalViewModel
    var body: some View {
        HStack {
            Text("Medium Term Probability: ")
                .font(.dmSans(normalize(14), weight: .bold))
                .foregroundStyle(.colorTextDark)

            Text(
                signalVM.signalData?.mediumTermProbability ?? ""
            )
            .font(.dmSans(normalize(14), weight: .regular))
            .foregroundStyle(.colorTextMutedDark)
        }
        .padding(.top, normalizeHeight(35))

        ZStack {
            // Visual ring
            let mtpi = signalVM.signalData?.mtpiValue ?? 0
            let mtpiRight =
                mtpi > 0 ? map01ToRing(abs(mtpi)) : 0.0
            let mtpiLeft =
                mtpi < 0 ? map01ToRing(abs(mtpi)) : 0.0
            RingChart(
                rightProgress: mtpiRight,
                leftProgress: mtpiLeft
            )
            Text("MTPI")
                .font(.dmSans(normalize(12), weight: .regular))
                .foregroundStyle(.colorTextDark)
        }
        .padding(.top, normalizeHeight(24))

        HStack {
            Text("Long Term Probability: ")
                .font(.dmSans(normalize(14), weight: .bold))
                .foregroundStyle(.colorTextDark)

            Text(signalVM.signalData?.longTermProbability ?? "")
                .font(.dmSans(normalize(14), weight: .regular))
                .foregroundStyle(.colorTextMutedDark)
        }
        .padding(.top, normalizeHeight(35))

        ZStack(alignment: .center) {
            // Visual ring
            let ltpi = signalVM.signalData?.ltpiValue ?? 0
            let ltpiRight =
                ltpi > 0 ? map01ToRing(abs(ltpi)) : 0.0
            let ltpiLeft =
                ltpi < 0 ? map01ToRing(abs(ltpi)) : 0.0
            RingChart(
                rightProgress: ltpiRight,
                leftProgress: ltpiLeft
            )
            Text("LTPI")
                .font(.dmSans(normalize(12), weight: .regular))
                .foregroundStyle(.colorTextDark)
        }
        .padding(.top, normalizeHeight(24))
        .padding(.bottom, normalizeHeight(15))
    }
    
    // 0...1  -->  0...0.4
    @inline(__always)
    func map01ToRing(_ v: Double, cap: Double = 0.4) -> CGFloat {
        let clamped = Swift.max(0.0, Swift.min(1.0, v))
        return CGFloat(clamped * cap)
    }
}

#Preview {
    Probabilities()
        .environmentObject(SignalViewModel())
}
