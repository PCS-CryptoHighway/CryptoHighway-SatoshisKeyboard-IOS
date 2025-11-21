//
//  SettingsSectionTitle.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 2.10.2025.
//

import SwiftUI

struct SettingsSectionTitle: View {
    var title: String
    var body: some View {
        HStack{
            Text(LocalizedStringKey(title))
                .font(.dmSans(normalize(14), weight: .medium))
                .foregroundStyle(.colorTextMutedDark2)
            Spacer()
        }
    }
}
