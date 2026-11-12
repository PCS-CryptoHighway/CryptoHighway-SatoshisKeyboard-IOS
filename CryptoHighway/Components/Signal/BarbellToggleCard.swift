//
//  BarbellToggleCard.swift
//  CryptoHighway
//

import SwiftUI

struct BarbellToggleCard: View {
    @EnvironmentObject var userVM: UserViewModel

    @State private var showConfirm: Bool = false
    @State private var isUpdating: Bool = false
    @State private var feedbackText: String? = nil
    @State private var feedbackIcon: String = "checkmark.circle.fill"
    @State private var feedbackColor: Color = Color.rdlVurgu
    @State private var showFeedback: Bool = false

    // 🔴 ÇİFT KAYNAK (2026-10-08, kabul turu iOS sk 59799879): aynı hesapta
    // Signal ekranı "Piyasa riski kapalı", Activity "%10 piyasa riski aktif"
    // yazdı — iki dilde. Kart Barbell durumunu yerel bir `@State`e
    // kopyalıyor ve yalnız `.onAppear`da okuyordu; cüzdan o anda henüz
    // inmemişse (`wallet == nil`) kopya "kapalı" doğuyor ve cüzdan gelince
    // GÜNCELLENMİYORDU. Oysa durumun tek sahibi Server `MemoryCore.strategyMode`
    // (GET /memory-cores → `UserWallet.strategyMode`); istemcide onun tek
    // türevi `UserWallet.isBarbellActive`.
    //
    // Artık kart cüzdanı DOĞRUDAN okur; kopya yok. `nil` cüzdan "bilinmiyor"
    // demektir, "kapalı" değil — o hâlde ne "kapalı" yazılır ne de anahtar
    // çizilir (ölçülemeyen "ölçülemedi" yazılır).
    // Nöbet: `tools/numbers/sk_barbell_kaynak_guard.py` (B1–B5).
    private var barbellDurumu: Bool? {
        userVM.wallet.map(\.isBarbellActive)
    }

    var body: some View {
        VStack(spacing: normalizeHeight(8)) {
            HStack {
                VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                    Text(AppLocale.t("signal.barbell.mode"))
                        .font(.inter(normalize(14), weight: .bold))
                        .foregroundStyle(Color.rdlMetin)

                    // Cüzdan henüz yoksa "—": bilinmiyor, kapalı DEĞİL.
                    Text(barbellDurumu.map { AppLocale.t($0 ? "signal.barbell.riskOn" : "signal.barbell.riskOff") } ?? "—")
                        .font(.inter(normalize(11), weight: .medium))
                        .foregroundStyle(barbellDurumu == nil ? Color.rdlSoluk : Color.brandCyan)
                }

                Spacer()

                if isUpdating || barbellDurumu == nil {
                    ProgressView()
                        .tint(Color.brandCyan)
                } else {
                    Toggle("", isOn: Binding(
                        get: { barbellDurumu == true },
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
        .alert(AppLocale.t("wallet.barbellStrategy"), isPresented: $showConfirm) {
            Button(AppLocale.t("common.cancel"), role: .cancel) {}
            Button(AppLocale.t("common.continue"), role: .destructive) {
                turnOff()
            }
        } message: {
            Text(AppLocale.t("signal.barbell.offConfirm"))
        }
    }

    // Başarıda cüzdanı `updateStrategyMode` yazar (`receiveValue` +
    // `getUserWallet(forceRefresh:)`); kart ayrıca bir şey tutmaz.
    // Başarısızlıkta cüzdan değişmediği için anahtar kendiliğinden eski
    // hâline döner.
    private func turnOn() {
        isUpdating = true
        userVM.updateStrategyMode("BARBELL") {
            isUpdating = false
            // Strateji devreye girdi — mekanik switch onayı (feeling).
            SFXManager.shared.playEnhanced(.action, haptic: .medium)
            // Refresh + notification + feedback all handled centrally in updateStrategyMode
        } onFailure: {
            isUpdating = false
        }
    }

    private func turnOff() {
        isUpdating = true
        userVM.updateStrategyMode("MISSION_FOLLOW") {
            isUpdating = false
            SFXManager.shared.playEnhanced(.action, haptic: .medium)
            // Refresh + notification + feedback all handled centrally in updateStrategyMode
        } onFailure: {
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
