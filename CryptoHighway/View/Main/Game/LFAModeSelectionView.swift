//
//  LFAModeSelectionView.swift
//  CryptoHighway
//

import SwiftUI

struct LFAModeSelectionView: View {
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var lfaStore: LFAStore
    @EnvironmentObject var lfaVM: LFAViewModel
    @EnvironmentObject var userVM: UserViewModel

    var body: some View {
        ZStack {
            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))

            VStack(spacing: 0) {
                Header(pageName: "Laser Focus Again Core")

                ScrollView(showsIndicators: false) {
                    VStack(spacing: normalizeHeight(16)) {

                        // Title
                        VStack(spacing: normalizeHeight(6)) {
                            Text("LASER FOCUS AGAIN CORE")
                                .font(.inter(normalize(13), weight: .bold))
                                .foregroundStyle(Color.rdlMetin.opacity(0.5))
                                .tracking(2)

                            Text(AppLocale.t("lfa.mode.tagline"))
                                .font(.inter(normalize(14), weight: .medium))
                                .foregroundStyle(Color.rdlMetin.opacity(0.7))
                        }
                        .padding(.top, normalizeHeight(20))

                        // Play button
                        // A · SONUÇLU — Core oturumunu başlatır.
                        Button {
                            SFXManager.shared.playEnhanced(.action, haptic: .medium)
                            startCore()
                        } label: {
                            HStack(spacing: normalizeWidth(16)) {
                                ZStack {
                                    Circle()
                                        .fill(Color.brandCyan.opacity(0.15))
                                        .frame(width: normalizeWidth(52), height: normalizeWidth(52))

                                    Image(systemName: "bolt.fill")
                                        .font(.system(size: normalize(20), weight: .semibold))
                                        .foregroundStyle(Color.brandCyan)
                                }

                                VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                                    Text("Core")
                                        .font(.inter(normalize(16), weight: .bold))
                                        .foregroundStyle(Color.rdlMetin)

                                    Text("Tap, combo, unleash Omegatsu")
                                        .font(.inter(normalize(12), weight: .medium))
                                        .foregroundStyle(Color.rdlMetin.opacity(0.5))
                                }

                                Spacer()

                                Image(systemName: "chevron.right")
                                    .font(.system(size: normalize(14), weight: .semibold))
                                    .foregroundStyle(Color.rdlMetin.opacity(0.3))
                            }
                            .padding(.horizontal, normalizeWidth(16))
                            .padding(.vertical, normalizeHeight(16))
                            .background(
                                RoundedRectangle(cornerRadius: normalize(12))
                                    .fill(Color.white.opacity(0.06))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: normalize(12))
                                            .strokeBorder(Color.brandCyan.opacity(0.15), lineWidth: 1)
                                    )
                            )
                        }
                        .buttonStyle(ScaleButtonStyle())

                    }
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.bottom, normalizeHeight(40))
                }
            }
        }
        .onAppear {
            lfaVM.fetchEquippedItems()
        }
    }

    private func startCore() {
        lfaStore.configureEquipmentStats(
            cpsMaxLimit: lfaVM.cpsMaxLimit,
            mugetsuMultiplier: lfaVM.mugetsuMultiplier,
            cpsPerTrigger: lfaVM.cpsPerTrigger,
            hasCPSMaster: lfaVM.hasCPSMaster
        )
        // resetGame() KALDIRILDI — LFA 7/24 aktif
        router.pushLFAPlay()
    }

}

#Preview {
    LFAModeSelectionView()
        .environmentObject(MainFlowRouter())
        .environmentObject(LFAStore())
        .environmentObject(LFAViewModel())
        .environmentObject(UserViewModel())
}
