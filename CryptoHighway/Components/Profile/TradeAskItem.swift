//
//  TradeAskItem.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 1.10.2025.
//

import SwiftUI

struct TradeAskItem: View {
    var value: String
    var action: () -> Void = {}
    var body: some View {
        HStack{
            Text(value)
                .font(.dmSans(normalize(16), weight: .medium))
                .foregroundStyle(.colorTextDark)
            
            Spacer()
            
            Button {
                //MARK: CaretDownFill Action
                action()
            } label: {
                Image("CaretDownFill")
                    .resizable()
                    .renderingMode(.template)
                    .frame(width: normalizeWidth(16), height: normalizeWidth(16))
                    .foregroundStyle(.colorTextMutedDark2)
            }

        }
        .padding(.horizontal, normalizeWidth(26))
        .padding(.top, normalizeHeight(12))
    }
}
