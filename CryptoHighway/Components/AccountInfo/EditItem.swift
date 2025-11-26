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
    var body: some View {
        HStack{
            Text(LocalizedStringKey(title))
                .font(.dmSans(normalize(12), weight: .regular))
                .foregroundStyle(.colorTextMutedDark2)
            Spacer()
            
            Text(LocalizedStringKey(info))
                .font(.dmSans(normalize(12), weight: .medium))
                .tint(.colorTextDark)
        }
    }
}

#Preview {
    ZStack{
        Color.colorBackgroundDark
            .ignoresSafeArea()
        EditItem(title: "Registration Info", info: "sefades@icloud.com")
            .padding(.horizontal)
    }
}
