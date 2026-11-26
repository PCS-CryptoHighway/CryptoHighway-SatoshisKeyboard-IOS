//
//  LFAButton.swift
//  CryptoHighway
//
//  Plan §46 (2026-04-27) — Visual polish + 120fps performance discipline.
//
//  iPhone Air baseline 120Hz ProMotion. Hedef: her saliseyi 120fps koru.
//  Memory feedback_performance_budget.md: main thread 8.33ms bütçesi.
//
//  Performans kuralları (kritik):
//   1. Sustained `repeatForever` animasyonu YALNIZ window açıkken
//      başlatılır (canUltimate / canOmegatsu true). Idle'da @State
//      mutate olmaz → body re-evaluation tetiklenmez.
//   2. Glow halo render YALNIZ window açıkken (`if canUltimate`).
//      Idle'da view tree'de yok → composit pass yok, GPU rahat.
//   3. Blur YASAK — Apple HIG glow için RadialGradient yeterli.
//      blur(radius:N) off-screen pass = GPU yükü, 120fps risk.
//   4. Shadow minimize — sadece active state'te. Idle'da shadow YOK.
//   5. ButtonStyle press feedback (LFAPressStyle) GPU-only scale,
//      main thread maliyet sıfır.
//
//  Memory feedback_lfa_locked.md: LFA mekanikleri (combo/drop/tier/
//  leaderboard/quantum/pasif) DONUK — bu dosyada YALNIZ UI polish.
//

import Combine
import SwiftUI

// LFAPressStyle Components/Common/LFAPressStyle.swift'e extract edildi
// (Plan §47). Ortak press feedback — LFAButton + LFAPlayView 3 tuş aynı
// tactile cevabı versin diye reuse.

struct LFAButton: View {
    @EnvironmentObject var lfaVM: LFAViewModel
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var lfaStore: LFAStore

    /// 2026-05-02 — frame parametreleştirildi. Activity'de geniş tap area
    /// gerekli (kullanıcı LEFT/RIGHT zone'unu küçük 130pt'lik alanda
    /// hedefleyemiyor → Ultimate/Omegatsu fire etmiyordu).
    /// Default 130x55 (legacy). Activity InstantComboView 240x70 verir.
    var widthOverride: CGFloat? = nil
    var heightOverride: CGFloat? = nil

    @State private var hasLoaded = false
    #if DEBUG || SK_K4_ABLATION
    // Blok 371 · Ö7-e ÖLÇÜM (`-sk_k4 kimlik`): kimlik başına doğum/ölüm. Yayını yok;
    // anahtar yoksa kayıt yok. Release'te derlenmez.
    @StateObject private var k4Ornek = SKK4Ornek("lfabutton")
    #endif
    @State private var ultimatePulse: CGFloat = 1.0
    @State private var omegatsuPulse: CGFloat = 1.0
    @State private var centerRipple: Bool = false

    // 2026-05-07 — iPhone glass sheen sweep. Window açıldığında butonun
    // üstünden bir kez geçen ışık şeridi (Liquid Glass "wakes up"). One-shot,
    // 1.0s easeInOut. Sustained motion YOK; sadece chain window cue.
    @State private var ultimateSheen: CGFloat = -1.0
    @State private var omegatsuSheen: CGFloat = -1.0

    // 2026-05-08 — Player POV polish katmanları (plan onayı).
    // - ultimateGlow / omegatsuGlow: window açılışında pill arkasında radyal
    //   glow halo expand+fade (0.30s easeOut). Discord notification dili.
    // - Settle bounce: mevcut ultimatePulse/omegatsuPulse state'leri 1.05 →
    //   1.0 spring "settle" için kullanılıyor (Apple iOS 26 bouncing tab).
    // Hepsi GPU-only, sustained motion YOK.
    @State private var ultimateGlow: Double = 0
    @State private var omegatsuGlow: Double = 0

    let haptic = UIImpactFeedbackGenerator(style: .medium)
    let heavyHaptic = UIImpactFeedbackGenerator(style: .heavy)

    private let cyan = Color.brandCyan
    private let amber = Color.brandAmber
    private let purple = Color.brandPurple

