//
//  ArrowLeft.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 8.09.2025.
//

import SwiftUI

struct ArrowLeft: View {
    var action: (() -> Void)
    var body: some View {
        HStack{
            Button {
               action()
            } label: {
                Image("ArrowLeft")
                    .resizable()
                    .renderingMode(.template)
                    .frame(width: normalizeWidth(24), height: normalizeWidth(24))
                    .foregroundStyle(.colorTextDark)
            }
            Spacer()
        }

    }
}

