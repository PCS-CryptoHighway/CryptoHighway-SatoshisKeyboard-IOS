//
//  ItemDropPopup.swift
//  CryptoHighway
//
//  Item drop popup — minimalist refined (Apple/Stripe/Linear language).
//  Tek tasarım dili tüm tier'lar için; rarity = tier rengi + glow yoğunluğu.
//  Loud "PRIMAL ANCIENT!" reklam dili kaldırıldı; haptic spam yok.
//
//  Tier-by-tier gradation:
//   • Basic   → toast-pill (top), SFX dismiss, light haptic
//   • Normal  → compact card, success haptic + chime
//   • Paragon → compact card + subtle particle (12), notification.success
//   • Ancient → compact card + warm glow + medium particle (20), rare chime
//   • Primal  → compact card + intense glow + particle (30), rare chime + 3 stage haptic
//

import SwiftUI

struct ItemDropPopup: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    let dropType: DropType
    let itemName: String
    /// Düşen item'ın kodu — yerel pixel-art ikon (ItemIcon). nil → jenerik simge.
    var itemCode: String? = nil
    let tier: ItemTier

    /// Oyuncunun SAHİP OLDUĞU item kodları — set ilerleme şeridinin girdisi.
    ///
    /// ⚠ DÜZ DEĞER, `@EnvironmentObject` DEĞİL. Bu popup `LFAOmegatsuResultHost`
    /// tarafından mount ediliyor ve o host **MainTabView KÖKÜNDE** yaşıyor;
    /// köke ya da kökten inen bir yaprağa yeni reaktif kaynak eklemek bu
    /// deponun kayıtlı cihaz-donması sınıfıdır (8 ayrı yerde yazılı). Host
    /// `userVM`'i ZATEN observe ediyor — hesap orada yapılır, buraya yalnız
    /// sonuç iner. Aynı felsefe `onOpenInventory` kapanışında da uygulanıyor.
    ///
    /// ⚠ TAZELİK SINIRI: liste `getUserItems()` ile beslenir ve DÜŞEN parça
    /// henüz içinde olmayabilir — sayaç "bu drop ÖNCESİ" hâli gösterebilir.
    /// Bu bilinçli bir ALT SINIR: eksik göstermek, olmayan bir parçayı var
    /// göstermekten iyidir (tören bir vaat değil, bir kayıt olmalı).
    var ownedCodes: Set<String> = []

    let onDismiss: () -> Void

    /// 🔴 ZİNCİRİN KOPMA NOKTASI KAPANIYOR — B1 (2026-08-18).
    ///
    /// The Reader: *"envanter - equipment - forge - activityScreen -
    /// LFAScreen bağ kurabilmeli … authenticity is true power birbirleri
    /// arasında olmalı."*
    ///
    /// ÖLÇÜLDÜ: bu popup'ın HER dokunuşu `dismissNow()` idi. Oyuncu item
    /// kazanıyor, kutlama oluyor, popup kapanıyor — ve *"bununla ne
    /// yapacağım"* sorusunun cevabı YOK. `LFAPlayView`in `router.push`
    /// sayısı da SIFIR: LFA bir ÇIKMAZ SOKAK. Zincir
    /// `(LFA(ItemTerminal(CryptoMarket)))` diye tasarlanmış ama LFA'da
    /// KAPANIYOR.
    ///
    /// Skill hükmü (`referans/24 §3.1`) bunu birebir yasaklıyor: *"her
    /// zihinsel adımın bir tetikleyicisi olmalı; bir adım eksikse zincir
    /// kopar … sonraki adımı tetikleyen somut öğe ne? Adlandıramıyorsan o
    /// adım gerçekleşmez."*
    ///
    /// ⚠ VE "BUTON YOK" KARARI KORUNUYOR: aşağıdaki köprü satırının kendi
    /// yorumu *"baskı yok, buton yok; yalnız bilgi"* diyor ve bu DOĞRU bir
    /// karardı — satış CTA'sı bir kutlamanın içine girmez. Bu yüzden buton
    /// EKLENMİYOR; var olan köprü satırı DOKUNULABİLİR oluyor. Varış da
    /// mağaza değil **ENVANTER**: oyuncu kazandığı şeyi GÖRÜR, satın almaya
    /// itilmez. MLBB deseni "tıkladıkça yönleniyorlar" — yönlendirme, satış
    /// değil.
    ///
    /// `nil` ise davranış BİREBİR eskisi gibi (düz yazı, tıklanamaz) —
    /// çağrı yerleri kademeli geçebilsin.
    var onOpenInventory: (() -> Void)? = nil

    @State private var showContent = false
    @State private var showParticles = false
    @State private var overlayOpacity: Double = 0
    @State private var itemScale: CGFloat = 0.92
    @State private var textOpacity: Double = 0
    @State private var glowOpacity: Double = 0

    // 2026-07-19 görsel sentez P1 — reveal sırası ters çevrildi (CR Legendary
    // Chest dersi): beyin önce "ne kadar nadir" (tier dot+label+glow T+0.12),
    // 0.4s sonra "ne düştü" (ikon T+0.55) öğrenir. Anticipation aralığı
    // dopamin tepesini büyütür. Ayrıca YALNIZ Ancient/Primal'a Diablo loot
    // beam: 2pt dikey ışık şaftı — düşüşte parlar, sonra sakin zemine iner.
    @State private var tierLabelOpacity: Double = 0
    @State private var iconOpacity: Double = 0
    @State private var beamScale: CGFloat = 0
    @State private var beamOpacity: Double = 0

    // Frame-mogging entry choreography (refined card only). One-shot,
    // layered on the existing scale + glow + text reveal.
    @State private var strokeTrim: CGFloat = 0
    @State private var topStripScaleX: CGFloat = 0
    @State private var cornerGemOpacity: Double = 0

    // 2026-06-11 — Tap-to-dismiss guard. Auto-dismiss asyncAfter + manuel
    // tap iki path; ikisi de dismissNow()'ı çağırınca state ikinci kez
    // mutate edilirse jitter + double onDismiss fire olur. Tek seferlik.
    @State private var didDismiss: Bool = false

    // CHAOS SPLIT-REVEAL (Brawl Stars 2025 "Chaos Drop", minimalist-Ryu cildi)
    // — reveal'dan önce ikon KARALTI (silhouette), ortasında kapı aralığından
    // sızan tier-ışık dikişi; reveal'da dikiş ikiye açılır ve karaltı yanar.
    // Tamamı tek-atış; celebrationsOn kapalıysa faz atlanır (eski davranış).
    @State private var silhouetteActive = false
    @State private var seamOpacity: Double = 0
    @State private var seamSplit: CGFloat = 0

    var body: some View {
        ZStack {
            // 2026-06-11 — Backdrop tap-to-dismiss (Blade & Soul). Önceki
            // "pass-through" kararı revize: drop popup'a tap → animation
            // cancel + dismiss. Tıklanmazsa kendi tier-based auto-dismiss
            // süresince kalır (2.2-5.5s). Basic toast backdrop kullanmaz.
            if dropType != .basic {
                Color.rdlOrtu.opacity(overlayOpacity)
                    .ignoresSafeArea()
                    .contentShape(Rectangle())
                    // his:[YOK] — tören kapatma. Drop kutlaması ZATEN dolu duyulu (ışık+ses+haptik); kapatma dokunuşuna ek his gürültü olur ve tören zamanlamasına dokunmak YASAK.
                    .onTapGesture { dismissNow() }
            }

            switch dropType {
            case .basic:
                basicToast
                    .contentShape(Rectangle())
                    // his:[YOK] — tören kapatma. Drop kutlaması ZATEN dolu duyulu (ışık+ses+haptik); kapatma dokunuşuna ek his gürültü olur ve tören zamanlamasına dokunmak YASAK.
                    .onTapGesture { dismissNow() }
                    .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun
            case .normal:
                refinedCard(
                    accent: Color.brandMuted,
                    label: "NORMAL",
                    glowStrength: 0,
                    particleCount: 0
                )
                .contentShape(Rectangle())
                // his:[YOK] — tören kapatma. Drop kutlaması ZATEN dolu duyulu (ışık+ses+haptik); kapatma dokunuşuna ek his gürültü olur ve tören zamanlamasına dokunmak YASAK.
                .onTapGesture { dismissNow() }
                .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun
            case .paragon:
                // 2026-05-10 RDL — glow 0.18 → 0.14, particle 12 → 6.
                // Audit faz 1.5: GPU bütçe + Maximinimalist sade.
                // 2026-07-19 — FBBF24 → tierParagon: label amber iken çerçeve
                // mavi ayrışıyordu; tier rengi tek token'dan konuşur.
                refinedCard(
                    accent: Color.tierParagon,
                    label: "PARAGON",
                    glowStrength: 0.14,
                    particleCount: 6
                )
                .contentShape(Rectangle())
                // his:[YOK] — tören kapatma. Drop kutlaması ZATEN dolu duyulu (ışık+ses+haptik); kapatma dokunuşuna ek his gürültü olur ve tören zamanlamasına dokunmak YASAK.
                .onTapGesture { dismissNow() }
                .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun
            case .ancient:
                // 2026-05-10 RDL — glow 0.28 → 0.20, particle 20 → 8.
                refinedCard(
                    accent: Color.tierAncient,
                    label: "ANCIENT",
                    glowStrength: 0.20,
                    particleCount: 8,
                    showBeam: true
                )
                .contentShape(Rectangle())
                // his:[YOK] — tören kapatma. Drop kutlaması ZATEN dolu duyulu (ışık+ses+haptik); kapatma dokunuşuna ek his gürültü olur ve tören zamanlamasına dokunmak YASAK.
                .onTapGesture { dismissNow() }
                .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun
            case .primalAncient:
                // 2026-05-10 RDL — glow 0.42 → 0.30, particle 30 → 12.
                // Note: ForgeParticles `min(N, 8)` clamp ediyor (line 155),
                // ama nominal değer audit önerisiyle uyumlu olsun.
                refinedCard(
                    accent: Color.brandRed,
                    label: "PRIMAL",
                    glowStrength: 0.30,
                    particleCount: 12,
                    isPrimal: true,
                    showBeam: true
                )
                .contentShape(Rectangle())
                // his:[YOK] — tören kapatma. Drop kutlaması ZATEN dolu duyulu (ışık+ses+haptik); kapatma dokunuşuna ek his gürültü olur ve tören zamanlamasına dokunmak YASAK.
                .onTapGesture { dismissNow() }
                .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun
            }
        }
        // 15.4 · VoiceOver kaçış (iki parmak Z): arka plana dokunmanın erişilebilir ikizi
        .accessibilityAction(.escape) { dismissNow() }
        .onAppear {
            AmbienceManager.shared.duck(to: 0.08, restoreAfter: 2.5)
            startAnimation()
        }
    }

    // MARK: - Basic toast

    private var basicToast: some View {
        VStack {
            if showContent {
                HStack(spacing: normalizeWidth(8)) {
                    if let itemCode, ItemIcon.localAsset(for: itemCode) != nil {
                        ItemIcon(itemCode: itemCode, imageUrl: nil, size: normalize(18))
                    } else {
                        Image(systemName: "gift")
                            .font(.system(size: normalize(13), weight: .regular))
                            .foregroundStyle(Color.brandAmber)
                    }
                    Text(itemName)
                        .font(.inter(normalize(12), weight: .semibold))
                        .foregroundStyle(Color.rdlMetin)
                    Text(AppLocale.t("celebrate.drop.earned"))
                        .font(.monoOlcekli(normalize(11), relativeTo: .caption2, weight: .medium))
                        .foregroundStyle(Color.rdlSoluk)
                        .skTekSatir()
                }
                .padding(.horizontal, normalizeWidth(12))
                .padding(.vertical, normalizeHeight(8))
                .background(
                    Capsule(style: .continuous)
                        .fill(.ultraThinMaterial)
                        .overlay(Capsule().fill(Color.rdlDerinlik.opacity(0.55)))
                        .overlay(
                            Capsule()
                                .strokeBorder(Color.brandAmber.opacity(0.2), lineWidth: 0.5)
                        )
                        .shadow(color: Color.rdlGolge(0.3), radius: 8, y: 2)
                )
                .transition(.move(edge: .top).combined(with: .opacity))
            }
            Spacer()
        }
        .padding(.top, normalizeHeight(64))
    }

    // MARK: - Refined card (Normal / Paragon / Ancient / Primal)

    @ViewBuilder
    private func refinedCard(
        accent: Color,
        label: String,
        glowStrength: Double,
        particleCount: Int,
        isPrimal: Bool = false,
        showBeam: Bool = false
    ) -> some View {
        ZStack {
            // Diablo loot beam — YALNIZ Ancient/Primal (hiyerarşi anlamlı
            // kalsın). 2pt dikey gradient şaft, alttan yükselir (one-shot),
            // T+0.9'da sakin zemin parlamasına iner. ~sıfır GPU.
            if showBeam && beamOpacity > 0 {
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [accent.opacity(0), accent, accent.opacity(0)],
                            startPoint: .bottom,
                            endPoint: .top
                        )
                    )
                    .frame(width: normalize(2), height: normalize(140))
                    .scaleEffect(y: beamScale, anchor: .bottom)
                    .opacity(beamOpacity)
                    .allowsHitTesting(false)
            }

            // 2026-05-02 — Performance fix (iPhone Air 120fps bütçesi).
            // Eski 440×440 glow circle ekran genişliğini (~393pt) aşıyordu →
            // popup ekran boyu uzayor + GPU pulse compositor pass'i çok
            // pahalıydı. 200×200'e küçültüldü; minimal aesthetic + compact.
            if glowStrength > 0 {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [accent.opacity(glowStrength * glowOpacity), .clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: normalize(100)
                        )
                    )
                    .frame(width: normalize(200), height: normalize(200))
                    .allowsHitTesting(false)
            }

            // Particle burst — sadece showParticles=true iken. Count azaltıldı:
            // Primal 30→8, Ancient 20→5, Paragon 12→3. Particle ForEach + her
            // tick @State mutate main thread bütçesinde sıkışıklık yaratıyordu.
            if showParticles && particleCount > 0 {
                ForgeParticles(color: accent, count: min(particleCount, 8))
                    .allowsHitTesting(false)
            }

            VStack(spacing: normalizeHeight(16)) {
                // Frame-mog top hairline — center-out scan-sweep.
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [accent.opacity(0.0), accent, accent.opacity(0.0)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(height: 1.5)
                    .frame(maxWidth: normalizeWidth(120))
                    .scaleEffect(x: topStripScaleX, y: 1, anchor: .center)

                // Tier label — reveal sırasının İLK konuşanı (T+0.12).
                HStack(spacing: normalizeWidth(6)) {
                    Circle()
                        .fill(accent)
                        .frame(width: normalize(5), height: normalize(5))
                    Text(label)
                        .font(.inter(normalize(10), weight: .black))
                        .foregroundStyle(accent)
                        .tracking(2)
                }
                .opacity(tierLabelOpacity)

                // Item visual frame — nadirlikten 0.4s SONRA görünür (P1).
                // CHAOS SPLIT-REVEAL — karaltı fazı: colorMultiply alfa korur,
                // renkleri söndürür; reveal tek modifier'la yakar (.white).
                TierFrameView(tier: tier, size: isPrimal ? .hero : .large) {
                    Group {
                        if let itemCode, ItemIcon.localAsset(for: itemCode) != nil {
                            // Düşen item'ın KENDİSİ kutlamanın yıldızı olsun.
                            ItemIcon(itemCode: itemCode, imageUrl: nil, contentMode: .fit)
                                .padding(normalize(6))
                        } else {
                            Image(systemName: isPrimal ? "flame.fill" : "sparkle")
                                .font(.system(size: normalize(isPrimal ? 36 : 26), weight: .regular))
                                .foregroundStyle(accent)
                        }
                    }
                    .colorMultiply(silhouetteActive ? Color(white: 0.22) : .white)
                    // Karaltı koyu zeminde okunabilsin — accent rim (yalnız fazda).
                    .shadow(color: accent.opacity(silhouetteActive ? 0.35 : 0), radius: 6)
                }
                .overlay {
                    // Tier-ışık dikişi — kapalı kapının aralığından sızan ışık.
                    // Reveal'da scaleX ile İKİYE AÇILIR (split ışık süpürmesi).
                    if seamOpacity > 0 {
                        Rectangle()
                            .fill(
                                LinearGradient(
                                    colors: [accent.opacity(0), accent, accent.opacity(0)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .frame(width: 1.5)
                            .scaleEffect(x: 1 + seamSplit * 24, y: 1)
                            .blendMode(.plusLighter)
                            .opacity(seamOpacity)
                            .allowsHitTesting(false)
                    }
                }
                .scaleEffect(itemScale)
                .opacity(iconOpacity)

                // Item name — single line, bold but not screaming
                if textOpacity > 0 {
                    Text(itemName)
                        .font(.inter(normalize(14), weight: .bold))
                        .foregroundStyle(Color.rdlMetin)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .opacity(textOpacity)
                        .padding(.horizontal, normalizeWidth(24))

                    // 🔴 SET İLERLEMESİ (2026-08-24) — düşen parça bir doktrin
                    // setine aitse, oyuncu o setin KAÇTA KAÇINDA olduğunu tam
                    // burada görür. Ölçüm: bu kart bugüne dek sete hiç
                    // değinmiyordu (`IdentitySet` dosyada 0 isabet) — yani
                    // "5 parçadan 4'ü sende" bilgisi, tam da onu duymanın en
                    // değerli olduğu anda söylenmiyordu.
                    //
                    // 🔒 SLAM YAPILMADI — VE BU BİLİNÇLİ. Bu dosya "tören
                    // zamanlamasına dokunmak YASAK" cümlesini ALTI KEZ taşıyor
                    // ve `itemScale` zinciri zaten bir mini-punch içeriyor
                    // (0.92 → 1.0 → 1.04 → 1.0). Ölçümün "slam eksik" dediği
                    // şey aslında KAYITLI BİR KARARDIR.
                    //
                    // Bu satırın yasal olmasının emsali hemen üstündeki
                    // `drop.owned.bridge`in kendisi: o da sonradan eklendi ve
                    // "görsel dil AYNEN, tören zamanlamasına dokunulmadı"
                    // mührüyle geçti. Aynı üç koşula uyulur:
                    //   · `textOpacity` fade'ini PAYLAŞIR (yeni animasyon yok)
                    //   · yeni `withAnimation`/`asyncAfter`/SFX EKLEMEZ
                    //   · `itemScale`/`glowOpacity`/`seamOpacity` zincirine
                    //     DOKUNMAZ
                    if let sahip = setIlerlemesi {
                        HStack(spacing: normalizeWidth(4)) {
                            ForEach(0..<sahip.toplam, id: \.self) { i in
                                Circle()
                                    .fill(i < sahip.sahipOlunan
                                          ? sahip.accent
                                          : Color.rdlMetin.opacity(0.16))
                                    .frame(width: normalize(4), height: normalize(4))
                            }
                            Text("\(sahip.sahipOlunan)/\(sahip.toplam)")
                                .foregroundStyle(sahip.accent.opacity(0.55))
                                .rdlYazi(.satir)
                                .padding(.leading, normalizeWidth(2))
                        }
                        .opacity(textOpacity)
                        .allowsHitTesting(false)
                    }
                    // Dalga 4 (eleştirmen mercek-1): ilk drop anından
                    // ekonomiye TEK sessiz köprü — sahiplik + yol. Baskı
                    // yok, buton yok; yalnız bilgi (MONEY IN hunisi).
                    //
                    // B1 (2026-08-18): satır artık DOKUNULABİLİR — gerekçe
                    // `onOpenInventory` tanımında. Görsel dil AYNEN: aynı
                    // punto, aynı opaklık, aynı tracking; yalnız köprü
                    // olduğunu söyleyen bir chevron eklendi (kapı varsa).
                    // Tören zamanlaması/spring/ses'e DOKUNULMADI.
                    Group {
                        if let openInventory = onOpenInventory {
                            HStack(spacing: normalizeWidth(4)) {
                                Text(AppLocale.t("drop.owned.bridge"))
                                Image(systemName: "chevron.right")
                                    .font(.system(size: normalize(7), weight: .bold))
                            }
                            .contentShape(Rectangle())
                            .onTapGesture {
                                // Önce törenin kendi kapanışı (bayraklar
                                // temizlenir), SONRA rota — `AchievementCTA`
                                // dersi: navigasyon dismiss'ten SONRA olur,
                                // yoksa exclusion gate açık kalır.
                                dismissNow()
                                openInventory()
                            }
                            .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun
                        } else {
                            Text(AppLocale.t("drop.owned.bridge"))
                        }
                    }
                        .rdlYazi(.eylem)
                        .foregroundStyle(Color.rdlSolukIkincil)
                        .opacity(textOpacity)

                }
            }
            .padding(.vertical, normalizeHeight(24))
            .padding(.horizontal, normalizeWidth(32))
            .background(
                RoundedRectangle(cornerRadius: normalize(16))
                    .fill(Color.rdlDerinlik)
                    .overlay(
                        // Frame-mog: tier-color vertical gradient stroke,
                        // saat yönünde çizilir. Eski düz hairline opacity
                        // 0.18 yerine gradient kendi falloff'unu yapar.
                        RoundedRectangle(cornerRadius: normalize(16))
                            .trim(from: 0, to: strokeTrim)
                            .stroke(
                                LinearGradient(
                                    colors: [
                                        accent.opacity(0.55),
                                        accent.opacity(0.10)
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                ),
                                lineWidth: 0.7
                            )
                    )
                    .overlay(
                        // Corner gem signature — Paragon/Ancient/Primal'da
                        // görünür (gemTargetOpacity > 0). Normal sade kalır.
                        cornerGems(accent: accent)
                    )
                    // Shadow blur radius 30→12 ve 12→4 — eski values
                    // off-screen GPU compositor pass yüksekti, 120fps bütçe
                    // riski. Tek aksiyon shadow + minimal blur.
                    .shadow(color: accent.opacity(0.20), radius: 12, y: 4)
            )
            .frame(maxWidth: normalizeWidth(260))
        }
    }

    /// 4 corner diamond gems — fade in last as a ceremonial stamp.
    /// Static after appear; opacity controlled by `cornerGemOpacity`
    /// which animateRefined sets per-tier (Normal: 0, Paragon: 0.85,
    /// Ancient: 0.90, Primal: 0.95).
    private func cornerGems(accent: Color) -> some View {
        let gem: CGFloat = normalize(5)
        let inset: CGFloat = normalize(7)
        return VStack {
            HStack {
                FrameMogCornerGem(color: accent, size: gem)
                Spacer()
                FrameMogCornerGem(color: accent, size: gem)
            }
            Spacer()
            HStack {
                FrameMogCornerGem(color: accent, size: gem)
                Spacer()
                FrameMogCornerGem(color: accent, size: gem)
            }
        }
        .padding(inset)
        .opacity(cornerGemOpacity)
        .allowsHitTesting(false)
    }

    // MARK: - Animation orchestrator

    private func startAnimation() {
        switch dropType {
        case .basic:
            // Toast pop, short stay, slide out
            SFXManager.shared.play(.combo, haptic: .selectionChange)
            withAnimation(RDLMotion.honest(.spring(response: 0.4, dampingFraction: 0.78))) {
                showContent = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) {
                // Dalga 7 fix — tap-dismiss olduysa çifte onDismiss +
                // fantom dismiss sesi yok.
                guard !didDismiss else { return }
                didDismiss = true
                withAnimation(RDLMotion.honest(RDLMotion.reveal)) { showContent = false }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { onDismiss() }
            }

        case .normal:
            SFXManager.shared.play(.success, haptic: .successPop)
            animateRefined(overlay: 0.45, autoDismiss: 2.8, gemTargetOpacity: 0)

        case .paragon:
            SFXManager.shared.play(.success, haptic: .successPop)
            animateRefined(overlay: 0.55, autoDismiss: 3.4, gemTargetOpacity: 0.85)

        case .ancient:
            SFXManager.shared.play(.rare, haptic: .heavy)
            animateRefined(overlay: 0.68, autoDismiss: 4.0, gemTargetOpacity: 0.90)
            // Single heavy follow-up after reveal — no spam
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                SFXManager.shared.haptic(.successPop)
            }

        case .primalAncient:
            SFXManager.shared.play(.rare, haptic: .heavy)
            animateRefined(overlay: 0.78, autoDismiss: 5.5, gemTargetOpacity: 0.95)
            // 3-stage refined haptic ladder (no 15x spam)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
                SFXManager.shared.haptic(.heavy)
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) {
                SFXManager.shared.haptic(.successPop)
            }
        }
    }

    /// Common timing for non-basic tiers — backdrop fade, item bring-in,
    /// glow pulse, text reveal, plus frame-mog stages (top hairline scan,
    /// stroke draw-in, corner gem signature). One-shot, no repeatForever.
    private func animateRefined(
        overlay: Double,
        autoDismiss: TimeInterval,
        gemTargetOpacity: Double
    ) {
        // Reset frame-mog state (in case popup re-shows mid-session)
        strokeTrim = 0
        topStripScaleX = 0
        cornerGemOpacity = 0
        tierLabelOpacity = 0
        iconOpacity = 0
        beamScale = 0
        beamOpacity = 0
        seamOpacity = 0
        seamSplit = 0
        silhouetteActive = false

        withAnimation(RDLMotion.honest(.easeIn(duration: 0.28), travel: false)) {
            overlayOpacity = overlay
        }
        // T+0.05: top hairline scan-sweep
        withAnimation(RDLMotion.honest(RDLMotion.arrive)?.delay(0.05)) {
            topStripScaleX = 1
        }
        // T+0.10: outer stroke draws clockwise
        withAnimation(RDLMotion.honest(RDLMotion.ceremony)?.delay(0.10)) {
            strokeTrim = 1
        }
        // P1 REVEAL SIRASI (CR/Diablo): önce NADİRLİK konuşur —
        // T+0.12 tier label + beam, T+0.15 glow; içerik bekletilir.
        withAnimation(RDLMotion.honest(.easeOut(duration: 0.3).delay(0.12), travel: false)) {
            tierLabelOpacity = 1.0
        }
        if dropType == .ancient || dropType == .primalAncient {
            beamOpacity = 0.35
            withAnimation(RDLMotion.honest(.spring(response: 0.45, dampingFraction: 0.75).delay(0.12))) {
                beamScale = 1.0
            }
            // T+0.9: şaft sakin zemin parlamasına iner, kart yaşadıkça statik.
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) {
                withAnimation(RDLMotion.honest(RDLMotion.arrive)) {
                    beamOpacity = 0.12
                }
            }
        }
        withAnimation(RDLMotion.honest(.easeOut(duration: 0.6).delay(0.15), travel: false)) {
            glowOpacity = 1.0
        }
        // CHAOS SPLIT-REVEAL (Brawl Stars 2025) — beklenti anı. İkon önce
        // KARALTI olarak iner (ne olduğu okunmaz), tier-ışık dikişi kademe
        // kademe parlar (ses merdiveni), reveal'da dikiş İKİYE AÇILIR ve
        // karaltı tek modifier'la yanar. celebrationsOn kapalıysa
        // anticipation = 0 → birebir eski zaman çizelgesi.
        let anticipation = anticipationHold()
        let revealAt = 0.55 + anticipation
        let fxI = min(EffectsSettings.intensity, 1.0)

        silhouetteActive = anticipation > 0
        withAnimation(RDLMotion.honest(.spring(response: 0.55, dampingFraction: 0.72).delay(0.55))) {
            itemScale = 1.0
        }
        withAnimation(RDLMotion.honest(.easeOut(duration: 0.3).delay(0.55), travel: false)) {
            iconOpacity = 1.0
        }

        if anticipation > 0 {
            // Ses merdiveni + dikiş kademeleri (tier'a göre 1-3 basamak).
            for (i, step) in seamSteps(anticipation: anticipation).enumerated() {
                withAnimation(RDLMotion.honest(.easeOut(duration: 0.16).delay(step.at), travel: false)) {
                    seamOpacity = step.opacity * fxI
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + step.at) {
                    guard !didDismiss else { return }
                    switch i {
                    case 0:  SFXManager.shared.play(.tap, haptic: .light)
                    case 1:  SFXManager.shared.play(.combo, haptic: .selectionChange)
                    default: SFXManager.shared.play(.combo, haptic: .medium)
                    }
                }
            }
            // Primal — vuruştan önceki nefes: reveal'den hemen önce glow kısılır
            // (reveal nefesi flashesOn'la aynı gate'te geri getirir).
            if dropType == .primalAncient && EffectsSettings.flashesOn {
                withAnimation(RDLMotion.honest(.easeIn(duration: 0.1).delay(revealAt - 0.12), travel: false)) {
                    glowOpacity = 0.7
                }
            }
            // REVEAL — dikiş ikiye açılır, karaltı yanar, partiküller ŞİMDİ doğar.
            // Ancient/Primal'ın mevcut +1.2s/+1.4s follow-up haptikleri (yukarıda,
            // startAnimation) bu anlarla birebir çakışır — reveal vuruşu onlar.
            DispatchQueue.main.asyncAfter(deadline: .now() + revealAt) {
                guard !didDismiss else { return }
                withAnimation(RDLMotion.honest(.easeOut(duration: 0.26), travel: false)) {
                    seamSplit = 1.0
                    seamOpacity = 0
                }
                withAnimation(RDLMotion.honest(RDLMotion.reveal)) {
                    silhouetteActive = false
                }
                withAnimation(RDLMotion.honest(.spring(response: 0.38, dampingFraction: 0.68))) {
                    itemScale = 1.04
                    showParticles = true
                }
                withAnimation(RDLMotion.honest(RDLMotion.panel)?.delay(0.16)) {
                    itemScale = 1.0
                }
                if EffectsSettings.flashesOn {
                    // Tek-atış glow nefesi — sonra baseline'a döner.
                    withAnimation(RDLMotion.honest(.easeIn(duration: 0.1), travel: false)) {
                        glowOpacity = 1.0 + 0.3 * fxI
                    }
                    withAnimation(RDLMotion.honest(RDLMotion.settle.delay(0.12), travel: false)) {
                        glowOpacity = 1.0
                    }
                }
            }
        } else {
            // Eski davranış — partiküller ikonla birlikte (sıfır-değişim yolu).
            withAnimation(RDLMotion.honest(.spring(response: 0.55, dampingFraction: 0.72).delay(0.55))) {
                showParticles = true
            }
        }

        // İsim reveal'DAN SONRA — karaltı fazında isim spoiler olmasın
        // (anticipation = 0 iken 0.75 = eski zamanlama).
        withAnimation(RDLMotion.honest(RDLMotion.settle.delay(revealAt + 0.20), travel: false)) {
            textOpacity = 1.0
        }
        // Corner gems — reveal'a göreli (anticipation = 0 iken 1.10 = eski).
        if gemTargetOpacity > 0 {
            withAnimation(RDLMotion.honest(RDLMotion.settle.delay(revealAt + 0.55), travel: false)) {
                cornerGemOpacity = gemTargetOpacity
            }
        }
        // Auto-dismiss beklenti kadar uzar — gerçek item'ın ekran süresi sabit.
        DispatchQueue.main.asyncAfter(deadline: .now() + autoDismiss + anticipation) {
            dismissNow()
        }
    }

    // MARK: - CHAOS SPLIT-REVEAL yardımcıları (BS 2025 → minimalist-Ryu)

    /// Beklenti aralığı — nadirlik arttıkça kapı daha uzun aralanır.
    /// celebrationsOn kapalıysa 0 → birebir eski zaman çizelgesi
    /// (EffectsSettings gate'i; set edilmemişse default açık).
    /// Düşen parçanın ait olduğu doktrin setindeki ilerleme — yoksa `nil`.
    ///
    /// Set, `itemCode`dan TÜRETİLİR (yeni alan gerekmez): `IdentitySet.codes`
    /// üç hattın her biri için 5 sabit kod taşıyor. Sahiplik `ownedCodes`ten
    /// gelir — host'un düz değer olarak geçtiği küme.
    ///
    /// ⚠ Bu tören kartında yalnız BİLGİ gösterilir, vaat değil: sayı
    /// "kaç parçan var" der, "şunu al" demez. Satış CTA'sının bir kutlamanın
    /// içine girmeyeceği kararı (dosyanın kendi mührü) korunur.
    private var setIlerlemesi: (sahipOlunan: Int, toplam: Int, accent: Color)? {
        guard let code = itemCode,
              let set = IdentitySet.allCases.first(where: { $0.codes.contains(code) })
        else { return nil }
        let sahip = set.codes.filter { ownedCodes.contains($0) }.count
        return (sahip, set.codes.count, set.accent)
    }

    private func anticipationHold() -> Double {
        guard EffectsSettings.celebrationsOn else { return 0 }
        switch dropType {
        case .basic:         return 0
        case .normal:        return 0.25
        case .paragon:       return 0.45
        case .ancient:       return 0.65
        case .primalAncient: return 0.85
        }
    }

    /// Dikiş kademeleri — (zaman, hedef opacity). İlk basamak karaltıyla aynı
    /// anda (T+0.55); sonrakiler beklenti aralığına yayılır (tırmanış).
    private func seamSteps(anticipation: Double) -> [(at: Double, opacity: Double)] {
        switch dropType {
        case .basic:
            return []
        case .normal:
            return [(0.55, 0.45)]
        case .paragon:
            return [(0.55, 0.30), (0.55 + anticipation * 0.55, 0.65)]
        case .ancient, .primalAncient:
            return [
                (0.55, 0.25),
                (0.55 + anticipation * 0.40, 0.55),
                (0.55 + anticipation * 0.75, 0.90),
            ]
        }
    }

    private func dismissNow() {
        guard !didDismiss else { return }
        didDismiss = true
        SFXManager.shared.haptic(.light)
        withAnimation(RDLMotion.honest(RDLMotion.reveal)) {
            overlayOpacity = 0
            itemScale = 0.96
            textOpacity = 0
            tierLabelOpacity = 0
            iconOpacity = 0
            beamOpacity = 0
            glowOpacity = 0
            seamOpacity = 0
            showContent = false
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.28) {
            onDismiss()
        }
    }
}

// MARK: - Drop Type

enum DropType {
    case basic
    case normal
    case paragon
    case ancient
    case primalAncient

    static func from(tier: ItemTier) -> DropType {
        switch tier {
        case .standard: return .normal
        case .paragon: return .paragon
        case .ancient: return .ancient
        case .primalAncient: return .primalAncient
        }
    }
}
