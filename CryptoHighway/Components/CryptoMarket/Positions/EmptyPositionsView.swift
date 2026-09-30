//
//  EmptyPositionsView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 3.12.2025.
//

import SwiftUI

struct EmptyPositionsView: View {
    var body: some View {
        VStack {
            HStack {
                Image("Info")
                    .resizable()
                    .renderingMode(.template)
                    .foregroundStyle(Color.rdlMetin)
                    .frame(
                        width: normalizeWidth(16),
                        height: normalizeWidth(16)
                    )

                Text(AppLocale.t("positions.empty.title"))
                    .font(.inter(normalize(16), weight: .semibold))
                    .foregroundStyle(Color.rdlMetin)
            }

            Text(AppLocale.t("market.positions.emptyCta"))
                .font(.inter(normalize(13), weight: .regular))
                .foregroundStyle(Color.rdlMetin.opacity(0.6))
        }
        .padding(.top, normalizeHeight(64))
    }
}

#Preview {
    ZStack {
        Color.rdlDerinlik.ignoresSafeArea()
        EmptyPositionsView()
    }
}
