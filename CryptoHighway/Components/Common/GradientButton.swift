//
//  GradientButton.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 27.08.2025.
//

import SwiftUI

struct GradientButton: View {
    var title: String
    var gradientColors: [Color]
    var action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(LocalizedStringKey(title))
                .font(.dmSans(16, weight: .bold))
                .foregroundStyle(.colorBackgroundDark)
                .frame(
                    width: normalizeWidth(350),
                    height: normalizeHeight(60)
                )
                .background(
                    LinearGradient(
                        gradient: Gradient(colors: gradientColors),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(normalize(12))
        }
        .buttonStyle(LFAPressStyle())   // 12.1 · BİRİNCİL — gradyan dolu zemin, sabit 350×60 CTA
    }
}

#Preview {
    GradientButton(
        title: "Get Started",
        gradientColors: [.colorPrimary1, .colorTextDark]
    ) {
        // tapped
    }
    .padding()
    .background(Color.black)
}
