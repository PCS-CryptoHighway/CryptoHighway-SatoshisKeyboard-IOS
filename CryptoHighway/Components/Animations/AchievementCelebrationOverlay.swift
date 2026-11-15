//
//  AchievementCelebrationOverlay.swift
//  CryptoHighway
//
//  Fires globally when user crosses an achievement threshold for the
//  FIRST time. Sci-fi badge unlock animation + SFX + haptic.
//
//  Pattern (memory project_reader_keyboard_loading.md): scoped
//  observer host mounted in MainTabView; only fires on @Published
//  state change, no per-tap re-render risk.
//

import SwiftUI

extension Notification.Name {
    static let achievementUnlocked = Notification.Name("achievementUnlocked")
    /// Achievement overlay CONTINUE butonu bir ctaRoute ile "varış" hook'una
    /// dönüştüğünde post edilir (object = AchievementCTA). MainTabView observe
    /// eder ve ilgili router push'unu yapar. ctaRoute nil → HİÇ post edilmez.
    static let achievementCTA = Notification.Name("achievementCTA")
    /// Görsel tur 3 (2026-08-10) — kutlama GERÇEKTEN sunulduğunda / kapandığında
    /// yayınlanır. LFAPlayView ambient katmanlarını (dojo mantrası, Reader
    /// koçluğu, score balonu) overlay açıkken fade-out etmek için dinler:
    /// backdrop yarı saydam (0.55) olduğu için alttaki metinler overlay
    /// copy'sinin içinden okunuyordu. .achievementUnlocked pending kuyruğuna
    /// düşebildiğinden (exclusion erteleme) sunum ANININ ayrı sinyali gerekir.
    /// Salt görsel katman — gameplay/gesture'a sıfır temas.
    static let achievementCelebrationBegan = Notification.Name("achievementCelebrationBegan")
    static let achievementCelebrationEnded = Notification.Name("achievementCelebrationEnded")
}

/// Achievement kutlamasının CONTINUE'sunu bir VARIŞA bağlayan opsiyonel yön.
/// Zirve-duyguda geri-dönüş hook'u = bağın en güçlü kaldıracı. Şimdilik yalnız
/// Convergence zaferi → Order Hub (aidiyet salonu). Yeni CTA hedefleri buraya
/// eklenir + MainTabView.onReceive(.achievementCTA)'de route edilir.
enum AchievementCTA {
    case orderHub
}

struct AchievementUnlockPayload {
    let id: String
    let title: String
    let description: String
    let categoryColor: String
    let icon: String
    /// Optional HUD header above title — default "◇  ACHIEVEMENT UNLOCKED  ◇".
    /// Daily Challenge claim, Streak milestones gibi farklı kategoriler aynı
    /// overlay infra'sını reuse ediyor; sadece header label değişir.
    let headerLabel: String
    /// Ryu/altın-standart — kilometre taşı mı? Milestone'lar (1000-chain,
    /// 365-gün, Primal forge) 3-gün 'Spark' ile AYNI hissetmez: şiddet-ölçekli
    /// ses+haptik (heavy + ikinci katman), daha uzun dwell, MILESTONE eyebrow.
    let isMilestone: Bool
    /// Opsiyonel "varış" yönü — set edilirse CONTINUE butonu label+aksiyonu
    /// değişir (Convergence zaferi → "ENTER THE HALL →", Order Hub). nil →
    /// CONTINUE aynen kalır (tüm diğer achievement'lar sıfır regresyon).
    let ctaRoute: AchievementCTA?
    let ctaLabel: String?
    /// THE ROAD (F04 §5.5) — basamağın KENDİ rozeti (asset catalog adı,
    /// sunucu `markAsset`). nil → `icon` SF Symbol çizilir (diğer kutlamalar
    /// sıfır regresyon).
    let assetIcon: String?

