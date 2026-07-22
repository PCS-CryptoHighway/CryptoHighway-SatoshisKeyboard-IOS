//
//  PnLCelebrationOverlay.swift
//  CryptoHighway
//
//  Position close PnL feedback — minimalist refined (Apple/Stripe/Linear
//  language). Profit = green flash + rising text. Loss = red flash only.
//  Total overlay duration ~1.2s profit, ~0.4s loss. No blocking UI.
//

import SwiftUI

extension Notification.Name {
    static let positionClosed = Notification.Name("positionClosed")
}

struct PnLClosePayload {
    let pnlUsd: Double
    let pnlPercent: Double
    let symbol: String
    let side: String
    /// 2026-05-11 — Pozisyon kapanma sebebi. Backend enum'undan
    /// (ActiveMissionCloseReason): "USER", "LIQUIDATION", "TPSL".
    /// Overlay bu değere göre dramatize edilir:
    ///   LIQUIDATION → red flash 0.40 + "LIQUIDATED" hero + heavy haptic
    ///   TPSL + profit → "TAKE PROFIT" header
    ///   TPSL + loss → "STOP LOSS" header
    ///   USER (default) → mevcut intensity-based davranış
    /// Eski call-site'lar nil geçse de geriye uyumlu (default USER davranışı).
    let closeReason: String?

    init(
        pnlUsd: Double,
        pnlPercent: Double,
        symbol: String,
        side: String,
        closeReason: String? = nil
    ) {
        self.pnlUsd = pnlUsd
        self.pnlPercent = pnlPercent
        self.symbol = symbol
        self.side = side
        self.closeReason = closeReason
    }
}

// MARK: - Host

struct PnLCelebrationHost: View {
    @EnvironmentObject var lfaStore: LFAStore
    @State private var payload: PnLClosePayload? = nil
    /// Omegatsu modal aktifken gelen PnL close payload'ları burada bekler.
    /// Modal dismiss'inden sonra (omegatsuResult nil) onChange'de present.
    /// Maximinimalist: tek seferde tek sinyal.
    @State private var pendingPayload: PnLClosePayload? = nil
    // FAZ-1 ilk-kâr founder dürtmesi Peak Card'a taşındı — bu host yalnız
    // ADAY sinyalini yayınlar (.founderFirstWinCandidate); bayrak sahipliği
    // ve tüm gate'ler FounderPeakCardHost'ta.

    var body: some View {
        ZStack {
            if let p = payload {
                PnLCelebrationOverlay(payload: p)
            }
        }
        .allowsHitTesting(false)
        .onReceive(NotificationCenter.default.publisher(for: .positionClosed)) { note in
            guard let p = note.object as? PnLClosePayload else { return }
            present(p)
        }
        .onChange(of: lfaStore.omegatsuResult) { _, newValue in
            if newValue == nil, let queued = pendingPayload {
                pendingPayload = nil
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.30) {
                    present(queued)
                }
            }
        }
    }

    private func present(_ p: PnLClosePayload) {
        // RDL §overlay exclusion — Omegatsu açıkken PnL flash (green/red)
        // chain complete'in tier renkleriyle çakışır. Pending'e at.
        guard lfaStore.omegatsuResult == nil else {
            pendingPayload = p
            return
        }
        payload = p
        // 2026-05-11 — LIQUIDATION dramatik: 1.8s (overlay'in lossAnimation
        // textOpacity fade'i 1.3s delay'inde başladığı için duration yetmeli).
        // TPSL ve USER mevcut süreler.
        let duration: TimeInterval
        if p.closeReason == "LIQUIDATION" {
            duration = 1.8
        } else {
            duration = p.pnlUsd >= 0 ? 1.4 : 1.2
        }
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: UInt64(duration * 1_000_000_000))
            payload = nil
            maybeShowFounderNudge(for: p)
        }
    }

    /// Kutlama söndükten sonra: kârlı kapanış = Founder Peak Card ADAYI.
    /// Sunum kararının tamamı (bayrak, teklif uygunluğu, çakışma gate'leri)
    /// FounderPeakCardHost'ta — burada yalnız sinyal.
    @MainActor
    private func maybeShowFounderNudge(for p: PnLClosePayload) {
        guard p.pnlUsd > 0 else { return }
        // B4 — ilk kârlı kapanış mantra milestone'u ("Stillness is speed.").
        MantraVault.registerFirstWin()
        NotificationCenter.default.post(name: .founderFirstWinCandidate, object: nil)
    }
}

