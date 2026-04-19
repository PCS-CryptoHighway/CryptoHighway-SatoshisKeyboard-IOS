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

                guard !hasLoaded else { return }
                hasLoaded = true

                lfaVM.getLfaItems {
                    lfaStore.setItems(lfaVM.items)
                }

                lfaVM.fetchEquippedItems()
                syncEquipmentStats()
            }
            .onChange(of: lfaVM.equippedItems) { _, _ in
                syncEquipmentStats()
            }
            .onDisappear {
                // resetGame() KALDIRILDI — LFA 7/24 aktif, combo sunucuda kalıcı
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
        ZStack {
            RoundedRectangle(cornerRadius: normalize(32))
                .foregroundStyle(.colorTextDark.opacity(0.1))

            Button {
                lfaStore.sendNormal()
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
                // Left button: Ultimate
                Button {
                    lfaStore.sendUltimate()
                    haptic.impactOccurred()
                } label: {
                    ZStack {
                        Image("electric")
                        Text("\(lfaStore.displayCombo)X")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(.white)
                    }
                }

                Spacer()

                // Right button: Onegetsu
                Button {
                    lfaStore.sendOnegetsu()
                    haptic.impactOccurred()
                } label: {
                    ZStack {
                        Image("lfa_circle")
                            .opacity(0.6)
                    }
                }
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
