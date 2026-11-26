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
    static var bgDeepStart: Color { Color.deepNavy }      // derin navy (taban)
    static var bgDeepEnd: Color { Color.bgDeepEnd }      // hafif açık navy (üst)
    static var laserCyan: Color { Color.brandCyan }      // brand — laser kaynağı
    static var laserBlue: Color { Color.brandBlue }      // derin maviye geçiş
    static var focusHeat: Color { Color.brandAmber }      // amber — combo heat (iç alev)
    static var flowPurple: Color { Color.brandPurple }      // Omegatsu window pulse
    static var textBright: Color { Color.rdlMetinYumusak }      // phase text — soft white
    static var textMuted: Color { Color.brandMuted }      // idle muted
    static var textAccent: Color { Color.brandCyan }      // "LFA" imzası
}

struct InstantComboView: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    @EnvironmentObject var lfaStore: LFAStore

    // 2026-07-19 — Ryu Etkisi LFACore'a iner: takılı kimlik hattı kartın
    // IDLE kimliğini giydirir (eyebrow + davet copy'si + glass tint).
    // @AppStorage reaktif ama anahtar YALNIZ equip'te yazılır (equip
    // frekansı — tap frekansı DEĞİL); 120Hz bütçesine sıfır ek yük.
    // Chain window cue'ları (Ultimate amber / Omegatsu purple) kimlik
    // aksanını DAİMA ezer — gameplay okunaklılığı önce gelir.
    @AppStorage("identityAmbienceLine") private var identityLineRaw: String = ""

    // Ryu Etkisi (Idle Stance) — çekirdek boşta kazanılmış unvanı giyer.
    // SetCompletionHost'un yazdığı tören bayrağını okur (tören görüldü ⇒
    // set 5/5 ⇒ unvan kazanıldı); item dizisini OBSERVE ETMEZ — tap zone
    // kanonu korunur (equip/tören frekansı, tap frekansı değil).
    @AppStorage("setCeremonyShown.bushido") private var bushidoCeremony = false
    @AppStorage("setCeremonyShown.tempest") private var tempestCeremony = false
    @AppStorage("setCeremonyShown.tetsu") private var tetsuCeremony = false

    private var wornTitleEarned: Bool {
        switch identityLine {
        case .bushido: return bushidoCeremony
        case .tempest: return tempestCeremony
        case .tetsu:   return tetsuCeremony
        case nil:      return false
        }
    }

    @State private var pumpScale: CGFloat = 1.0
    @State private var pumpWorkItem: DispatchWorkItem? = nil

    // 2026-05-08 — Player POV outer card pump. Mevcut `pumpScale` combo
    // content'in iç anchor leading pump'ı; bu @State kart bütününün dış
    // anchor center subtle nefesi. Tap'te 1.0 → 1.02 → 1.0 spring,
    // dokunuşa "tüm kart cevap veriyor" hissi. One-shot, sustained motion YOK.
    @State private var cardPumpScale: CGFloat = 1.0
    @State private var cardPumpWorkItem: DispatchWorkItem? = nil

    // Plan §29.2 + ADIM-6 [30] — davet TEK atış değil: ilk chain
    // tamamlanana dek en çok 3 kez görünür (tek gösterim, hiç oynamamış
    // oyuncuda bir daha asla çıkmıyordu — davet kapısı erken kapanıyordu).
    // Salt gösterim mantığı; mekanik/gesture dokunuşu yok.
    @AppStorage("lfaCoreFirstTapHintCount") private var firstTapHintCount: Int = 0
    @AppStorage("lfaLastChainTs") private var lastChainTs: Double = 0
    private var firstTapHintEligible: Bool { firstTapHintCount < 3 && lastChainTs == 0 }
    @State private var showFirstTapHint: Bool = false
    @State private var firstTapHintWorkItem: DispatchWorkItem? = nil

    // Combo delta feedback artık merkez $+5 pop'una (DamageBurstEmitter →
    // .realizePop) gider — eski floating combat text pool kaldırıldı.
    @State private var lastComboValue: Int = 0

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                Text(lfaStore.comboPhase == .idle
                     ? AppLocale.t("lfa.card.idleTitle")
                     : AppLocale.t("lfa.card.activeTitle"))
                    .foregroundStyle(LFACorePalette.textBright.opacity(0.75))
                    .font(.inter(normalize(16), weight: .semibold))
                    .animation(.none, value: lfaStore.comboPhase)

                // SKILL ADIM-6 / denetçi WIIFM hükmü: bölgenin tek fayda
                // cümlesi iki ekran derindeydi (LFAPairSelectCard nav kartı);
                // İLK TEMAS yüzeyine taşındı. Yalnız idle'da — oyun akarken
                // pazarlama susar. Statik, hit-test dışı, gesture yok.
                if lfaStore.comboPhase == .idle {
                    Text(AppLocale.t("lfa.card.wiifm"))
                        .foregroundStyle(LFACorePalette.textBright.opacity(0.4))
                        .rdlYazi(.mantra)
                        .allowsHitTesting(false)
                }

                comboContent
                    .scaleEffect(pumpScale, anchor: .leading)
                    .animation(.spring(response: 0.18, dampingFraction: 0.45), value: pumpScale)
            }

            Spacer()
        }
        .padding(.vertical, normalizeHeight(24))
        .padding(.horizontal, normalizeWidth(16))
        // İLK-DOKUNUŞ DAVETİ İÇİN ŞERİT (2026-08-29, A.1 kanıtı).
        //   `firstTapHintOverlay` bottomLeading'de duruyor ve boştaki davet
        //   satırıyla AYNI köşeye biniyordu — iki metin üst üste okunuyordu.
        //   Bu çakışma bugüne kadar GÖRÜLMEDİ çünkü kart hiçbir ekranda mount
        //   edilmemişti (tek referansı kendi #Preview'ıydı); EV onu sahneye
        //   çıkarınca ilk karede ortaya çıktı. Overlay'e kendi şeridi verildi.
        .padding(.bottom, normalizeHeight(24))
        .overlay(alignment: .trailing) {
            LFAButton()
                .padding(.top, normalizeHeight(64))
                .padding(.trailing, normalizeWidth(20))
        }
        .overlay(alignment: .topTrailing) {
            identityEyebrow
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
        // a11y:[YOK] — bu LFA'nın TAP YÜZEYİ (`sendOmegatsu`/`sendUltimate`), bir düğme değil oyunun kendisi; LFA mekaniği DONUK ve VoiceOver'a 'düğme' demek yanlış etkileşim modeli öğretir.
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
            NotificationCenter.default.post(name: .chwWarpPulse, object: nil)
        }
        .simultaneousGesture(
            DragGesture(minimumDistance: 30)
                .onEnded { _ in
                    dismissFirstTapHint()
                    lfaStore.sendDash()
                    hapticFeedback()
                    triggerPump()
                    NotificationCenter.default.post(name: .chwWarpPulse, object: nil)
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
        .scaleEffect(cardPumpScale)
        .animation(RDLMotion.honest(RDLMotion.tapOut), value: cardPumpScale)
    }

    // MARK: - Kimlik hattı katmanı (Ryu Etkisi — Paquito×Ryu dersi)
    //
    // Kostüm karakteri main yaptırır: takılı doktrin hattı LFACore'un
    // duruşunu değiştirir. Tamamı STATİK (eyebrow + copy + tint) —
    // mekaniğe ve tap zone'a sıfır dokunuş.

    private var identityLine: IdentitySet? {
        IdentitySet(rawValue: identityLineRaw)
    }

    /// Idle davet copy'si — hat takılıysa doktrin sesi, değilse nötr.
    private var idleInviteCopy: String {
        // E-15 — üç doktrin satırı [K] (TR tablosunda da EN yaşar: kazanılmış
        // ses tek dildedir); yalnız nötr davet çevrilir.
        switch identityLine {
        case .bushido: return AppLocale.t("lfa.card.invite.bushido")
        case .tempest: return AppLocale.t("lfa.card.invite.tempest")
        case .tetsu:   return AppLocale.t("lfa.card.invite.tetsu")
        case nil:      return AppLocale.t("lfa.card.invite.neutral")
        }
    }

    /// Kartın sağ-üst köşesinde hat imzası — statik, hit-test dışı.
    /// Ryu Etkisi: kazanılmış unvan (STILL HAND) varsa imzanın altında
    /// brandGold çip olarak görünür — idle = imza duruşu + kazanım.
    @ViewBuilder
    private var identityEyebrow: some View {
        if let line = identityLine {
            VStack(alignment: .trailing, spacing: 2) {
                Text("◆ \(lineDisplayName(line))")
                    .rdlYazi(.satir)
                    .foregroundStyle(line.accent.opacity(0.85))

                if wornTitleEarned {
                    Text(line.title)
                        .font(.monoOlcekli(normalize(7), relativeTo: .caption2, weight: .black))
                        .skHarfAraligi(1)
                        .foregroundStyle(Color.inkOnAccent)
                        .padding(.horizontal, normalizeWidth(4))
                        .padding(.vertical, 2)
                        .background(Capsule().fill(Color.brandGold))
                        .skTekSatir()
                }
            }
            .padding(.top, normalizeHeight(8))
            .padding(.trailing, normalizeWidth(12))
            .allowsHitTesting(false)
        }
    }

    private func lineDisplayName(_ line: IdentitySet) -> String {
        switch line {
        case .bushido: return "BUSHIDŌ"
        case .tempest: return "TEMPEST"
        case .tetsu:   return "TETSU"
        }
    }

    // MARK: - First-tap onboarding hint (Plan §29.2)

    @ViewBuilder
    private var firstTapHintOverlay: some View {
        if showFirstTapHint && firstTapHintEligible {
            // Hint çerçevesi kaldırıldı (user: "hepsini minimalize et").
            // Capsule background + cyan strokeBorder yerine icon + text
            // serbest duruyor; LFACore tap zone'unun yanında "frame algısı"
            // bırakmıyor. allowsHitTesting(false) korundu (zaten passif).
            HStack(spacing: normalizeWidth(6)) {
                Image(systemName: "hand.tap.fill")
                    .font(.system(size: normalize(11), weight: .semibold))
                    .foregroundStyle(LFACorePalette.laserCyan)
                Text(AppLocale.t("lfa.card.firstCombo"))
                    .font(.inter(normalize(11), weight: .semibold))
                    .foregroundStyle(LFACorePalette.textBright)
            }
            // 2026-07-19 görsel denetim — hint kartın içerik hizasına (16)
            // çekildi; 12'de serbest yüzüyordu (çerçeve kalkınca referans
            // kaybolmuştu).
            .padding(normalizeWidth(16))
            .transition(.opacity.combined(with: .move(edge: .bottom)))
            .allowsHitTesting(false)
        }
    }

    private func scheduleFirstTapHint() {
        guard firstTapHintEligible, lfaStore.comboPhase == .idle else { return }
        firstTapHintWorkItem?.cancel()
        let work = DispatchWorkItem {
            withAnimation(RDLMotion.honest(.easeIn(duration: 0.4))) {
                showFirstTapHint = true
            }
        }
        firstTapHintWorkItem = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 5.0, execute: work)
    }

    private func dismissFirstTapHint() {
        firstTapHintWorkItem?.cancel()
        if showFirstTapHint {
            // gösterim harcandı — sayaç yalnız gerçekten görünen davet için artar
            firstTapHintCount += 1
            withAnimation(RDLMotion.honest(RDLMotion.reveal)) {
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
        let shape = RoundedRectangle(cornerRadius: normalize(24), style: .continuous)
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
                shape.stroke(Color.rdlMetin.opacity(0.06), lineWidth: 0.5)
            )
            .frame(maxHeight: normalizeHeight(104))
    }

    /// Tier color mapping — chainGlowColor ile aynı dil, ama glass tint için.
    /// Idle'da takılı kimlik hattının aksanı; chain window'lar daima ezer.
    private var chainGlassTint: Color {
        if lfaStore.canOmegatsu { return LFACorePalette.flowPurple }
        if lfaStore.canUltimate { return LFACorePalette.focusHeat }
        return identityLine?.accent ?? LFACorePalette.laserCyan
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
        return identityLine?.accent ?? LFACorePalette.laserCyan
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
            // Kimlik hattı takılıysa davet copy'si doktrin sesiyle konuşur
            // (statik metin — animasyon yok, mekanik yok).
            Text(idleInviteCopy)
                .foregroundStyle(identityLine?.accent.opacity(0.75) ?? LFACorePalette.textMuted)
                .font(.inter(normalize(11), weight: .medium))

        case .firstTap:
            HStack(spacing: normalize(8)) {
                Text(AppLocale.t("lfa.combo.firstTap"))
                    .foregroundStyle(LFACorePalette.textBright)
                    .font(.inter(normalize(12), weight: .semibold))
                comboCounter
            }

        case .again:
            HStack(spacing: normalize(8)) {
                // V11 (2026-08-17) — "AGAIN." bir emirdi; soru hâli oyuncuyu
                // MEKANİZMAYA döndürür (dōjō koçunun kanonik iki-kelime kalıbı).
                // [K] EN kalır: koç ustanın sesidir (K4 hükmü, havuz EN-kanonik).
                Text(AppLocale.t("lfa.card.again"))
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

        return HStack(alignment: .bottom, spacing: normalize(2)) {
            Text(verbatim: "\(lfaStore.displayCombo)x")   // KARAR 62 c: kombo sonda küçük x
                .font(.inter(normalize(13), weight: .black))
                // #517: TR kısa biçimi («1,2 Mnx») tek satır; dar alanda küçülür, kesilmez/sarılmaz.
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .foregroundStyle(counterColor)
                .shadow(color: glowColor, radius: glowRadius)
                .animation(.easeInOut(duration: 0.4), value: glowRadius)
            Text("LFA")
                .font(.inter(normalize(8), weight: .bold))
                // İmza rengi: kimlik hattı takılıysa hat aksanı, değilse cyan.
                .foregroundStyle((identityLine?.accent ?? LFACorePalette.textAccent).opacity(0.85))
                .padding(.bottom, 0)
        }
    }

    /// 2026-05-07 — Liquid Glass uyumu için glow radius hairline'a çekildi
    /// (3/5/7 → 1/2/3). Glass üstünde kalın halo aşırı parlardı; minimalist
    /// dilinde tier sinyali RENK ile, halo subtle hint.
    ///
    /// 2026-07-19 — Merdiven LFAPlayView ComboTier (§48) ile TAM senkron
    /// uzatıldı: eskiden 1000+ sonsuza dek flat kırmızıydı — endgame'de
    /// (10K/100K/1M+) görsel ilerleme ölüyordu. Renkler play view tier
    /// imzalarının aynısı (massive→absolute); glow hairline kalır (max 4).
    private func comboTierStyle(_ value: Int) -> (Color, Color, CGFloat) {
        switch value {
        case 0..<10:
            return (LFACorePalette.focusHeat, .clear, 0)
        case 10..<100:
            return (LFACorePalette.focusHeat, LFACorePalette.laserCyan.opacity(0.30), 1)
        case 100..<1_000:
            return (LFACorePalette.focusHeat, LFACorePalette.focusHeat.opacity(0.40), 2)
        case 1_000..<10_000:            // MASSIVE — orange fury
            return (Color.tierAncient, Color.tierAncient.opacity(0.45), 2)
        case 10_000..<100_000:          // LEGENDARY — red intense
            return (Color.brandRed, Color.brandRed.opacity(0.45), 3)
        case 100_000..<1_000_000:       // PRIMAL — magenta
            return (Color.comboPrimal, Color.comboPrimal.opacity(0.45), 3)
        case 1_000_000..<10_000_000:    // MYTHIC — violet
            return (Color.tierPro, Color.tierPro.opacity(0.50), 3)
        case 10_000_000..<100_000_000:  // GODLIKE — deep purple
            return (Color.brandPurple, Color.brandPurple.opacity(0.50), 4)
        case 100_000_000..<1_000_000_000: // TRANSCENDENT — gold shimmer
            return (Color.comboTranscendent, Color.comboTranscendent.opacity(0.55), 4)
        default:                        // ABSOLUTE — white-hot + gold halo
            return (.white, Color.comboTranscendent.opacity(0.60), 4)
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
    }

    // MARK: - Damage Burst spawn (DI Rift)

    /// Dalga 3 — spawn/pool/lifetime tek kaynağa (DamageBurstEmitter) indi;
    /// iki yüzey aynı reçeteyi paylaşır, drift kapanır.
    private func spawnDamageBurst(amount: Int) {
        DamageBurstEmitter.spawn(amount: amount)
    }
}

#Preview {
    ZStack {
        Color.rdlZemin.ignoresSafeArea()
        InstantComboView()
            .environmentObject(LFAStore())
            .environmentObject(LFAViewModel())
            .environmentObject(UserViewModel())
            .padding()
    }
}
