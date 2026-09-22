//
//  TierFrameView.swift
//  CryptoHighway
//
//  Reusable tier frame — LoL ranked border inspired.
//  Wraps any content with tier-appropriate border, glow, and ornaments.
//

import SwiftUI

// MARK: - TierFrameView

/// Vitrin-1 — sahneleme dili. `.inline` (default) mevcut davranışın birebir
/// aynısı (tüm eski call-site'lar değişmeden derlenir); `.display` = Diablo
/// DURUŞU: dövülmüş-metal bevel + oturma gölgesi. Statik — animasyon yok.
enum TierFrameStaging {
    case inline
    case display
}

/// B5 — kimlik hattı çerçeve motifi (Ryu Etkisi). Statik, one-shot; 120Hz
/// bütçesine sıfır etki. Bushidō = ensō fırça halkası + kırmızı mühür.
enum TierFrameMotif {
    case bushido
    case tempest
    case tetsu

    /// Item kodundan motif çözümü (kimlik hattı prefix'leri).
    static func forItemCode(_ code: String?) -> TierFrameMotif? {
        guard let code else { return nil }
        if code.hasPrefix("BUSHIDO_") { return .bushido }
        if code.hasPrefix("TEMPEST_") { return .tempest }
        if code.hasPrefix("TETSU_") { return .tetsu }
        return nil
    }
}

/// TEMPEST şimşeği — 3 kırıklı yalın bolt (statik path).
struct TempestBoltShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.maxX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.midX, y: rect.height * 0.4))
        p.addLine(to: CGPoint(x: rect.width * 0.7, y: rect.height * 0.55))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        return p
    }
}

struct TierFrameView<Content: View>: View {
    let tier: ItemTier
    let size: TierFrameSize
    let motif: TierFrameMotif?
    let staging: TierFrameStaging
    let content: () -> Content

    init(
        tier: ItemTier,
        size: TierFrameSize = .medium,
        motif: TierFrameMotif? = nil,
        staging: TierFrameStaging = .inline,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.tier = tier
        self.size = size
        self.motif = motif
        self.staging = staging
        self.content = content
    }

