//
//  StreakHeroCard.swift
//  CryptoHighway
//
//  Activity hero — kompakt yatay halka + identity yığını + P1X rain.
//  Maxi-minimalist + flex: halka 70pt (eski 220'den ~3× küçük) → tap
//  zone yukarı çıkar. P1X count-up sırasında 8 cyan parçacık yağar
//  (one-shot, count-up duration'ında bitiyor — sustained motion YOK).
//

import SwiftUI

struct StreakHeroCard: View {
    @EnvironmentObject var signalVM: SignalViewModel
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var authVM: AuthViewModel

    @State private var ringTrim: CGFloat = 0
    @State private var topStripScaleX: CGFloat = 0
    @State private var contentOpacity: Double = 0
    @State private var p1xDisplay: Double = 0
    @State private var rainTrigger: Int = 0

    private var streak: Int { signalVM.signalProgress?.currentStreak ?? 0 }
    private var username: String { authVM.user?.username ?? "" }

    private var p1xRaw: String { userVM.wallet?.p1xBalance ?? "" }
    private var p1xValue: Double {
        Double(p1xRaw.filter { $0.isNumber || $0 == "." }) ?? 0
    }

    // 2026-07-19 görsel sentez P8 — hero accent'i takılı kimlik hattından
    // türer (CR sezon ambiyansı dili: kimlik atmosfere sızar). Hat yoksa
    // brandCyan. @AppStorage yalnız equip'te yazılır — tap-frekans yükü yok.
    @AppStorage("identityAmbienceLine") private var identityLineRaw: String = ""
    private var accent: Color {
        IdentitySet(rawValue: identityLineRaw)?.accent ?? Color.brandCyan
    }

    // P11 — streak milestone hedef-gradyanı: 7 günlük döngüde bir sonraki
    // eşiğe MESAFE görselleşir (geri sayım baskısı YOK, yalnız yön).
    private var nextMilestone: Int {
        streak + (7 - (streak % 7))
    }
    private var milestoneProgress: Double {
        Double(streak % 7) / 7.0
    }

    // GERÇEK all-time streak rekoru — server'da kalıcı (birikim). currentStreak'i
    // oyuncunun KENDİ zirvesiyle ilişkilendirmenin çekirdeği.
    private var longestStreak: Int { signalVM.signalProgress?.longestStreak ?? 0 }

    /// Bağlama-uyarlanır streak satırı — TEK satır, en motive edici mesaj (clutter
    /// yok). Üç durum, ikisi kişisel-rekor bağı (gerçek-veri + birikim + anlatı):
    ///  • Rekoru KOVALIYORSAN (current < longest): kendi hayaletin — somut mesafe.
    ///  • Uzun rekor YAZIYORSAN (current >= longest, >7d): her gün tarih.
    ///  • Yeni/kısa streak: combo çarpanı yönü (mekanik eğitim hook'u korunur).
    /// isRecord=true olan iki durum accent'le vurgulanır (kimlik), diğeri muted (yön).
    private var streakContext: (text: String, isRecord: Bool) {
        if longestStreak > streak, streak > 0 {
            return ("\(longestStreak - streak)d to your record · \(longestStreak)d", true)
        }
        if streak >= longestStreak, streak > 7 {
            return ("◆ your longest yet · \(streak)d and counting", true)
        }
        if streak > 0 {
            return ("next · \(nextMilestone)d → combo ×\(nextMilestone)", false)
        }
        return ("first chain today → day 1", false)
    }

    var body: some View {
        HStack(spacing: normalizeWidth(16)) {
            ringWithStreak

            identityColumn
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, normalizeWidth(20))
        .padding(.vertical, normalizeHeight(18))
        .background(heroSurface)
        .onAppear {
            signalVM.fetchSignalProgress()
            startEntry()
        }
        .onChange(of: p1xRaw) { _, _ in
            withAnimation(.easeOut(duration: 0.5)) {
                p1xDisplay = p1xValue
            }
            rainTrigger &+= 1
        }
    }