    init(
        id: String,
        title: String,
        description: String,
        categoryColor: String,
        icon: String,
        headerLabel: String = AppLocale.t("ach.cer.header"),
        isMilestone: Bool = false,
        ctaRoute: AchievementCTA? = nil,
        ctaLabel: String? = nil,
        assetIcon: String? = nil
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.categoryColor = categoryColor
        self.icon = icon
        self.headerLabel = headerLabel
        self.isMilestone = isMilestone
        self.ctaRoute = ctaRoute
        self.ctaLabel = ctaLabel
        self.assetIcon = assetIcon
    }
}

// MARK: - Host

struct AchievementCelebrationHost: View {
    /// DEBUG-only ölçüm bayrağı — kare kanıtı için otomatik sunumu bastırır.
    private static var achievementPopSuppressed: Bool {
        #if DEBUG
        return ProcessInfo.processInfo.arguments.contains("-noAchievementPop")
        #else
        return false
        #endif
    }

    @EnvironmentObject var lfaStore: LFAStore
    // Ryu — zirve kuşanılan doktrinin sesiyle konuşur (worn yoksa .rare).
    @AppStorage("identityAmbienceLine") private var identityLineRaw: String = ""
    @State private var current: AchievementUnlockPayload? = nil
    @State private var dismissTask: Task<Void, Never>? = nil
    /// Omegatsu modal aktifken gelen achievement notification'lar burada
    /// bekler. Modal dismiss'inden sonra (`omegatsuResult` nil olunca)
    /// onChange'de present çağrılır. Maximinimalist: tek seferde tek sinyal.
    @State private var pendingPayload: AchievementUnlockPayload? = nil