    var body: some View {
        ZStack {
            // Vitrin-1 .display — oturma gölgesi (DURUŞ): relic zeminde
            // durur, havada asılı değil. Statik, animasyonsuz; yalnız
            // sahne yüzeyinde render edilir (scroll satırlarında asla).
            if staging == .display {
                Ellipse()
                    .fill(Color.black.opacity(0.55))
                    .frame(width: size.dim * 0.95, height: size.dim * 0.2)
                    .blur(radius: size.glowRadius)
                    .offset(y: size.dim / 2 + size.gemSize + 2)
                    .allowsHitTesting(false)
            }

            // Glow layer (behind everything)
            if tier != .standard {
                RoundedRectangle(cornerRadius: size.cornerRadius + 2)
                    .fill(tier.frameBorderColor.opacity(glowOpacity))
                    .frame(width: size.dim + 6, height: size.dim + 6)
                    .blur(radius: size.glowRadius)
            }

            // Background fill
            RoundedRectangle(cornerRadius: size.cornerRadius)
                .fill(tier.backgroundColor)
                .frame(width: size.dim, height: size.dim)

            // Content
            content()
                .frame(width: size.dim - borderW * 2, height: size.dim - borderW * 2)
                .clipShape(RoundedRectangle(cornerRadius: max(0, size.cornerRadius - 2)))

            // Border
            borderLayer

            // Vitrin-1 .display — dövülmüş metal bevel: üstten ışık, alttan
            // gölge alan statik hairline. Metalin kendisi her tier'da vardır.
            if staging == .display {
                RoundedRectangle(cornerRadius: size.cornerRadius)
                    .stroke(
                        LinearGradient(
                            colors: [.white.opacity(0.35), .clear, .black.opacity(0.45)],
                            startPoint: .top,
                            endPoint: .bottom
                        ),
                        lineWidth: max(1, borderW * 0.5)
                    )
                    .frame(width: size.dim, height: size.dim)
                    .allowsHitTesting(false)
            }

            // Corner gems (Paragon+)
            if tier == .paragon || tier == .ancient {
                cornerGems
            }

            // Primal: animated border + crown
            if tier == .primalAncient {
                PrimalBorderOverlay(size: size)
                if size != .small {
                    crownIcon
                }
            }

            // B5 — kimlik hattı motifi (statik; tier kanon dilinin ÜSTÜNE
            // hattın imzası). Bushidō: kapanmamış ensō fırça halkası
            // (üst-sağ boşluk = "yarının antrenmanı oradan girer") +
            // The Reader'ın kırmızı mührü.
            if motif == .bushido {
                Circle()
                    .trim(from: 0.06, to: 0.96)
                    .stroke(
                        Color.ensoKagit.opacity(0.55),
                        style: StrokeStyle(lineWidth: max(1.5, size.dim * 0.035), lineCap: .round)
                    )
                    .rotationEffect(.degrees(-60))
                    .frame(width: size.dim * 0.92, height: size.dim * 0.92)
                    .allowsHitTesting(false)
                Circle()
                    .fill(Color.muhurKirmizi)
                    .frame(width: max(3, size.dim * 0.09), height: max(3, size.dim * 0.09))
                    .offset(x: size.dim * 0.36, y: size.dim * 0.36)
                    .allowsHitTesting(false)
            }

            // TETSU: üst-sağda demir çubuk (örs yüzü) + alt-solda kor noktası —
            // ⚠ Aşağıdaki demirGri ile `ItemTier.standard.frameBorderColor` AYNI
            //   hex'tir ama aynı şey değildir: burası DEMİR (motif), orası
            //   Standard tier'in çerçevesi. Ayrışırlarsa ikinci bir token açılır;
            //   bugün ham kopya yasak olduğu için ikisi de `Color.demirGri`.
            // KURAL #1'in imzası (statik; demir eğilmez, acı söner, iz kalır).
            if motif == .tetsu {
                RoundedRectangle(cornerRadius: 2)
                    .fill(Color.demirGri.opacity(0.85))
                    .frame(width: size.dim * 0.26, height: max(2, size.dim * 0.06))
                    .offset(x: size.dim * 0.3, y: -size.dim * 0.36)
                    .allowsHitTesting(false)
                Circle()
                    .fill(IdentitySet.tetsu.accent)
                    .frame(width: max(3, size.dim * 0.08), height: max(3, size.dim * 0.08))
                    .offset(x: -size.dim * 0.36, y: size.dim * 0.36)
                    .allowsHitTesting(false)
            }

            // TEMPEST: köşede kırık şimşek + zıt köşede kıvılcım — öfke yüzünün
            // imzası (statik; fırtına kesiktir, çember değil).
            if motif == .tempest {
                TempestBoltShape()
                    .stroke(
                        IdentitySet.tempest.accent.opacity(0.7),
                        style: StrokeStyle(lineWidth: max(1.5, size.dim * 0.035), lineCap: .square)
                    )
                    .frame(width: size.dim * 0.3, height: size.dim * 0.34)
                    .offset(x: size.dim * 0.3, y: -size.dim * 0.3)
                    .allowsHitTesting(false)
                Circle()
                    .fill(Color.brandPurple)
                    .frame(width: max(3, size.dim * 0.08), height: max(3, size.dim * 0.08))
                    .offset(x: -size.dim * 0.36, y: size.dim * 0.36)
                    .allowsHitTesting(false)
            }
        }
        .frame(width: totalWidth, height: totalHeight)
    }

    // MARK: - Computed

    private var borderW: CGFloat { tier.borderWidthForSize(size) }
    private var glowOpacity: Double {
        switch tier {
        case .standard: return 0
        case .paragon: return 0.35
        case .ancient: return 0.45
        case .primalAncient: return 0.55
        }
    }
    private var totalWidth: CGFloat {
        tier == .primalAncient ? size.dim + 8 : size.dim + (tier == .standard ? 0 : 4)
    }
    private var totalHeight: CGFloat {
        if tier == .primalAncient && size != .small {
            return size.dim + size.gemSize * 2 + 4
        }
        return totalWidth
    }

    // MARK: - Border

    @ViewBuilder
    private var borderLayer: some View {
        if tier == .primalAncient {
            EmptyView()  // PrimalBorderOverlay handles it
        } else {
            RoundedRectangle(cornerRadius: size.cornerRadius)
                .stroke(tier.frameBorderColor, lineWidth: borderW)
                .frame(width: size.dim, height: size.dim)
        }
    }

    // MARK: - Corner Gems

    private var cornerGems: some View {
        let gemS = size.gemSize
        let off = size.dim / 2
        let color = tier == .paragon ? Color.brandBlue : ItemTier.ancient.nameColor
        return ZStack {
            ForEach(0..<4, id: \.self) { i in
                GemDiamond(color: color, gemSize: gemS)
                    .offset(
                        x: (i % 2 == 0 ? -1 : 1) * off,
                        y: (i < 2 ? -1 : 1) * off
                    )
            }
        }
    }

    // MARK: - Crown

