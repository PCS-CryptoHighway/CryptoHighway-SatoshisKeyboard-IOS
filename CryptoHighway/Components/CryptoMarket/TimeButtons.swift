//
//  TimeButtons.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 16.09.2025.
//

import SwiftUI

struct TimeButtons: View {
    var body: some View {
        HStack{
            Text("1s")
                .font(.dmSans(normalize(12), weight: .medium))
                .foregroundStyle(.colorTextMutedDark2)
            
            Text("1m")
                .font(.dmSans(normalize(12), weight: .medium))
                .foregroundStyle(.colorTextMutedDark2)
            
            Text("1h")
                .font(.dmSans(normalize(12), weight: .medium))
                .foregroundStyle(.colorTextMutedDark2)
            
            Text("4h")
                .font(.dmSans(normalize(12), weight: .medium))
                .foregroundStyle(.colorTextMutedDark2)
            
            Text("1d")
                .font(.dmSans(normalize(12), weight: .medium))
                .foregroundStyle(.colorTextMutedDark2)
            
            Text("1w")
                .font(.dmSans(normalize(12), weight: .medium))
                .foregroundStyle(.colorTextMutedDark2)
            
            Button {
                //
            } label: {
                HStack(spacing:0){
                    Text("More")
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(.colorTextMutedDark2)
                    Image("CaretDownFill")
                        .resizable()
                        .renderingMode(.template)
                        .foregroundStyle(.colorTextMutedDark2)
                        .frame(width: normalizeWidth(16), height: normalizeWidth(16))
                }
            }
            
            Spacer()
        }
    }
}

#Preview {
    TimeButtons()
}