    // 2026-07-19 dalga 4 (kullanıcı düzeltmesi: LFACore = bu 3 TUŞ, kart
    // değil) — kimlik aksanı tuşların kendisine iner. Yalnız STATİK renk
    // kaynağı değişir (equip frekansı — @AppStorage anahtar yalnız equip'te
    // yazılır); gesture zincirine, window-state cue'larına (Ultimate amber /
    // Omegatsu purple) ve animasyon desenlerine SIFIR dokunuş.
    @AppStorage("identityAmbienceLine") private var identityLineRaw: String = ""
    private var lineAccent: Color {
        IdentitySet(rawValue: identityLineRaw)?.accent ?? cyan
    }

    /// Ultimate tuşundaki combo sayısı endgame merdiveniyle renklenir —
    /// kart sayacıyla senkron dil; renk yalnız eşik geçişinde değişir.
    /// 1B+ beyaza döner (ABSOLUTE white-hot).
    private func comboAccent(_ value: Int) -> Color {
        switch value {
        case ..<1_000:                     return .white
        case 1_000..<10_000:               return Color.tierAncient
        case 10_000..<100_000:             return Color.brandRed
        case 100_000..<1_000_000:          return Color.comboPrimal
        case 1_000_000..<10_000_000:       return Color.tierPro
        case 10_000_000..<100_000_000:     return Color.brandPurple
        case 100_000_000..<1_000_000_000:  return Color.comboTranscendent
        default:                           return .white
        }
    }

    var body: some View {
        buttonContent
            .onAppear {
                haptic.prepare()
                heavyHaptic.prepare()
            }
            // Blok 263 — ağ çağrıları ilk kuruluş turundan sonraki tura
            // (`.task`); tek-atım `hasLoaded` kapısı ve sıra aynen.
            .task {
                #if DEBUG || SK_K4_ABLATION
                await SKK4Ablation.taskGecik("lfabutton")   // Blok 365 K4 (v) + Blok 371 `kimlik` etiketi; varsayılan kapalı
                #endif
                guard !hasLoaded else { return }
                hasLoaded = true

                lfaVM.getLfaItems {
                    lfaStore.setItems(lfaVM.items)
                }

                lfaVM.fetchEquippedItems()
                syncEquipmentStats()
            }
            .onChange(of: lfaVM.equippedItems) { _, _ in
                syncEquipmentStats()
            }
            // 2026-05-07 — Sustained `repeatForever` pulse'lar Plan §58 dersi
            // ve Liquid Glass minimalist dilinde çıkarıldı. Window-gated halo
            // statik kalır (sadece opacity), tek-shot fade-in (0.22s easeOut)
            // window açıldığında. Window cue glass tint + tier-color halo'dan
            // okunaklı; sürekli nefes alan animasyon dikkat dağıtıyordu.
            .onChange(of: lfaStore.canUltimate) { _, newValue in
                if newValue {
                    // Player POV: settle bounce (1.05 → 1.0 spring overshoot).
                    // Apple iOS 26 bouncing tab pattern. One-shot.
                    ultimatePulse = 1.05
                    withAnimation(RDLMotion.honest(.spring(response: 0.32, dampingFraction: 0.55))) {
                        ultimatePulse = 1.0
                    }
                    // iPhone glass sheen sweep — sol dışından sağ dışına bir
                    // kez geçer. Window "wakes up" hissi.
                    ultimateSheen = -1.0
                    withAnimation(RDLMotion.honest(.easeInOut(duration: 1.0).delay(0.1))) {
                        ultimateSheen = 1.0
                    }
                    // Player POV: radyal glow halo expand+fade (Discord
                    // notification dili). One-shot, 0.30s.
                    ultimateGlow = 1.0
                    withAnimation(RDLMotion.honest(.easeOut(duration: 0.3).delay(0.05), travel: false)) {
                        ultimateGlow = 0
                    }
                } else {
                    withAnimation(RDLMotion.honest(RDLMotion.reveal)) {
                        ultimatePulse = 1.0
                    }
                    ultimateSheen = -1.0
                    ultimateGlow = 0
                }
            }
            .onChange(of: lfaStore.canOmegatsu) { _, newValue in
                if newValue {
                    // Settle bounce.
                    omegatsuPulse = 1.05
                    withAnimation(RDLMotion.honest(.spring(response: 0.32, dampingFraction: 0.55))) {
                        omegatsuPulse = 1.0
                    }
                    omegatsuSheen = -1.0
                    withAnimation(RDLMotion.honest(.easeInOut(duration: 1.0).delay(0.1))) {
                        omegatsuSheen = 1.0
                    }
                    // Player POV: glow halo (purple).
                    omegatsuGlow = 1.0
                    withAnimation(RDLMotion.honest(.easeOut(duration: 0.3).delay(0.05), travel: false)) {
                        omegatsuGlow = 0
                    }
                } else {
                    withAnimation(RDLMotion.honest(RDLMotion.reveal)) {
                        omegatsuPulse = 1.0
                    }
                    omegatsuSheen = -1.0
                    omegatsuGlow = 0
                }
            }
            .onDisappear {
                // resetGame() KALDIRILDI — LFA 7/24 aktif, combo sunucuda kalıcı
            }
            .safeAreaPadding(.bottom, normalizeHeight(82))
    }

