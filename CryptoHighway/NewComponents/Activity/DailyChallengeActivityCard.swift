//
//  DailyChallengeActivityCard.swift
//  CryptoHighway
//
//  Activity sayfasındaki Daily Challenge kartı — Daily Challenge sayfasının
//  görsel kimliğiyle (HoloFrame .orange + hairline ring + central glyph +
//  monospace HUD tracker + amber/gold reward chip + UTC countdown) hizalı
//  kompakt giriş kartı. Tıklamaya cezbedecek "Operations Console" feel.
//
//  Önceki versiyon generic ActivityCard idi (cyan teal flat). Bu versiyon:
//   • Hero glyph: calendar.badge.clock + amber radial glow + 1px ring
//   • Wordmark: "DAILY OPERATION" (10pt, mono, black — ◇ seremoni katına rezerve)
//   • Title: vm.challenge.modifier.title (varsa) / fallback "Today's Mission"
//   • Description: modifier.description (2 line max)
//   • Bonus chip: "+X% BONUS" (gold gradient capsule)
//   • Countdown pill: live UTC reset timer (1s timer text update)
//   • CTA: "ENTER →" (amber→gold gradient capsule)
//
//  Performans: HoloFrame docstring'i repeatForever animasyonların AttributeGraph
//  cycle warning'ine yol açtığını söylüyor → bu kartta hiç repeatForever yok,
//  sadece numeric text content transition (countdown saniyede bir).
//

import SwiftUI

struct DailyChallengeActivityCard: View {
    @StateObject private var vm = DailyChallengeViewModel()
    @State private var countdown: String = "—"
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    private let amber = Color.brandAmber
    private let gold  = Color.brandGold
    private let dark  = Color(hex: "020E14")

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            topRow
            footerRow
        }
        .padding(normalize(14))
        .holoFrame(accent: .orange, label: "DAILY OP")
        .contentShape(Rectangle())
        .onAppear {
            vm.fetchToday()
            countdown = vm.resetCountdown ?? "—"
        }
        .onReceive(timer) { _ in
            countdown = vm.resetCountdown ?? "—"
        }
    }

    // MARK: - Top row: hero + content + bonus chip

    private var topRow: some View {
        HStack(alignment: .top, spacing: normalizeWidth(14)) {
            heroGlyph

            VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                Text("DAILY OPERATION")
                    .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                    .foregroundStyle(amber)
                    .tracking(2.5)

                Text(vm.challenge?.modifier.title ?? "Today's Mission")
                    .font(.dmSans(normalize(18), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)

                Text(vm.challenge?.modifier.description
                     ?? "Hit today's chain target to unlock the bonus drop.")
                    .font(.inter(normalize(11), weight: .medium))
                    .foregroundStyle(.colorTextDark.opacity(0.65))
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)

            if let m = vm.challenge?.modifier {
                bonusChip(percent: Int(m.bonusMultiplier * 100))
            }
        }
    }

    // MARK: - Footer: countdown pill + ENTER CTA

    private var footerRow: some View {
        HStack(spacing: normalizeWidth(10)) {
            countdownPill
            Spacer()
            enterCTA
        }
    }

    // MARK: - Hero glyph (Daily Challenge sayfasının ring+glyph mirror'ı)

    private var heroGlyph: some View {
        ZStack {
            Circle()
                .stroke(amber.opacity(0.45), lineWidth: 1)
                .frame(width: normalize(54), height: normalize(54))

            Circle()
                .fill(
                    RadialGradient(
                        colors: [amber.opacity(0.30), .clear],
                        center: .center,
                        startRadius: 0,
                        endRadius: normalize(24)
                    )
                )
                .frame(width: normalize(46), height: normalize(46))

            Image(systemName: "calendar.badge.clock")
                .font(.system(size: normalize(22), weight: .light))
                .foregroundStyle(
                    LinearGradient(
                        colors: [gold, Color.tierAncient],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .shadow(color: amber.opacity(0.6), radius: 6)
        }
        .frame(width: normalize(58), height: normalize(58))
    }

    // MARK: - Bonus chip

    private func bonusChip(percent: Int) -> some View {
        Text("+\(percent)% BONUS")
            .font(.system(size: normalize(10), weight: .black, design: .monospaced))
            .foregroundStyle(gold)
            .tracking(1)
            .padding(.horizontal, normalizeWidth(8))
            .padding(.vertical, normalizeHeight(4))
            .background(
                Capsule()
                    .fill(gold.opacity(0.12))
                    .overlay(Capsule().strokeBorder(gold.opacity(0.4), lineWidth: 0.5))
            )
    }

    // MARK: - Countdown pill

    private var countdownPill: some View {
        HStack(spacing: normalizeWidth(6)) {
            Image(systemName: "timer")
                .font(.system(size: normalize(11), weight: .bold))
                .foregroundStyle(amber)
            Text(countdown)
                .font(.system(size: normalize(13), weight: .black, design: .monospaced))
                .foregroundStyle(.colorTextDark)
                .contentTransition(.numericText())
            Text("UTC")
                .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                .foregroundStyle(.colorTextDark.opacity(0.4))
                .tracking(1)
        }
        .padding(.horizontal, normalizeWidth(10))
        .padding(.vertical, normalizeHeight(6))
        .background(
            Capsule()
                .fill(amber.opacity(0.12))
                .overlay(Capsule().strokeBorder(amber.opacity(0.4), lineWidth: 0.5))
        )
    }

    // MARK: - ENTER CTA

    private var enterCTA: some View {
        HStack(spacing: normalizeWidth(6)) {
            Text("ENTER")
                .font(.system(size: normalize(12), weight: .black, design: .monospaced))
                .foregroundStyle(dark)
                .tracking(1.5)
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
                        colors: [amber, gold],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
        )
        .shadow(color: amber.opacity(0.4), radius: 6)
    }
}
