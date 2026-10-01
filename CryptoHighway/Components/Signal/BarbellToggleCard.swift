//
//  BarbellToggleCard.swift
//  CryptoHighway
//

import SwiftUI

struct BarbellToggleCard: View {
    @EnvironmentObject var userVM: UserViewModel

    @State private var isBarbellOn: Bool = false
    @State private var showConfirm: Bool = false
    @State private var isUpdating: Bool = false
    @State private var feedbackText: String? = nil
    @State private var feedbackIcon: String = "checkmark.circle.fill"
    @State private var feedbackColor: Color = .brand
    @State private var showFeedback: Bool = false

    var body: some View {
        VStack(spacing: normalizeHeight(8)) {
            HStack {
                VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                    Text(AppLocale.t("signal.barbell.mode"))
                        .font(.inter(normalize(14), weight: .bold))
                        .foregroundStyle(Color.rdlMetin)

                    Text(AppLocale.t(isBarbellOn ? "signal.barbell.riskOn" : "signal.barbell.riskOff"))
                        .font(.inter(normalize(11), weight: .medium))
                        .foregroundStyle(Color.brandCyan)
                }

                Spacer()

                if isUpdating {
                    ProgressView()
                        .tint(Color.brandCyan)
                } else {
                    Toggle("", isOn: Binding(
                        get: { isBarbellOn },
                        set: { newValue in
                            if newValue {
                                turnOn()
                            } else {
                                showConfirm = true
                            }
                        }
                    ))
                    .toggleStyle(SwitchToggleStyle(tint: Color.brandCyan))
                    .labelsHidden()
                }
            }
        }
        .padding(.horizontal, normalizeWidth(12))
        .padding(.vertical, normalizeHeight(12))
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .foregroundStyle(Color.rdlKart)
        )
        .overlay {
            if showFeedback, let text = feedbackText {
                VStack(spacing: normalizeHeight(6)) {
                    Image(systemName: feedbackIcon)
                        .font(.system(size: normalize(24), weight: .semibold))
                        .foregroundStyle(feedbackColor)
                    Text(text)
                        .font(.inter(normalize(13), weight: .bold))
                        .foregroundStyle(Color.rdlMetin)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, normalizeWidth(24))
                .padding(.vertical, normalizeHeight(16))
                .background(
                    RoundedRectangle(cornerRadius: normalize(16))
                        .fill(Color.rdlDerinlik.opacity(0.95))
                        .overlay(
                            RoundedRectangle(cornerRadius: normalize(16))
                                .stroke(feedbackColor.opacity(0.3), lineWidth: 1)
                        )
                        .shadow(color: feedbackColor.opacity(0.2), radius: 12)
                )
                .transition(.scale.combined(with: .opacity))
            }
        }
        .onAppear {
            isBarbellOn = userVM.wallet?.strategyMode == "BARBELL"
        }
        .alert(AppLocale.t("wallet.barbellStrategy"), isPresented: $showConfirm) {
            Button(AppLocale.t("common.cancel"), role: .cancel) {}
            Button(AppLocale.t("common.continue"), role: .destructive) {
                turnOff()
            }
        } message: {
            Text(AppLocale.t("signal.barbell.offConfirm"))
        }
    }

    private func turnOn() {
        isUpdating = true
        userVM.updateStrategyMode("BARBELL") {
            isBarbellOn = true
            isUpdating = false
            // Strateji devreye girdi — mekanik switch onayı (feeling).
            SFXManager.shared.playEnhanced(.action, haptic: .medium)
            // Refresh + notification + feedback all handled centrally in updateStrategyMode
        } onFailure: {
            isBarbellOn = false
            isUpdating = false
        }
    }

    private func turnOff() {
        isUpdating = true
        userVM.updateStrategyMode("MISSION_FOLLOW") {
            isBarbellOn = false
            isUpdating = false
            SFXManager.shared.playEnhanced(.action, haptic: .medium)
            // Refresh + notification + feedback all handled centrally in updateStrategyMode
        } onFailure: {
            isBarbellOn = true
            isUpdating = false
        }
    }

    private func showFeedbackBanner(text: String, icon: String, color: Color) {
        hapticFeedback()
        feedbackText = text
        feedbackIcon = icon
        feedbackColor = color
        withAnimation(RDLMotion.honest(.spring(response: 0.4, dampingFraction: 0.7))) {
            showFeedback = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            withAnimation(RDLMotion.honest(.easeOut(duration: 0.3))) {
                showFeedback = false
            }
        }
    }
}

#Preview {
    ZStack {
        Color.rdlDerinlik.ignoresSafeArea()
        BarbellToggleCard()
            .environmentObject(UserViewModel())
            .padding()
    }
}