    private func syncEquipmentStats() {
        lfaStore.configureEquipmentStats(
            cpsMaxLimit: lfaVM.cpsMaxLimit,
            mugetsuMultiplier: lfaVM.mugetsuMultiplier,
            cpsPerTrigger: lfaVM.cpsPerTrigger,
            hasCPSMaster: lfaVM.hasCPSMaster
        )
    }

    var buttonContent: some View {
        ZStack {
            // Çerçeve KALDIRILDI (user: "hepsini minimalize et"). Önceki
            // glassy capsule (fill 8% + strokeBorder 0.5pt) idle butonların
            // etrafında görünür bir çerçeve oluşturuyordu — user'ın "çerçeve
            // hâlâ duruyor" şikayetinin asıl kaynağıydı. Hit-test sınırı
            // .contentShape(Rectangle()) ile aşağıda korunuyor; Ultimate
            // amber + Omegatsu purple radial halo'lar chain window'unda
            // functional cue veriyor (idle'da görünmez).

            // CENTER — Normal tap. Tek-shot ripple halo on tap (sustained
            // animation YOK). Idle'da hiç render maliyeti.
            Button {
                lfaStore.sendNormal()
                if SFXManager.shared.hapticEnabled { haptic.impactOccurred() }
                triggerCenterRipple()
            } label: {
                ZStack {
                    // Tek-shot ripple — sadece centerRipple=true iken render.
                    // Idle'da view tree'de YOK. Conditional rendering = 0 cost.
                    if centerRipple {
                        // 2026-05-07 — Glass dilinde ripple stroke %70 → %42,
                        // 1.5pt → 1.0pt. Tap'in vurma cue'su korunur ama
                        // Liquid Glass dokusunu domine etmez.
                        Circle()
                            .stroke(lineAccent.opacity(0.42), lineWidth: 1.0)
                            .frame(
                                width: normalizeWidth(42),
                                height: normalizeWidth(42),
                            )
                            .scaleEffect(centerRipple ? 1.8 : 1.0)
                            .opacity(centerRipple ? 0 : 1)
                            .transition(.opacity)
                    }

                    // 2026-05-07 — Center button glass dili: .brand solid
                    // yerine ultraThinMaterial + cyan tint + ince rim hairline.
                    // iPhone Liquid Glass tarzı — system blur arkasında brand
                    // tint, icon hâlâ keskin.
                    // Orta tuş tint'i: kimlik hattı takılıysa hat aksanı
                    // (Paquito×Ryu — kostüm TUŞA iner), değilse brand cyan.
                    Circle()
                        .fill(.ultraThinMaterial)
                        .overlay(Circle().fill(lineAccent.opacity(0.18)))
                        .overlay(
                            Circle().stroke(.white.opacity(0.18), lineWidth: 0.6)
                        )
                        .frame(
                            width: normalizeWidth(42),
                            height: normalizeWidth(42)
                        )

                    Image("cryptohighway2")
                        .resizable()
                        .renderingMode(.template)
                        .frame(
                            width: normalizeWidth(25),
                            height: normalizeWidth(25)
                        )
                        .foregroundStyle(Color.rdlMetin.opacity(0.95))
                }
            }
            .buttonStyle(LFAPressStyle())
            .allowsHitTesting(false)

            HStack {
                // LEFT — Ultimate. Glow halo + image scale YALNIZ canUltimate
                // window açıkken render edilir (conditional). Idle'da
                // sadece flat Image, 0 sustained animation.
                Button {
                    if SFXManager.shared.hapticEnabled { heavyHaptic.impactOccurred() }
                    lfaStore.sendUltimate()
                } label: {
                    ZStack {
                        // Conditional glass tint — idle'da view tree'de YOK.
                        // canUltimate açılınca ultraThinMaterial + amber tint
                        // (iPhone Liquid Glass dili).
                        if lfaStore.canUltimate {
                            // Player POV: radyal glow halo expand+fade (Discord
                            // notification dili). One-shot, ultimateGlow ramp 0→0
                            // 0.30s easeOut. Idle'da view tree'de YOK.
                            if ultimateGlow > 0 {
                                Circle()
                                    .fill(
                                        RadialGradient(
                                            colors: [
                                                Color.brandAmber.opacity(0.55),
                                                Color.brandAmber.opacity(0.15),
                                                .clear
                                            ],
                                            center: .center,
                                            startRadius: 0,
                                            endRadius: normalize(40)
                                        )
                                    )
                                    .scaleEffect(0.6 + ultimateGlow * 0.6)
                                    .opacity(ultimateGlow)
                                    .frame(width: normalize(80), height: normalize(80))
                                    .allowsHitTesting(false)
                            }

                            Circle()
                                .fill(.ultraThinMaterial)
                                .overlay(Circle().fill(amber.opacity(0.22)))
                                .overlay(
                                    Circle().stroke(amber.opacity(0.35), lineWidth: 0.6)
                                )
                                .frame(width: normalize(56), height: normalize(56))
                                .scaleEffect(ultimatePulse)
                                .transition(.opacity)

                            // iPhone glass sheen sweep — diagonal ışık şeridi
                            // window açıldığında bir kez geçer. UnitPoint
                            // hareketi ile pure GPU compositor pass.
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            .clear,
                                            .white.opacity(0.55),
                                            .clear
                                        ],
                                        startPoint: UnitPoint(x: ultimateSheen - 0.3, y: 0),
                                        endPoint: UnitPoint(x: ultimateSheen + 0.3, y: 1)
                                    )
                                )
                                .frame(width: normalize(56), height: normalize(56))
                                .blendMode(.plusLighter)
                                .allowsHitTesting(false)
                        }

                        Image("electric")
                            .opacity(lfaStore.canUltimate ? 1.0 : 0.45)
                            .scaleEffect(lfaStore.canUltimate ? ultimatePulse * 0.95 : 1.0)

                        // ZERO LAW (2026-08-17) — çip sıfırda "0X" basıyordu.
                        // Muamele GİZLEME (kelime değil): combo her zincirden sonra
                        // sıfıra döner, `NOT YET` ilk zincirden sonra yalan olurdu.
                        // Emsal: scoreBubble:993 · hero:1052 · LFAScoreView.hasRank.
                        // `electric` ikonu KALIR → buton okunur; ZStack olduğu için
                        // gizleme hiçbir şeyi kaydırmaz. Yeni animasyon/gesture YOK
                        // ([[feedback-lfa-tapzone-gesture]]).
                        if (Int(lfaStore.rawCombo) ?? 0) > 0 {
                            Text(verbatim: "\(lfaStore.displayCombo)x")   // KARAR 62 c: kombo sonda küçük x
                                .font(.system(size: normalize(12), weight: .black, design: .monospaced))
                                // #517: TR kısa biçimi EN'den uzun («999,9 Bx» · «1,2 Mnx»); tek satır sözleşmesi
                                // (`skTekSatir`, taban SKMetinSozlesmesi.asgariOlcek 0,76): 56'lık tuş dairesine
                                // sığmazsa küçülür — kesme/sarma yok. Ölçüldü (SF Mono black, CoreText): en uzun
                                // TR «999,9 Mnx» 66,8 pt → ölçek 0,839 (≥ 0,76); EN en uzunu «999.9Kx» 51,9 pt, ölçek 1.
                                .skTekSatir()
                                .frame(maxWidth: normalize(56))
                                // Endgame merdiveni tuşta da yaşar (1K+ renklenir).
                                .foregroundStyle(comboAccent(Int(lfaStore.rawCombo) ?? 0))
                                .contentTransition(.numericText())
                                .shadow(color: .black.opacity(0.5), radius: 1)
                        }
                    }
                }
                .buttonStyle(LFAPressStyle())
                .disabled(!lfaStore.canUltimate)
                .animation(.easeInOut(duration: 0.25), value: lfaStore.canUltimate)
                .allowsHitTesting(false)

