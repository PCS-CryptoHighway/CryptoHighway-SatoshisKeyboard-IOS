//
//  EditItem.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 2.10.2025.
//

import SwiftUI

struct EditItem: View {
    var title: String
    var info: String
    var imageName: String
    var body: some View {
        HStack{
            Text(LocalizedStringKey(title))
                .font(.dmSans(normalize(12), weight: .regular))
                .foregroundStyle(.colorTextMutedDark2)
            Spacer()
            
            Text(LocalizedStringKey(info))
                .font(.dmSans(normalize(12), weight: .medium))
                .foregroundStyle(.colorTextDark)
            Button {
                //MARK: Action
            } label: {
                Image(imageName)
                    .resizable()
                    .renderingMode(.template)
                    .frame(width: normalizeWidth(16), height: normalizeWidth(16))
                    .foregroundStyle(.colorTextMutedDark2)
            }
        }
    }
}