    // MARK: - Elite hero surface (katmanlı materyal — AAA lobi hero paneli)
    //
    // Hero'yu destekleyici kartların ÜSTÜNE kaldıran tek premium kap:
    // dikey navy gradient + worn accent'te üst kenar-ışığı hairline +
    // yumuşak accent glow + siyah derinlik gölgesi. Tamamen statik (120Hz);
    // içerik (ring/P1X) animasyonu değişmeden içeride akar. repeatForever YOK.
    private var heroSurface: some View {
        RoundedRectangle(cornerRadius: normalize(22), style: .continuous)
            .fill(
                LinearGradient(
                    colors: [Color.bgDeepEnd.opacity(0.5), Color.deepNavy.opacity(0.5)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .overlay(
                RoundedRectangle(cornerRadius: normalize(22), style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [accent.opacity(0.5), accent.opacity(0.06)],
                            startPoint: .top,
                            endPoint: .bottom
                        ),
                        lineWidth: 1
                    )
            )
            .shadow(color: accent.opacity(0.16), radius: normalize(16), y: normalize(6))
            .shadow(color: Color.black.opacity(0.32), radius: normalize(10), y: normalize(4))
    }

    // MARK: - Compact ring (70pt) — streak günü içinde

    private var ringWithStreak: some View {
        ZStack {
            // Halka — vertical gradient hairline, trim 0→1 saat yönünde.
            Circle()
                .trim(from: 0, to: ringTrim)
                .stroke(
                    // 2026-07-19 görsel denetim — alt uç 0.10 → 0.28: 70pt
                    // boyutta halkanın alt yarısı kayboluyordu ("yarım
                    // çizilmiş çember" pürüzü). Hairline dili korunur.
                    LinearGradient(
                        colors: [accent.opacity(0.65), accent.opacity(0.28)],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    style: StrokeStyle(lineWidth: 1, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))

            // Streak günü — center
            VStack(spacing: 0) {
                Text("\(streak)")
                    .font(.system(size: normalize(22), weight: .black, design: .monospaced))
                    .foregroundStyle(.colorTextDark)
                    .contentTransition(.numericText())
                Text("d")
                    .font(.system(size: normalize(9), weight: .bold, design: .monospaced))
                    .foregroundStyle(accent)
                    .tracking(2)
                    .padding(.top, 1)
            }
            .opacity(contentOpacity)
        }
        .frame(width: normalize(70), height: normalize(70))
        .overlay {
            // P11 — milestone gem: bir sonraki 7'lik eşiğin açısında tek
            // elmas; eşiğe yaklaştıkça belirginleşir (statik hesap).
            if streak > 0 {
                FrameMogCornerGem(color: accent, size: normalize(5))
                    .opacity(0.3 + 0.6 * milestoneProgress)
                    .offset(y: -normalize(35))
                    .rotationEffect(.degrees(milestoneProgress * 360))
            }
        }
        .overlay(alignment: .top) {
            // Top hairline scan-sweep — halka entry'sinin signature'ı.
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [accent.opacity(0.0), accent, accent.opacity(0.0)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(width: normalize(28), height: 1)
                .scaleEffect(x: topStripScaleX, y: 1, anchor: .center)
                .offset(y: -normalize(4))
        }
    }

    // MARK: - Identity column (username + P1X with rain)

    private var identityColumn: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(2)) {
            Text(username.isEmpty ? " " : "@\(username)")
                .font(.system(size: normalize(11), weight: .medium, design: .monospaced))
                .foregroundStyle(.colorTextDark.opacity(0.55))
                .tracking(1.5)
                .lineLimit(1)
                .opacity(contentOpacity)

            ZStack(alignment: .leading) {
                // P1X rain — count-up sırasında 8 cyan glyph yukarıdan
                // aşağı düşer. One-shot, count-up bitince durur.
                P1XRainOverlay(trigger: rainTrigger, color: accent)
                    .frame(height: normalize(50))
                    .allowsHitTesting(false)

                HStack(alignment: .lastTextBaseline, spacing: normalizeWidth(6)) {
                    CountingText(
                        value: p1xDisplay,
                        formatter: { v in formatToShortNumber("\(Int(v.rounded()))") },
                        font: .system(size: normalize(34), weight: .black, design: .monospaced),
                        color: .colorTextDark
                    )
                    Text("P1X")
                        .font(.system(size: normalize(12), weight: .black, design: .monospaced))
                        .foregroundStyle(accent)
                        .tracking(2)
                }
                .opacity(contentOpacity)
            }

            // Bağlama-uyarlanır tek satır: kişisel rekor bağı (kovala/yaz) ya da
            // yeni oyuncuya combo yönü. isRecord accent'le vurgulanır (kimlik),
            // yön muted kalır (baskısız). streak==0 → "first chain" daveti.
            Text(streakContext.text)
                .font(.system(size: normalize(9), weight: streakContext.isRecord ? .bold : .medium, design: .monospaced))
                .foregroundStyle(streakContext.isRecord ? accent.opacity(0.72) : .colorTextDark.opacity(0.4))
                .tracking(0.8)
                .lineLimit(1)
                .minimumScaleFactor(0.85)
                .opacity(contentOpacity)
        }
    }

    private func startEntry() {
        ringTrim = 0
        topStripScaleX = 0
        contentOpacity = 0
        p1xDisplay = 0

        withAnimation(.easeOut(duration: 0.45).delay(0.05)) {
            topStripScaleX = 1
        }
        withAnimation(.easeOut(duration: 0.85).delay(0.10)) {
            ringTrim = 1
        }
        withAnimation(.easeOut(duration: 0.30).delay(0.20)) {
            contentOpacity = 1
        }
        withAnimation(.easeOut(duration: 0.7).delay(0.30)) {
            p1xDisplay = p1xValue
        }
        // Rain entry'de ilk count-up ile birlikte tetiklenir.
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.30) {
            rainTrigger &+= 1
        }
    }
}

// MARK: - P1X Rain Overlay

/// Count-up duration'ı boyunca 8 cyan "+" glyph yukarıdan aşağı düşer.
/// `trigger` her değiştiğinde fresh particle batch spawn olur (`.id`
/// recreate). Tek shot, ~0.95s'de biter; sustained motion YOK.
private struct P1XRainOverlay: View {
    let trigger: Int
    let color: Color

