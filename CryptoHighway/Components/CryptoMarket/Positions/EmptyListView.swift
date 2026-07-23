//
//  EmptyListView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 13.03.2026.
//

import SwiftUI

struct EmptyListView: View {
    var title: String
    var subtitle: String

    // Ryu Etkisi — kuşanılan doktrin boş listede sessizce bekler (kanonik okuma
    // deseni). Semantik Info glyph'i worn accent'te yanar; alt-satırda kazanılmış
    // unvan + felsefe satırı. Kuşanılmamışsa nötr — sıfır ek iz. Statik metin/tint,
    // yeni efekt/animasyon/gate YOK (brandGold değil — kazanılmamış nötr yüzey).
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    private var worn: IdentitySet? { IdentitySet(rawValue: wornRaw) }

    var body: some View {
        VStack {
            HStack {
                Image("Info")
                    .resizable()
                    .renderingMode(.template)
                    .foregroundStyle(worn?.accent.opacity(0.9) ?? .colorTextDark)
                    .frame(
                        width: normalizeWidth(16),
                        height: normalizeWidth(16)
                    )

                Text(title)
                    .font(.inter(normalize(16), weight: .semibold))
                    .foregroundStyle(.colorTextDark)
            }

            Text(subtitle)
                .font(.inter(normalize(13), weight: .regular))
                .foregroundStyle(.colorTextDark.opacity(0.6))

            // Boş an ustanın sesiyle dolar ("usta seni bekliyor"). Statik.
            if let worn {
                VStack(spacing: normalizeHeight(3)) {
                    Text(worn.title)
                        .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                        .tracking(2)
                        .foregroundStyle(worn.accent.opacity(0.85))
                    Text(worn.doctrineLine)
                        .font(.inter(normalize(11), weight: .regular))
                        .italic()
                        .foregroundStyle(worn.accent.opacity(0.45))
                        .multilineTextAlignment(.center)
                }
                .padding(.top, normalizeHeight(12))
            }
        }
        .padding(.vertical, normalizeHeight(40))
    }
}
