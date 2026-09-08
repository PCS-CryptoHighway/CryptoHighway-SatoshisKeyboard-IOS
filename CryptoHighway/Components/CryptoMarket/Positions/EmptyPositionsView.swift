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
                    .foregroundStyle(.colorTextDark)
                    .frame(
                        width: normalizeWidth(16),
                        height: normalizeWidth(16)
                    )

                Text(AppLocale.t("positions.empty.title"))
                    .font(.inter(normalize(16), weight: .semibold))
                    .foregroundStyle(.colorTextDark)
            }

            Text("Open a trade position now!")
                .font(.inter(normalize(13), weight: .regular))
                .foregroundStyle(.colorTextDark.opacity(0.6))
        }
        .padding(.top, normalizeHeight(70))
    }
}

#Preview {
    ZStack {
        Color.colorTabBar.ignoresSafeArea()
        EmptyPositionsView()
    }
}
