//
//  LFAScoreView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 22.12.2025.
//

import SwiftUI

struct LFAScoreView: View {
    var title: String = "Best Score"
    var colors: [Color] = [.lfaFirstBlue, .lfaSecondBlue, .lfaThirdBlue]
    var showSun: Bool = true
    var rank: String = "0"
    var score: String = "0"

    var body: some View {
        VStack{
            Text(title)
                .font(.dmSans(normalize(14), weight: .medium))
                .foregroundStyle(LinearGradient(colors: colors, startPoint: .leading, endPoint: .trailing))
            ZStack{
                
                RoundedRectangle(cornerRadius: normalize(12))
                    .fill(Color.clear)
                    .frame(width: normalizeWidth(40), height: normalizeHeight(40))
                    .background {
                        if showSun{
                            ZStack(alignment: .topTrailing) {
                                RadialGradient(
                                    colors: [
                                        Color.yellow.opacity(0.3),
                                        Color.clear
                                    ],
                                    center: .topTrailing,
                                    startRadius: 0,
                                    endRadius: normalizeWidth(35)
                                )
                                Text("🟡")
                                    .offset(x: normalizeWidth(10), y: -normalizeHeight(10))
                            }
                            .clipShape(RoundedRectangle(cornerRadius: normalize(12)))
                        }
                    }
                    .overlay {
                        RoundedRectangle(cornerRadius: normalize(12))
                            .stroke(.lfaFirstBlue, lineWidth: normalize(0.5))
                    }
                    
                VStack(alignment: .leading,spacing: normalizeHeight(3)){
                    Text("#\(rank)")
                        .font(.dmSans(normalize(12), weight: .bold))
                        .foregroundStyle(LinearGradient(colors: [.lfaFirstBlue, .lfaSecondBlue, .lfaThirdBlue], startPoint: .leading, endPoint: .trailing))
                        .contentTransition(.numericText())

                    Text("\(formatToShortNumber(score))")
                        .font(.dmSans(normalize(12), weight: .bold))
                        .foregroundStyle(LinearGradient(colors: [.lfaFirstBlue, .lfaSecondBlue, .lfaThirdBlue], startPoint: .leading, endPoint: .trailing))
                        .contentTransition(.numericText())
                }
      
            }
        }
    }
}

#Preview {
    LFAScoreView()
}