    var body: some View {
        ZStack {
            if let payload = current {
                AchievementCelebrationOverlay(payload: payload) {
                    dismissCurrent()
                }
                .transition(.opacity.combined(with: .scale(scale: 0.92)))
                .zIndex(999)
            }
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.7), value: current?.id)
        .onReceive(NotificationCenter.default.publisher(for: .achievementUnlocked)) { note in
            guard let payload = note.object as? AchievementUnlockPayload else { return }
            // ÖLÇÜM ALTYAPISI — `-noAchievementPop` (DEBUG-only, 2026-08-26).
            //
            // `sim-probe`nin kendi yasası: *"KARE, YÜZEYİN KANITIDIR ANCAK O
            // YÜZEYİ GÖSTERİYORSA."* Achievement kutlaması `zIndex(999)` ile
            // tam ekranı örtüyor ve altındaki yüzeyin karesini KANITSIZ
            // bırakıyor — TRUE MIND kartının ilk karesi tam bu yüzden alınamadı.
            //
            // Emsal birebir `-noAutoDailyReturn` (DailyReturnSceneHost): yalnız
            // OTOMATİK SUNUM bastırılır; tetik, kuyruk ve dismiss mantığı AYNEN
            // çalışır. Release'e derlenmez.
            if Self.achievementPopSuppressed { return }
            present(payload)
        }
        .onChange(of: lfaStore.omegatsuResult) { _, newValue in
            // Omegatsu kapandığında bekleyen achievement varsa present et.
            // Kuyruğu birden fazla payload tutmuyoruz — sadece en son raporlananı
            // sakla, eskisi düşer (tek sinyal felsefesi).
            if newValue == nil, let queued = pendingPayload {
                pendingPayload = nil
                // Modal dismiss transition (~0.22s) bittikten sonra present
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.30) {
                    present(queued)
                }
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .purchaseAscensionEnded)) { _ in
            // Purchase Ascension töreni bitti — ertelenen achievement varsa present et.
            if let queued = pendingPayload {
                pendingPayload = nil
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.30) {
                    present(queued)
                }
            }
        }
        // Denetim fix (HIGH, build 205) — Daily Return sahnesi OPAK; açıkken
        // sunulan kutlama (özellikle haftalık Convergence zaferi + ENTER THE HALL)
        // sahnenin ALTINDA görünmez yanıp o hafta için kayboluyordu (hayalet
        // ses/shake dahil). Sahne kapanınca ertelenen payload replay edilir.
        .onReceive(NotificationCenter.default.publisher(for: .dailyReturnSceneDismissed)) { _ in
            if let queued = pendingPayload {
                pendingPayload = nil
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.30) {
                    present(queued)
                }
            }
        }
    }

    private func present(_ payload: AchievementUnlockPayload) {
        // RDL §overlay exclusion — Omegatsu chain complete açıkken renk
        // çakışması olur (red flash + badge glow). Pending'e at, modal
        // kapandığında onChange present'i tetikler.
        guard lfaStore.omegatsuResult == nil,
              !CelebrationExclusion.purchaseAscensionActive,
              // Denetim fix (MEDIUM) — KARŞILIKLILIĞIN diğer yarısı: PACK reveal
              // achievementActive'i bekliyordu ama biz packRevealActive'i
              // beklemiyorduk → teslim töreni kaskadının üstüne biniyordu.
              !CelebrationExclusion.packRevealActive,
              !DailyReturnViewModel.shared.isScenePresented else {
            // Omegatsu / Purchase Ascension / AÇIK Daily Return sahnesi —
            // ERTELE: opak sahne altında görünmez kutlama YAKILMAZ; ilgili
            // replay ekseni (onChange / ascensionEnded / sceneDismissed) oynatır.
            pendingPayload = payload
            return
        }
        current = payload
        CelebrationExclusion.achievementActive = true  // PACK reveal ile karşılıklı gate.
        // Görsel tur 3 (2026-08-10) — ambient katman fade sinyali (LFAPlayView).
        NotificationCenter.default.post(name: .achievementCelebrationBegan, object: nil)
        // Doktrin sesi (worn) → zirve senin davulunla mühürlenir; şiddet-ölçek:
        // kilometre taşı ağır + ikinci katman (winner şölen), normal başarı sade.
        // worn yoksa eski .rare (SFX) korunur.
        let worn = IdentitySet(rawValue: identityLineRaw)
        if payload.isMilestone {
            // TROPHY SLAM — ekran darbesi (impact). screenShakeOn gate + kalite
            // intensity çarpanı TraumaShakeModifier'da; kapalıysa no-op.
            NotificationCenter.default.post(name: .screenShake, object: TraumaScale.achievement)
            if let worn {
                SFXManager.shared.playEnhanced(worn.sting, haptic: .heavy)
            } else {
                SFXManager.shared.play(.rare, haptic: .heavy)
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                SFXManager.shared.playEnhanced(.win)
            }
        } else {
            if let worn {
                SFXManager.shared.playEnhanced(worn.sting, haptic: .successPop)
            } else {
                SFXManager.shared.play(.rare, haptic: .successPop)
            }
        }
        dismissTask?.cancel()
        let dwell: UInt64 = payload.isMilestone ? 5_000_000_000 : 3_500_000_000
        dismissTask = Task { @MainActor in
            try? await Task.sleep(nanoseconds: dwell)
            guard !Task.isCancelled else { return }
            dismissCurrent()
        }
    }

    private func dismissCurrent() {
        dismissTask?.cancel()
        dismissTask = nil
        // Görsel tur 3 (2026-08-10) — çift dismiss (backdrop tap + dwell task
        // yarışı) Ended sinyalini iki kez yayınlamasın; current zaten nil ise
        // gate de zaten temiz.
        guard current != nil else { return }
        current = nil
        CelebrationExclusion.achievementActive = false  // gate temizle → PACK reveal ilerleyebilir.
        NotificationCenter.default.post(name: .achievementCelebrationEnded, object: nil)
    }
}

// MARK: - Overlay

private struct AchievementCelebrationOverlay: View {
    let payload: AchievementUnlockPayload
    let onDismiss: () -> Void

    // Ryu — zirvede doktrin felsefesi konuşur (worn varsa mantra havuzu yerine).
    @AppStorage("identityAmbienceLine") private var identityLineRaw: String = ""

