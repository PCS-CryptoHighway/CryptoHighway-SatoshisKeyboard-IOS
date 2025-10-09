//
//  CoinAction.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 17.09.2025.
//

import SwiftUI

struct CoinAction: View {
    var body: some View {
        VStack {
            HStack{
                Text("PEPE")
                    .font(.dmSans(normalize(16), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                    .padding(.trailing, normalizeWidth(8))
                
                Text("+ %100")
                    .font(.dmSans(normalize(10), weight: .regular))
                    .foregroundStyle(.colorPrimary1)
                    .padding(.vertical, normalizeHeight(2))
                    .padding(.horizontal, normalizeWidth(3))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(4))
                            .foregroundStyle(.colorPrimary1.opacity(0.15))
                    )
                
                Spacer()
                
                Text("$0,0004")
                    .font(.dmSans(normalize(16), weight: .regular))
                    .foregroundStyle(.colorTextDark)
                
               
                
            }
        }
    }
}