                Spacer()

                // RIGHT — Omegatsu (boss) when canOmegatsu, else Onegetsu (+10).
                // Aynı conditional pattern: glow halo YALNIZ canOmegatsu açıkken.
                Button {
                    if lfaStore.canOmegatsu {
                        if SFXManager.shared.hapticEnabled { heavyHaptic.impactOccurred() }
                        lfaStore.sendOmegatsu()
                    } else {
                        if SFXManager.shared.hapticEnabled { haptic.impactOccurred() }
                        lfaStore.sendOnegetsu()
                    }
                } label: {
                    ZStack {
                        if lfaStore.canOmegatsu {
                            // Player POV: radyal glow halo (purple ton).
                            if omegatsuGlow > 0 {
                                Circle()
                                    .fill(
                                        RadialGradient(
                                            colors: [
                                                Color.brandPurple.opacity(0.60),
                                                Color.brandPurple.opacity(0.18),
                                                .clear
                                            ],
                                            center: .center,
                                            startRadius: 0,
                                            endRadius: normalize(44)
                                        )
                                    )
                                    .scaleEffect(0.6 + omegatsuGlow * 0.6)
                                    .opacity(omegatsuGlow)
                                    .frame(width: normalize(86), height: normalize(86))
                                    .allowsHitTesting(false)
                            }

                            // Glass disk + purple tint + hairline.
                            Circle()
                                .fill(.ultraThinMaterial)
                                .overlay(Circle().fill(purple.opacity(0.24)))
                                .overlay(
                                    Circle().stroke(purple.opacity(0.40), lineWidth: 0.6)
                                )
                                .frame(width: normalize(60), height: normalize(60))
                                .scaleEffect(omegatsuPulse)
                                .transition(.opacity)

                            // iPhone glass sheen sweep — same as Ultimate.
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            .clear,
                                            .white.opacity(0.55),
                                            .clear
                                        ],
                                        startPoint: UnitPoint(x: omegatsuSheen - 0.3, y: 0),
                                        endPoint: UnitPoint(x: omegatsuSheen + 0.3, y: 1)
                                    )
                                )
                                .frame(width: normalize(60), height: normalize(60))
                                .blendMode(.plusLighter)
                                .allowsHitTesting(false)
                        }

                        Image("lfa_circle")
                            .opacity(lfaStore.canOmegatsu ? 1.0 : 0.6)
                            .scaleEffect(lfaStore.canOmegatsu ? omegatsuPulse * 0.96 : 1.0)
                    }
                }
                .buttonStyle(LFAPressStyle())
                .animation(.easeInOut(duration: 0.25), value: lfaStore.canOmegatsu)
                .allowsHitTesting(false)
                // ADIM-6 [29] — Activity kartının sağ tuşu bedelini SÖYLEMİYORDU
                // (LFAPlayView pill'i İ-01'de aldı, kart almadı). Kapalıyken
                // statik mikro-etiket: bedel ifşası. Hit-test dışı, gesture yok
                // (feedback_lfa_tapzone_gesture) — salt gösterim.
                .overlay(alignment: .bottom) {
                    if !lfaStore.canOmegatsu {
                        // dalga-8: dize "%@ P1X" BİÇİMLENMEDEN basılıyordu ("ONE · %@ P1X");
                        // artık bedel sanal $ ile doldurulur (h.34).
                        Text(verbatim: "ONE · " + String(format: AppLocale.t("lfa.action.one.sub"), LFACost.onegetsuP1XShort))
                            .font(.system(size: normalize(6), weight: .black, design: .monospaced))
                            .tracking(1)
                            .foregroundStyle(Color.rdlSolukIkincil)
                            .offset(y: normalize(13))
                            .allowsHitTesting(false)
                    }
                }
            }
            .padding(.horizontal, normalizeWidth(12))

            // Plan §60 PASS 28 — Multi-touch surface (top layer, raw input).
            // SwiftUI Button'lar yukarıda .allowsHitTesting(false) ile pasif;
            // tüm tap detection bu surface'ten geliyor. 4 parmak aynı anda →
            // 4 ayrı `touchesBegan(Set<UITouch>)` callback → 4 ayrı action.
            // Cytus II / Phigros / Arcaea pattern'i.
            LFAMultiTouchSurface(
                onTap: handleSurfaceTap,
                onSwipe: handleSurfaceSwipe
            )
        }
        .frame(
            width: widthOverride ?? normalizeWidth(130),
            height: heightOverride ?? normalizeHeight(55)
        )
        .contentShape(Rectangle())
    }

    // MARK: - Multi-Touch Surface Handlers (Plan §60 PASS 28)

    /// Surface tap → location → zone → action. Multi-touch: aynı anda 4 parmak
    /// 4 ayrı `handleSurfaceTap` çağrısı tetikler.
    private func handleSurfaceTap(_ location: CGPoint, _ size: CGSize) {
        let zone = classifyTap(location, in: size)
        switch zone {
        case .left:
            if lfaStore.canUltimate {
                if SFXManager.shared.hapticEnabled { heavyHaptic.impactOccurred() }
                lfaStore.sendUltimate()
            }
        case .right:
            if lfaStore.canOmegatsu {
                if SFXManager.shared.hapticEnabled { heavyHaptic.impactOccurred() }
                lfaStore.sendOmegatsu()
            } else {
                if SFXManager.shared.hapticEnabled { haptic.impactOccurred() }
                lfaStore.sendOnegetsu()
            }
        case .center:
            if SFXManager.shared.hapticEnabled { haptic.impactOccurred() }
            lfaStore.sendNormal()
            triggerCenterRipple()
        }
    }

    /// Surface swipe (>30pt movement) → Dash. Her parmağın bağımsız swipe'ı
    /// ayrı action olarak tetiklenir (multi-touch).
    private func handleSurfaceSwipe(_ start: CGPoint, _ delta: CGSize, _ size: CGSize) {
        if SFXManager.shared.hapticEnabled { haptic.impactOccurred() }
        lfaStore.sendDash()
    }

    /// Tap location'a göre Left/Center/Right zone classification.
    /// 130×55 frame: 0..30%=Left, 70..100%=Right, kalan=Center.
    private func classifyTap(_ location: CGPoint, in size: CGSize) -> LFATapZone {
        let leftBoundary = size.width * 0.30
        let rightBoundary = size.width * 0.70
        if location.x < leftBoundary { return .left }
        if location.x > rightBoundary { return .right }
        return .center
    }

    private enum LFATapZone {
        case left, center, right
    }

    // MARK: - Center ripple trigger

    /// Tek-shot ripple: 0.45s expand+fade, sonra state false → conditional
    /// render view tree'den çıkar. iPhone Air 120fps korumalı.
    private func triggerCenterRipple() {
        withAnimation(RDLMotion.honest(RDLMotion.arrive)) {
            centerRipple = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.46) {
            centerRipple = false
        }
    }
}

