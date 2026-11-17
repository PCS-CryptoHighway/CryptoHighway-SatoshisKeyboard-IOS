//
//  ForgeAnimationOverlay.swift
//  CryptoHighway
//
//  Quantum Forge result animations — success, fail, tier upgrade
//

import SwiftUI

struct ForgeAnimationOverlay: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    let result: RefinementResultResponse
    let itemName: String
    /// Oyuncunun DÖVDÜĞÜ item — zirvede jenerik alev yerine gerçek item yükselir.
    var itemCode: String? = nil
    var imageUrl: String = ""
    let onDismiss: () -> Void
    /// B3 — BAĞ ZİNCİRİ: başarıdan sonraki **ileri kapı** (kuşan).
    /// `nil` ise satır HİÇ çizilmez → çağıranı olmayan yerde sıfır değişiklik,
    /// ıska dalında zaten hiç mount olmaz (`successContent` içinde).
    var onEquip: (() -> Void)? = nil

    /// Erken dismiss'te (t≈1.2 tap) Primal'ın t=1.4-3.0 gecikmeli haptik/ses
    /// closure'ları hayalet titreşim atmasın — lifecycle guard.
    @State private var cancelled = false

    @State private var phase: AnimationPhase = .start
    @State private var overlayOpacity: Double = 0
    @State private var itemScale: CGFloat = 1.0
    @State private var showText = false
    @State private var showParticles = false
    @State private var shakeOffset: CGFloat = 0

    // 2026-07-19 görsel sentez P3 — şok dalgası (Diablo level-up'ın tek
    // altın shockwave halkası: loop yok, konfeti yok, anın büyüklüğü temiz
    // geometriden gelir) + tier atlamasında CR kart-yükseltme dikey ışını.
    // Halka YENİ tier renginde çizilir — "yeni kimliğin ilk görünümü
    // halkayla gelir". Tamamı one-shot, repeatForever yok.
    @State private var ringScale: CGFloat = 0.6
    @State private var ringOpacity: Double = 0
    @State private var sweepOffset: CGFloat = 70
    @State private var sweepOpacity: Double = 0

    private var newTier: ItemTier { result.newItemTier }
    private var displayName: String { formatItemName(itemName, level: result.newLevel) }
    private var isTierUpgrade: Bool {
        guard result.success else { return false }
        let oldTier = TierDisplayInfo.from(internalLevel: result.newLevel - 1).tier
        return oldTier != newTier
    }

    var body: some View {
        ZStack {
            // Dark overlay
            Color.rdlOrtu.opacity(overlayOpacity)
                .ignoresSafeArea()

            if result.success {
                successContent
            } else {
                failContent
            }
        }
        .onAppear { startAnimation() }
        .onDisappear { cancelled = true }
    }

    // MARK: - Success Content

    private var successContent: some View {
        ZStack {
            // Glow burst
            if showParticles {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [newTier.nameColor.opacity(0.6), .clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: normalize(100)
                        )
                    )
                    .frame(width: normalize(200), height: normalize(200))
                    .scaleEffect(showParticles ? 1.5 : 0.1)
            }

            // Particles
            if showParticles {
                ForgeParticles(color: newTier.nameColor, count: isTierUpgrade ? 8 : 6)
            }

            // P3 — şok dalgası halkası (yeni tier renginde, one-shot expand+fade).
            if ringOpacity > 0 {
                Circle()
                    .stroke(newTier.nameColor, lineWidth: 1.5)
                    .frame(width: normalize(80), height: normalize(80))
                    .scaleEffect(ringScale)
                    .opacity(ringOpacity)
                    .allowsHitTesting(false)
            }

            // P3 — tier atlamasında dikey ışın süpürmesi (alttan üste, tek geçiş).
            if sweepOpacity > 0 {
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [
                                newTier.nameColor.opacity(0),
                                newTier.nameColor.opacity(0.8),
                                newTier.nameColor.opacity(0)
                            ],
                            startPoint: .bottom,
                            endPoint: .top
                        )
                    )
                    .frame(width: 1.5, height: normalize(120))
                    .offset(y: sweepOffset)
                    .opacity(sweepOpacity)
                    .allowsHitTesting(false)
            }

            VStack(spacing: normalizeHeight(16)) {
                // Zirve — oyuncunun DÖVDÜĞÜ item yeni tier çerçevesinde yükselir
                // (jenerik alev yalnız itemCode yoksa fallback). Tier renkleri korunur.
                Group {
                    if let itemCode {
                        TierFrameView(tier: newTier, size: .hero) {
                            ItemIcon(itemCode: itemCode, imageUrl: imageUrl, tier: newTier)
                        }
                    } else {
                        Image(systemName: "flame.fill")
                            .font(.system(size: normalize(60)))
                            .foregroundStyle(newTier.nameColor)
                    }
                }
                .scaleEffect(itemScale)

                if showText {
                    if isTierUpgrade {
                        tierUpgradeText
                    } else {
                        normalSuccessText
                    }
                    // B3 — BAĞ ZİNCİRİ (2026-08-18): dövdüğün güç KUŞANILSIN.
                    // Ölçüm: bu törenin `onDismiss`i yalnız `resetForgeState()`
                    // çağırıyordu ve `QuantumForgeView`in TEK çıkışı
                    // `pushPurchase` idi — yani oyuncu item'ını güçlendiriyor,
                    // tören bitiyor ve önündeki tek kapı MAĞAZA oluyordu.
                    // Güç kullanılmadan kalıyordu; `ItemDropPopup`ta kapatılan
                    // kopmanın (B1) birebir ikizi.
                    //
                    // Kapı YALNIZ BAŞARIDA çizilir (bu blok `successContent`
                    // içinde) — ıskada kuşanacak yeni bir şey yok ve o an
                    // ileri kapı göstermek bedeli örtmek olurdu.
                    //
                    // Dil B1 ile AYNI gramerde: `<durum> · <sonraki eylem>` +
                    // chevron; buton değil. İki tören tek dil konuşur.
                    if let onEquip {
                        HStack(spacing: normalizeWidth(4)) {
                            Text(AppLocale.t("forge.success.wear"))
                            Image(systemName: "chevron.right")
                                .font(.system(size: normalize(7), weight: .bold))
                        }
                        .rdlYazi(.eylem)
                        .foregroundStyle(Color.rdlSoluk)
                        .padding(.top, normalizeHeight(6))
                        .contentShape(Rectangle())
                        .onTapGesture {
                            guard phase == .result else { return }
                            // 12.0 · yalnız kapatma DEĞİL: `onEquip()` de çağırıyor.
                            hapticFeedback(style: .medium)
                            onDismiss()
                            onEquip()
                        }
                        .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun
                    }
                }
            }
        }
        // his:[YOK] — yalnız kapatma (kuşanma DEĞİL — o ayrı tetikte ve hisli); kapanış animasyonu geri bildirimdir.
        .onTapGesture {
            if phase == .result {
                onDismiss()
            }
        }
        .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun
    }

    private var normalSuccessText: some View {
        VStack(spacing: normalizeHeight(8)) {
            Text("SUCCESS!")
                .font(.inter(normalize(24), weight: .black))
                .foregroundStyle(Color.brandCyan)

            Text(displayName)
                .font(.inter(normalize(16), weight: .bold))
                .foregroundStyle(newTier.nameColor)
        }
        .transition(.scale.combined(with: .opacity))
    }

    private var tierUpgradeText: some View {
        VStack(spacing: normalizeHeight(12)) {
            // Tier-specific big text
            // i18n:[K-BLOK] — TIER ADLARI (Paragon · Ancient · Primal Ancient)
            // F3.1 [K] listesinde; kalan tek şey item adı. Çevrilecek kelime
            // yok. "TIER UPGRADE!" betimleyicidir ve AYRI anahtarlandı.
            switch newTier {
            case .paragon:
                Text("PARAGON \(itemName)!")
                    .font(.inter(normalize(24), weight: .black))
                    .foregroundStyle(Color.brandBlue)
            case .ancient:
                Text("ANCIENT \(itemName)!")
                    .font(.inter(normalize(24), weight: .black))
                    .foregroundStyle(ItemTier.ancient.nameColor)
            case .primalAncient:
                Text("PRIMAL ANCIENT \(itemName)!")
                    .font(.inter(normalize(24), weight: .black))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [ItemTier.primalAncient.nameColor, ItemTier.ancient.nameColor],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
            default:
                Text(displayName)
                    .font(.inter(normalize(20), weight: .bold))
                    .foregroundStyle(Color.rdlMetin)
            }

            Text(AppLocale.t("forge.tierUpgrade"))
                .font(.inter(normalize(14), weight: .bold))
                .foregroundStyle(Color.rdlMetin.opacity(0.7))
        }
        .transition(.scale.combined(with: .opacity))
    }

    // MARK: - Fail Content

    /// Iskada FİİLEN ödenen bedel — her sayı `result`tan, hiçbiri hesaplanmaz.
    /// Sıfır olan kalem hiç yazılmaz (0 basmak bilgi değil gürültüdür).
    @ViewBuilder
    private var costLine: some View {
        // DİL NOTU: bu satırdaki her kelime ya bir SAYI ya bir [K] özel isim
        // (P1X · GOLD · BOOST SCROLL — F3.1 çevrilmez listesi). Bu yüzden
        // burada çeviri kalemi YOK ve `NSLocalizedString` de yok (F3.3:
        // in-app dil değişimine cevap vermez). Tek betimleyici kelime
        // aşağıdaki `forge.fail.chance.label` ve o bir nokta-anahtar.
        let cost = result.costPaid
        let parts: [String] = {
            var p: [String] = []
            // SAYI POLİTİKASI §7b.2 — LEDGER LINE FIX (2026-08-20).
            // Bu satır FİİLEN ÖDENEN bedeli basar → "maliyet/fiyat etiketi"
            // FACT'tir: "ASLA ölçeklenmez, ASLA gizlenmez, ASLA kısaltılmaz."
            // Eskiden `formatCompact` hem kısaltıyor hem HALF-UP yuvarlıyordu
            // (45_600 GOLD → "46K"). Oyuncunun ıska attığı anda ne ödediğini
            // TAM görmesi bu ekranın tek işi.
            // dalga-8 (h.34): P1X bedeli sanal $ (÷100, tam).
            if cost.p1xAmount > 0 { p.append(P1XSymbol.dolar(cost.p1xAmount, dil: AppLocale.paraDili)) }
            if cost.goldAmount > 0 { p.append("\(TrueScale.exact(cost.goldAmount, dil: AppLocale.paraDili)) GOLD") }
            if result.boostItemsUsed > 0 { p.append("\(result.boostItemsUsed)x BOOST SCROLL") }
            return p
        }()

        VStack(spacing: normalizeHeight(2)) {
            if !parts.isEmpty {
                Text(verbatim: parts.joined(separator: "  ·  "))
                    .font(.system(size: normalize(11), weight: .black, design: .monospaced))
                    .foregroundStyle(Color.brandRed.opacity(0.85))
                    .multilineTextAlignment(.center)
            }
            // Oran ateşten ÖNCE de ekrandaydı (Cost&Chance satırı); burada
            // tekrarı bir itiraftır: "bu oranı bilerek bastın, ıska bu oranın
            // parçasıydı." Sunucunun UYGULADIĞI `effectiveChance` — kartın
            // gösterdiği tahmin değil.
            //
            // Etiket + ayraç + sayı olarak kurulur; cümle olarak DEĞİL. Sebep:
            // biçimli cümle ya sentence-key ister (F3.2 yasak) ya
            // `NSLocalizedString` (F3.3 bayat kalır). Etiket-ayraç-sayı
            // grameri iki dilde de doğru okunur ve kelime sırasına bağlı değil.
            (
                Text(LocalizedStringKey("forge.fail.chance.label"))
                    + Text(verbatim: " · " + SKSayi.bps(result.effectiveChance.rounded() * 100, dil: AppLocale.paraDili, hane: 0...0))   // EN 75% · TR %75
            )
            .foregroundStyle(Color.rdlSolukIkincil)
            .rdlYazi(.satir)
        }
    }

    private var failContent: some View {
        ZStack {
            // Red flash
            if showParticles {
                Color.red.opacity(0.15)
                    .ignoresSafeArea()
            }

            VStack(spacing: normalizeHeight(12)) {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: normalize(40)))
                    .foregroundStyle(Color.brandRed)
                    .offset(x: shakeOffset)

                if showText {
                    VStack(spacing: 4) {
                        Text(LocalizedStringKey("forge.fail.title"))
                            .font(.inter(normalize(20), weight: .black))
                            .foregroundStyle(Color.brandRed)

                        Text(LocalizedStringKey("forge.fail.preserved"))
                            .font(.inter(normalize(12), weight: .medium))
                            .foregroundStyle(Color.rdlSoluk)

                        // NE ÖDEDİĞİNİ SÖYLE (2026-08-12, ADIM 2).
                        //
                        // Bu overlay `result.costPaid` (P1X + Gold),
                        // `boostItemsUsed` ve `effectiveChance` verisini
                        // ELİNDE TUTUYORDU ve HİÇBİRİNİ basmıyordu; tek
                        // cümlesi "Materials consumed" idi — hangi malzeme,
                        // ne kadar, hangi oranda? Oyuncu oyunun en büyük
                        // Gold/P1X çıkışında ne kaybettiğini bilmiyordu.
                        //
                        // Kayıp doktrinin parçası; kaybın MİKTARININ gizli
                        // olması değil. Sayılar sunucu yanıtından gelir —
                        // hiçbiri istemcide hesaplanmaz.
                        costLine
                            .padding(.top, normalizeHeight(8))

                        // Ryu Etkisi — başarısızlık sessiz değil: kuşanılan
                        // doktrinin felsefesi burada konuşur (TETSU 'it will
                        // hurt more' bu anın ta kendisi). Kuşanma yoksa sade.
                        if let worn = IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "") {
                            Text(worn.doctrineLine)
                                .font(.monoOlcekli(normalize(11), relativeTo: .caption2, weight: .semibold))
                                .foregroundStyle(worn.accent.opacity(0.85))
                                .multilineTextAlignment(.center)
                                .padding(.top, normalizeHeight(6))
                        }

                        // ÇIKIŞ ADLANDIRILIR (§6 "tetikleyen öğe" satırı boş
                        // kalamaz). Dokunmatik alan aynı — yalnız görünmez
                        // olan çıkış artık kendini söylüyor ve nereye
                        // döndüğünü adlandırıyor: örs hâlâ orada.
                        Text(LocalizedStringKey("forge.fail.cta.anvil"))
                            .foregroundStyle(Color.rdlSoluk)
                            .rdlYazi(.eylem)
                            .padding(.top, normalizeHeight(12))
                    }
                    .transition(.opacity)
                }
            }
        }
        // his:[YOK] — yalnız kapatma (kuşanma DEĞİL — o ayrı tetikte ve hisli); kapanış animasyonu geri bildirimdir.
        .onTapGesture {
            if phase == .result {
                onDismiss()
            }
        }
        .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun
    }

    // MARK: - Animation Sequence

    private func startAnimation() {
        // t=0.0 overlay fade in
        withAnimation(RDLMotion.honest(.easeIn(duration: 0.3), travel: false)) {
            overlayOpacity = result.success ? (isTierUpgrade ? 0.8 : 0.5) : 0.3
        }

        if result.success {
            successSequence()
        } else {
            failSequence()
        }
    }

    private func successSequence() {
        // Forge SFX — tier-aware. Standard upgrade gets soft success
        // chime, Paragon+ tier crossings get the "rare drop" payment
        // success chime for higher dopamine. Plays on the burst frame.
        let isRareTier = isTierUpgrade && (newTier == .ancient || newTier == .primalAncient)

        // t=0.5 particle burst
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            withAnimation(RDLMotion.honest(.spring(response: 0.4, dampingFraction: 0.5))) {
                showParticles = true
                itemScale = 1.3
            }
            // Ryu Etkisi — Ancient/Primal zirvesi kuşanılan doktrinin
            // sesiyle mühürlenir (MUGETSU apex precedent'i); doktrin yoksa
            // .rare korunur. Standard upgrade sade success chime.
            if isRareTier,
               let worn = IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "") {
                SFXManager.shared.playEnhanced(worn.sting, haptic: isTierUpgrade ? .heavy : .medium)
            } else {
                SFXManager.shared.play(
                    isRareTier ? .rare : .success,
                    haptic: isTierUpgrade ? .heavy : .medium,
                )
            }

            // P3 — şok dalgası: burst karesinde halka doğar, 0.55s'de
            // 2.2×'e açılıp söner (Diablo tek-halka disiplini).
            ringScale = 0.6
            ringOpacity = 0.7
            withAnimation(RDLMotion.honest(.easeOut(duration: 0.55))) {
                ringScale = 2.2
                ringOpacity = 0
            }

            // Tier atlamasında dikey ışın — alttan üste tek süpürme (CR).
            if isTierUpgrade {
                sweepOffset = 70
                sweepOpacity = 1
                withAnimation(RDLMotion.honest(RDLMotion.arrive)) {
                    sweepOffset = -70
                    sweepOpacity = 0
                }
            }
        }

        // t=1.0 item settles
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            withAnimation(RDLMotion.honest(.spring(response: 0.3, dampingFraction: 0.7))) {
                itemScale = 1.0
            }
        }

        // t=1.2 show text
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            withAnimation(RDLMotion.honest(.spring(response: 0.4, dampingFraction: 0.6))) {
                showText = true
                phase = .result
            }
            if isTierUpgrade, SFXManager.shared.hapticEnabled {
                UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
            }
        }

        // Primal Ancient extra haptics + 2nd rare chime — the absolute
        // peak forge moment in the game deserves crown treatment.
        if isTierUpgrade && newTier == .primalAncient {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) {
                // Erken kapatıldıysa hayalet ses çalmasın (lifecycle guard).
                guard !cancelled else { return }
                // İkinci zirve çanı da doktrinin sesinde (varsa).
                if let worn = IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "") {
                    SFXManager.shared.playEnhanced(worn.sting)
                } else {
                    SFXManager.shared.play(.rare)
                }
            }
            for i in 1...5 {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5 + Double(i) * 0.3) {
                    // Erken kapatıldıysa hayalet titreşim atma.
                    guard !cancelled, SFXManager.shared.hapticEnabled else { return }
                    UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
                }
            }
        }
    }

    private func failSequence() {
        // t=0.3 shake — soft error chime + warning haptic
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            showParticles = true
            shakeAnimation()
            SFXManager.shared.play(.error, haptic: .warning)
        }

        // t=0.8 show text
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
            withAnimation(RDLMotion.honest(.easeOut(duration: 0.3))) {
                showText = true
                phase = .result
            }
        }
    }

    private func shakeAnimation() {
        let shakes = [CGFloat(8), -8, 6, -6, 4, -4, 2, 0]
        for (i, offset) in shakes.enumerated() {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.04) {
                withAnimation(RDLMotion.honest(.linear(duration: 0.04))) {
                    shakeOffset = offset
                }
            }
        }
    }

    enum AnimationPhase {
        case start, forging, result
    }
}

// MARK: - Particle System

struct ForgeParticles: View {
    let color: Color
    let count: Int

    @State private var particles: [ParticleData] = []

    var body: some View {
        ZStack {
            ForEach(particles) { p in
                Circle()
                    .fill(p.color)
                    .frame(width: p.size, height: p.size)
                    .offset(x: p.x, y: p.y)
                    .opacity(p.opacity)
            }
        }
        .onAppear {
            particles = (0..<count).map { _ in
                ParticleData(
                    color: color.opacity(Double.random(in: 0.4...1.0)),
                    size: CGFloat.random(in: 3...8),
                    x: 0, y: 0,
                    opacity: 1.0
                )
            }
            withAnimation(RDLMotion.honest(.easeOut(duration: 1.5))) {
                particles = particles.map { p in
                    var p = p
                    let angle = Double.random(in: 0...(2 * .pi))
                    let distance = CGFloat.random(in: 60...180)
                    p.x = cos(angle) * distance
                    p.y = sin(angle) * distance
                    p.opacity = 0
                    return p
                }
            }
        }
    }
}

struct ParticleData: Identifiable {
    let id = UUID()
    var color: Color
    var size: CGFloat
    var x: CGFloat
    var y: CGFloat
    var opacity: Double
}
