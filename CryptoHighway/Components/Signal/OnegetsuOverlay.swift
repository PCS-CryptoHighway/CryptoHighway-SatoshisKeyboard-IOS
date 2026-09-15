//
//  OnegetsuOverlay.swift
//  CryptoHighway
//
//  Laser-Focus-AGAIN — Omegatsu silence effect
//

import SwiftUI

struct OnegetsuOverlay: View {
    @ObservedObject var store: LFAStore
    /// 🔴 FAZDA BOŞA DOKUNUŞ OLMAZ (2026-08-24).
    ///
    /// Onegetsu 1.000.000 P1X ister ve prod ölçümüne göre oyuncuların
    /// **%88'inin** bakiyesi bunu karşılamıyor (medyan 3.000). Bakiye
    /// yetmezken sağ bölgeye basmak sunucuda REDDEDİLİYOR ve reddedilen
    /// aksiyon Redis'e hiç girmediği için skor da APS de artmıyordu —
    /// yani oyuncu fazın zirvesinde boşa dokunuyordu ve sebebini göremiyordu.
    ///
    /// Karar: bakiye yetmiyorsa sağ bölge de **Normal** gönderir. Oyuncu her
    /// dokunuşta skor alır. Sunucu kuralı DEĞİŞMEDİ (Onegetsu hâlâ 1M ister);
    /// değişen tek şey, istemcinin ödeyemeyeceği bir aksiyonu göndermemesi.
    ///
    /// Faz açılışında BİR KEZ okunur: 3,7 saniyede bakiye anlamlı ölçüde
    /// değişmez ve sıcak yolda okuma yapmak 120Hz bütçesini yer.
    @State private var onegetsuKarsilaniyor = false

    // Phase states
    @State private var bgOpacity: Double = 1.0
    @State private var laserScaleX: CGFloat = 0.0
    @State private var laserOpacity: Double = 0.0
    @State private var dustOpacity: Double = 0.0
    @State private var pulseIntensity: Double = 0.0
    @State private var particles: [LaserDustParticle] = []

    private let heavyFeedback = UIImpactFeedbackGenerator(style: .heavy)
    private let lightFeedback = UIImpactFeedbackGenerator(style: .light)

    var body: some View {
        GeometryReader { geo in
            let center = CGPoint(x: geo.size.width / 2, y: geo.size.height / 2)

            ZStack {
                // 1. Bembeyaz arka plan — silence everything
                Color.white
                    .opacity(bgOpacity)
                    .ignoresSafeArea()

                // 2. Laser system — black infinite line
                ZStack {
                    // Outer dust shadow
                    Capsule()
                        .fill(Color.black.opacity(0.02))
                        .frame(width: geo.size.width * 1.4, height: 80)
                        .blur(radius: 35)
                        .opacity(dustOpacity)

                    // Mid glow
                    Capsule()
                        .fill(Color.black.opacity(0.06 + pulseIntensity * 0.04))
                        .frame(width: geo.size.width * 1.4, height: 24)
                        .blur(radius: 14)
                        .opacity(dustOpacity)

                    // Inner shadow
                    Rectangle()
                        .fill(Color.black.opacity(0.12 + pulseIntensity * 0.08))
                        .frame(width: geo.size.width * 1.4, height: 4)
                        .blur(radius: 3)
                        .opacity(laserOpacity)

                    // Core — single molecule black line
                    Rectangle()
                        .fill(Color.black)
                        .frame(width: geo.size.width * 1.4, height: 1.5)
                        .opacity(laserOpacity)
                        .shadow(color: .black.opacity(0.5), radius: 1)
                }
                .scaleEffect(x: laserScaleX, y: 1.0, anchor: .center)
                .position(center)

                // 3. Dust particles — drifting from laser line
                ForEach(particles) { p in
                    Circle()
                        .fill(Color.black.opacity(p.opacity))
                        .frame(width: p.size, height: p.size)
                        .blur(radius: p.blur)
                        .offset(x: p.x, y: p.y)
                        .position(center)
                }

                // Plan §60 PASS 28 — Multi-touch surface (4 simultaneous fingers).
                // Eski `.onTapGesture` SwiftUI single-touch'tu — 4 parmakla atan
                // user'ın 3 tap'i kayıp oluyordu (boss phase score eksik). Şimdi:
                //   tap → recordOmegatsuTap (Onegetsu +1 APS, +10 combo base ×
                //         phase 10× × streak × omegatsu_master)
                //   swipe → recordOmegatsuSwipe (Dash +3 APS)
                // 2026-05-11 — Spec NOTE re-interpretation: tap → Onegetsu
                // (eski Normal'a dönüştürme kaldırıldı). Combo katlanır.
                // Cytus II / Phigros pattern'i — biological input adaleti garantili.
                MultiTouchTapView(
                    maxTouches: 4,
                    swipeThresholdPt: 30,
                    onTap: { handleTap(onegetsu: false) },
                    onSwipe: { handleSwipe() },
                    // 🔴 BÖLGE AYRIMI (K-LFA-1, 2026-08-24): sağ üçte bir
                    // Onegetsu, gerisi Normal. Önceki hâl faz içindeki HER
                    // dokunuşu Onegetsu yapıyordu ve oyuncuların %88'i onu
                    // ödeyemediği için fazın tamamı sunucuda REDDEDİLİYORDU.
                    // ⚠ Bu YENİ BİR GESTURE DEĞİL: aynı tap, yalnız başladığı
                    // yer okunuyor. Tap zone gesture yasağı korunur.
                    onTapAt: { oran in handleTap(onegetsu: oran >= 2.0 / 3.0 && onegetsuKarsilaniyor) }
                )
            }
        }
        .background(Color.clear)
        .onAppear {
            onegetsuKarsilaniyor =
                UserDefaults.standard.double(forKey: LFAStore.p1xKopruAnahtari)
                >= LFAStore.onegetsuP1xBedeli
            startAnimation()
        }
    }

