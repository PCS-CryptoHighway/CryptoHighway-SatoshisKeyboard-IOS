//
//  SignalReactionsBar.swift
//  CryptoHighway
//

import SwiftUI

struct SignalReactionsBar: View {
    @EnvironmentObject var signalVM: SignalViewModel

    private let validEmojis = ["⚡️", "🪖", "🔥"]

    var body: some View {
        HStack(spacing: normalizeWidth(12)) {
            ForEach(validEmojis, id: \.self) { emoji in
                ReactionButton(
                    emoji: emoji,
                    count: countFor(emoji),
                    onTap: { signalVM.react(emoji: emoji) }
                )
            }
            Spacer()
        }
        .padding(.vertical, normalizeHeight(10))
        .padding(.horizontal, normalizeWidth(16))
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .foregroundStyle(.colorBlack.opacity(0.2))
        )
    }

    private func countFor(_ emoji: String) -> Int {
        signalVM.reactions.first(where: { $0.emoji == emoji })?.count ?? 0
    }
}

private struct ReactionButton: View {
    let emoji: String
    let count: Int
    let onTap: () -> Void

    @State private var isBouncing = false

    var body: some View {
        Button {
            SFXManager.shared.playEnhanced(.select, haptic: .light)
            withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
                isBouncing = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                isBouncing = false
            }
            onTap()
        } label: {
            HStack(spacing: normalizeWidth(6)) {
                Text(emoji)
                    .font(.system(size: normalize(18)))
                Text("\(count)")
                    .font(.inter(normalize(14), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                    .contentTransition(.numericText())
            }
            .padding(.horizontal, normalizeWidth(14))
            .padding(.vertical, normalizeHeight(8))
            .background(
                Capsule()
                    .foregroundStyle(.colorTextDark.opacity(0.08))
            )
        }
        .buttonStyle(LFAPressStyle())
        .scaleEffect(isBouncing ? 1.2 : 1.0)
    }
}

#Preview {
    ZStack {
        Color.colorTabBar.ignoresSafeArea()
        SignalReactionsBar()
            .environmentObject(SignalViewModel())
            .padding()
    }
}