    private var crownIcon: some View {
        Image(systemName: "crown.fill")
            .font(.system(size: size.gemSize * 2))
            .foregroundStyle(
                LinearGradient(
                    colors: [Color.brandGold, Color.tierAncient],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .offset(y: -(size.dim / 2 + size.gemSize * 0.5))
    }
}

// MARK: - Primal Ancient Animated Border

private struct PrimalBorderOverlay: View {
    let size: TierFrameSize
    @State private var rotation: Double = 0
    @State private var pulse = false

    var body: some View {
        ZStack {
            // Pulsating glow
            RoundedRectangle(cornerRadius: size.cornerRadius + 2)
                .fill(Color.brandRed.opacity(pulse ? 0.6 : 0.25))
                .frame(width: size.dim + 6, height: size.dim + 6)
                .blur(radius: size.glowRadius + 2)

            // Rotating gradient border
            RoundedRectangle(cornerRadius: size.cornerRadius)
                .stroke(
                    AngularGradient(
                        colors: [
                            Color.brandRed,
                            Color.tierAncient,
                            Color.brandGold,
                            Color.tierAncient,
                            Color.brandRed
                        ],
                        center: .center,
                        startAngle: .degrees(rotation),
                        endAngle: .degrees(rotation + 360)
                    ),
                    lineWidth: 4
                )
                .frame(width: size.dim, height: size.dim)

            // Corner ornaments
            let gemS = size.gemSize
            let off = size.dim / 2
            ZStack {
                GemDiamond(color: Color.brandRed, gemSize: gemS)
                    .offset(x: -off, y: -off)
                GemDiamond(color: Color.brandGold, gemSize: gemS)
                    .offset(x: off, y: -off)
                GemDiamond(color: Color.brandGold, gemSize: gemS)
                    .offset(x: -off, y: off)
                GemDiamond(color: Color.brandRed, gemSize: gemS)
                    .offset(x: off, y: off)
            }
        }
        .onAppear {
            withAnimation(RDLMotion.honest(.linear(duration: 3).repeatForever(autoreverses: false))) {
                rotation = 360
            }
            withAnimation(RDLMotion.honest(.easeInOut(duration: 1.5).repeatForever(autoreverses: true))) {
                pulse = true
            }
        }
        // R1 — dönen AngularGradient GPU-pahalı; grid/scroll recycle'da ve
        // ekran kapanınca hayalet döngü bırakmasın.
        .onDisappear {
            var t = Transaction()
            t.disablesAnimations = true
            withTransaction(t) {
                rotation = 0
                pulse = false
            }
        }
    }
}

// MARK: - Gem Diamond

private struct GemDiamond: View {
    let color: Color
    let gemSize: CGFloat

    var body: some View {
        Canvas { context, canvasSize in
            let cx = canvasSize.width / 2
            let cy = canvasSize.height / 2
            var path = Path()
            path.move(to: CGPoint(x: cx, y: 0))
            path.addLine(to: CGPoint(x: canvasSize.width, y: cy))
            path.addLine(to: CGPoint(x: cx, y: canvasSize.height))
            path.addLine(to: CGPoint(x: 0, y: cy))
            path.closeSubpath()

            // Fill
            context.fill(path, with: .color(color))

            // Highlight
            var highlight = Path()
            highlight.move(to: CGPoint(x: cx, y: 0))
            highlight.addLine(to: CGPoint(x: canvasSize.width, y: cy))
            highlight.addLine(to: CGPoint(x: cx, y: cy))
            highlight.closeSubpath()
            context.fill(highlight, with: .color(.white.opacity(0.35)))
        }
        .frame(width: gemSize, height: gemSize)
    }
}

// MARK: - Frame Sizes

enum TierFrameSize: Equatable {
    case small      // Slot card icon
    case medium     // Picker list icon
    case large      // Inventory / detail
    case hero       // Forge main item
    case stage      // Vitrin-1 — ItemStageView tam ekran sahne boyutu

    var dim: CGFloat {
        switch self {
        case .small:  return 40
        case .medium: return 44
        case .large:  return 60
        case .hero:   return 100
        case .stage:  return 148
        }
    }

    var cornerRadius: CGFloat {
        switch self {
        case .small:  return 8
        case .medium: return 8
        case .large:  return 10
        case .hero:   return 12
        case .stage:  return 16
        }
    }

    var glowRadius: CGFloat {
        switch self {
        case .small:  return 4
        case .medium: return 6
        case .large:  return 10
        case .hero:   return 14
        case .stage:  return 18
        }
    }

    var gemSize: CGFloat {
        switch self {
        case .small:  return 6
        case .medium: return 7
        case .large:  return 9
        case .hero:   return 11
        case .stage:  return 13
        }
    }
}

// MARK: - ItemTier border width helper

private extension ItemTier {
    func borderWidthForSize(_ size: TierFrameSize) -> CGFloat {
        switch self {
        case .standard: return 2
        case .paragon: return 2.5
        case .ancient: return 3
        case .primalAncient: return 4
        }
    }
}