    @State private var glowScale: CGFloat = 0.4
    @State private var badgeScale: CGFloat = 0.6
    @State private var outerRingTrim: CGFloat = 0
    @State private var showText: Bool = false
    /// Milestone ışık patlaması — tek atış ışın genişlemesi (0→1). repeatForever
    /// YOK; sin-bump ile görün→parla→sön, sonra static.
    @State private var burstProgress: CGFloat = 0
    /// $+5 açılış flash'ı — tek-atış softLight accent opaklığı (canonical RealizePop
    /// dili). Peak → 0, one-shot, repeatForever YOK (settle'da 0, onDisappear gerekmez).
    @State private var flashOpacity: Double = 0
    /// TROPHY SLAM — milestone "eylemi kazandın" şok halkası (0→1 expand+fade,
    /// tek-atış). Overlay her achievement'ta yeniden yaratılır → snap gerekmez.
    @State private var shockwave: CGFloat = 0

    /// Açılış flash'ı kuşanılan doktrin accent'iyle konuşur (kimlik bağı — $+5 dili);
    /// doktrin yoksa achievement kategori rengine düşer. Ses zaten worn.sting çaldığı
    /// için flash SES EKLEMEZ, yalnız görsel açılış beat'i $+5 diline geçer.
    private var flashAccent: Color {
        IdentitySet(rawValue: identityLineRaw)?.accent ?? Color(hex: payload.categoryColor)
    }

    /// Kuşanılan doktrin varsa onun felsefesi (karakter kimliği — dilüe etme).
    /// Doktrin yoksa oyuncunun KAZANDIĞI mantra havuzu (The Reader'ın senin
    /// kazandığın sözü) generic Try-Again'den önce gelir → zirvede kişisel
    /// bilgelik konuşur, doktrin sistemine özendirir. Havuz boşsa Try-Again imzası.
    private var displayTagline: String {
        if let worn = IdentitySet(rawValue: identityLineRaw)?.doctrineLine { return worn }
        return earnedMantra ?? selectedTagline
    }
    /// Overlay yaşamı boyunca stabil kazanılmış-mantra seçimi (flicker yok).
    private let earnedMantra: String? = MantraVault.earnedTexts().first
    private var taglineColor: Color {
        IdentitySet(rawValue: identityLineRaw)?.accent.opacity(0.45) ?? .white.opacity(0.35)
    }

    /// Plan §45 — Brand consistency: "Try Again" mantrası tüm celebration'lara
    /// imza atar. Achievement unlock'ta milestone bir final değil, attempt
    /// zincirinin başka bir halkası. Her overlay açılışında randomElement
    /// seçilir — back-to-back unlock'larda farklı mantra görünür.
    /// dil-rol (TF 2009 K5): TR kartta İngilizce basılıyordu; havuz anahtardır.
    private static let tryAgainTaglines: [String] = [
        "ach.tagline.chain", "ach.tagline.attempt", "ach.tagline.tryAgain",
        "ach.tagline.milestone", "ach.tagline.accumulate", "ach.tagline.lfa",
    ]
    private let selectedTagline = AppLocale.t(tryAgainTaglines.randomElement() ?? "ach.tagline.chain")

