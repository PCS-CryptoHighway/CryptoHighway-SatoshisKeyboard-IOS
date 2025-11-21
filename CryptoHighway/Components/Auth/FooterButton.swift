//
//  FooterButton.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 28.08.2025.
//

import SwiftUI

struct FooterButton: View {
    var firstText: String
    var secondText: String
    var action: () -> Void = {}
    var body: some View {
        HStack{
            Text(LocalizedStringKey(firstText))
                .font(.dmSans(normalize(12), weight: .regular))
                .foregroundStyle(.colorTextDark)
            
            Button(action: {
                //MARK: Sign Up
              action()
            }, label: {
                Text(LocalizedStringKey(secondText))
                    .font(.dmSans(normalize(12), weight: .bold))
                    .foregroundStyle(.colorPrimary1)
            })
        }
    }
}

