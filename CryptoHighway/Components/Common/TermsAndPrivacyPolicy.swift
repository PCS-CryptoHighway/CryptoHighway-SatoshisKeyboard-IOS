//
//  TermsAndPrivacyPolicy.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 8.09.2025.
//

import SwiftUI

struct TermsAndPrivacyPolicy: View {
    var firstText: String = "By using CryptoHighway, you agree to the"
    var secondText: String = "Terms and Privacy Policy."
    
    // Kelimeleri dışarıdan alıyoruz
    var terms: String = "Terms"
    var and: String = " and "
    var privacyPolicy: String = "Privacy Policy"
    
    // Action'lar
    var termsAction: () -> Void = { }
    var privacyAction: () -> Void = { }
    
    var body: some View {
        VStack(spacing: 4) { 
            // 1. Satır: "By using CryptoHighway..."
            Text(LocalizedStringKey(firstText))
                .font(.dmSans(12, weight: .regular))
                .foregroundStyle(.colorTextDark)
            
            // 2. Satır: Linklerin olduğu kısım
            HStack(spacing: 0) {
                
                // TERMS BUTONU
                Text(LocalizedStringKey(terms))
                    .font(.dmSans(12, weight: .bold))
                    .foregroundStyle(.colorPrimary1)
                    .onTapGesture {
                        termsAction()
                    }
                
                // " and "
                Text(LocalizedStringKey(and))
                    .font(.dmSans(12, weight: .regular))
                    .foregroundStyle(.colorTextDark)
                
                // PRIVACY POLICY BUTONU
                Text(LocalizedStringKey(privacyPolicy))
                    .font(.dmSans(12, weight: .bold))
                    .foregroundStyle(.colorPrimary1)
                    .onTapGesture {
                        privacyAction()
                    }
            }
        }
        .padding(.top, normalizeHeight(42))
    }
}

#Preview {
    TermsAndPrivacyPolicy(
        termsAction: {
            print("Terms tıklandı")
        },
        privacyAction: {
            print("Privacy tıklandı")
        }
    )
}