// MARK: - Yardımcı Animasyon Yapıları (mevcut, korunur)

struct RippleEffect: View {
    var isActive: Bool

    private let duration: Double = 0.6

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.rdlAmberCH, lineWidth: 2)
                .frame(width: normalizeWidth(40), height: normalizeWidth(40))
                .scaleEffect(isActive ? 2.5 : 1)
                .opacity(isActive ? 0 : 1)
                .animation(
                    isActive
                        ? .easeOut(duration: duration) : .linear(duration: 0),
                    value: isActive
                )

            Circle()
                .stroke(Color.rdlAmberCH.opacity(0.7), lineWidth: 2)
                .frame(width: normalizeWidth(40), height: normalizeWidth(40))
                .scaleEffect(isActive ? 2 : 1)
                .opacity(isActive ? 0 : 1)
                .animation(
                    isActive
                        ? .easeOut(duration: duration).delay(0.1)
                        : .linear(duration: 0),
                    value: isActive
                )
        }
        .opacity(isActive ? 1 : 0)
        .animation(nil, value: isActive)
    }
}

struct ShakeRotationModifier: ViewModifier, Animatable {
    var intensity: Double
    var shakes: Double
    var progress: Double

    var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    func body(content: Content) -> some View {
        content
            .rotationEffect(
                .degrees(intensity * sin(progress * .pi * shakes))
            )
    }
}

extension View {
    func shakeRotation(isActive: Bool, intensity: Double = 10) -> some View {
        self.modifier(
            ShakeRotationModifier(
                intensity: intensity,
                shakes: 30,
                progress: isActive ? 1 : 0
            )
        )
        .animation(
            isActive ? .linear(duration: 0.6) : .linear(duration: 0),
            value: isActive
        )
    }
}

#Preview {
    ZStack {
        Color.rdlZemin.ignoresSafeArea()
        LFAButton()
            .environmentObject(LFAViewModel())
            .environmentObject(LFAStore())
            .environmentObject(UserViewModel())
    }
}
