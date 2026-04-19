//
//  OnegetsuOverlay.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 17.12.2025.
//

import SwiftUI

struct OnegetsuOverlay: View {
    @ObservedObject var store: LFAStore
    
    // Opaklık animasyonu için state
    @State private var contentOpacity: Double = 1.0
    
    // Slash (Işık) Animasyonu
    @State private var showSlash: Bool = false
    @State private var slashOpacity: Double = 0.0
    @State private var slashHeight: CGFloat = 0.0
    
    let heavyFeedback = UIImpactFeedbackGenerator(style: .heavy)
    let lightFeedback = UIImpactFeedbackGenerator(style: .light)
    
    var body: some View {
        ZStack {
            // 1. Siyah Arka Plan
            Color.black
                .opacity(contentOpacity) // Tüm görünümün opaklığını buradan yönetiyoruz
                .ignoresSafeArea()
            
            // 2. Slash Efekti
            if showSlash {
                ZStack {
                    Capsule().fill(Color.white.opacity(0.03)).frame(width: 60, height: slashHeight)
                    Capsule().fill(Color.white.opacity(0.08)).frame(width: 30, height: slashHeight)
                    Capsule().fill(Color.white.opacity(0.25)).frame(width: 12, height: slashHeight)
                        .shadow(color: .white.opacity(0.8), radius: 15)
                    Capsule().fill(Color.white).frame(width: 3, height: slashHeight)
                        .shadow(color: .white, radius: 8)
                }
                .opacity(slashOpacity)
            }
        }
        // Full Screen Cover içinde olduğumuz için transparan arka plan gerekli
        .background(Color.clear)
        .contentShape(Rectangle())
        .onTapGesture {
            handleTap()
        }
        .onAppear {
            // View açıldığında animasyonu başlat
            startOpeningAnimation()
        }
    }
    
    private func startOpeningAnimation() {
        // Haptic Feedback
        heavyFeedback.prepare()
        heavyFeedback.impactOccurred()
        
        // İlk slash'i çak
        triggerSlash()
        
        // 3.7 Saniye boyunca yavaşça yok ol (Fade Out)
        // fullScreenCover açıldığında opacity 1.0'dır (Simsiyah).
        // Buradan 0'a doğru iner.
        withAnimation(.linear(duration: 3.7)) {
            contentOpacity = 0.0
        }
    }
    
    private func handleTap() {
        store.recordOmegatsuTap()
        lightFeedback.impactOccurred()
        triggerSlash()
    }
    
    private func triggerSlash() {
        showSlash = true
        slashHeight = UIScreen.main.bounds.height
        slashOpacity = 0.0
        
        // Çok hızlı çizgi açılışı
        withAnimation(.easeOut(duration: 0.1)) {
            slashOpacity = 1.0
        }
        
        // Çizginin sönmesi
        withAnimation(.easeOut(duration: 0.3).delay(0.1)) {
            slashOpacity = 0.0
        }
    }
}
