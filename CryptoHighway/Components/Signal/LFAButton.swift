//
//  LFAButton.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 12.12.2025.
//

import SwiftUI

struct LFAButton: View {
    @EnvironmentObject var lfaVM: LFAViewModel
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var lfaStore: LFAStore
    
    let timer = Timer.publish(every: 0.1, on: .main, in: .common).autoconnect()
    @State private var lastFrameTime: Date = Date()
    
    // Titreşim için
    let haptic = UIImpactFeedbackGenerator(style: .medium)
    
    var body: some View {
        ZStack {
            // MARK: - 1. KATMAN: Arka Plan
            RoundedRectangle(cornerRadius: normalize(32))
                .foregroundStyle(.colorTextDark.opacity(0.1))
            
            // MARK: - 2. KATMAN: Ortadaki Click Butonu
            Button {
                lfaStore.click()
            } label: {
                ZStack {
                    Circle()
                        .frame(width: normalizeWidth(42), height: normalizeWidth(42))
                        .foregroundStyle(.colorTextDark)
                    Image("CaretDown")
                        .resizable()
                        .renderingMode(.template)
                        .frame(width: normalizeWidth(25), height: normalizeWidth(25))
                        .foregroundStyle(.colorBackgroundDark)
                }
            }
            
            // MARK: - 3. KATMAN: Sol ve Sağ Butonlar
            HStack {
                // MARK: SOL BUTON
                Button {
                    if lfaStore.combo <= 0 { return }
                    haptic.impactOccurred()
                    lfaVM.comboClaims(combo: lfaStore.combo) {
                        lfaStore.resetGame()
                        userVM.getUserWallet(forceRefresh: true)
                    }
                } label: {
                    ZStack {
                        Image("electric")
                        Text("\(formatToShortNumber(lfaStore.combo))X")
                            .font(.dmSans(normalize(12), weight: .bold))
                            .foregroundStyle(.colorPrimary2)
                    }
                }
                .disabled(lfaVM.comboClaimsLoading || lfaStore.combo == 0)
                
                Spacer()
                
                // MARK: SAĞ BUTON (OneGetsu)
                Button {
                    // Buton aksiyonu
                } label: {
                    Image("oneGetsu")
                }
                .background {
                    RippleEffect(isActive: lfaStore.isOnegetsuActive)
                }
                .shakeRotation(isActive: lfaStore.isOnegetsuActive, intensity: 10)
            }
            .padding(.horizontal, normalizeWidth(11))
        }
        .frame(width: normalizeWidth(130), height: normalizeHeight(55))
        .padding(.bottom, normalizeHeight(40))
        .onReceive(timer) { currentTime in
            let deltaTime = currentTime.timeIntervalSince(lastFrameTime)
            lastFrameTime = currentTime
            lfaStore.tick(deltaTime: deltaTime)
        }
        .onAppear {
            lastFrameTime = Date()
            lfaVM.getLfaItems {
                lfaStore.setItems(lfaVM.items)
            }
            haptic.prepare()
        }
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
                .animation(isActive ? .easeOut(duration: duration) : .linear(duration: 0), value: isActive)
            
            // Halka 2
            Circle()
                .stroke(Color.colorPrimary2.opacity(0.7), lineWidth: 2)
                .frame(width: normalizeWidth(40), height: normalizeWidth(40))
                .scaleEffect(isActive ? 2 : 1)
                .opacity(isActive ? 0 : 1)
                .animation(isActive ? .easeOut(duration: duration).delay(0.1) : .linear(duration: 0), value: isActive)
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
        self.modifier(ShakeRotationModifier(intensity: intensity, shakes: 30, progress: isActive ? 1 : 0))
            .animation(isActive ? .linear(duration: 0.6) : .linear(duration: 0), value: isActive)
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
