//
//  ScoreHeading.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 4.09.2025.
//

import SwiftUI

struct ScoreHeading: View {
    var body: some View {
        HStack(alignment: .top,spacing: 0){
            Score(iconName: "signals", iconSize: 13, number: "-097")
                .padding(.top, normalizeHeight(3))
                .padding(.leading, normalizeWidth(18))
            
            Score(iconName: "ellipse", iconSize: 8, number: "597")
                .padding(.top, normalizeHeight(3))
                .padding(.leading, normalizeWidth(8))
            
            Spacer()
            
            WalletCoin(coinName: "USD", coinValue: "999K")
            WalletCoin(coinName: "USD", coinValue: "999K")
            WalletCoin(coinName: "USD", coinValue: "999K")
            WalletCoin(coinName: "USD", coinValue: "999K")
        }
    }
}

#Preview {
    ScoreHeading()
}
