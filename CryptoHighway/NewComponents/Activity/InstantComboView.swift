//
//  InstantComboView.swift
//  CryptoHighway
//
//  LFACore kartı — Activity sayfasına gömülü Laser Focus Again gameplay yüzeyi.
//  Renkler: deep navy zemin (odak derinliği), cyan→blue laser border, amber combo heat.
//

import SwiftUI

// MARK: - Palet (LFACore)

private enum LFACorePalette {
    static let bgDeepStart = Color(hex: "0A1128")      // derin navy (taban)
    static let bgDeepEnd   = Color(hex: "1A2345")      // hafif açık navy (üst)
    static let laserCyan   = Color(hex: "2DD4A8")      // brand — laser kaynağı
    static let laserBlue   = Color(hex: "60A5FA")      // derin maviye geçiş
    static let focusHeat   = Color(hex: "F59E0B")      // amber — combo heat (iç alev)
    static let flowPurple  = Color(hex: "8B5CF6")      // Omegatsu window pulse
    static let textBright  = Color(hex: "E5E7EB")      // phase text — soft white
    static let textMuted   = Color(hex: "94A3B8")      // idle muted
    static let textAccent  = Color(hex: "2DD4A8")      // "LFA" imzası
}

struct InstantComboView: View {
    @EnvironmentObject var lfaStore: LFAStore

    @State private var pumpScale: CGFloat = 1.0
    @State private var pumpWorkItem: DispatchWorkItem? = nil

    // 2026-05-08 — Player POV outer card pump. Mevcut `pumpScale` combo
    // content'in iç anchor leading pump'ı; bu @State kart bütününün dış
    // anchor center subtle nefesi. Tap'te 1.0 → 1.02 → 1.0 spring,
    // dokunuşa "tüm kart cevap veriyor" hissi. One-shot, sustained motion YOK.
    @State private var cardPumpScale: CGFloat = 1.0
    @State private var cardPumpWorkItem: DispatchWorkItem? = nil

    // 2026-05-08 — Tap zone (kart container) iPhone-native polish (refinement).
    // - pressDepress: parmak değdiği an kart sıkışır (0.985), kalkınca spring
    //   back. App Store kart press dili. cardPumpScale ile çarpılır
    //   (compound transform).
    // - cardSheen: tap'te kartın oval clip'i içinden geçen diagonal ışık
    //   şeridi. Buton sheen'inden bağımsız, kart yüzeyinde. iOS 26 Liquid
    //   Glass refraction. -1.2 → 1.2 easeInOut 0.65s, sonra durur.
    // - ripples: parmağın değdiği lokasyonda RadialGradient expand+fade.
    //   SpatialTapGesture (iOS 16.4+) location verir. Pool max 4 (rapid 4-
    //   parmak overlap için), 0.5s sonra auto-cleanup.
    @State private var pressDepress: CGFloat = 1.0
    @State private var cardSheen: CGFloat = -1.2
    @State private var ripples: [TapRipple] = []
    private let maxRipples: Int = 4

    // Plan §29.2 — first-launch onboarding hint. Shows once, after 5 s of
    // idle, then disappears forever after the first tap.
    @AppStorage("lfaCoreFirstTapShown") private var firstTapShown: Bool = false
    @State private var showFirstTapHint: Bool = false
    @State private var firstTapHintWorkItem: DispatchWorkItem? = nil

    // 2026-05-07 — Diablo Immortal Rift hissi: her combo delta için ephemeral
    // floating damage number (LFADamageBurst). LFAPlayView'daki pattern
    // Activity LFACore'a taşındı. Pool 10 burst (lifetime 1.1s rapid-tap
    // overlap için), FIFO drop. allowsHitTesting(false) — tap zone bloklanmaz.
    @State private var damageBursts: [DamageBurst] = []
    @State private var lastComboValue: Int = 0
    private let maxBursts: Int = 10

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                Text(lfaStore.comboPhase == .idle ? "Instant Click." : "Laser Focus &")
                    .foregroundStyle(LFACorePalette.textBright.opacity(0.75))
                    .font(.inter(normalize(16), weight: .semibold))
                    .animation(.none, value: lfaStore.comboPhase)

