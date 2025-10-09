//
//  CreateUsername.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 12.09.2025.
//

import SwiftUI

struct CreateUsername: View {
    @Binding var username: String
    var body: some View {
        Spacer()
        HStack{
            Text("username*")
                .font(.dmSans(normalize(24), weight: .semibold))
                .foregroundStyle(.colorTextDark)
            
            Spacer()
        }
        
        HStack{
            TextField("", text: $username, prompt: Text("CryptoHighway").font(.dmSans(normalize(32), weight: .bold)).foregroundStyle(.colorPrimary1).underline())
                .font(.dmSans(normalize(32), weight: .bold))
                .foregroundStyle(.colorPrimary1)
                .underline()
                .autocapitalization(.none)
                .textFieldStyle(.plain)
                .multilineTextAlignment(.leading)
                .accentColor(.colorPrimary1)
                .onChange(of: username) { _, newValue in
                    // Limit to 20 characters, then remove all whitespace characters
                    let trimmed = String(newValue.prefix(20))
                    let filtered = trimmed.filter { !$0.isWhitespace }
                    if username != filtered {
                        username = filtered
                    }
                }
            
            Spacer()
        }
        .padding(.top, normalizeHeight(4))
    }
}
