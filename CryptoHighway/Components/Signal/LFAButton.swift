//
//  LFAButton.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 12.12.2025.
//

import Combine
import SwiftUI

struct LFAButton: View {
    @EnvironmentObject var lfaVM: LFAViewModel
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var lfaStore: LFAStore

    @State private var hasLoaded = false
    let haptic = UIImpactFeedbackGenerator(style: .medium)

    var body: some View {
        buttonContent
            .onAppear {
                haptic.prepare()
                lfaStore.startTimer()

                // getLfaItems sadece bir kez çağrılır - tekrar onAppear tetiklenirse çalışmaz
                guard !hasLoaded else { return }
                hasLoaded = true

                lfaVM.getLfaItems {
                    lfaStore.setItems(lfaVM.items)
                }

                // Fetch equipped items for gameplay stats
                lfaVM.fetchEquippedItems()
                // Configure with current stats (may already be loaded from Activity)
                syncEquipmentStats()
            }
            .onChange(of: lfaVM.equippedItems) { _, _ in
                syncEquipmentStats()
            }
            .onDisappear {
                lfaStore.stopTimer()
                // Auto-claim combo when leaving if combo > 0 (Mini mode on Activity)
                if lfaStore.combo > 0 {
                    lfaVM.comboClaims(combo: lfaStore.combo) {
                        userVM.getUserWallet(forceRefresh: true)
                    }
                    lfaStore.resetGame()
                }
            }
            .safeAreaPadding(.bottom, normalizeHeight(82))
    }

    private func syncEquipmentStats() {
        lfaStore.configureEquipmentStats(
            cpsMaxLimit: lfaVM.cpsMaxLimit,
            mugetsuMultiplier: lfaVM.mugetsuMultiplier,
            cpsPerTrigger: lfaVM.cpsPerTrigger,
            hasCPSMaster: lfaVM.hasCPSMaster
        )
    }

    var buttonContent: some View {
        // ... (Bu kısım tamamen aynı kalacak, kodlarını koru) ...
        ZStack {
            RoundedRectangle(cornerRadius: normalize(32))
                .foregroundStyle(.colorTextDark.opacity(0.1))

            Button {
                lfaStore.click()
                haptic.impactOccurred()
            } label: {
                ZStack {
                    Circle()
                        .frame(
                            width: normalizeWidth(42),
                            height: normalizeWidth(42)
                        )
                        .foregroundStyle(.brand)
                    Image("cryptohighway2")
                        .resizable()
                        .renderingMode(.template)
                        .frame(
                            width: normalizeWidth(25),
                            height: normalizeWidth(25)
                        )
                        .foregroundStyle(.colorBackgroundDark)
                }
            }

            HStack {
                // Left button: Claim combo
                Button {
                    if lfaStore.combo <= 0 { return }
                    haptic.impactOccurred()
                    let finalCombo = lfaStore.combo
                    lfaVM.comboClaims(combo: finalCombo) {
                        userVM.getUserWallet(forceRefresh: true)
                        NotificationCenter.default.post(
                            name: .showInAppToast,
                            object: nil,
                            userInfo: ["title": "Claimed!", "message": "\(finalCombo)x combo deposited"]
                        )
                    }
                    lfaStore.resetGame()
                } label: {
                    ZStack {
                        Image("electric")
                        if lfaVM.comboClaimsLoading {
                            ProgressView()
                                .tint(.white)
                                .scaleEffect(0.7)
                        } else {
                            Text("\(lfaStore.combo)X")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundStyle(.white)
                        }
                    }
                }
                .disabled(lfaVM.comboClaimsLoading || lfaStore.combo == 0)

                Spacer()

                // Right button: Open LFA modes
                Button {
                    haptic.impactOccurred()
                    // No longer Onegetsu from Activity — user opens LFA modes instead
                } label: {
                    ZStack {
                        Image("lfa_circle")
                            .opacity(0.6)
                    }
                }
                .disabled(true)
            }
            .padding(.horizontal, normalizeWidth(11))
        }
        .frame(width: normalizeWidth(130), height: normalizeHeight(55))
        .contentShape(Rectangle())
    }
}

// MARK: - Yardımcı Animasyon Yapıları

struct RippleEffect: View {
    var isActive: Bool

    // Animasyon Süresi (Shake ile aynı olmalı)
    private let duration: Double = 0.6

    var body: some View {
        ZStack {
            // Halka 1
            Circle()
                .stroke(Color.colorPrimary2, lineWidth: 2)
                .frame(width: normalizeWidth(40), height: normalizeWidth(40))
                .scaleEffect(isActive ? 2.5 : 1)
                .opacity(isActive ? 0 : 1)
                .animation(
                    isActive
                        ? .easeOut(duration: duration) : .linear(duration: 0),
                    value: isActive
                )

            // Halka 2
            Circle()
                .stroke(Color.colorPrimary2.opacity(0.7), lineWidth: 2)
                .frame(width: normalizeWidth(40), height: normalizeWidth(40))
                .scaleEffect(isActive ? 2 : 1)
                .opacity(isActive ? 0 : 1)
                .animation(
                    isActive
                        ? .easeOut(duration: duration).delay(0.1)
                        : .linear(duration: 0),
                    value: isActive
                )
        }
        .opacity(isActive ? 1 : 0)
        .animation(nil, value: isActive)
    }
}

// MARK: - ROTATION SHAKE (Olduğu Yerde Titreme)
struct ShakeRotationModifier: ViewModifier, Animatable {
    var intensity: Double
    var shakes: Double
    var progress: Double

    var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    func body(content: Content) -> some View {
        content
            .rotationEffect(
                .degrees(intensity * sin(progress * .pi * shakes))
            )
    }
}

extension View {
    func shakeRotation(isActive: Bool, intensity: Double = 10) -> some View {
        self.modifier(
            ShakeRotationModifier(
                intensity: intensity,
                shakes: 30,
                progress: isActive ? 1 : 0
            )
        )
        .animation(
            isActive ? .linear(duration: 0.6) : .linear(duration: 0),
            value: isActive
        )
    }
}

#Preview {
    ZStack {
        Color.colorBackgroundDark.ignoresSafeArea()
        LFAButton()
            .environmentObject(LFAViewModel())
            .environmentObject(LFAStore())
            .environmentObject(UserViewModel())
    }
}

/*
 export const calculateMR = (timestamps: number[]) => {
   if (timestamps.length < 5) return 0;

   let maxCPS = 0;
   const K = 4;

   for (let i = K; i < timestamps.length; i++) {
     const timeStart = timestamps[i - K];
     const timeEnd = timestamps[i];

     const deltaT = timeEnd - timeStart;

     if (deltaT > 0) {
       const currentCPS = K / (deltaT / 1000);

       if (currentCPS > maxCPS) {
         maxCPS = currentCPS;
       }
     }
   }
   return parseFloat(maxCPS.toFixed(6));
 };
*/
