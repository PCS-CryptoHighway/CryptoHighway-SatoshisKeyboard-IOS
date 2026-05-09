//
//  RankUserScore.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 9.10.2025.
//

import SwiftUI

struct RankUserScore: View {
    var rank: Int = 1
    var name: String? = nil
    var username: String = "The Reader"
    var avatarUrl: String = "human_1"
    var score: String = "120,2500"

    // Maximinimalist rank-up dopamine (C4 step):
    // Rank DÜŞÜŞÜ = pozisyon İYİLEŞMESİ. Rakam küçüldüğünde badge scale-pop
    // 1.0 → 1.10 → 1.0 (microPop) + microGlow burst (opacity 0 → 0.55 → 0).
    // Sadece pozitif yön tetiklenir; rank yükselmesi (kötüleşme) sessiz.
    @State private var rankPopScale: CGFloat = 1.0
    @State private var rankBurstOpacity: Double = 0
    @State private var lastRank: Int = -1

    /// Top-3 sci-fi treatment: HUD frame + accent glow + medal color.
    /// 4-10 mid-tier subtle treatment. 11+ minimal.
    private var rankAccent: String {
        switch rank {
        case 1:  return "FFD700"  // gold
        case 2:  return "C0C0C0"  // silver
        case 3:  return "CD7F32"  // bronze
        case 4...10: return "60A5FA"
        default: return "94A3B8"
        }
    }

    private var rankBadge: String {
        switch rank {
        case 1: return "crown.fill"
        case 2: return "medal.fill"
        case 3: return "rosette"
        default: return ""
        }
    }

    private var isPodium: Bool { rank <= 3 }

    var body: some View {
        HStack(spacing: normalizeWidth(12)) {
            // Sci-fi rank badge
            ZStack {
                // Maximinimalist rank-up burst — pozisyon iyileştiğinde
                // arkada cyan microGlow patlar, popSpring ile fade.
                Circle()
                    .fill(Color(hex: rankAccent))
                    .frame(width: normalize(44), height: normalize(44))
                    .blur(radius: 10)
                    .opacity(rankBurstOpacity)

                if isPodium {
                    // Outer glow ring for top 3
                    Circle()
                        .stroke(Color(hex: rankAccent).opacity(0.4), lineWidth: 1)
                        .frame(width: normalize(38), height: normalize(38))
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color(hex: rankAccent).opacity(0.3), .clear],
                                center: .center,
                                startRadius: 0,
                                endRadius: normalize(20)
                            )
                        )
                        .frame(width: normalize(36), height: normalize(36))
                }
                Circle()
                    .fill(Color(hex: rankAccent).opacity(isPodium ? 0.18 : 0.08))
                    .frame(width: normalize(28), height: normalize(28))
                    .overlay(
                        Circle()
                            .stroke(Color(hex: rankAccent).opacity(isPodium ? 0.7 : 0.25), lineWidth: 1)
                    )
                if isPodium && !rankBadge.isEmpty {
                    Image(systemName: rankBadge)
                        .font(.system(size: normalize(13), weight: .bold))
                        .foregroundStyle(Color(hex: rankAccent))
                        .shadow(color: Color(hex: rankAccent).opacity(0.5), radius: 3)
                } else {
                    Text("\(rank)")
                        .font(.system(size: normalize(13), weight: .black, design: .monospaced))
                        .foregroundStyle(Color(hex: rankAccent))
                        .contentTransition(.numericText())
                }
            }
            .scaleEffect(rankPopScale)

            Avatar(imageName: avatarUrl, frame: 30, showBadge: false)

            VStack(alignment: .leading, spacing: 2) {
                Text(name ?? username)
                    .font(.inter(normalize(14), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                    .lineLimit(1)
                Text(username)
                    .font(.inter(normalize(11), weight: .regular))
                    .foregroundStyle(.colorTextDark.opacity(0.45))
                    .lineLimit(1)
            }

            Spacer()

            // Score with mono numerics — sci-fi readout feel
            Text(score)
                .font(.system(size: normalize(15), weight: .black, design: .monospaced))
                .foregroundStyle(isPodium ? Color(hex: rankAccent) : .brand)
                .shadow(color: isPodium ? Color(hex: rankAccent).opacity(0.4) : .clear, radius: 3)
                .contentTransition(.numericText())
        }
        .padding(.top, normalizeHeight(14))
        .padding(.horizontal, normalizeWidth(16))
        .padding(.bottom, normalizeHeight(12))
        .background(
            // Top-3 podium subtle gradient highlight
            isPodium
                ? AnyView(
                    LinearGradient(
                        colors: [Color(hex: rankAccent).opacity(0.08), .clear],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                : AnyView(Color.clear)
        )
        .overlay(alignment: .bottom) {
            Rectangle()
                .frame(height: 0.5)
                .foregroundStyle(Color(hex: rankAccent).opacity(0.15))
                .padding(.horizontal, normalizeWidth(16))
        }
        .onAppear { lastRank = rank }
        .onChange(of: rank) { _, newRank in
            // Maximinimalist rank-up: yalnızca pozitif yön (rank küçülüyor)
            // tetiklenir. Düşüş sessiz — kayıp dopamin ile karşılanmaz.
            guard lastRank > 0, newRank < lastRank else {
                lastRank = newRank
                return
            }
            // Scale-pop microPop ile, sonra geri normale
            withAnimation(Anim.microPop) { rankPopScale = 1.10 }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.16) {
                withAnimation(Anim.microPop) { rankPopScale = 1.0 }
            }
            // microGlow burst, sonra fade
            withAnimation(Anim.popSpring) { rankBurstOpacity = 0.55 }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.30) {
                withAnimation(Anim.medExit) { rankBurstOpacity = 0 }
            }
            // FeedbackLevel.medium — bilinçli aksiyon dozunda
            SFXManager.shared.play(.combo, haptic: .selectionChange)
            lastRank = newRank
        }
    }
}

#Preview {
    ZStack {
        Color.colorBackgroundDark
            .ignoresSafeArea()
        VStack {
            RankUserScore()
            RankUserScore(username: "Sefades")
            RankUserScore(username: "benim")
        }
    }
}
