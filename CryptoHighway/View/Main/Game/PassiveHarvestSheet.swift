//
//  PassiveHarvestSheet.swift
//  CryptoHighway
//

import SwiftUI

struct PassiveHarvestSheet: View {
    @ObservedObject var tycoonVM: TycoonViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: normalizeHeight(20)) {
            // Header
            Image(systemName: "leaf.fill")
                .font(.system(size: 48))
                .foregroundStyle(Color(hex: "2DD4A8"))
                .padding(.top, normalizeHeight(8))

            Text("Passive Harvest")
                .font(.inter(normalize(20), weight: .bold))
                .foregroundStyle(.white)

            Text("Earn P1X while you are offline. Up to 12 hours of passive income can be accumulated.")
                .font(.inter(normalize(13), weight: .regular))
                .foregroundStyle(.colorTextDark.opacity(0.6))
                .multilineTextAlignment(.center)
                .padding(.horizontal, normalizeWidth(32))

            // Result display
            if let result = tycoonVM.harvestResult {
                if result.claimed {
                    VStack(spacing: normalizeHeight(12)) {
                        HStack {
                            Text("Offline Hours")
                                .font(.inter(normalize(14), weight: .medium))
                                .foregroundStyle(.colorTextDark.opacity(0.6))
                            Spacer()
                            Text("\(result.formattedHours)h")
                                .font(.inter(normalize(14), weight: .bold))
                                .foregroundStyle(.white)
                        }

                        Divider().background(.colorTextDark.opacity(0.1))

                        HStack {
                            Text("P1X Earned")
                                .font(.inter(normalize(14), weight: .medium))
                                .foregroundStyle(.colorTextDark.opacity(0.6))
                            Spacer()
                            Text("+\(result.formattedAmount)")
                                .font(.inter(normalize(14), weight: .bold))
                                .foregroundStyle(Color(hex: "2DD4A8"))
                        }
                    }
                    .padding(normalizeWidth(16))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(12))
                            .fill(Color.white.opacity(0.05))
                    )
                    .padding(.horizontal, normalizeWidth(24))

                    Button {
                        dismiss()
                    } label: {
                        Text("Done")
                            .font(.inter(normalize(14), weight: .bold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, normalizeHeight(14))
                            .background(
                                RoundedRectangle(cornerRadius: normalize(12))
                                    .fill(Color(hex: "2DD4A8"))
                            )
                    }
                    .padding(.horizontal, normalizeWidth(32))
                } else {
                    Text("No offline earnings available yet. Come back later!")
                        .font(.inter(normalize(14), weight: .medium))
                        .foregroundStyle(.colorTextDark.opacity(0.5))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, normalizeWidth(32))
                }
            } else {
                // Claim button
                Button {
                    tycoonVM.claimPassiveHarvest()
                } label: {
                    if tycoonVM.isLoading {
                        ProgressView()
                            .tint(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, normalizeHeight(14))
                            .background(
                                RoundedRectangle(cornerRadius: normalize(12))
                                    .fill(Color(hex: "2DD4A8").opacity(0.6))
                            )
                    } else {
                        Text("Claim Passive P1X")
                            .font(.inter(normalize(14), weight: .bold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, normalizeHeight(14))
                            .background(
                                RoundedRectangle(cornerRadius: normalize(12))
                                    .fill(Color(hex: "2DD4A8"))
                            )
                    }
                }
                .disabled(tycoonVM.isLoading)
                .padding(.horizontal, normalizeWidth(32))
            }

            if let error = tycoonVM.errorMessage {
                Text(error)
                    .font(.inter(normalize(12), weight: .medium))
                    .foregroundStyle(.colorError)
                    .padding(.horizontal, normalizeWidth(32))
            }

            Spacer()
        }
        .padding(.top, normalizeHeight(24))
    }
}
