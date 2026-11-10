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
    /// Dolgunun üstündeki mürekkep: vurgu dolgusu → `rdlVurguUstu` (varsayılan),
    /// altın/kimlik dolgusu → `inkOnGold` (M1-E G6). Çağıran dolgusuna göre verir.
    var murekkep: Color = .rdlVurguUstu
    var action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(LocalizedStringKey(title))
                .font(.inter(16, weight: .bold))
                .foregroundStyle(murekkep)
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
        gradientColors: [Color.rdlKazancCH, Color.rdlMetin]
    ) {
        // tapped
    }
    .padding()
    .background(Color.black)
}