    var body: some View {
        ZStack {
            // 2026-06-11 — Backdrop tap-to-dismiss (Blade & Soul). Önceki
            // allowsHitTesting(false) overlay subtree'sini tamamen pass-through
            // yapıyordu → CONTINUE butonu da basılamıyordu. Şimdi backdrop +
            // badge alanı + CONTINUE button hep tap-to-dismiss yolu.
            Color.rdlOrtu.opacity(0.55)
                .ignoresSafeArea()
                .contentShape(Rectangle())
                // his:[YOK] — kutlama arka planına dokunup kapatma; kutlamanın kendi ışığı/sesi zaten geri bildirim, üstüne his eklemek töreni bir tuşa çevirir.
                .onTapGesture { onDismiss() }

            // $+5 açılış flash'ı — tek-atış softLight accent (canonical RealizePop
            // dili). Yüzeyde başka full-screen flash yok → çift-flash değil; ses
            // zaten worn.sting çaldığından yeni ses EKLENMEZ, salt görsel beat.
            flashAccent
                .opacity(flashOpacity)
                .ignoresSafeArea()
                .blendMode(.softLight)
                .allowsHitTesting(false)

            VStack(spacing: normalizeHeight(20)) {
                // Badge with orbital rings + radial glow
                ZStack {
                    // Milestone ışık patlaması — yalnız kilometre taşında. 16 ışın
                    // rozetin ardından dışa fırlar; opaklık sin(π·p) ile
                    // görün→parla→sön (tek atış, easeOut, sonra static). Doktrin
                    // accent'i (categoryColor) = karakterin ışığı. repeatForever YOK.
                    if payload.isMilestone && EffectsSettings.flashesOn {
                        ForEach(0..<16, id: \.self) { i in
                            Capsule()
                                .fill(Color(hex: payload.categoryColor))
                                .frame(width: normalize(2.5), height: normalize(20))
                                .offset(y: -normalize(64) - burstProgress * normalize(46))
                                .rotationEffect(.degrees(Double(i) * 22.5))
                                .opacity(Double(sin(min(max(burstProgress, 0), 1) * .pi)) * 0.7)
                        }
                    }

                    // TROPHY SLAM — doktrin renginde tek-atış ŞOK HALKASI: rozet
                    // "eylemi kazandın" darbesiyle dışa patlar (expand+fade). Yalnız
                    // milestone + Full-screen Flash açık; kalite intensity ile ölçekli.
                    // repeatForever YOK (0→1 tek-atış). flashAccent = worn accent.
                    if payload.isMilestone && shockwave > 0.001 && EffectsSettings.flashesOn {
                        Circle()
                            .stroke(
                                flashAccent.opacity(Double(1 - shockwave) * 0.55),
                                lineWidth: normalize(2) + (1 - shockwave) * normalize(3)
                            )
                            .frame(width: normalize(120), height: normalize(120))
                            .scaleEffect(0.5 + shockwave * 1.7 * CGFloat(EffectsSettings.intensity))
                            .allowsHitTesting(false)
                    }

                    // Frame-mog: outer ring with tick marks. Eski sustained
                    // ringRotation `.repeatForever` (8s linear) KALDIRILDI
                    // (Plan §58 + 120Hz performans bütçesi). Yerine one-shot
                    // trim draw-in: ring saat yönünde çizilir, tick'ler
                    // çizimle birlikte fade-in olur, sonra static kalır.
                    Circle()
                        .trim(from: 0, to: outerRingTrim)
                        .stroke(Color(hex: payload.categoryColor).opacity(0.4), lineWidth: 1)
                        .frame(width: normalize(180), height: normalize(180))
                        .overlay(
                            ForEach(0..<12, id: \.self) { i in
                                Rectangle()
                                    .fill(Color(hex: payload.categoryColor).opacity(0.7))
                                    .frame(width: 1.5, height: 8)
                                    .offset(y: -normalize(90))
                                    .rotationEffect(.degrees(Double(i) * 30))
                                    .opacity(outerRingTrim)
                            }
                        )

                    // Mid ring
                    Circle()
                        .stroke(Color(hex: payload.categoryColor).opacity(0.6), lineWidth: 0.8)
                        .frame(width: normalize(140), height: normalize(140))

                    // Radial glow
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    Color(hex: payload.categoryColor).opacity(0.7),
                                    Color(hex: payload.categoryColor).opacity(0.2),
                                    .clear,
                                ],
                                center: .center,
                                startRadius: 0,
                                endRadius: normalize(80),
                            )
                        )
                        .frame(width: normalize(150), height: normalize(150))
                        .scaleEffect(glowScale)

                    // Inner badge frame
                    RoundedRectangle(cornerRadius: normalize(16))
                        .fill(Color(hex: payload.categoryColor).opacity(0.18))
                        .frame(width: normalize(96), height: normalize(96))
                        .overlay(
                            RoundedRectangle(cornerRadius: normalize(16))
                                .stroke(Color(hex: payload.categoryColor), lineWidth: 2)
                        )
                        .scaleEffect(badgeScale)
                        .shadow(color: Color(hex: payload.categoryColor).opacity(0.6), radius: 16)

                    // Central icon — THE ROAD basamağı kendi rozetini taşır
                    // (`assetIcon`, sunucu `markAsset`); diğerleri SF Symbol.
                    if let asset = payload.assetIcon {
                        Image(asset)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: normalize(64), height: normalize(64))
                            .shadow(color: Color(hex: payload.categoryColor), radius: 12)
                            .scaleEffect(badgeScale)
                    } else {
                        Image(systemName: payload.icon)
                            .font(.system(size: normalize(40), weight: .bold))
                            .foregroundStyle(Color(hex: payload.categoryColor))
                            .shadow(color: Color(hex: payload.categoryColor), radius: 12)
                            .scaleEffect(badgeScale)
                    }
                }
                .frame(height: normalize(200))

                if showText {
                    VStack(spacing: normalizeHeight(6)) {
                        // Kilometre taşı damgası — 1000-chain 3-gün 'Spark' değil.
                        if payload.isMilestone {
                            Text(AppLocale.t("achievement.milestone.title"))
                                .foregroundStyle(Color(hex: payload.categoryColor).opacity(0.85))
                                .rdlYazi(.bolum)
                        }
                        Text(payload.headerLabel)
                            .foregroundStyle(Color(hex: payload.categoryColor))
                            .rdlYazi(.bolum)
                        Text(payload.title)
                            .font(.inter(normalize(24), weight: .black))
                            .foregroundStyle(Color.rdlMetin)
                        Text(payload.description)
                            .font(.inter(normalize(13), weight: .medium))
                            .foregroundStyle(Color.rdlMetin.opacity(0.7))
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.horizontal, normalizeWidth(40))
                    }
                    // 🔴 OPAK ZEMİN — D-3 / SEÇ-3 (2026-08-17).
                    //
                    // ÖLÇÜLEN KUSUR (`karne/probe/activity.png`): bu törenin
                    // metni ALTINDAKİ Activity kartlarının metniyle aynı
                    // düzlemde okunuyordu — "ACHIEVEMENT UNLOCKED" ile
                    // "@decision", "First Omegatsu" ile istatistik satırları,
                    // ve alt satırda iki metnin üst üste binmiş hâli.
                    // Sebep ölçüldü: bu yüzeyin KART KAPSAYICISI YOK —
                    // rozet ve metin doğrudan 0.55'lik perdenin üstünde
                    // yüzüyor. Perdeyi koyultmak çözmez (koyu arayüzde
                    // karartma GÖRELİ kontrastı korur; 0.7'de bile okunuyordu).
                    //
                    // ⚠ ZEMİN YALNIZ METNİN ALTINA KONDU, TÜM VSTACK'İN
                    // ALTINA DEĞİL — ve bu bilinçli: rozetin yörünge halkaları
                    // + radyal glow'u 150pt çerçeveden DIŞA taşıyor
                    // (`endRadius: 80`, milestone ışınları). Onları bir kartın
                    // içine almak törenin ÖLÇEĞİNİ değiştirirdi ve
                    // "zamanlama/spring/ölçek/ses AYNEN" korumasının ihlali
                    // olurdu. Rozet dokunulmadan kaldı; okunabilirlik kusuru
                    // metin düzleminde olduğu için orada kapandı.
                    //
                    // Reçete `IdentityRevealHost:251` ile aynı (RoundedRectangle
                    // + `Color.deepNavy` opak + accent stroke); gölge YOK —
                    // plaka yüzmüyor, yalnız okutuyor (§4.11-T4: offscreen
                    // pass'i hak etmeyen yere koymam).
                    // `allowsHitTesting(false)`: bugün metne dokunmak HİÇBİR
                    // ŞEY yapmıyor (perde ALTTA), zemin o davranışı korur.
                    // X261 S23: plaka buradan törenin TAMAMINA taşındı (aşağıda, VStack sonu).
                    .transition(.opacity.combined(with: .offset(y: 12)))
                }

                Spacer().frame(height: normalizeHeight(20))

                Button(action: {
                    // Convergence zaferi gibi ctaRoute set edilmiş payload'larda
                    // CONTINUE bir VARIŞ olur: aidiyet salonuna yürü. .achievementCTA
                    // → MainTabView router.pushOrderHub(); ardından onDismiss overlay'i
                    // kapatır (exclusion gate temizlenir) — navigasyon dismiss'ten SONRA,
                    // çift kutlama yok. ctaRoute nil → yalnız dismiss (tüm diğer
                    // achievement'lar birebir eski davranış, sıfır regresyon).
                    // Denetim fix — sıra yorumla hizalandı: ÖNCE dismiss (exclusion
                    // gate temizlenir), SONRA navigasyon post'u → route, kutlama
                    // kapanmışken gerçekleşir (senkron post/route yarışı yok).
                    onDismiss()
                    if let route = payload.ctaRoute {
                        NotificationCenter.default.post(name: .achievementCTA, object: route)
                    }
                }) {
                    Text(payload.ctaRoute != nil ? (payload.ctaLabel ?? AppLocale.t("ach.celebration.continue")) : AppLocale.t("ach.celebration.continue"))
                        .font(.system(size: normalize(12), weight: .black, design: .monospaced))
                        .skHarfAraligi(2)
                        .foregroundStyle(Color(hex: payload.categoryColor))
                        .padding(.horizontal, normalizeWidth(24))
                        .padding(.vertical, normalizeHeight(8))
                        .background(
                            // D-3 İKİNCİ ÖRTÜŞME ZONU (2026-08-17, "sonra"
                            // karesiyle görüldü): metin plakası indikten SONRA
                            // alınan karede CONTINUE hâlâ alttaki istatistik
                            // satırlarının (661 ZİNCİR · 112 ZİRVE COMBO ·
                            // 35 ZİRVE APS · 1.1K OYUN) üstünde okunuyordu —
                            // buton zemini yalnız `stroke` taşıyordu, DOLGU YOK.
                            // Kapsül aynı, ölçü aynı, yalnız opak zemin eklendi.
                            Capsule()
                                .fill(Color.rdlDerinlik)
                                .overlay(
                                    Capsule()
                                        .stroke(Color(hex: payload.categoryColor).opacity(0.6), lineWidth: 1)
                                )
                        )
                        .skTekSatir()
                }
                .buttonStyle(LFAPressStyle())   // 12.1 · BİRİNCİL — kutlamanın TEK eylemi (CONTINUE), dolu kapsül zemin
                .opacity(showText ? 1 : 0)

                // Plan §45 — Brand consistency micro-tagline. Try Again
                // mantrası her achievement unlock'ta imza atar; milestone
                // bir final değil, attempt zincirinin başka bir halkası.
                Text(displayTagline)
                    .font(.system(size: normalize(9), weight: .medium, design: .monospaced))
                    .foregroundStyle(taglineColor)
                    .tracking(2)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, normalizeWidth(40))
                    .padding(.top, normalizeHeight(8))
                    .opacity(showText ? 1 : 0)
            }
            // 🔴 X261 S23 (2026-11-15, TF 2017 elle deneme kare 34) — TEK OPAK PANEL.
            // ÖLÇÜLEN KUSUR: 08-17 plakası yalnız başlık/ad/açıklamanın altındaydı;
            // CONTINUE kapsülü, «Yeniden dene — şimdi bile.» satırı, plaka ile kapsül
            // arasındaki boşluk ve rozet alanı 0,55 örtünün üstünde çıplak kaldı →
            // Activity'nin «Açık pozisyon yok» · «Güncel Piyasa» · «BİLİNMİYOR» yazıları
            // törenin yazılarıyla iç içe okunuyordu. Rol emsali `SKYeniKabukKarti`:
            // 0,55 örtü + ÜSTÜNDE tek opak panel; törenin her parçası panelin içinde.
            // Rozetin ölçüsü, zamanlaması, sesi AYNEN — yalnız zemin büyüdü; halka/ışın
            // panelin kenarından taşabilir (kırpma yok, `clipShape` konmaz).
            .padding(.horizontal, normalizeWidth(16))
            .padding(.vertical, normalizeHeight(16))
            .background(
                RoundedRectangle(cornerRadius: normalize(16))
                    .fill(Color.rdlDerinlik)
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(16))
                            .stroke(
                                LinearGradient(
                                    colors: [
                                        Color(hex: payload.categoryColor).opacity(0.55),
                                        Color(hex: payload.categoryColor).opacity(0.08),
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                ),
                                lineWidth: 0.7
                            )
                    )
                    .allowsHitTesting(false)
            )
            .padding(.horizontal, normalizeWidth(24))
            // VStack badge/text alanına tap-to-dismiss. CONTINUE button bounds
            // içinde Button hit-test'i kazanır (SwiftUI gesture priority),
            // dışında VStack onTapGesture yakalar. İki yol da onDismiss().
            .contentShape(Rectangle())
            // his:[YOK] — kutlama arka planına dokunup kapatma; kutlamanın kendi ışığı/sesi zaten geri bildirim, üstüne his eklemek töreni bir tuşa çevirir.
            .onTapGesture { onDismiss() }
            .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun
        }
        // 15.4 · VoiceOver kaçış (iki parmak Z): arka plana dokunmanın erişilebilir ikizi
        .accessibilityAction(.escape) { onDismiss() }
        .onAppear {
            // $+5 açılış flash'ı — peak → 0, tek-atış (canonical RealizePop timing).
            // Milestone massive-peak, normal strong-peak. repeatForever YOK.
            // Ayarlardan "Full-screen Flash" kapalıysa 0 + kalite intensity çarpanı.
            let flashPeak: Double = EffectsSettings.flashesOn ? (payload.isMilestone ? 0.35 : 0.22) * EffectsSettings.intensity : 0
            withAnimation(RDLMotion.honest(RDLMotion.tapIn)) { flashOpacity = flashPeak }
            withAnimation(RDLMotion.honest(RDLMotion.settle.delay(0.08))) { flashOpacity = 0 }
            withAnimation(RDLMotion.honest(.spring(response: 0.45, dampingFraction: 0.65), travel: false)) {
                glowScale = payload.isMilestone ? 1.35 : 1.2
            }
            if payload.isMilestone {
                // TROPHY SLAM — badge scale-PUNCH (0.6→1.28 overshoot → 1.08 settle):
                // "eylemi kazandın" ağırlığı. Ekran darbesi host'ta (.screenShake,
                // screenShakeOn gate); şok halkası flashesOn ile. beklenti→bırakma.
                withAnimation(.spring(response: 0.26, dampingFraction: 0.5)) { badgeScale = 1.28 }
                withAnimation(RDLMotion.honest(.spring(response: 0.34, dampingFraction: 0.7).delay(0.13))) { badgeScale = 1.08 }
                if EffectsSettings.flashesOn {
                    withAnimation(RDLMotion.honest(.easeOut(duration: 0.6).delay(0.04))) { shockwave = 1 }
                }
            } else {
                withAnimation(RDLMotion.honest(.spring(response: 0.45, dampingFraction: 0.65))) { badgeScale = 1.0 }
            }
            // T+0.10: outer ring saat yönünde çizilir + tick'ler fade-in.
            // One-shot, 0.85s easeOut. Sustained rotation YOK.
            withAnimation(RDLMotion.honest(RDLMotion.ceremony)?.delay(0.10)) {
                outerRingTrim = 1
            }
            // Milestone: doktrin renginde tek-atış ışın patlaması (worn.sting
            // davulu ile eşzamanlı → ses+ışık aynı vuruş). Sadece kilometre taşı.
            if payload.isMilestone {
                withAnimation(RDLMotion.honest(.easeOut(duration: 0.7).delay(0.05))) {
                    burstProgress = 1
                }
            }
            withAnimation(RDLMotion.honest(.easeOut(duration: 0.3).delay(0.35))) {
                showText = true
            }
        }
    }
}
