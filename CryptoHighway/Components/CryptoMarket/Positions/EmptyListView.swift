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

                Text(title)
                    .font(.inter(normalize(16), weight: .semibold))
                    .foregroundStyle(.colorTextDark)
            }

            Text(subtitle)
                .font(.inter(normalize(13), weight: .regular))
                .foregroundStyle(.colorTextDark.opacity(0.6))
        }
        .padding(.vertical, normalizeHeight(40))
    }
}
