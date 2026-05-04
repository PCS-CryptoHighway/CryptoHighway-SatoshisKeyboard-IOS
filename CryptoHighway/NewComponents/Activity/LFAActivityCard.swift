//
//  LFAActivityCard.swift
//  CryptoHighway
//
//  Activity sayfasının ana feature CTA kartı — Laser Focus Again gameplay'e
//  push eden HUD-stil component. Daily Challenge (.orange) ve Crypto Market
//  (.cyan) kartlarının üçüncü kardeşi: HoloFrame .purple ("ultimate flow"
//  accent) — meditative/focus tonu, "enter the loop" davetiyesi.
//
//  Anatomy aynı 3 kartta korunur:
//   • Hero glyph (hairline ring + radial glow + central icon)
//   • Wordmark monospace tracker (◇ LASER FOCUS AGAIN ◇)
//   • Title (DM Sans bold) + 2-line description
//   • Status pill (sol footer)
//   • Gradient CTA capsule (sağ footer)
//
//  Compliance: LFA gameplay simulated focus training; gerçek değer yok.
//  "GAMEPLAY ONLY" chip eklenmedi çünkü LFA pure-game (trading sim değil),
//  ek uyarı false-flag olur. Memory feedback_language_tone — fraud/
//  saldırgan dil kullanma; "training" çerçevesi tercih edildi.
//
//  Performans: HoloFrame uyarısı uyarınca repeatForever yok; sadece status
//  badge'in subtle opacity nefesi (no animation eklemedim — pure static).
//

import SwiftUI

struct LFAActivityCard: View {
    private let purple = Color(hex: "8B5CF6")
    private let lavender = Color(hex: "C4B5FD")
    private let dark = Color(hex: "020E14")

    var onEnter: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            topRow
            footerRow
        }
        .padding(normalize(14))
        .holoFrame(accent: .purple, label: "FOCUS LOOP")
        .contentShape(Rectangle())
        .onTapGesture {
            hapticFeedback()
            onEnter()
        }
    }

    // MARK: - Top: hero + content + ready badge

    private var topRow: some View {
        HStack(alignment: .top, spacing: normalizeWidth(14)) {
            heroGlyph

            VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                Text("◇  TRAINING PROTOCOL  ◇")
                    .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                    .foregroundStyle(purple)
                    .tracking(2.5)

                Text("Laser Focus Again")
                    .font(.dmSans(normalize(18), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)

                Text("Chain-link focus state.\nTrain sustained attention. Earn Gold drops.")
                    .font(.inter(normalize(11), weight: .medium))
                    .foregroundStyle(.colorTextDark.opacity(0.65))
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)

            readyBadge
        }
    }

    // MARK: - Footer: status pill + ENTER LFA CTA

    private var footerRow: some View {
        HStack(spacing: normalizeWidth(10)) {
            statusPill
            Spacer()
            enterCTA
        }
    }

    // MARK: - Hero glyph (Daily/Crypto mirror, purple accent + target icon)

    private var heroGlyph: some View {
        ZStack {
            Circle()
                .stroke(purple.opacity(0.45), lineWidth: 1)
                .frame(width: normalize(54), height: normalize(54))

            Circle()
                .fill(
                    RadialGradient(
                        colors: [purple.opacity(0.30), .clear],
                        center: .center,
                        startRadius: 0,
                        endRadius: normalize(24)
                    )
                )
                .frame(width: normalize(46), height: normalize(46))

            Image(systemName: "target")
                .font(.system(size: normalize(22), weight: .semibold))
                .foregroundStyle(
                    LinearGradient(
                        colors: [lavender, purple],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .shadow(color: purple.opacity(0.6), radius: 6)
        }
        .frame(width: normalize(58), height: normalize(58))
    }

    // MARK: - "READY NOW" badge (top-right)

    private var readyBadge: some View {
        HStack(spacing: normalizeWidth(4)) {
            Circle()
                .fill(Color(hex: "2DD4A8"))
                .frame(width: normalize(6), height: normalize(6))
                .shadow(color: Color(hex: "2DD4A8"), radius: 3)
            Text("READY")
                .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                .foregroundStyle(Color(hex: "2DD4A8"))
                .tracking(1)
        }
        .padding(.horizontal, normalizeWidth(7))
        .padding(.vertical, normalizeHeight(4))
        .background(
            Capsule()
                .stroke(Color(hex: "2DD4A8").opacity(0.55), lineWidth: 1)
                .background(Capsule().fill(Color(hex: "2DD4A8").opacity(0.1)))
        )
    }

    // MARK: - Status pill (left footer)

    private var statusPill: some View {
        HStack(spacing: normalizeWidth(6)) {
            Image(systemName: "scope")
                .font(.system(size: normalize(11), weight: .bold))
                .foregroundStyle(purple)
            Text("FOCUS")
                .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                .foregroundStyle(.colorTextDark.opacity(0.7))
                .tracking(1)
            Text("•")
                .font(.system(size: normalize(11), weight: .black))
                .foregroundStyle(.colorTextDark.opacity(0.3))
            Text("DROP")
                .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                .foregroundStyle(.colorTextDark.opacity(0.7))
                .tracking(1)
            Text("•")
                .font(.system(size: normalize(11), weight: .black))
                .foregroundStyle(.colorTextDark.opacity(0.3))
            Text("CHAIN")
                .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                .foregroundStyle(.colorTextDark.opacity(0.7))
                .tracking(1)
        }
        .padding(.horizontal, normalizeWidth(10))
        .padding(.vertical, normalizeHeight(6))
        .background(
            Capsule()
                .stroke(purple.opacity(0.3), lineWidth: 1)
                .background(Capsule().fill(purple.opacity(0.06)))
        )
    }

    // MARK: - ENTER LFA CTA

    private var enterCTA: some View {
        HStack(spacing: normalizeWidth(6)) {
            Text("ENTER LFA")
                .font(.system(size: normalize(11), weight: .black, design: .monospaced))
                .foregroundStyle(dark)
                .tracking(1.2)
            Image(systemName: "arrow.right")
                .font(.system(size: normalize(11), weight: .black))
                .foregroundStyle(dark)
        }
        .padding(.horizontal, normalizeWidth(12))
        .padding(.vertical, normalizeHeight(7))
        .background(
            Capsule()
                .fill(
                    LinearGradient(
                        colors: [lavender, purple],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
        )
        .shadow(color: purple.opacity(0.4), radius: 6)
    }
}
