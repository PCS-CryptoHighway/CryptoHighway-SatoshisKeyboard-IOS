//
//  SettingsSectionItem.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 2.10.2025.
//

import SwiftUI

struct SettingsSectionItem: View {
    var title: String
    var subtitle: String?
    var imageName: String?
    var action: () -> Void = {}
    var body: some View {
        Button {
            //MARK: Action
            action()
        } label: {
            HStack{
                Text(LocalizedStringKey(title))
                    .font(.dmSans(normalize(16), weight: .semibold))
                    .foregroundStyle(.colorTextDark)
                
                Spacer()
                
                Text(LocalizedStringKey(subtitle ?? ""))
                    .font(.dmSans(normalize(16), weight: .regular))
                    .foregroundStyle(.colorTextMutedDark2)
                if imageName != nil {
                    Image(imageName!)
                        .resizable()
                        .frame(width: normalizeWidth(16), height: normalizeWidth(16))
                }
                Image("CaretRight")
                    .resizable()
                    .frame(width: normalizeWidth(16), height: normalizeWidth(16))
                    .foregroundStyle(.colorTextMutedDark2)
            }
        }

    }
}
