//
//  DisclaimerModal.swift
//  CryptoHighway
//

import SwiftUI

struct DisclaimerModal: View {
    @EnvironmentObject var disclaimerVM: DisclaimerViewModel

    private let welcomeBody = "CryptoHighway is a game. All currencies (P1X, Gold), items, and mechanics are entirely virtual with no real-world value. Market data is used for educational entertainment only."

    var body: some View {
        ZStack {
            Color.black.opacity(0.85)
                .ignoresSafeArea()

            VStack(spacing: normalizeHeight(24)) {
                Text("Welcome to CryptoHighway")
                    .font(.inter(normalize(22), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                    .multilineTextAlignment(.center)

                Text(welcomeBody)
                    .font(.inter(normalize(14), weight: .regular))
                    .foregroundStyle(.colorTextMutedDark)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)

                CustomButton(
                    title: "I Understand",
                    bgColor: .colorPrimary1,
                    textColor: .colorTextDark,
                    cornerRadius: 12
                ) {
                    disclaimerVM.dismissFirstLaunch()
                }
            }
            .padding(normalizeWidth(24))
            .background(
                RoundedRectangle(cornerRadius: normalize(20))
                    .fill(Color.colorSurfaceDark)
            )
            .padding(.horizontal, normalizeWidth(24))
        }
    }
}
