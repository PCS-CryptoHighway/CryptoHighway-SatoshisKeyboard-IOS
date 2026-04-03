//
//  BarbellToggleCard.swift
//  CryptoHighway
//

import SwiftUI

struct BarbellToggleCard: View {
    @EnvironmentObject var userVM: UserViewModel

    @State private var isBarbellOn: Bool = false
    @State private var showConfirm: Bool = false
    @State private var isProgrammaticChange: Bool = false

    private func syncBarbell(_ value: Bool) {
        guard isBarbellOn != value else { return }
        isProgrammaticChange = true
        isBarbellOn = value
    }

    var body: some View {
        VStack(spacing: normalizeHeight(8)) {
            HStack {
                VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                    Text("Barbell Mode")
                        .font(.inter(normalize(14), weight: .bold))
                        .foregroundStyle(.colorTextDark)

                    Text(isBarbellOn ? "Signals 90% · Manual 10%" : "Signals 100%")
                        .font(.inter(normalize(11), weight: .medium))
                        .foregroundStyle(Color(hex: "2DD4A8"))
                }

                Spacer()

                if userVM.isTogglingStrategy {
                    ProgressView()
                        .tint(Color(hex: "2DD4A8"))
                } else {
                    Toggle("", isOn: $isBarbellOn)
                        .toggleStyle(SwitchToggleStyle(tint: Color(hex: "2DD4A8")))
                        .labelsHidden()
                        .onChange(of: isBarbellOn) { oldValue, newValue in
                            guard oldValue != newValue else { return }
                            if isProgrammaticChange {
                                isProgrammaticChange = false
                                return
                            }
                            if !newValue {
                                showConfirm = true
                            } else {
                                userVM.updateStrategyMode("BARBELL") {
                                    // success
                                } onFailure: {
                                    syncBarbell(false)
                                }
                            }
                        }
                }
            }
        }
        .padding(.horizontal, normalizeWidth(14))
        .padding(.vertical, normalizeHeight(12))
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .foregroundStyle(.colorBlack.opacity(0.2))
        )
        .onAppear {
            syncBarbell(userVM.wallet?.isBarbellActive ?? false)
        }
        .onChange(of: userVM.wallet?.strategyMode) { _, newValue in
            syncBarbell(newValue == "BARBELL")
        }
        .alert("Barbell Strategy", isPresented: $showConfirm) {
            Button("Cancel", role: .cancel) {
                syncBarbell(true)
            }
            Button("Continue", role: .destructive) {
                userVM.updateStrategyMode("SIGNAL_FOLLOW") {
                    // success
                } onFailure: {
                    syncBarbell(true)
                }
            }
        } message: {
            Text("Turning off Barbell Strategy will automatically close all open market positions. Continue?")
        }
    }
}

#Preview {
    ZStack {
        Color.colorTabBar.ignoresSafeArea()
        BarbellToggleCard()
            .environmentObject(UserViewModel())
            .padding()
    }
}