extension Notification.Name {
    /// Kârlı pozisyon kapanışı — peak-end hunisinin tetik sinyali.
    static let founderFirstWinCandidate = Notification.Name("founderFirstWinCandidate")
}

// MARK: - Overlay

private struct PnLCelebrationOverlay: View {
    let payload: PnLClosePayload

    @State private var flashOpacity: Double = 0
    @State private var textScale: CGFloat = 0.5
    @State private var textOpacity: Double = 0
    @State private var textOffsetY: CGFloat = 0
    @State private var shakeOffset: CGFloat = 0
    // Doctrine Signature Strike — .massive kâr FİNISHER'ı: doktrin renginde
    // çapraz süpürme (zafer darbesi), tek atış. -1→1 süpürür, sonra kapalı.
    @State private var finisherSweep: CGFloat = -1.0

    private var isProfit: Bool { payload.pnlUsd >= 0 }
    private var isLiquidation: Bool { payload.closeReason == "LIQUIDATION" }
    private var isTPSL: Bool { payload.closeReason == "TPSL" }

    private var wornSet: IdentitySet? {
        IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")
    }
    private var accentColor: Color {
        if isLiquidation { return Color.brandRed }
        // Celebration Hierarchy — KAZANÇ artık senin doktrininin renginde:
        // metin + glow + full-screen flash (satır 174) kuşandığın hatta bürünür,
        // böylece zafer KİMLİĞİNLE mühürlenir (kayıp evrensel kırmızı kalır).
        // Kayıp cinematic (liquidation), kazanç da eşit ağırlıkta parlar.
        if isProfit { return wornSet?.accent ?? Color.brandCyan }
        return Color.brandRed
    }

    /// 2026-05-11 — closeReason'a göre üst başlık (hero text):
    /// LIQUIDATION → "LIQUIDATED" (red dramatic)
    /// TPSL + profit → "TAKE PROFIT"
    /// TPSL + loss → "STOP LOSS"
    /// USER/nil → nil (header yok, mevcut sade davranış)
    private var closeReasonHeader: String? {
        if isLiquidation { return "LIQUIDATED" }
        if isTPSL { return isProfit ? "TAKE PROFIT" : "STOP LOSS" }
        return nil
    }

    private var pnlText: String {
        let sign = isProfit ? "+" : ""
        return "\(sign)$\(formatToShortNumber(String(format: "%.2f", payload.pnlUsd)))"
    }

    private var percentText: String {
        let sign = isProfit ? "+" : ""
        return "\(sign)\(String(format: "%.1f", payload.pnlPercent))%"
    }

    private var intensity: PnLIntensity {
        // LIQUIDATION her zaman massive — para kaybı dramatik.
        if isLiquidation { return .massive }
        let absPct = abs(payload.pnlPercent)
        if absPct < 5 { return .subtle }
        if absPct < 50 { return .medium }
        if absPct < 200 { return .strong }
        return .massive
    }

    var body: some View {
        ZStack {
            accentColor
                .opacity(flashOpacity)
                .ignoresSafeArea()
                .blendMode(.softLight)

            if isProfit {
                profitContent
            } else {
                lossContent
            }

            // .massive kâr FİNISHER'ı — doktrin renginde çapraz süpürme (zafer
            // darbesi). Tek atış, plusLighter, hit-test kapalı — repeatForever YOK.
            if finisherSweep > -0.95 {
                LinearGradient(
                    colors: [.clear, accentColor.opacity(0.5), .clear],
                    startPoint: UnitPoint(x: finisherSweep - 0.4, y: 1),
                    endPoint: UnitPoint(x: finisherSweep + 0.4, y: 0)
                )
                .ignoresSafeArea()
                .blendMode(.plusLighter)
                .allowsHitTesting(false)
            }
        }
        .offset(x: shakeOffset)
        .onAppear { startAnimation() }
    }