    // MARK: - Main Animation Sequence

    private func startAnimation() {
        heavyFeedback.prepare()
        if SFXManager.shared.hapticEnabled { heavyFeedback.impactOccurred() }
        spawnDust()

        // t=0: Laser shoots across — instant
        withAnimation(RDLMotion.honest(RDLMotion.tapIn)) {
            laserScaleX = 1.0
            laserOpacity = 1.0
        }

        // t=0.06: Dust cloud appears
        withAnimation(RDLMotion.honest(RDLMotion.arrive)?.delay(0.06)) {
            dustOpacity = 1.0
        }

        // t=0.5: White background begins fade
        withAnimation(RDLMotion.honest(.linear(duration: 3.2).delay(0.5), travel: false)) {
            bgOpacity = 0.0
        }

        // t=2.5: Laser and dust fade out
        withAnimation(RDLMotion.honest(.easeIn(duration: 1.2).delay(2.5), travel: false)) {
            laserOpacity = 0.0
            dustOpacity = 0.0
        }
    }

    // MARK: - Tap / Swipe Handlers (Plan §60 PASS 28 multi-touch)

    private func handleTap(onegetsu: Bool) {
        store.recordOmegatsuTap(onegetsu: onegetsu)
        SFXManager.shared.playAttackThrottled(.lfaHit)
        if SFXManager.shared.hapticEnabled { lightFeedback.impactOccurred() }
        // Brief intensity pulse
        withAnimation(RDLMotion.honest(.easeOut(duration: 0.05))) {
            pulseIntensity = 1.0
        }
        withAnimation(RDLMotion.honest(.easeIn(duration: 0.2).delay(0.05))) {
            pulseIntensity = 0.0
        }

        // Small tap dust burst
        spawnTapDust()
    }

    /// Plan §60 PASS 28 — phase'de swipe Dash action olarak gönderilir.
    /// User'ın "biyolojik APS adaleti" niyeti: tap +1 APS, swipe +3 APS.
    private func handleSwipe() {
        store.recordOmegatsuSwipe()
        SFXManager.shared.playAttackThrottled(.lfaDash)
        if SFXManager.shared.hapticEnabled { heavyFeedback.impactOccurred() }
        // Heavier intensity pulse for Dash
        withAnimation(RDLMotion.honest(.easeOut(duration: 0.05))) {
            pulseIntensity = 1.0
        }
        withAnimation(RDLMotion.honest(.easeIn(duration: 0.25).delay(0.05))) {
            pulseIntensity = 0.0
        }

        spawnTapDust()
    }

    // MARK: - Dust Particles

    private func spawnDust() {
        let count = 24
        particles = (0..<count).map { _ in
            LaserDustParticle(
                size: CGFloat.random(in: 1.5...5),
                x: CGFloat.random(in: -200...200),
                y: 0,
                opacity: 0,
                blur: CGFloat.random(in: 0.5...2.5)
            )
        }

        // Drift outward from laser line
        withAnimation(RDLMotion.honest(.easeOut(duration: 1.2).delay(0.1))) {
            particles = particles.map { p in
                var np = p
                np.y = CGFloat.random(in: -30...30)
                np.opacity = Double.random(in: 0.08...0.25)
                return np
            }
        }

        // Fade out
        withAnimation(RDLMotion.honest(.easeIn(duration: 1.5).delay(2.0))) {
            particles = particles.map { p in
                var np = p
                np.opacity = 0
                np.y = p.y * 2.5
                return np
            }
        }
    }

    private func spawnTapDust() {
        let tapParticles = (0..<6).map { _ in
            LaserDustParticle(
                size: CGFloat.random(in: 1...3),
                x: CGFloat.random(in: -100...100),
                y: CGFloat.random(in: -3...3),
                opacity: Double.random(in: 0.1...0.3),
                blur: CGFloat.random(in: 0.5...2)
            )
        }
        let tapIDs = Set(tapParticles.map { $0.id })
        particles.append(contentsOf: tapParticles)

        // Animate outward
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.02) {
            withAnimation(RDLMotion.honest(RDLMotion.arrive)) {
                for i in particles.indices where tapIDs.contains(particles[i].id) {
                    particles[i].y = CGFloat.random(in: -25...25)
                }
            }
        }

        // Fade tap particles
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            withAnimation(RDLMotion.honest(.easeIn(duration: 0.3))) {
                for i in particles.indices where tapIDs.contains(particles[i].id) {
                    particles[i].opacity = 0
                }
            }
        }

        // Clean up
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
            particles.removeAll { tapIDs.contains($0.id) }
        }
    }
}

// MARK: - Dust Particle Model

private struct LaserDustParticle: Identifiable {
    let id = UUID()
    var size: CGFloat
    var x: CGFloat
    var y: CGFloat
    var opacity: Double
    var blur: CGFloat
}
