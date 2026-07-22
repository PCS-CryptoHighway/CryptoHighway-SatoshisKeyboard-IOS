//
//  PurchaseAscensionHost.swift
//  CryptoHighway
//
//  MONEY IN — Ryu etkisi. Her GERÇEK satın alma bir TAÇ GİYME TÖRENİ olur:
//  ekran kararır, merkezden tier renginde bir IŞIK SÜTUNU yükselir, arkasında
//  ışın burst'ü açılır, bir taç kurulur, kuşandığın doktrin davulu düşer. Para
//  güce dönüştüğü an fiziksel olarak ekranı ele geçirir. Şiddet TAAHHÜDÜN
//  BOYUTUYLA ölçeklenir (Basic = kıvılcım, Ultimate/Founder = supernova).
//
//  Düz 2.2s checkmark yerine (PurchaseSuccessBadge) — makbuz değil, taç.
//  Global host (MainTabView), .purchaseAscension ile ateşlenir. Tek-atış,
//  kendini sonlandırır (repeatForever YOK, allowsHitTesting false).
//

import SwiftUI

extension Notification.Name {
    /// Gerçek satın alma başarısında post edilir (subscription / founder / pack).
    static let purchaseAscension = Notification.Name("purchaseAscension")
    /// Tören kapanınca — ertelenen achievement sahnesi replay edilsin diye.
    static let purchaseAscensionEnded = Notification.Name("purchaseAscensionEnded")
}

struct PurchaseAscensionPayload {
    let title: String        // "PREMIUM ASCENDED"
    let subtitle: String     // "Commander's Legacy"
    let accentHex: String    // tier rengi (hex)
    let rank: Int            // 0 Basic · 1 Premium · 2 Ultimate · 3 Founder — şiddet
}

// MARK: - Host

struct PurchaseAscensionHost: View {
    @State private var current: PurchaseAscensionPayload? = nil
    @State private var dismissTask: Task<Void, Never>? = nil

    var body: some View {
        ZStack {
            if let p = current {
                PurchaseAscensionOverlay(payload: p) { dismiss() }
                    .transition(.opacity)
                    .id(p.title + p.subtitle)
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .purchaseAscension)) { note in
            guard let p = note.object as? PurchaseAscensionPayload else { return }
            present(p)
        }
    }

    private func present(_ p: PurchaseAscensionPayload) {
        dismissTask?.cancel()
        CelebrationExclusion.purchaseAscensionActive = true
        withAnimation(.easeOut(duration: 0.22)) { current = p }
        let dwell: UInt64 = p.rank >= 2 ? 3_200_000_000 : 2_500_000_000
        dismissTask = Task { [dwell] in
            try? await Task.sleep(nanoseconds: dwell)
            // Rapid re-fire'da eski task iptal edilir; Task.sleep CancellationError'ı
            // try? yutar → guard olmazsa fall-through ile YENİ overlay'i yıkardı.
            guard !Task.isCancelled else { return }
            await MainActor.run { dismiss() }
        }
    }

    private func dismiss() {
        dismissTask?.cancel()
        CelebrationExclusion.purchaseAscensionActive = false
        // Tören bitti — ertelenmiş achievement sahnesi varsa replay edilsin.
        NotificationCenter.default.post(name: .purchaseAscensionEnded, object: nil)
        withAnimation(.easeIn(duration: 0.35)) { current = nil }
    }
}

// MARK: - Overlay

private struct PurchaseAscensionOverlay: View {
    let payload: PurchaseAscensionPayload
    let onDone: () -> Void

    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""

    @State private var dim: Double = 0
    @State private var pillar: CGFloat = 0        // ışık sütunu yükselişi (tek atış)
    @State private var burst: CGFloat = 0         // ışın burst'ü (tek atış)
    @State private var crownScale: CGFloat = 0.4
    @State private var crownOpacity: Double = 0
    @State private var textOpacity: Double = 0