    /// closeReason header rendering (LIQUIDATED / TAKE PROFIT / STOP LOSS).
    /// Nil ise hiç render edilmez (USER close mevcut sade davranış).
    @ViewBuilder private var reasonHeader: some View {
        if let title = closeReasonHeader {
            Text(title)
                .font(.system(size: normalize(20), weight: .black, design: .monospaced))
                .tracking(3)
                .foregroundStyle(accentColor)
                .shadow(color: accentColor.opacity(0.75), radius: 12)
                .padding(.bottom, normalizeHeight(8))
        }
    }

    private var profitContent: some View {
        VStack(spacing: normalizeHeight(4)) {
            reasonHeader
            Text(pnlText)
                .font(.system(size: normalize(intensity.fontSize), weight: .black, design: .monospaced))
                .foregroundStyle(accentColor)
                .shadow(color: accentColor.opacity(0.6), radius: intensity.glowRadius)

            Text(percentText)
                .font(.system(size: normalize(14), weight: .bold, design: .monospaced))
                .foregroundStyle(accentColor.opacity(0.75))

            // .massive kâr FİNISHER'ı — kazanılan unvan damgası (STORMBORN vb.);
            // büyük zafer kimliğinle mühürlenir. Yalnız kuşanılıyken + .massive'de.
            if intensity == .massive, let wornSet {
                Text(wornSet.title)
                    .font(.system(size: normalize(13), weight: .black, design: .monospaced))
                    .foregroundStyle(accentColor)
                    .tracking(4)
                    .shadow(color: accentColor.opacity(0.6), radius: normalize(8))
                    .padding(.top, normalizeHeight(6))
            }
        }
        .scaleEffect(textScale)
        .opacity(textOpacity)
        .offset(y: textOffsetY)
    }

    private var lossContent: some View {
        VStack(spacing: normalizeHeight(4)) {
            reasonHeader
            Text(pnlText)
                .font(.system(size: normalize(intensity.fontSize), weight: .black, design: .monospaced))
                .foregroundStyle(accentColor)
                .shadow(color: accentColor.opacity(0.5), radius: intensity.glowRadius)

            Text(percentText)
                .font(.system(size: normalize(14), weight: .bold, design: .monospaced))
                .foregroundStyle(accentColor.opacity(0.75))
        }
        .scaleEffect(textScale)
        .opacity(textOpacity)
        .offset(x: shakeOffset)
    }

    // MARK: - Animation

    private func startAnimation() {
        if isProfit {
            profitAnimation()
        } else {
            lossAnimation()
        }
    }

    private func profitAnimation() {
        // Session Ascension Heat — kârlı kapanış da bir kazanç (cross-surface heat:
        // trade zaferi bir sonraki LFA zincir kutlamasını yükseltir).
        SessionHeatTracker.shared.registerWin()

        let flashPeak: Double = intensity.flashPeak

        // Foundations of Feel — dev kâr ekranı sarsar.
        if intensity == .massive {
            NotificationCenter.default.post(name: .screenShake, object: CGFloat(0.6))
        }

        // .massive kâr FİNISHER'ı — doktrin çapraz süpürme (tek atış, sonra snap).
        if intensity == .massive, wornSet != nil {
            finisherSweep = -1.0
            withAnimation(.easeOut(duration: 0.7)) { finisherSweep = 1.0 }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.75) {
                var t = Transaction(); t.disablesAnimations = true
                withTransaction(t) { finisherSweep = -1.0 }
            }
        }