                ZStack(alignment: .leading) {
                    comboContent
                        .scaleEffect(pumpScale, anchor: .leading)
                        .animation(.spring(response: 0.18, dampingFraction: 0.45), value: pumpScale)

                    // Diablo Immortal Rift hissi — combo delta'ları rakam
                    // olarak combo display'in üstünden drift edip kaybolur.
                    ForEach(damageBursts) { burst in
                        DamageBurstView(burst: burst)
                    }
                    .allowsHitTesting(false)
                }
            }

            Spacer()
        }
        .padding(.vertical, normalizeHeight(24))
        .padding(.horizontal, normalizeHeight(16))
        .overlay(alignment: .trailing) {
            LFAButton()
                .padding(.top, normalizeHeight(80))
                .padding(.trailing, normalizeHeight(20))
        }
        .background(cardBackground)
        .shadow(
            color: chainGlowColor.opacity(chainGlowOpacity),
            radius: chainGlowRadius
        )
        .animation(.easeInOut(duration: 0.25), value: lfaStore.canUltimate)
        .animation(.easeInOut(duration: 0.25), value: lfaStore.canOmegatsu)
        // 2026-05-02 — Tap bug fix: `.onTapGesture` + `.gesture(DragGesture)`
        // birlikte uygulandığında SwiftUI gesture priority'sinde çakışma
        // oluyor; tap event swallow ediliyordu. Çözüm: DragGesture'ı
        // `.simultaneousGesture` ile geç → tap ve drag bağımsız recognize
        // edilir, sendNormal her tap'te fire eder. Ayrıca Ultimate/Omegatsu
        // window-aware fallback ile parent kart'a basıldığında da fire eder.
        .contentShape(Rectangle())
        .onTapGesture {
            dismissFirstTapHint()
            if lfaStore.canOmegatsu {
                lfaStore.sendOmegatsu()
                hapticFeedback(style: .heavy)
            } else if lfaStore.canUltimate {
                lfaStore.sendUltimate()
                hapticFeedback(style: .heavy)
            } else {
                lfaStore.sendNormal()
                hapticFeedback()
            }
            triggerPump()
        }
        .simultaneousGesture(
            DragGesture(minimumDistance: 30)
                .onEnded { _ in
                    dismissFirstTapHint()
                    lfaStore.sendDash()
                    hapticFeedback()
                    triggerPump()
                }
        )
        // onChange: LFAButton overlay içindeki Ultimate/Onegetsu button tap'lerini de yakalar.
        .onChange(of: lfaStore.slashTrigger) { _, _ in
            triggerPump()
        }
        // Diablo Immortal Rift damage spawn — her combo delta için bir burst.
        // LFAPlayView'daki ile aynı pattern: delta hesabı + FIFO pool spawn.
        .onChange(of: lfaStore.rawCombo) { _, newValue in
            let v = Int(newValue) ?? 0
            let delta = v - lastComboValue
            lastComboValue = v
            if delta > 0 { spawnDamageBurst(amount: delta) }
        }
        .overlay(alignment: .bottomLeading) {
            firstTapHintOverlay
        }
        .onAppear {
            scheduleFirstTapHint()
        }
        .onDisappear {
            firstTapHintWorkItem?.cancel()
        }
        // Player POV: outer card pump (anchor center). Mevcut iç pumpScale
        // combo content'in leading anchor pump'ından bağımsız — kart bütünü
        // dokunuşa subtle nefesle cevap verir. One-shot 0.13s, sustained YOK.
        // 2026-05-08 — pressDepress ile compound: parmak değdiği an kart hafif
        // sıkışır (0.985), kalkınca cardPumpScale (1.02) genişleme spring back.
        // App Store kart press dili. Çarpım: idle 1.0 × 1.0 = 1.0; press-down
        // 1.0 × 0.985 = 0.985; release 1.02 × 1.0 = 1.02 → 1.0.
        .scaleEffect(cardPumpScale * pressDepress)
        .animation(.spring(response: 0.25, dampingFraction: 0.65), value: cardPumpScale)
        .onLongPressGesture(
            minimumDuration: 0,
            maximumDistance: .infinity,
            perform: {},
            onPressingChanged: { pressing in
                withAnimation(.spring(response: 0.18, dampingFraction: 0.65)) {
                    pressDepress = pressing ? 0.985 : 1.0
                }
            }
        )
        // 2026-05-08 — SpatialTapGesture simultaneous: mevcut .onTapGesture
        // tap action'ını korur, paralel olarak tap location'ı yakalayıp
        // ripple spawn eder. Tek dokunuşta hem normal action hem ripple fire.
        .simultaneousGesture(
            SpatialTapGesture(coordinateSpace: .local)
                .onEnded { event in
                    spawnRipple(at: event.location)
                }
        )
        // Tap-point ripple overlay — ripples pool ForEach. allowsHitTesting
        // false: tap yolunu blokmaz, sadece görsel.
        .overlay {
            ZStack {
                ForEach(ripples) { ripple in
                    CardTapRipple(location: ripple.location)
                }
            }
            .allowsHitTesting(false)
        }
    }

    // MARK: - First-tap onboarding hint (Plan §29.2)

    @ViewBuilder
    private var firstTapHintOverlay: some View {
        if showFirstTapHint && !firstTapShown {
            // Hint çerçevesi kaldırıldı (user: "hepsini minimalize et").
            // Capsule background + cyan strokeBorder yerine icon + text
            // serbest duruyor; LFACore tap zone'unun yanında "frame algısı"
            // bırakmıyor. allowsHitTesting(false) korundu (zaten passif).
            HStack(spacing: normalizeWidth(6)) {
                Image(systemName: "hand.tap.fill")
                    .font(.system(size: normalize(11), weight: .semibold))
                    .foregroundStyle(LFACorePalette.laserCyan)
                Text("Tap to start your first combo")
                    .font(.inter(normalize(11), weight: .semibold))
                    .foregroundStyle(LFACorePalette.textBright)
            }
            .padding(normalizeWidth(12))
            .transition(.opacity.combined(with: .move(edge: .bottom)))
            .allowsHitTesting(false)
        }
    }

    private func scheduleFirstTapHint() {
        guard !firstTapShown, lfaStore.comboPhase == .idle else { return }
        firstTapHintWorkItem?.cancel()
        let work = DispatchWorkItem {
            withAnimation(.easeIn(duration: 0.4)) {
                showFirstTapHint = true
            }
        }
        firstTapHintWorkItem = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 5.0, execute: work)
    }

    private func dismissFirstTapHint() {
        firstTapHintWorkItem?.cancel()
        if !firstTapShown {
            firstTapShown = true
        }
        if showFirstTapHint {
            withAnimation(.easeOut(duration: 0.25)) {
                showFirstTapHint = false
            }
        }
    }

    // MARK: - Card Background (Liquid Glass — iOS 17.6 fallback, glassEffect iOS 26+ ileride)

    /// 2026-05-07 — Deep navy gradient kaldırıldı, yerini iOS Liquid Glass
    /// dili aldı. `.ultraThinMaterial` system blur + tier-aware subtle tint
    /// (chain state'iyle uyumlu) + wet-glass top-edge inner highlight + ince
    /// rim hairline. iOS 26'da `.glassEffect()` modifier'ı tek satıra düşer
    /// (deployment target henüz 17.6 — fallback).
    private var cardBackground: some View {
        // 2026-05-08 — User direktifi: tap zone kart oval olsun. Apple iOS 26
        // sheet/pill dili: cornerRadius 14 → 28 continuous. Daha yumuşak oval
        // ama tam Capsule değil (içerik padding'i şekli kaybetmez).
        let shape = RoundedRectangle(cornerRadius: normalize(28), style: .continuous)
        return shape
            .fill(.ultraThinMaterial)
            .overlay(
                // Tier-aware subtle tint — chain state'iyle harmonik. Idle
                // cyan, Ultimate amber, Omegatsu purple. Düşük opacity (~5%)
                // glass'ı renklendirip içeriği tinted-glass içinde gösterir.
                shape.fill(chainGlassTint.opacity(chainGlassTintOpacity))
            )
            .overlay(
                // Wet-glass top-edge inner highlight — ışık üst kenardan
                // gelir hissi (Apple Liquid Glass). 0.18 → 0 gradient.
                shape.stroke(
                    LinearGradient(
                        colors: [
                            .white.opacity(0.18),
                            .white.opacity(0.04),
                            .clear
                        ],
                        startPoint: .top,
                        endPoint: .center
                    ),
                    lineWidth: 0.8
                )
            )
            .overlay(
                // Çok ince rim — glass kenarının okunaklılığı için hairline.
                shape.stroke(.white.opacity(0.06), lineWidth: 0.5)
            )
            .overlay(
                // 2026-05-08 — Card-wide diagonal sheen sweep. Tap'te kartın
                // oval clip'i içinden bir kez geçen ışık şeridi. iOS 26 Liquid
                // Glass refraction dili. cardSheen -1.2 → 1.2 easeInOut 0.65s
                // (triggerPump fires). blendMode .plusLighter glass üstünde
                // doygun parlamayı verir. clipShape oval içinde kalır.
                LinearGradient(
                    colors: [
                        .clear,
                        .white.opacity(0.16),
                        .clear
                    ],
                    startPoint: UnitPoint(x: cardSheen - 0.35, y: -0.2),
                    endPoint: UnitPoint(x: cardSheen + 0.35, y: 1.2)
                )
                .blendMode(.plusLighter)
                .clipShape(shape)
                .allowsHitTesting(false)
            )
            .frame(maxHeight: normalizeHeight(104))
    }

    /// Tier color mapping — chainGlowColor ile aynı dil, ama glass tint için.
    private var chainGlassTint: Color {
        if lfaStore.canOmegatsu { return LFACorePalette.flowPurple }
        if lfaStore.canUltimate { return LFACorePalette.focusHeat }
        return LFACorePalette.laserCyan
    }

    private var chainGlassTintOpacity: Double {
        if lfaStore.canOmegatsu { return 0.10 }
        if lfaStore.canUltimate { return 0.08 }
        if lfaStore.comboPhase != .idle { return 0.05 }
        return 0.03  // idle — neredeyse şeffaf, sadece tab bar'ı tinted gösterir
    }

    // MARK: - Chain glow (outer shadow, chain window'a göre renk + yoğunluk)

    private var chainGlowColor: Color {
        if lfaStore.canOmegatsu { return LFACorePalette.flowPurple }
        if lfaStore.canUltimate { return LFACorePalette.focusHeat }
        return LFACorePalette.laserCyan
    }

    /// 2026-05-07 — Glass card üstünde eski opacity ramp (0.08-0.45) çok
    /// parlaktı; minimalist Liquid Glass dilinde halo daha "fısıltı". Yeni
    /// ramp: idle 0.04, comboPhase 0.10, Ultimate 0.22, Omegatsu 0.30.
    private var chainGlowOpacity: Double {
        if lfaStore.canOmegatsu { return 0.30 }
        if lfaStore.canUltimate { return 0.22 }
        if lfaStore.comboPhase != .idle { return 0.10 }
        return 0.04
    }

    /// Radius da düşürüldü — glass'ta yumuşak tek-katmanlı halo.
    private var chainGlowRadius: CGFloat {
        if lfaStore.canOmegatsu { return 14 }
        if lfaStore.canUltimate { return 11 }
        return 8
    }

    // MARK: - Combo phase content

    @ViewBuilder
    private var comboContent: some View {
        switch lfaStore.comboPhase {
        case .idle:
            Text("tap to activate")
                .foregroundStyle(LFACorePalette.textMuted)
                .font(.inter(normalize(11), weight: .medium))

        case .firstTap:
            HStack(spacing: normalize(8)) {
                Text("Laser Focus! &")
                    .foregroundStyle(LFACorePalette.textBright)
                    .font(.inter(normalize(12), weight: .semibold))
                comboCounter
            }

        case .again:
            HStack(spacing: normalize(8)) {
                Text("AGAIN.")
                    .foregroundStyle(LFACorePalette.textBright)
                    .font(.inter(normalize(12), weight: .bold))
                comboCounter
            }
        }
    }

    // MARK: - Combo counter "13X LFA"

    /// Plan §49 — Threshold-based tier color sync with LFAPlayView §48.
    /// 0..<10 amber (focusHeat baseline) / 10..<100 amber + subtle cyan glow /
    /// 100..<1000 amber + amber glow / 1000+ red + red glow. iPhone Air 120fps:
    /// shadow GPU compositor pass, body re-eval ternary <0.01ms.
    private var comboCounter: some View {
        let comboValue = Int(lfaStore.rawCombo) ?? 0
        let (counterColor, glowColor, glowRadius) = comboTierStyle(comboValue)

        return HStack(alignment: .bottom, spacing: normalize(3)) {
            Text("\(lfaStore.displayCombo)X")
                .font(.inter(normalize(13), weight: .black))
                .foregroundStyle(counterColor)
                .shadow(color: glowColor, radius: glowRadius)
                .animation(.easeInOut(duration: 0.4), value: glowRadius)
            Text("LFA")
                .font(.inter(normalize(8), weight: .bold))
                .foregroundStyle(LFACorePalette.textAccent.opacity(0.85))  // cyan imza
                .padding(.bottom, 1)
        }
    }

    /// 2026-05-07 — Liquid Glass uyumu için glow radius hairline'a çekildi
    /// (3/5/7 → 1/2/3). Glass üstünde kalın halo aşırı parlardı; minimalist
    /// dilinde tier sinyali RENK ile, halo subtle hint.
    private func comboTierStyle(_ value: Int) -> (Color, Color, CGFloat) {
        switch value {
        case 0..<10:
            return (LFACorePalette.focusHeat, .clear, 0)
        case 10..<100:
            return (LFACorePalette.focusHeat, LFACorePalette.laserCyan.opacity(0.30), 1)
        case 100..<1000:
            return (LFACorePalette.focusHeat, LFACorePalette.focusHeat.opacity(0.40), 2)
        default: // 1000+
            return (Color(hex: "EF4444"), Color(hex: "EF4444").opacity(0.45), 3)
        }
    }

    // MARK: - Pump animation

    private func triggerPump() {
        // 2026-05-07 — Glass dilinde subtle "weighty" hissi: 1.18 → 1.10.
        // Rapid fire: zaten 1.10 ise redundant @State willSet tetiklenmesin.
        if pumpScale != 1.10 { pumpScale = 1.10 }
        pumpWorkItem?.cancel()
        let workItem = DispatchWorkItem {
            pumpScale = 1.0
        }
        pumpWorkItem = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.13, execute: workItem)

        // 2026-05-08 — Outer card pump (anchor center). Iç pumpScale combo
        // sayısının leading anchor pump'ı; bu kart bütününün cevabı.
        if cardPumpScale != 1.02 { cardPumpScale = 1.02 }
        cardPumpWorkItem?.cancel()
        let cardWork = DispatchWorkItem {
            cardPumpScale = 1.0
        }
        cardPumpWorkItem = cardWork
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.13, execute: cardWork)

        // 2026-05-08 — Card-wide diagonal sheen sweep. Tap'te kartın yüzeyinden
        // ışık şeridi geçer (-1.2 → 1.2 easeInOut 0.65s). One-shot, idle'da
        // -1.2'de durur (görünmez, clip dışında).
        cardSheen = -1.2
        withAnimation(.easeInOut(duration: 0.65)) {
            cardSheen = 1.2
        }
    }

    // MARK: - Damage Burst spawn (DI Rift)

    /// Combo delta'sı için ephemeral floating number spawn eder. Pool max 10
    /// (DamageBurstView lifetime 1.1s — rapid tap'te ~10 burst overlap olabilir).
    /// Oldest FIFO drop. Auto-cleanup 1.1s sonra (DamageBurstView animasyon
    /// süresi: spawn pop + float 1.0s + fade 0.27s — total 1.1s civarı).
    private func spawnDamageBurst(amount: Int) {
        let burst = DamageBurst.make(amount: amount)
        damageBursts.append(burst)
        if damageBursts.count > maxBursts {
            damageBursts.removeFirst()
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.1) {
            damageBursts.removeAll { $0.id == burst.id }
        }
    }

    // MARK: - Tap-point ripple spawn (Player POV polish, 2026-05-08)

    /// SpatialTapGesture location'ında radyal beyaz halo expand+fade.
    /// Pool max 4 — rapid 4-parmak tap için. 0.5s sonra auto-cleanup.
    private func spawnRipple(at location: CGPoint) {
        if ripples.count >= maxRipples {
            ripples.removeFirst()
        }
        let r = TapRipple(location: location)
        ripples.append(r)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            ripples.removeAll { $0.id == r.id }
        }
    }
}