    private let count = 8

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .topLeading) {
                ForEach(0..<count, id: \.self) { i in
                    P1XRainParticle(
                        color: color,
                        x: (CGFloat(i) + 0.5) / CGFloat(count) * geo.size.width,
                        fallHeight: geo.size.height,
                        delay: Double(i) * 0.05
                    )
                }
            }
        }
        .id(trigger)  // trigger değişince ZStack tamamen recreate → fresh @State
    }
}

private struct P1XRainParticle: View {
    let color: Color
    let x: CGFloat
    let fallHeight: CGFloat
    let delay: Double

    @State private var y: CGFloat = -6
    @State private var opacity: Double = 0

    var body: some View {
        Text("+")
            .font(.system(size: 10, weight: .heavy, design: .monospaced))
            .foregroundStyle(color.opacity(opacity))
            .position(x: x, y: y)
            .onAppear {
                // Fall (0.7s) + fade-in (0.15s) + fade-out (0.25s) per particle.
                withAnimation(.easeIn(duration: 0.7).delay(delay)) {
                    y = fallHeight
                }
                withAnimation(.easeOut(duration: 0.15).delay(delay)) {
                    opacity = 0.85
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + delay + 0.55) {
                    withAnimation(.easeOut(duration: 0.25)) {
                        opacity = 0
                    }
                }
            }
    }
}

#Preview {
    ZStack {
        Color.colorTabBar.ignoresSafeArea()
        StreakHeroCard()
            .environmentObject(SignalViewModel())
            .environmentObject(UserViewModel())
            .environmentObject(AuthViewModel())
            .padding()
    }
}