    private var accent: Color { Color(hex: payload.accentHex) }
    private var rays: Int { payload.rank >= 2 ? 24 : 16 }
    private var isSupernova: Bool { payload.rank >= 2 }

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width, h = geo.size.height
            ZStack {
                // 1) Dünya kararır — sahne törene toplanır.
                Color.black.opacity(dim * 0.72).ignoresSafeArea()

                // 2) IŞIK SÜTUNU — merkezden tier renginde yükselir (dikey pillar).
                LinearGradient(
                    colors: [.clear, accent.opacity(0.45 * pillar), accent.opacity(0.10 * pillar), .clear],
                    startPoint: .bottom, endPoint: .top
                )
                .frame(width: w * (0.30 + 0.20 * pillar))
                .frame(maxHeight: .infinity)
                .blur(radius: normalize(18))
                .blendMode(.plusLighter)
                .ignoresSafeArea()

                // 3) Merkez bloom — patlayıp söner (plusLighter ışık).
                RadialGradient(
                    colors: [accent.opacity(0.55 * pillar), accent.opacity(0.14 * pillar), .clear],
                    center: .center, startRadius: 0,
                    endRadius: max(w, h) * (0.28 + 0.62 * pillar)
                )
                .blendMode(.plusLighter)
                .ignoresSafeArea()

                // 4) IŞIN BURST — tacın arkasında açılan ışınlar (tek atış).
                ForEach(0..<rays, id: \.self) { i in
                    Capsule()
                        .fill(accent.opacity(Double(sin(min(max(burst, 0), 1) * .pi)) * (isSupernova ? 0.8 : 0.65)))
                        .frame(width: normalize(isSupernova ? 3.5 : 2.5), height: normalize(isSupernova ? 60 : 44))
                        .offset(y: -normalize(72) - burst * normalize(isSupernova ? 64 : 46))
                        .rotationEffect(.degrees(Double(i) / Double(rays) * 360))
                }
                .position(x: w * 0.5, y: h * 0.42)

                // 5) TAÇ + ünvan — törenin kalbi.
                VStack(spacing: normalizeHeight(10)) {
                    Image(systemName: "crown.fill")
                        .font(.system(size: normalize(isSupernova ? 54 : 42), weight: .black))
                        .foregroundStyle(accent)
                        .shadow(color: accent.opacity(0.7), radius: normalize(isSupernova ? 22 : 16))
                        .scaleEffect(crownScale)
                        .opacity(crownOpacity)

                    Text(payload.title)
                        .font(.system(size: normalize(isSupernova ? 26 : 22), weight: .black, design: .monospaced))
                        .foregroundStyle(accent)
                        .tracking(3)
                        .shadow(color: accent.opacity(0.6), radius: normalize(12))
                        .multilineTextAlignment(.center)

                    Text(payload.subtitle)
                        .font(.system(size: normalize(13), weight: .bold, design: .monospaced))
                        .foregroundStyle(Color(hex: "E8E0CD").opacity(0.9))
                        .tracking(2)
                }
                .position(x: w * 0.5, y: h * 0.42)
                .opacity(textOpacity)
            }
        }
        .allowsHitTesting(false)
        .onAppear { animate() }
    }

    private func animate() {
        // Doktrin davulu — törenin vuruşu (worn yoksa güçlü .win).
        let sting = IdentitySet(rawValue: wornRaw)?.sting ?? ActionSound.win
        SFXManager.shared.playEnhanced(sting, haptic: isSupernova ? .heavy : .successPop)
        AmbienceManager.shared.duck(to: 0.08, restoreAfter: 3.0)
        // Foundations of Feel — taç giyme ekranı sarsar (üst tier = daha ağır).
        NotificationCenter.default.post(name: .screenShake, object: CGFloat(isSupernova ? 0.85 : 0.4))

        // Dim + pillar erupts.
        withAnimation(.easeOut(duration: 0.28)) { dim = 1 }
        withAnimation(.easeOut(duration: 0.55)) { pillar = 1 }

        // Burst açılır (tek atış).
        withAnimation(.easeOut(duration: 0.7)) { burst = 1 }

        // Taç kurulur — spring overshoot.
        withAnimation(.spring(response: 0.42, dampingFraction: 0.6).delay(0.1)) {
            crownScale = 1.0
            crownOpacity = 1
            textOpacity = 1
        }

        // Pillar + bloom sönümlenir (tören oturur).
        withAnimation(.easeIn(duration: 0.9).delay(0.7)) { pillar = 0.22 }
    }
}
