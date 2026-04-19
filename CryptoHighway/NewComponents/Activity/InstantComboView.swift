//
//  InstantComboView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 10.02.2026.
//

import SwiftUI

struct InstantComboView: View {
    @EnvironmentObject var lfaStore: LFAStore

    @State private var pumpScale: CGFloat = 1.0

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                Text(lfaStore.comboPhase == .idle ? "Instant Click." : "Laser Focus &")
                    .foregroundStyle(.colorTextDark)
                    .font(.inter(normalize(16), weight: .bold))
                    .animation(.none, value: lfaStore.comboPhase)

                comboContent
                    .scaleEffect(pumpScale, anchor: .leading)
                    .animation(.spring(response: 0.18, dampingFraction: 0.45), value: pumpScale)
            }

            Spacer()
        }
        .padding(.vertical, normalizeHeight(24))
        .padding(.horizontal, normalizeHeight(16))
        .overlay(alignment: .trailing) {
            LFAButton()
                .padding(.top, normalizeHeight(80))
                .padding(.trailing, normalizeHeight(20))
        }
        .background(
            RoundedRectangle(cornerRadius: normalize(14))
                .foregroundStyle(Color(hex: "00917D"))
                .frame(maxHeight: normalizeHeight(104))
        )
        .contentShape(Rectangle())
        .onTapGesture {
            lfaStore.sendNormal()
            hapticFeedback()
            triggerPump()
        }
        .gesture(
            DragGesture(minimumDistance: 30)
                .onEnded { _ in
                    lfaStore.sendDash()
                    hapticFeedback()
                    triggerPump()
                }
        )
        .onChange(of: lfaStore.slashTrigger) { _, _ in
            triggerPump()
        }
    }

    // MARK: - Combo phase content

    @ViewBuilder
    private var comboContent: some View {
        switch lfaStore.comboPhase {
        case .idle:
            Text("tap to activate")
                .foregroundStyle(.colorTextDark.opacity(0.45))
                .font(.inter(normalize(11), weight: .medium))

        case .firstTap:
            HStack(spacing: normalize(8)) {
                Text("Laser Focus! &")
                    .foregroundStyle(.colorTextDark)
                    .font(.inter(normalize(12), weight: .semibold))
                comboCounter
            }

        case .again:
            HStack(spacing: normalize(8)) {
                Text("AGAIN.")
                    .foregroundStyle(.colorTextDark)
                    .font(.inter(normalize(12), weight: .bold))
                comboCounter
            }
        }
    }

    // MARK: - Combo counter "13X LFA"

    private var comboCounter: some View {
        HStack(alignment: .bottom, spacing: normalize(3)) {
            Text("\(lfaStore.displayCombo)X")
                .font(.inter(normalize(13), weight: .black))
                .foregroundStyle(.colorTextDark)
            Text("LFA")
                .font(.inter(normalize(8), weight: .bold))
                .foregroundStyle(.colorTextDark.opacity(0.65))
                .padding(.bottom, 1)
        }
    }

    // MARK: - Pump animation

    private func triggerPump() {
        pumpScale = 1.18
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.13) {
            pumpScale = 1.0
        }
    }
}

#Preview {
    ZStack {
        Color.colorBackgroundDark.ignoresSafeArea()
        InstantComboView()
            .environmentObject(LFAStore())
            .environmentObject(LFAViewModel())
            .environmentObject(UserViewModel())
            .padding()
    }
}