// MARK: - Tap Ripple model + view (Player POV polish, 2026-05-08)

/// Identifiable so SwiftUI ForEach pool drop'larını izleyebilsin.
private struct TapRipple: Identifiable {
    let id = UUID()
    let location: CGPoint
}

/// 0.45s expand+fade radyal halo. iOS keyboard / Apple TV remote tap
/// feedback dili. allowsHitTesting(false) — tap yolunu blokmaz.
private struct CardTapRipple: View {
    let location: CGPoint

    @State private var expand: CGFloat = 0.2
    @State private var opacity: Double = 0.55

    var body: some View {
        Circle()
            .fill(
                RadialGradient(
                    colors: [
                        .white.opacity(0.55),
                        .white.opacity(0.18),
                        .clear
                    ],
                    center: .center,
                    startRadius: 0,
                    endRadius: 60
                )
            )
            .frame(width: 120, height: 120)
            .scaleEffect(expand)
            .opacity(opacity)
            .position(location)
            .allowsHitTesting(false)
            .onAppear {
                withAnimation(.easeOut(duration: 0.45)) {
                    expand = 1.6
                    opacity = 0
                }
            }
    }
}

#Preview {
    ZStack {
        Color.colorBackgroundDark.ignoresSafeArea()
        InstantComboView()
            .environmentObject(LFAStore())
            .environmentObject(LFAViewModel())
            .environmentObject(UserViewModel())
            .padding()
    }
}
