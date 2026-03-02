//
//  PositionInfoCard.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 2.03.2026.
//

import SwiftUI

struct PositionInfoCard: View {
    var body: some View {
        HStack{
            Circle()
                .frame(
                    width: normalizeWidth(28),
                    height: normalizeWidth(28)
                )

            HStack {
                Text("SOL")
                    .font(.inter(normalize(14), weight: .semibold))
                    .foregroundStyle(.colorTextDark)
                Image("check-badge")
            }
            .padding(.leading, normalizeWidth(12))
            
            Spacer()
            
            VStack(alignment: .trailing){
                Text("$23,09")
                    .font(.inter(normalize(14), weight: .semibold))
                    .foregroundStyle(.colorTextDark)
                
                Text("23,09")
                    .font(.inter(normalize(12), weight: .regular))
                    .foregroundStyle(.colorTextDark.opacity(0.4))
            }
            .padding(.trailing, normalizeWidth(32))
            
            VStack(alignment: .trailing){
                Text("$0,00")
                    .font(.inter(normalize(14), weight: .semibold))
                    .foregroundStyle(.colorTextDark)
                
                Text("%0")
                    .font(.inter(normalize(12), weight: .regular))
                    .foregroundStyle(.colorTextDark.opacity(0.4))
            }

        }
        .padding(.vertical, normalizeHeight(14))
        .padding(.horizontal, normalizeWidth(16))
        .background(
            RoundedRectangle(cornerRadius: normalize(14))
                .foregroundStyle(Color(hex: "#031D2B"))
        )
    }
}
