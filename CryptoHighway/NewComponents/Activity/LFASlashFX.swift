//
//  LFASlashFX.swift
//  CryptoHighway
//
//  Her tap'te ekranda çıkan LAZER/SLASH — LFA'nın görsel şöleni (MLBB Ryu etkisi).
//  Kullanıcı: rakamlara değil, TAP LAZERLERİNE odaklan. Kuşandığın doktrin her
//  darbeyi kendi enerjisine çevirir (Ryu-skin): BUSHIDŌ altın katana / TEMPEST
//  cyan şimşek / TETSU turuncu köz. İnce gri çizgi → parlak çekirdek + enerji
//  hâlesi + impact patlaması (kıvılcım yıldızı).
//
//  MEKANİĞE SIFIR TEMAS: trigger = mevcut lfaStore.slashTrigger (her tap'te artar,
//  zaten var olan per-tap sinyal — yeni gesture YOK), allowsHitTesting(false).
//  Perf: MAX cap + FIFO (hızlı tap burst'ünde GPU sabit) + kısa ömür (~0.5s) +
//  tek-atış animasyonlar (repeatForever YOK). iPhone Air 120fps.
//

import SwiftUI

// MARK: - Slash Theme (korunur — mugetsu vb. item temaları)

enum LFASlashTheme: Equatable {
    case defaultTheme
    case mugetsu

    static let defaultLine: Color = .brand
    static let defaultGlow: Color = Color.brand.opacity(0.55)

    var hasWhiteFlash: Bool { self == .mugetsu }
}

// MARK: - Strike model

private struct StrikeParticle: Identifiable {
    let id = UUID()
    let xRatio: CGFloat
    let yRatio: CGFloat
    let lengthRatio: CGFloat
    let angle: Double
    let energy: Color      // doktrin enerjisi (accent) / nötr
    let mirrored: Bool
}

/// Aynı anda maksimum darbe — cap + FIFO ile GPU sabit.
private let MAX_STRIKES = 5

// MARK: - Overlay

struct LFASlashOverlay: View {
    @EnvironmentObject var lfaStore: LFAStore
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    @State private var strikes: [StrikeParticle] = []
    @State private var flashOpacity: Double = 0

    private var theme: LFASlashTheme {
        lfaStore.items.contains { $0.name.lowercased().contains("mugetsu") } ? .mugetsu : .defaultTheme
    }
    /// Kuşandığın doktrinin enerji rengi; yoksa marka rengi.
    private var energyColor: Color {
        IdentitySet(rawValue: wornRaw)?.accent ?? LFASlashTheme.defaultLine
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Impact flash — her darbede doktrin renginde kısa ekran vurgusu.
                if flashOpacity > 0 {
                    RadialGradient(
                        colors: [energyColor.opacity(flashOpacity * 0.16), .clear],
                        center: .center,
                        startRadius: 0,
                        endRadius: max(geo.size.width, geo.size.height) * 0.7
                    )
                    .ignoresSafeArea()
                    .blendMode(.plusLighter)
                }

                ForEach(strikes) { s in
                    StrikeView(particle: s, container: geo.size)
                }
            }
            .onChange(of: lfaStore.slashTrigger) { _, _ in
                spawn(in: geo.size)
            }
        }
        .allowsHitTesting(false)
    }

    private func spawn(in size: CGSize) {
        let trig = lfaStore.slashTrigger
        // Konum: merkeze hafif eğilimli (impact odaklı), açı çeşitli.
        let particle = StrikeParticle(
            xRatio: CGFloat.random(in: 0.24...0.76),
            yRatio: CGFloat.random(in: 0.28...0.66),
            lengthRatio: CGFloat.random(in: 0.34...0.56),
            angle: [-52.0, -38.0, 38.0, 52.0, -45.0, 45.0].randomElement() ?? 45,
            energy: energyColor,
            mirrored: trig % 2 == 0
        )
        if strikes.count >= MAX_STRIKES { strikes.removeFirst() }
        strikes.append(particle)

        // Impact flash — tek atış, doktrin renginde.
        withAnimation(.easeOut(duration: 0.05)) { flashOpacity = 1 }
        withAnimation(.easeIn(duration: 0.22).delay(0.05)) { flashOpacity = 0 }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            if let idx = strikes.firstIndex(where: { $0.id == particle.id }) {
                strikes.remove(at: idx)
            }
        }
    }
}

// MARK: - Tek darbe (enerji slash + impact yıldızı)

