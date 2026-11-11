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

extension Notification.Name {
    /// Doctrine Signature Strike — LFA dışında (Terminal trade fill vb.) doktrin
    /// darbesini ateşlemek için. LFASlashOverlay dinler; lfaStore.slashTrigger
    /// (LFA tap) yolundan bağımsız, aynı görsel silahı çizer.
    static let doctrineStrike = Notification.Name("doctrineStrike")
}

// MARK: - Slash Theme (korunur — mugetsu vb. item temaları)

enum LFASlashTheme: Equatable {
    case defaultTheme
    case mugetsu

    static let defaultLine: Color = Color.rdlVurgu
    static var defaultGlow: Color { Color.rdlVurgu.opacity(0.55) }

    var hasWhiteFlash: Bool { self == .mugetsu }
}

// MARK: - Slash karakteri (item-driven — Ryu etkisi)

/// Kuşandığın doktrin = taktığın item ailesi → tap darbesinin KARAKTERİ değişir.
/// Item değiştirince LFA gözle görülür dönüşür (Paquito×Ryu).
enum SlashStyle {
    case blade    // BUSHIDŌ — zarif katana izi (keskin, tek stroke)
    case bolt     // TEMPEST — çatallı şimşek arkı (elektrik)
    case impact   // TETSU   — ağır örs darbesi (kalın + şok halkası)

    static func from(_ set: IdentitySet?) -> SlashStyle {
        switch set {
        case .bushido: return .blade
        case .tempest: return .bolt
        case .tetsu:   return .impact
        case .none:    return .blade
        }
    }
}

// MARK: - Strike model

private struct StrikeParticle: Identifiable {
    let id = UUID()
    let xRatio: CGFloat
    let yRatio: CGFloat
    let lengthRatio: CGFloat
    let angle: Double
    let energy: Color      // doktrin enerjisi (accent) / nötr
    let style: SlashStyle  // item ailesine göre darbe karakteri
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

