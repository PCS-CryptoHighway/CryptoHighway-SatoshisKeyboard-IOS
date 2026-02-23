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
                .font(.inter(normalize(12), weight: .regular))
                .foregroundStyle(.colorTextDark.opacity(0.6))
            Spacer()
        }
    }
}
