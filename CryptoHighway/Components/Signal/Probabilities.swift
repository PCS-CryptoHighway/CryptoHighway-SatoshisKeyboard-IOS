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
        HStack{
            VStack{
                Text("Medium")
                    .font(.inter(normalize(15), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                
                Text("Trend Probability\nIndicator")
                    .font(.inter(normalize(10), weight: .bold))
                    .foregroundStyle(.colorTextDark.opacity(0.4))
                    .multilineTextAlignment(.center)
                Rectangle()
                    .frame(height: 1)
                    .foregroundStyle(.colorTextDark.opacity(0.1))
                    .padding(.vertical, normalizeHeight(16))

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
                    VStack {
                        Text("MTPI")
                            .font(.inter(normalize(13), weight: .bold))
                            .foregroundStyle(.colorTextDark)
                        Text("\(formattedPrice(mtpi))")
                            .font(.inter(normalize(9), weight: .bold))
                            .foregroundStyle(mtpi > 0 ? .colorPrimary1 : mtpi < 0 ? .colorError : .colorTextDark.opacity(0.5))
                            .padding(.top, normalizeHeight(4))
                    }
                }
            }
            .padding(.vertical, normalizeHeight(16))
            .padding(.horizontal, normalizeWidth(16))
            .background(
                RoundedRectangle(cornerRadius: normalize(16))
                    .foregroundStyle(.colorBlack.opacity(0.2))
            )
            
            VStack{
                Text("Long")
                    .font(.inter(normalize(15), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                
                Text("Trend Probability\nIndicator")
                    .font(.inter(normalize(10), weight: .bold))
                    .foregroundStyle(.colorTextDark.opacity(0.4))
                    .multilineTextAlignment(.center)
                Rectangle()
                    .frame(height: 1)
                    .foregroundStyle(.colorTextDark.opacity(0.1))
                    .padding(.vertical, normalizeHeight(16))

                ZStack(alignment: .center) {
                    // Visual ring
                    let ltpi = signalVM.signalData?.ltpiValue ?? 0.0
                    let ltpiRight =
                        ltpi > 0 ? map01ToRing(abs(ltpi)) : 0.0
                    let ltpiLeft =
                        ltpi < 0 ? map01ToRing(abs(ltpi)) : 0.0
                    RingChart(
                        rightProgress: ltpiRight,
                        leftProgress: ltpiLeft
                    )
                    VStack {
                        Text("LTPI")
                            .font(.inter(normalize(13), weight: .bold))
                            .foregroundStyle(.colorTextDark)
                        Text("\(formattedPrice(ltpi))")
                            .font(.inter(normalize(9), weight: .bold))
                            .foregroundStyle(ltpi > 0 ? .colorPrimary1 : ltpi < 0 ? .colorError : .colorTextDark.opacity(0.5))
                            .padding(.top, normalizeHeight(4))
                    }
                }
            }
            .padding(.vertical, normalizeHeight(16))
            .padding(.horizontal, normalizeWidth(16))
            .background(
                RoundedRectangle(cornerRadius: normalize(16))
                    .foregroundStyle(.colorBlack.opacity(0.2))
            )
        }
    }
    
    // 0...1  -->  0...0.4
    @inline(__always)
    func map01ToRing(_ v: Double, cap: Double = 0.4) -> CGFloat {
        let clamped = Swift.max(0.0, Swift.min(1.0, v))
        return CGFloat(clamped * cap)
    }
}

#Preview {
    ZStack{
        Color.colorTabBar
            .ignoresSafeArea()
        VStack{
            Probabilities()
        }
    }
    .environmentObject(SignalViewModel())
}
