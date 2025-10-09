//
//  SquareButton.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 27.08.2025.
//

import SwiftUI

struct SquareButton: View {
    var iconName: String
    var action: () -> Void = {}
  
    var body: some View {
        Button {
            action()
        } label: {
            ZStack{
                RoundedRectangle(cornerRadius: normalize(14))
                    .foregroundStyle(.colorTextDark)
                    .frame(width: normalizeWidth(44), height: normalizeHeight(44))
                
                Image(iconName)
                    .resizable()
                    .frame(width: normalizeWidth(25), height: normalizeHeight(25))
            }
        }

    }
}
