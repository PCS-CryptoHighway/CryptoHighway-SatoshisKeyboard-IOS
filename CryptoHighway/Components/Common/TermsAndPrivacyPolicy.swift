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
    var terms: String = "Terms"
    var and: String = " and "
    var privacyPolicy: String = "Privacy Policy"
    var action: () -> Void = { }
    var body: some View {
        VStack {
            Text(firstText)
                .font(.dmSans(12, weight: .regular))
                .foregroundStyle(.colorTextDark)
            (
                Text(terms)
                    .font(.dmSans(12, weight: .regular))
                    .foregroundStyle(.colorPrimary1)
                +
                Text(and)
                    .font(.dmSans(12, weight: .regular))
                    .foregroundStyle(.colorTextDark)
                +
                Text(privacyPolicy)
                    .font(.dmSans(12, weight: .regular))
                    .foregroundStyle(.colorPrimary1)
            )
        }
        .padding(.top, normalizeHeight(42))
        .onTapGesture {
            //MARK: Terms and Privacy Policy Sheet
            action()
        }
    }
}

#Preview {
    TermsAndPrivacyPolicy()
}