        withAnimation(.easeOut(duration: 0.08)) {
            flashOpacity = flashPeak
        }
        withAnimation(.easeOut(duration: 0.35).delay(0.08)) {
            flashOpacity = 0
        }

        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
            textScale = intensity.textMaxScale
            textOpacity = 1
        }
        withAnimation(.spring(response: 0.25, dampingFraction: 0.7).delay(0.15)) {
            textScale = 1.0
        }

        withAnimation(.easeIn(duration: 0.4).delay(0.8)) {
            textOpacity = 0
            textOffsetY = -30
        }

        AmbienceManager.shared.duck(to: 0.08, restoreAfter: 2.5)
        switch intensity {
        case .subtle:
            // Küçük kâr da DUYULMALI — kullanıcı geri bildirimi (2026-07-17):
            // "pozisyon kapatınca ses gelmiyor". Yumuşak tık + hafif titreşim.
            SFXManager.shared.playEnhanced(ActionSound.win, haptic: .light)
        case .medium:
            SFXManager.shared.play(.combo, haptic: .medium)
        case .strong:
            SFXManager.shared.play(.success, haptic: .successPop)
        case .massive:
            SFXManager.shared.play(.rare, haptic: .heavy)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) {
                SFXManager.shared.haptic(.successPop)
            }
        }
    }

    private func lossAnimation() {
        // 2026-05-11 — Liquidation case dramatik override:
        //   • Flash peak 0.35 → 0.55 (daha güçlü red)
        //   • Shake daha agresif (12pt amplitude)
        //   • Haptic triple-burst (warning + heavy + heavy)
        //   • Overlay 1.2s → 1.8s (loss default 1.2; liquidation Host'ta 1.8s gerek)
        let flashPeak: Double = isLiquidation ? 0.55 : 0.35
        let shakeAmp: CGFloat = isLiquidation ? 12 : 6

        withAnimation(.easeOut(duration: 0.08)) {
            flashOpacity = flashPeak
        }
        withAnimation(.easeOut(duration: 0.4).delay(0.08)) {
            flashOpacity = 0
        }

        withAnimation(.spring(response: 0.25, dampingFraction: 0.65)) {
            textScale = 1.0
            textOpacity = 1
        }

        let shakes: [CGFloat] = [
            shakeAmp, -shakeAmp, shakeAmp * 0.66, -shakeAmp * 0.66,
            shakeAmp * 0.33, -shakeAmp * 0.33, 0,
        ]
        for (i, offset) in shakes.enumerated() {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.04) {
                withAnimation(.linear(duration: 0.04)) {
                    shakeOffset = offset
                }
            }
        }

        withAnimation(.easeIn(duration: 0.3).delay(isLiquidation ? 1.3 : 0.7)) {
            textOpacity = 0
        }

        if isLiquidation {
            SFXManager.shared.play(.rare, haptic: .heavy)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.10) {
                SFXManager.shared.haptic(.heavy)
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) {
                SFXManager.shared.haptic(.warning)
            }
        } else {
            // Zarar kapanışı da sessiz kalmasın — negatif ama yumuşak ton.
            SFXManager.shared.playEnhanced(ActionSound.loss, haptic: .warning)
        }
    }
}

// MARK: - Intensity Levels

private enum PnLIntensity {
    case subtle   // <5%
    case medium   // 5-50%
    case strong   // 50-200%
    case massive  // 200%+

    var fontSize: CGFloat {
        switch self {
        case .subtle:  return 28
        case .medium:  return 34
        case .strong:  return 40
        case .massive: return 46
        }
    }

    var textMaxScale: CGFloat {
        switch self {
        case .subtle:  return 1.1
        case .medium:  return 1.3
        case .strong:  return 1.5
        case .massive: return 1.8
        }
    }

    var flashPeak: Double {
        switch self {
        case .subtle:  return 0.08
        case .medium:  return 0.15
        case .strong:  return 0.22
        case .massive: return 0.35
        }
    }

    var glowRadius: CGFloat {
        switch self {
        case .subtle:  return 4
        case .medium:  return 8
        case .strong:  return 14
        case .massive: return 22
        }
    }
}
