//
//  DailyReturnActivityCard.swift
//  CryptoHighway
//
//  FAZ-2 — Activity ekranı Daily Return giriş kartı. Self-gating:
//  server available:false iken EmptyView (SIFIR iz — dark-launch).
//  Timer YOK (Activity scroll bütçesi); sıfırlama bilgisi statik.
//  Tap → sahne (auto-shown durumundan bağımsız, manuel her zaman açılır).
//

import SwiftUI

struct DailyReturnActivityCard: View {
    @ObservedObject private var vm = DailyReturnViewModel.shared

    var body: some View {
        if let home = vm.home, home.available, let today = home.today {
            Button {
                hapticFeedback()
                vm.requestPresentation(source: "activity_card")
            } label: {
                HStack(spacing: normalizeWidth(12)) {
                    StreakBadgeView(
                        streak: home.streak?.current ?? 0,
                        size: normalize(34)
                    )

                    VStack(alignment: .leading, spacing: 2) {
                        Text("DAILY RETURN")
                            .font(.system(size: normalize(12), weight: .black, design: .monospaced))
                            .foregroundStyle(Color.brandGold)
                            .tracking(1.2)

                        Text(
                            today.claimable
                                ? "Day \(today.cycleDay) is ready for you."
                                : "Claimed — resets 00:00 UTC"
                        )
                        .font(.inter(normalize(11), weight: .medium))
                        .foregroundStyle(.colorTextMutedDark2)
                    }

                    Spacer()

                    if today.claimable {
                        Text("READY")
                            .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                            .tracking(1)
                            .foregroundStyle(Color(hex: "020E14"))
                            .padding(.horizontal, normalizeWidth(10))
                            .padding(.vertical, normalizeHeight(5))
                            .background(Capsule().fill(Color.brandGold))
                    } else {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.system(size: normalize(16), weight: .bold))
                            .foregroundStyle(Color.brandCyan.opacity(0.8))
                    }
                }
                .padding(.horizontal, normalizeWidth(14))
                .padding(.vertical, normalizeHeight(12))
                .background(
                    RoundedRectangle(cornerRadius: normalize(14))
                        .fill(Color.deepNavy.opacity(0.6))
                        .overlay(
                            RoundedRectangle(cornerRadius: normalize(14))
                                .strokeBorder(
                                    Color.brandGold.opacity(today.claimable ? 0.4 : 0.15),
                                    lineWidth: 1
                                )
                        )
                )
            }
            .buttonStyle(ScaleButtonStyle())
            .padding(.horizontal, normalizeWidth(16))
        }
    }
}