private struct StrikeView: View {
    let particle: StrikeParticle
    let container: CGSize

    @State private var draw: CGFloat = 0     // 0→1 blade çizilme (uçtan uca sweep)
    @State private var impact: CGFloat = 0   // 0→1 impact yıldızı patlaması
    @State private var fade: CGFloat = 1

    private var length: CGFloat { container.width * particle.lengthRatio }
    private var thickness: CGFloat { max(3, length * 0.085) }
    private var x: CGFloat { container.width * particle.xRatio }
    private var y: CGFloat { container.height * particle.yRatio }

    var body: some View {
        ZStack {
            // Impact yıldızı (strike noktasında) — 4 kısa parlak kol + çekirdek.
            impactStar

            // Enerji blade — geniş hâle + parlak çekirdek + beyaz-sıcak orta çizgi.
            blade
                .rotationEffect(.degrees(particle.angle))
        }
        .position(x: x, y: y)
        .opacity(Double(fade))
        .onAppear {
            withAnimation(.easeOut(duration: 0.09)) { draw = 1 }
            withAnimation(.spring(response: 0.22, dampingFraction: 0.5)) { impact = 1 }
            withAnimation(.easeIn(duration: 0.26).delay(0.18)) { fade = 0 }
        }
    }

    // Enerji blade — vesica (mekik) şekilli, uçtan uca çizilir (Ryu enerji darbesi).
    private var blade: some View {
        ZStack {
            // 1) Geniş enerji hâlesi (blur) — darbenin auras'ı.
            SlashBlade()
                .fill(particle.energy.opacity(0.5))
                .frame(width: length, height: thickness * 3.2)
                .blur(radius: 9)

            // 2) Parlak çekirdek — enerji→beyaz→enerji, sert glow.
            SlashBlade()
                .fill(
                    LinearGradient(
                        colors: [particle.energy.opacity(0.2), .white, particle.energy, .white, particle.energy.opacity(0.2)],
                        startPoint: .leading, endPoint: .trailing
                    )
                )
                .frame(width: length, height: thickness)
                .shadow(color: particle.energy.opacity(0.9), radius: 12)
                .shadow(color: .white.opacity(0.6), radius: 4)

            // 3) Beyaz-sıcak orta çizgi — laser keskinliği.
            Capsule()
                .fill(.white)
                .frame(width: length * 0.9, height: max(1.2, thickness * 0.22))
                .shadow(color: .white, radius: 3)
        }
        // Uçtan uca sweep çizilme (mirrored → ters yön).
        .scaleEffect(x: draw, y: 1, anchor: particle.mirrored ? .trailing : .leading)
        .scaleEffect(y: 0.7 + 0.3 * draw)   // hafif açılma
    }

    // Impact yıldızı — strike noktasında patlayan kıvılcım (MLBB hit spark).
    private var impactStar: some View {
        ZStack {
            // Merkez parlama.
            Circle()
                .fill(RadialGradient(colors: [.white.opacity(0.95), particle.energy.opacity(0.5), .clear], center: .center, startRadius: 0, endRadius: thickness * 2.4))
                .frame(width: thickness * 5, height: thickness * 5)
                .scaleEffect(0.3 + impact * 0.9)
                .opacity(Double(1 - impact) * 0.9 + 0.1)

            // 4 kısa parlak kol (+ şeklinde patlama).
            ForEach(0..<4, id: \.self) { i in
                Capsule()
                    .fill(LinearGradient(colors: [.white, particle.energy.opacity(0)], startPoint: .leading, endPoint: .trailing))
                    .frame(width: thickness * (2.2 + 2.6 * impact), height: max(1.5, thickness * 0.3))
                    .offset(x: thickness * (1.1 + 1.3 * impact))
                    .rotationEffect(.degrees(Double(i) * 90 + 45))
                    .opacity(Double(1 - impact) * 0.85)
            }
        }
    }
}

// MARK: - Enerji blade şekli (vesica / mekik — uçları sivri, ortası dolgun)

private struct SlashBlade: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        let midY = r.midY
        p.move(to: CGPoint(x: r.minX, y: midY))
        p.addQuadCurve(to: CGPoint(x: r.maxX, y: midY), control: CGPoint(x: r.midX, y: r.minY))
        p.addQuadCurve(to: CGPoint(x: r.minX, y: midY), control: CGPoint(x: r.midX, y: r.maxY))
        p.closeSubpath()
        return p
    }
}