    // W8 (BLOK A) — ölü `theme` computed'ı silindi: dosyada tek geçişi
    // tanımıydı, hiçbir çizim okumuyordu (renk kaynağı energyColor/slashStyle).
    /// Kuşandığın doktrinin enerji rengi; yoksa marka rengi.
    private var energyColor: Color {
        IdentitySet(rawValue: wornRaw)?.accent ?? LFASlashTheme.defaultLine
    }
    /// Taktığın item ailesine göre darbe karakteri (item-driven Ryu etkisi).
    private var slashStyle: SlashStyle {
        SlashStyle.from(IdentitySet(rawValue: wornRaw))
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
            // Doctrine Signature Strike — LFA dışı tetik (Terminal trade fill).
            .onReceive(NotificationCenter.default.publisher(for: .doctrineStrike)) { _ in
                spawn(in: geo.size)
            }
        }
        .allowsHitTesting(false)
    }

    private func spawn(in size: CGSize) {
        // Ayarlardan "Slash FX" kapalıysa hiç darbe üretme.
        guard EffectsSettings.slashOn else { return }
        let trig = lfaStore.slashTrigger
        // Konum: merkeze hafif eğilimli (impact odaklı), açı çeşitli.
        let particle = StrikeParticle(
            xRatio: CGFloat.random(in: 0.24...0.76),
            yRatio: CGFloat.random(in: 0.28...0.66),
            lengthRatio: CGFloat.random(in: 0.34...0.56),
            angle: [-52.0, -38.0, 38.0, 52.0, -45.0, 45.0].randomElement() ?? 45,
            energy: energyColor,
            style: slashStyle,
            mirrored: trig % 2 == 0
        )
        if strikes.count >= MAX_STRIKES { strikes.removeFirst() }
        strikes.append(particle)

        // Impact flash — tek atış, doktrin renginde.
        withAnimation(.easeOut(duration: 0.05)) { flashOpacity = 1 }
        withAnimation(RDLMotion.honest(.easeIn(duration: 0.22).delay(0.05))) { flashOpacity = 0 }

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
    // İNCE + PERF: kalınlık 0.085→0.052 (kullanıcı: lazerler çok kalın). Blur/shadow
    // maliyeti (asıl fps sürücüsü) blade'lerde ayrıca kısıldı.
    private var thickness: CGFloat { max(2, length * 0.052) }
    private var x: CGFloat { container.width * particle.xRatio }
    private var y: CGFloat { container.height * particle.yRatio }

    var body: some View {
        ZStack {
            // TETSU ağır darbe — dışa patlayan şok halkası (örs vuruşu ağırlığı).
            if particle.style == .impact {
                Circle()
                    .stroke(particle.energy.opacity(Double(1 - impact) * 0.5), lineWidth: max(2, thickness))
                    .frame(width: length * 1.3, height: length * 1.3)
                    .scaleEffect(0.2 + impact * 1.0)
                    .blur(radius: 0.5)
            }

            // Impact yıldızı (strike noktasında) — 4 kısa parlak kol + çekirdek.
            impactStar

            // Darbe — item ailesine göre karakter (katana/şimşek/ağır darbe).
            blade
                .rotationEffect(.degrees(particle.angle))
        }
        .position(x: x, y: y)
        .opacity(Double(fade))
        .onAppear {
            withAnimation(RDLMotion.honest(RDLMotion.tapIn)) { draw = 1 }
            withAnimation(.spring(response: 0.22, dampingFraction: 0.5)) { impact = 1 }
            withAnimation(RDLMotion.honest(.easeIn(duration: 0.26).delay(0.18))) { fade = 0 }
        }
    }

    // Darbe — taktığın item ailesine göre KARAKTER değişir (item-driven Ryu):
    // katana izi / şimşek arkı / ağır örs darbesi.
    @ViewBuilder
    private var blade: some View {
        Group {
            switch particle.style {
            case .blade:  vesicaBlade(widthMul: 1.0)   // BUSHIDŌ — zarif katana
            case .impact: vesicaBlade(widthMul: 1.7)   // TETSU — kalın ağır darbe
            case .bolt:   boltBlade                     // TEMPEST — çatallı şimşek
            }
        }
        // Uçtan uca sweep çizilme (mirrored → ters yön).
        .scaleEffect(x: draw, y: 1, anchor: particle.mirrored ? .trailing : .leading)
        .scaleEffect(y: 0.7 + 0.3 * draw)
    }

    // Vesica (mekik) enerji bıçağı — katana (ince) / ağır darbe (kalın).
    private func vesicaBlade(widthMul: CGFloat) -> some View {
        let th = thickness * widthMul
        return ZStack {
            // PERF: glow blur 9→4 + yükseklik 3.2→2.6 (blur maliyeti yarıya).
            SlashBlade()
                .fill(particle.energy.opacity(0.5))
                .frame(width: length, height: th * 2.6)
                .blur(radius: 4)
            SlashBlade()
                .fill(
                    LinearGradient(
                        colors: [particle.energy.opacity(0.2), .white, particle.energy, .white, particle.energy.opacity(0.2)],
                        startPoint: .leading, endPoint: .trailing
                    )
                )
                .frame(width: length, height: th)
                // PERF: iki blur shadow 12+4 → tek shadow 6 (ince blade zaten parlak).
                .shadow(color: particle.energy.opacity(0.85), radius: 6)
            Capsule()
                .fill(Color.rdlMetin)
                .frame(width: length * 0.9, height: max(1, th * 0.22))
        }
    }

    // Çatallı şimşek arkı (TEMPEST) — LightningBolt stroke'lu, elektrik.
    private var boltBlade: some View {
        ZStack {
            // PERF: glow blur 6→3, kalınlık 1.6→1.15 (ince şimşek).
            LightningBolt()
                .stroke(particle.energy.opacity(0.55), style: StrokeStyle(lineWidth: thickness * 1.15, lineCap: .round, lineJoin: .round))
                .blur(radius: 3)
            LightningBolt()
                .stroke(
                    LinearGradient(colors: [particle.energy, .white, particle.energy], startPoint: .top, endPoint: .bottom),
                    style: StrokeStyle(lineWidth: max(1.5, thickness * 0.6), lineCap: .round, lineJoin: .round)
                )
                // PERF: iki shadow 10+3 → tek shadow 5.
                .shadow(color: particle.energy.opacity(0.85), radius: 5)
        }
        .frame(width: length, height: length * 0.72)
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

// MARK: - Şimşek şekli (TEMPEST — çatallı yatay ark)

private struct LightningBolt: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        let w = r.width, h = r.height, my = r.midY
        p.move(to: CGPoint(x: 0, y: my))
        p.addLine(to: CGPoint(x: w * 0.22, y: my - h * 0.32))
        p.addLine(to: CGPoint(x: w * 0.38, y: my + h * 0.10))
        p.addLine(to: CGPoint(x: w * 0.55, y: my - h * 0.28))
        p.addLine(to: CGPoint(x: w * 0.72, y: my + h * 0.14))
        p.addLine(to: CGPoint(x: w * 0.86, y: my - h * 0.22))
        p.addLine(to: CGPoint(x: w, y: my))
        return p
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
