//
//  LFAOmegatsuResultHost.swift
//  CryptoHighway
//
//  Chain Complete sonuç overlay'i — minimalist refined design (Apple/Stripe/Linear
//  language). Generous whitespace, hairline borders, monospaced numerics, decisive
//  spring motion. Tier rare ise daha güçlü SFX + haptic kombinasyonu (rareKind).
//
//  Tasarım kararları:
//   • Bolt-icon header KALDIRILDI — tier indicator'ı tek görsel anchor
//   • Sayılar SF Mono (monospacedDigit) — aynı pozisyonda kalır, oynamaz
//   • Background: deep navy + 1px hairline tier renk strok, geniş ama yumuşak shadow
//   • Daily bonus: ince pill, "rozet" değil — bilgi
//   • Item drop: hairline border, tier rengi accent olarak sadece sol kenarda
//   • Entry: opacity 0 → 1 + scale 0.94 → 1 spring(response: 0.4, damping: 0.78)
//   • Exit: opacity 1 → 0 + scale 1 → 0.96 ease-out 0.22s
//

import SwiftUI

struct LFAOmegatsuResultHost: View {
    @EnvironmentObject var lfaStore: LFAStore
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var signalVM: SignalViewModel
    @EnvironmentObject var marketplaceVM: MarketPlaceViewModel

    @State private var showOmegatsuResult: Bool = false
    @State private var showItemDrop: Bool = false
    /// Z-01 — kapının çıkış fade'ini kesmemesi için kısa askı (0.35s).
    @State private var dismissLinger: Bool = false
    @State private var dropItem: LFADropInfo? = nil
    @State private var dropTier: ItemTier = .standard

    // Plan §41 — tier-specific celebration intensity. Primal/Ancient drop
    // sırasında full-screen tier-renkli flash overlay (~280ms ease-out).
    // Paragon/Normal/Basic için flash YOK — celebration scaled to rarity.
    @State private var tierFlashColor: Color = .clear
    @State private var tierFlashOpacity: Double = 0
    // MUGETSU signature stroke — score≥100 zirvesinde doktrin renginde tam-ekran
    // çapraz süpürme (imza darbesi). Tek atış -1→1, sonra snap.
    @State private var mugetsuSweep: CGFloat = -1.0

    // Plan §29.2 — first-ever streak celebration: extra pulse rendered
    // inside the result modal the very first time the player reaches
    // streak == 1. One-shot, persisted across launches.
    @AppStorage("firstStreakEverShown") private var firstStreakEverShown: Bool = false

    // ─────────────────────────────────────────────────────────────────────────
    // 🥇 TME TÖREN KÖPRÜSÜ — düz değerler, YENİ GÖZLEM YOK.
    //
    // `TrueMindViewModel` bunları `GET /tme/home` cevabından yazar; burası
    // YAPRAK düzeyinde okur. Emsal: `identityAmbienceLine` köprüsü (~30 yüzey
    // aynı desende okur, hiçbiri VM istemez). Bu dosyaya bir
    // `@EnvironmentObject` sokmak, başlıkta altı kez yasaklanan
    // AttributeGraph/donma sınıfını yeniden açardı.
    @AppStorage("tme.ceremony.namingLine") private var tmeNamingLine: String = ""
    @AppStorage("tme.ceremony.dayKey") private var tmeGunKey: String = ""
    @AppStorage("tme.ceremony.standRun") private var tmeStandRun: Int = 0
    @AppStorage("tme.ceremony.standLifetime") private var tmeStandLifetime: Int = 0
    /// Adlandırmanın GÖSTERİLDİĞİ gün — "günde en fazla 1" (§1042) burada çivili.
    @AppStorage("tme.ceremony.seenDay") private var tmeGorulenGun: String = ""
    /// MAKRO ARK — taban 1 (STABLE) ve 4 çentik: sunucu susarsa bile yay
    /// boş çizilmez (§7 ZeroLaw). `notchCount` sunucudan gelir, TÜRETİLMEZ.
    @AppStorage("tme.ceremony.arcPhase") private var tmeArkFazi: Int = 1
    @AppStorage("tme.ceremony.arcNotches") private var tmeArkCentik: Int = 4

    /// Tören TME'yi konuşmalı mı: satır VAR, gün BİLİNİYOR ve o gün HENÜZ
    /// konuşulmadı. Üçü birden — biri eksikse tören susar (boş satır çizmek,
    /// olmayan bir olay ima eder).
    private var tmeAdlandirmaGorunur: Bool {
        !tmeNamingLine.isEmpty && !tmeGunKey.isEmpty && tmeGorulenGun != tmeGunKey
    }
    @State private var celebrateFirstStreak: Bool = false

    // Plan §42 + §58 — Try Again brand celebration entegre Chain Complete'in
    // İÇİNE. Plan §58'de sade rewrite: chain orbital ring + sustained glow
    // pulse + multi-layer center badge KALDIRILDI ("çok karışık" feedback).
    // Kalan @State: hero entry bouncy + counter reveal flicker + message.
    @State private var tryAgainMessage: String = ""
    @State private var tryAgainHeroScale: CGFloat = 0.6
    @State private var tryAgainHeroOpacity: Double = 0
    @State private var tryAgainCounterReveal: Bool = false

    // 2026-05-08 — User: "chain completed minimalistleştir, iPhone gibi".
    // Frame-mogging katmanları sadeleştirildi:
    //   - Stroke draw-in (1.0s clockwise trim) → SİLİNDİ. Statik full stroke.
    //   - Top hairline scan-sweep (scaleX 0→1) → SİLİNDİ. Statik 1.
    //   - Corner gem signature (4 köşe diamond fade-in) → SİLİNDİ.
    // Kalan: hero bouncy (damping softened), score/APS count-up, counter
    // reveal flicker, tier flash (peak softened).
    @State private var scoreDisplay: Double = 0
    @State private var apsDisplay: Double = 0

    // RDL §Image+TextSheet parity (2026-05-10) — Chain Complete pop-up'a tek
    // katman tier-color glow halo + soldan sağa açılan hairline accent.
    // Image+TextSheet'teki dilden birebir taşındı: blur(32)'lik Circle aura
    // (popSpring peak + medExit fade) + 1pt Rectangle slowReveal.
    // Maximinimalist: tek katman, particle yok, repeat-forever yok.
    // 2026-07-19 görsel denetim — modal tek kartta 3 hairline taşıyordu
    // (tier strip + başlık altı + TRY AGAIN divider). "Tekrarları yok et"
    // budaması: yalnız üst tier strip kaldı; hairlineWidth state'i ve
    // divider silindi. Kutlama yüzeyinde tek signature line kuralı.
    @State private var haloOpacity: Double = 0

    // 2026-07-19 görsel sentez P2 — "muhasebe töreni" (Diablo Elder Rift
    // defteri + CR trophy iniş vuruşu + MLBB unvan merdiveni): stat
    // kolonları SIRAYLA iner (0.35/0.55/0.75 + hafif haptic tık), count-up
    // bitişinde dinamik settle underline (statik süs envanterine girmez,
    // yalnız kazanç mühürlenirken doğar) + doktrin tonunda unvan damgası.
    // Drop satırı en son gelir (T+0.95). Tamamı one-shot, mekanik sıfır.
    @State private var scoreColOpacity: Double = 0
    @State private var apsColOpacity: Double = 0
    @State private var streakColOpacity: Double = 0
    @State private var settleScaleX: CGFloat = 0
    @State private var titleStampVisible = false
    @State private var chainTitle: String = ""
    @State private var chainTitleAccent: Color = .brandCyan
    // Session Ascension Heat — üst üste kazanç bandı ("×3 ASCENDING"); nil = soğuk.
    @State private var heatBand: String? = nil
    // MVP / PERSONAL BEST (MLBB Dalga 3) — bu zincir tüm-zamanların skor rekorunu
    // kırdıysa true; settle vuruşunda "NEW PEAK · MVP" bandı gösterir. Yalnız gerçek
    // rekorda → nadir/anlamlı; her result başında sıfırlanır.
    @State private var isNewPeak: Bool = false
    /// Global combo high-water (in-memory) — HER yüzeyden (LFA Play + Activity/
    /// InstantComboView) rawCombo izlenir; chain-complete'te lfaPeakCombo'ya flush.
    fileprivate static var globalPeakWatch: Int = 0
    @State private var dropRowVisible = false

    // Dalga 7 fix (çakışma denetimi) — 3.2s auto-dismiss artık iptal
    // edilebilir: eski timer ESKİ result'ı yakalayıp YENİ modalı yarıda
    // kesiyordu (ikinci chain'in drop'u + reveal sinyali kayboluyordu).
    @State private var autoDismissWorkItem: DispatchWorkItem? = nil

    /// 10 motivational messages — sequential rotation. User brand metnindeki
    /// ana cümlelerin distilled hali (Plan §42.6). Counter sürekli artar,
    /// mesaj listesi modulo ile döner.
    /// Z-03 HÜKMÜ (2026-08-14): bu havuz [K] SINIFI — K4 kararının birebir
    /// kardeşi (koç havuzu EN-kanonik; kazanılmış ustanın sesi tek dilde,
    /// Localizable'a GİRMEZ). "Anahtarlansın" kalemi bu hükümle kapanır.
    private static let tryAgainMessages: [String] = [
        "Every attempt adds to the chain.",
        "700 attempts. 701 wins. The chain remembers all of them.",
        "617 days of trying transforms reality.",
        "Accumulate effort. Collect the pain.",
        "Lose or win — the answer is the same.",
        "Pain is the essence of the universe — collect it like gold.",
        "Mind set: try again, even if you win.",
        "Laser Focus Again. Always again.",
        "Never give up.",
        "The chain knows.",
        // The Reader öğretisi — sayma felsefesi (2026-07-17).
        // Bunlar KAZANILMIŞ ustanın sesidir ve BİLEREK çevrilmez
        // (`MantraVault.swift:43-49` mühürlü kararı: "kazanılan ve verilen aynı
        // dili paylaşmaz"). Bu satırlar [K] sınıfıdır.
        //
        // ⚠ MÜKERRER SÖKÜLDÜ (2026-08-12, Y-06'nın GERÇEK yeri):
        // Buradan `"Stop counting. Just attack. — The Reader"` çıkarıldı.
        // O cümle [K] DEĞİL — TABAN mantradır ve EN+TR lock-step çevrilidir
        // (`lfa.mantra.base`, `MantraVault.baseMantra`), çünkü yeni oyuncunun
        // İLK temasıdır. İki yerde birden yaşayınca TR cihazda aynı oturumda
        // aynı cümle iki dilde görünüyordu: dōjō'da "Saymayı bırak. Sadece
        // saldır.", Omegatsu sonucunda "Stop counting. Just attack."
        // Cümlenin evi taban mantradır; buradaki kopya bir sızıntıydı.
        //
        // NOT: planın Y-06 kalemi bu mükerrerin `LFAPlayView:418,422`'de
        // olduğunu söylüyordu — ORASI BAYAT. O satırlarda ham dize yok;
        // `dojoMantraText` zaten `AppLocale.t(...)` üzerinden kuruluyor.
        "If you count, you can't break your limits. — The Reader",
        "Counting builds walls. Fury breaks them. — The Reader",
        "Numbers are limits. You are not a number. — The Reader",
        "Don't measure the storm. Be the storm. — The Reader",
    ]

    /// Z-01 (2026-08-14) — TÖREN KAPISI. Bu host MainTabView kökünde HER
    /// ZAMAN mount ve `lfaStore`u observe ediyor: oyuncu vururken (30 APS'e
    /// kadar) her tap bu body'yi yeniden değerlendiriyordu ve tören BOŞTAYKEN
    /// bile tüm ağır ZStack (backdrop + flash + sweep + modal iskeleti)
    /// kuruluyordu — build-214 dersinin kalan yarısı. Kapı kapalıyken body
    /// boş Group'a düşer (değerlendirme ~bedava); onChange/onAppear zinciri
    /// Group'ta yaşadığı için combo izleme + probe + sunum tetikleri AYNEN.
    /// `dismissLinger` çıkış fade'ini (0.22s) korur: kapı, animasyon bitmeden
    /// kapanıp kareyi kesemez. Denetim kalemi "iki struct" tarif ediyordu;
    /// state+onChange bağı tek struct'ta kapı ile aynı kazanımı verir —
    /// tören davranışı bit-birebir (önce/sonra video: karne/w3/).
    private var ceremonyEngaged: Bool {
        lfaStore.omegatsuResult != nil || showOmegatsuResult || showItemDrop
            || dropItem != nil || tierFlashOpacity > 0 || mugetsuSweep > -0.95
            || dismissLinger
    }

    var body: some View {
        Group {
        if ceremonyEngaged {
        ZStack {
            // RDL §backdrop dim (2026-05-10) — modal "her şeyin üzerinde"
            // hissi: chain complete açıkken tab bar + activity bg dahil
            // tüm ekran karartılır, modal tek "aydınlık" eleman olur.
            // ignoresSafeArea: TabView tab bar'ını da kapsar. allowsHitTesting
            // kapalı: tap pass-through invariant korunur (modal allows
            // hit-testing yasağı line 471 ile aynı dilden).
            // Opacity-bound (showOmegatsuResult ? 0.45 : 0) — body'deki
            // withAnimation(.spring) entry + withAnimation(.easeOut) dismiss
            // ikisinde de yumuşak fade.
            // 2026-06-11 — Tap-to-dismiss (Blade & Soul animation cancel).
            // Backdrop modal görünürken hit-test alır; tap'le animation kesilir,
            // modal kapanır, drop popup (varsa) auto-dismiss yolunda olduğu
            // gibi sıraya girer. Modal kapalıyken hit-test off → tap zone
            // invariant'ı korunur.
            Color.black
                .opacity(showOmegatsuResult ? 0.45 : 0)
                .ignoresSafeArea()
                .allowsHitTesting(showOmegatsuResult)
                .onTapGesture {
                    if let r = lfaStore.omegatsuResult { completeDismiss(with: r) }
                }

            // Plan §41 — full-screen tier flash overlay. Sadece
            // Primal/Ancient için tetiklenir (tierFlashOpacity > 0).
            // Diğer tier'lar için tamamen invisible (zero render cost).
            if tierFlashOpacity > 0 {
                tierFlashColor
                    .opacity(tierFlashOpacity)
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
                    .blendMode(.screen)
            }

            // MUGETSU signature stroke — zirvenin doktrin renginde tam-ekran çapraz
            // süpürmesi (imza darbesi). Tek atış, plusLighter, hit-test kapalı.
            if mugetsuSweep > -0.95 {
                LinearGradient(
                    colors: [.clear, chainTitleAccent.opacity(0.55), .clear],
                    startPoint: UnitPoint(x: mugetsuSweep - 0.4, y: 1),
                    endPoint: UnitPoint(x: mugetsuSweep + 0.4, y: 0)
                )
                .ignoresSafeArea()
                .blendMode(.plusLighter)
                .allowsHitTesting(false)
            }

            if showOmegatsuResult, let result = lfaStore.omegatsuResult {
                // RDL §Image+TextSheet parity — modal arkasında tek katman
                // tier-color glow halo. Modal genişliği ~320pt; halo
                // 420pt + blur(40) ile modal kabuğunun dışına taşan tier
                // aura oluşturur (220pt + blur 32 modal opaque bg'sinin
                // içinde gizli kalıyordu). Modal'dan önce render → Z-axis'te
                // arkada. allowsHitTesting yasak (tap pass-through invariant
                // korunur).
                Circle()
                    .fill(tierColor(result.dropTier))
                    .frame(width: normalize(420), height: normalize(420))
                    .blur(radius: 40)
                    .opacity(haloOpacity)
                    .allowsHitTesting(false)

                omegatsuResultOverlay(result)
                    .transition(
                        .scale(scale: 0.94)
                        .combined(with: .opacity)
                    )
                    .onTapGesture { completeDismiss(with: result) }
                    .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun
            }

            if showItemDrop, let drop = dropItem {
                ItemDropPopup(
                    dropType: DropType.from(tier: dropTier),
                    itemName: drop.itemName,
                    itemCode: drop.itemCode,
                    tier: dropTier,
                    // Set şeridinin girdisi — gerekçe `ItemDropPopup.ownedCodes`.
                    ownedCodes: Set(userVM.userItems.filter { $0.quantity > 0 }.map(\.itemCode)),
                    onDismiss: {
                        SFXManager.shared.play(.dismiss, haptic: .light)
                        withAnimation(.easeOut(duration: 0.22)) {
                            showItemDrop = false
                        }
                        dropItem = nil
                        CelebrationExclusion.dropPopupActive = false
                    },
                    // B1 — ZİNCİRİN İLK HALKASI (2026-08-18): drop → envanter.
                    // Popup'ın köprü satırı artık bir KAPI; buraya kadar
                    // oyuncu item kazanıp "ne yapacağım" sorusuyla baş başa
                    // kalıyordu (`LFAPlayView`in push sayısı SIFIR).
                    //
                    // ⚠ ROUTER BURAYA ENJEKTE EDİLMEDİ ve bu bilinçli: bu
                    // host `MainTabView` KÖKÜNDE mount ve köke yeni reaktif
                    // kaynak eklemek YASAK (AttributeGraph / cihaz donması
                    // dersi, 8 ayrı yerde yazılı). Kanonik emsal
                    // `AchievementCelebrationOverlay`: host `NotificationCenter`
                    // post eder, `MainTabView` route eder — router'ı ZATEN
                    // observe ettiği için yeni observation doğmaz.
                    //
                    // Popup kendi `dismissNow()`unu ÖNCE çağırıyor, sinyal
                    // SONRA gider — exclusion gate temiz kapanır.
                    onOpenInventory: {
                        NotificationCenter.default.post(name: .dropOpenInventory, object: nil)
                    }
                )
                .zIndex(100)
            }
        }
        // 15.4 · VoiceOver kaçış (iki parmak Z): arka plana dokunmanın erişilebilir ikizi
        .accessibilityAction(.escape) { if let r = lfaStore.omegatsuResult { completeDismiss(with: r) } }
        }
        }
        // Denetim fix (HIGH, build 206) — lfaPeakCombo'nun tek yazarı
        // LFAPlayView.onDisappear'dı: Activity'de (InstantComboView) oynayan
        // oyuncuda süresiz 0 kalır → PathLedger PEAK COMBO / Investiture journey /
        // caravan sensei hepsi boş. Bu host HER ZAMAN mount + lfaStore'u ZATEN
        // observe ediyor → global high-water burada izlenir (in-memory, per-tap
        // DİSK YAZIMI YOK) ve chain-complete'te (nadir) flush edilir.
        .onChange(of: lfaStore.rawCombo) { _, v in
            let n = Int(v) ?? 0
            if n > Self.globalPeakWatch { Self.globalPeakWatch = n }
        }
        #if DEBUG
        // `-uiProbe dropnow` (2026-08-18) — B1'in KANIT KARESİ kapısı.
        // Drop popup'ı yalnız gerçek bir Omegatsu düşüşünde doğuyor; onu
        // simülatörde beklemek kareyi imkânsız kılıyordu, kanıtsız iniş de
        // "indi" sayılmaz. Bu blok sahneyi GERÇEK yolundan kurar: aynı
        // state, aynı spring, aynı exclusion bayrağı, aynı ses.
        // Release'e derlenmez → sıfır sürüm maliyeti.
        .onReceive(NotificationCenter.default.publisher(for: .debugStageItemDrop)) { _ in
            self.dropItem = LFADropInfo(
                itemName: "Keyboard",
                itemCode: "KEYBOARD",
                imageUrl: "",
                level: 6,
                tierDisplay: "Ancient"
            )
            self.dropTier = TierDisplayInfo.from(internalLevel: 6).tier
            CelebrationExclusion.dropPopupActive = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
                SFXManager.shared.play(.combo, haptic: .selectionChange)
                withAnimation(.spring(response: 0.45, dampingFraction: 0.72)) {
                    self.showItemDrop = true
                }
            }
        }
        #endif
        // MAĞAZA SAYFASI ÇEKİM ROTASI (2026-08-12, DEBUG-only).
        //
        // `screenshot-captions.md` #3 karesi ("P1X is never sold.") bu töreni
        // istiyor. Tören sunucudan gelen bir chain-complete mesajıyla doğuyor
        // ve otomasyonla kurulamıyor. `forgetut` emsali: probe, AÇTIĞI EKRANIN
        // İÇİNDE yaşar — MainTabView kökünde `lfaStore` BİLEREK observe
        // edilmiyor (build 214 AttributeGraph kuralı), oradan kurulamazdı.
        //
        // NE YAPAR, NE YAPMAZ — çekim sırasında ÖLÇÜLDÜ, tahmin değil:
        //  · Sunucuya hiçbir şey gitmez, hiçbir P1X/Gold/item grant edilmez,
        //    hiçbir skor yazılmaz. Release'e derlenmez.
        //  · AMA sahne masum değil: `omegatsuResult` set edilince aşağıdaki
        //    `onChange` zinciri de koşar — `MantraVault.registerOmegatsuCompletion()`
        //    yerel sayacı ilerletir ve achievement recompute tetiklenir.
        //    İlk çekimde bunun sonucu görüldü: kadraja Omegatsu sonucu yerine
        //    bir achievement kutlaması ("Repetition Master") girdi.
        //    Bu yüzden probe YALNIZ çekim cihazında kullanılır; oyuncu
        //    verisinin tutulduğu bir profilde koşturulmaz.
        // Sayılar gerçek: Omegatsu eşiği 1.000.000 (`lfa.service.ts:23`).
        #if DEBUG
        .onAppear {
            let args = ProcessInfo.processInfo.arguments
            guard let ix = args.firstIndex(of: "-uiProbe"),
                  args.indices.contains(ix + 1),
                  lfaStore.omegatsuResult == nil
            else { return }
            switch args[ix + 1] {
            case "omegatsu":
                probeOmegatsuWhenQuiet(attempt: 0)
            case "omegatsunow":
                // W3 KANIT VARYANTI (2026-08-14, DEBUG-only) — sessizlik
                // kapısını BEKLEMEZ: tören önce/sonra VİDEO kanıtı
                // deterministik olsun diye 3 sn'de sahneler. quiet-bekleyen
                // probe LFA'da dōjō/mantra yüzünden 30 sn tavanına dayanıp
                // vazgeçebiliyordu (DURUM.md dersi). Tören koduna dokunmaz.
                DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                    guard lfaStore.omegatsuResult == nil else { return }
                    stageProbeResult()
                }
            case "omegatsuflagged", "omegatsuflaggedpace":
                // AC-1 KANIT VARYANTI — sayılmayan koşu + SEBEP satırı.
                // Gerçek oyunda bu hâl ancak anti-cheat tetiklenince doğar;
                // kasten üretmek imkânsız, o yüzden kanıt karesinin tek yolu
                // bu. `pace` ve `cadence` AYRI: iki metin de ayrı ayrı
                // görülmeli, biri diğerinin yerine kanıt sayılamaz
                // ([[feedback_ikiz_ekran]]).
                DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                    guard lfaStore.omegatsuResult == nil else { return }
                    stageProbeResult(sebep: "PACE")
                }
            case "omegatsuflaggedcadence":
                DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                    guard lfaStore.omegatsuResult == nil else { return }
                    stageProbeResult(sebep: "CADENCE")
                }
            default:
                break
            }
        }
        #endif
        .onChange(of: lfaStore.omegatsuResult) { _, result in
            guard let result else { return }
            // Global peak flush — chain tamamlandı (nadir an, disk yazımı güvenli).
            if Self.globalPeakWatch > UserDefaults.standard.integer(forKey: "lfaPeakCombo") {
                UserDefaults.standard.set(Self.globalPeakWatch, forKey: "lfaPeakCombo")
            }
            isNewPeak = false  // her yeni result — settle'da gerçek rekorda set edilir.

            // Plan §41 — tier-specific celebration intensity. Eski binary
            // (rare/normal) yerine 5 tier ayrı feedback. Primal/Ancient için
            // ayrıca full-screen flash overlay tetiklenir.
            playTierCelebration(tier: result.dropTier)

            // Plan §42 — Try Again counter advance + message rotation.
            // Counter UserDefaults'tan +1, mesaj sequential rotation.
            // Chain Complete pop-up İÇİNDE Try Again katmanı render eder.
            advanceTryAgainState()

            // B4 Mantra sistemi — Omegatsu tamamlama milestone sayacı
            // (10/25'te yeni mantra AÇILIR; asla satılmaz, yalnız kazanılır).
            MantraVault.registerOmegatsuCompletion()

            // Plan §42 — Tier-Normal/Basic veya drop-yok için ek SFX katmanı.
            // Rare drop'larda tier celebration zaten cinema-grade, Try Again
            // ek burst yok (overkill önle). Normal/Basic'te yumuşak iki
            // aşamalı: T+0.5 .combo+selection, T+0.85 .tap+light.
            let isRareTier = ["Primal", "Ancient", "Paragon"].contains(result.dropTier)
            if !isRareTier {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.50) {
                    guard showOmegatsuResult else { return }
                    SFXManager.shared.play(.combo, haptic: .selectionChange)
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.85) {
                    guard showOmegatsuResult else { return }
                    SFXManager.shared.play(.tap, haptic: .light)
                }
            }

            withAnimation(.spring(response: 0.4, dampingFraction: 0.78)) {
                showOmegatsuResult = true
            }

            // RDL §Image+TextSheet parity — modal entry ile glow halo +
            // hairline accent tetikle. Halo: 0.18s delay (tier flash bitsin
            // ilk, sonra halo açılsın → sequential layering, audit faz 1.4)
            // → popSpring peak (0.70) → 0.55s sonra sustained baseline (0.22).
            // Hairline: 0.30s delay + slowReveal 0.45s easeOut.
            haloOpacity = 0
            withAnimation(.spring(response: 0.35, dampingFraction: 0.70).delay(0.18)) {
                haloOpacity = 0.70
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.55) {
                withAnimation(.easeOut(duration: 0.55)) {
                    haloOpacity = 0.22
                }
            }

            // Plan §42 — Try Again animation zinciri pop-up entry ile.
            // Hero bouncy spring overshoot + counter reveal flicker + glow
            // pulse sustained inhale/exhale. Chain ring infinite rotation.
            startTryAgainAnimations(result)

            // Plan §29.2 first-streak celebration trigger: only fires when
            // the player's currentStreak == 1 AND we haven't celebrated
            // before on this device.
            if let streak = result.currentStreak, streak == 1, !firstStreakEverShown {
                firstStreakEverShown = true
                withAnimation(.spring(response: 0.5, dampingFraction: 0.6)) {
                    celebrateFirstStreak = true
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.6) {
                    withAnimation(.easeOut(duration: 0.3)) {
                        celebrateFirstStreak = false
                    }
                }
            }

            // Plan §29.4 retention hook — reschedule the 22 h streak reminder
            // local notification on every chain that advances the streak.
            // Also persist the chain timestamp so MainTabView can show the
            // "!" badge on the Streak tab when today's chain is missing.
            // Reminder gated by user toggle (NotificationsSettingsView →
            // Game Reminders). Defaults to enabled when the flag is unset.
            if let streak = result.currentStreak, streak > 0 {
                let remindersEnabled =
                    (UserDefaults.standard.object(forKey: "lfaStreakRemindersEnabled") as? Bool) ?? true
                if remindersEnabled {
                    // Order-variant copy YALNIZ canlı standings gerçek yakın
                    // settlement + gerçekten yakın yarış bildirdiğinde; aksi
                    // halde nil → kanonik streak reminder aynen kalır.
                    let convergenceOverride = OrdersViewModel.shared
                        .convergenceReminderOverride(fireInSeconds: 22 * 60 * 60)
                    LFAStreakReminderScheduler.schedule(orderOverride: convergenceOverride)
                }
                UserDefaults.standard.set(Date().timeIntervalSince1970, forKey: "lfaLastChainTs")
                UserDefaults.standard.set(streak, forKey: "lfaLastChainStreak")
            }

            // Backend cache refresh — chain count + streak için
            signalVM.fetchSignalProgress()

            // Z-02 (2026-08-14, onaylı plan AN-1) — 3,2 sn auto-dismiss ÖLDÜ.
            // Tören artık kendi kendini kapatmaz: çıkış tetikleyicisi
            // OYUNCUNUN dokunuşudur (tap-to-dismiss zaten vardı ve tek yol
            // oldu). Kartın altındaki "The chamber is still open." satırı bu
            // sözleşmenin görünür yüzü. Ayrıca eski timer, fazın kendisiyle
            // (3,7 sn) yarışan ikinci bir saatti — o yarış da bitti.
            autoDismissWorkItem?.cancel()
            autoDismissWorkItem = nil
        }
    }

    // MARK: - Tap-to-dismiss (Blade & Soul animation cancel)
    //
    // 2026-06-11 — Auto-dismiss (asyncAfter +3.2s) ve manuel tap aynı
    // helper'ı çağırır. `showOmegatsuResult` guard'ı geç-fire asyncAfter'ın
    // ikinci kez state mutate etmesini engeller (ghost double-present).
    // Animation lifecycle: hairlineWidth + haloOpacity reset zorunlu —
    // sonraki chain temiz başlangıçtan animate olur.
    #if DEBUG
    /// MAĞAZA SAYFASI ÇEKİMİ — Omegatsu sonucu sahnesi (yalnız DEBUG).
    ///
    /// Sabit gecikme İŞE YARAMADI: her hesabın otomatik-tören kuyruğu
    /// (Daily Return · Set Complete · achievement) sahneyi örtüyordu.
    /// `presentEarlySupporterPop`'un bekleme disiplini birebir uygulanır —
    /// sakin olana kadar bekle, 30 sn tavanla vazgeç.
    private func probeOmegatsuWhenQuiet(attempt: Int) {
        guard attempt < 40, lfaStore.omegatsuResult == nil else { return }
        guard CelebrationExclusion.quietForAutoPresent else {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.75) {
                probeOmegatsuWhenQuiet(attempt: attempt + 1)
            }
            return
        }
        stageProbeResult()
    }

    /// Sahneleme gövdesi — quiet-probe da `omegatsunow` da bunu çağırır.
    ///
    /// ⚠ `sebep` parametresi AC-1 ile geldi ve varsayılanı `nil`: normal
    /// nöbet SAYILAN koşuyu sahneler, yani varsayılan davranış değişmedi.
    /// `-uiProbe omegatsuflagged` ise sayılmayan hâli kurar — çünkü o satır
    /// gerçek oyunda ancak anti-cheat tetiklendiğinde doğar ve onu kasten
    /// üretmek **imkânsızdır**. Kanıt karesi olmadan "eklendi" bir iddiadır
    /// ([[feedback_nobet_sadakati]]: nöbet gerçek oyuncunun GÖRDÜĞÜ hâli
    /// üretmelidir).
    private func stageProbeResult(sebep: String? = nil) {
        lfaStore.omegatsuResult = LFAOmegatsuResult(
            score: "1000000",
            displayScore: "1,000,000",
            peakAPS: "14",
            dropTier: "ANCIENT",
            drop: nil,
            currentStreak: 12,
            currentChainCount: 3,
            dailyP1xReward: "0",
            isFirstChainOfDay: false,
            // DEBUG önizleme: sebep verilmediyse SAYILAN koşu.
            ranked: sebep == nil,
            rankedReason: sebep
        )
    }
    #endif

    private func completeDismiss(with result: LFAOmegatsuResult) {
        // Dalga 7 — kimlik kontrolü (kemer+askı): bayat çağrı yeni sunumu
        // kapatamaz; yeni drop'un popup'ı yutulamaz.
        guard showOmegatsuResult, lfaStore.omegatsuResult == result else { return }
        autoDismissWorkItem?.cancel()
        autoDismissWorkItem = nil
        // Z-01 — kapı, çıkış animasyonu (0.22s) bitmeden kapanmasın.
        dismissLinger = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { dismissLinger = false }
        SFXManager.shared.play(.dismiss, haptic: .light)
        withAnimation(.easeOut(duration: 0.22)) {
            showOmegatsuResult = false
        }
        haloOpacity = 0
        lfaStore.omegatsuResult = nil
        // Drop'un terminal'de Owned olarak görünmesi + GOLD karşılığı
        // satılabilmesi için inventory + pair cache'i tazele.
        userVM.refreshAfterAction()
        signalVM.fetchSignalProgress()
        marketplaceVM.getPairs()

        if let drop = result.drop {
            let tier = TierDisplayInfo.from(internalLevel: drop.level).tier
            self.dropItem = drop
            self.dropTier = tier
            // Dalga 7 fix — popup penceresi exclusion'a kayıtlı: sinyal
            // ANINDA set (0.18s boşlukta bile sahne sızamaz).
            CelebrationExclusion.dropPopupActive = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
                SFXManager.shared.play(.combo, haptic: .selectionChange)
                withAnimation(.spring(response: 0.45, dampingFraction: 0.72)) {
                    self.showItemDrop = true
                }
            }
        }

        // Ryu Etkisi — celebration-anchored reveal sinyali. Yalnız
        // Primal/Ancient zirvelerinde: yeni hat tanıtımı en yüksek duygu
        // anına demirlenir. Sunum kararı IdentityRevealHost'ta (gecikme +
        // imperatif gate'ler); burada yalnız sinyal.
        if ["Primal", "Ancient"].contains(result.dropTier) {
            NotificationCenter.default.post(name: .identityRevealCandidate, object: nil)
        }

        // MİSAFİR S8 — tören adayı sinyali (B8: AchievementCTA'ya case
        // EKLENMEZ; NotificationCenter deseni). Her Omegatsu kapanışında
        // ucuz sinyal; hak kararının TAMAMI sunucuda + host'ta (isimlenmiş
        // oyuncuda GET hasNamed:true → host hiç sunmaz). LFA tap gesture'ına
        // / animasyonuna hiçbir şey eklenmedi.
        NotificationCenter.default.post(name: .identityClaimCandidate, object: nil)
    }

    // MARK: - Result Overlay (minimalist refined)

    private func omegatsuResultOverlay(_ result: LFAOmegatsuResult) -> some View {
        let tierAccent = tierColor(result.dropTier)
        let intensity = frameIntensity(result.dropTier)

        return VStack(spacing: 0) {
            // MARK: Tier indicator strip — single hairline at top.
            // 2026-05-08 — Scan-sweep scaleX entry kaldırıldı, statik
            // (iPhone-native minimalist).
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [tierAccent.opacity(0.0), tierAccent, tierAccent.opacity(0.0)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(height: 1.5)
                .frame(maxWidth: normalizeWidth(180))

            VStack(spacing: normalizeHeight(20)) {
                // MARK: Tier label + chain # (compact header)
                VStack(spacing: normalizeHeight(6)) {
                    HStack(spacing: normalizeWidth(8)) {
                        Circle()
                            .fill(tierAccent)
                            .frame(width: normalize(6), height: normalize(6))
                        Text(result.dropTier.uppercased())
                            .font(.inter(normalize(11), weight: .black))
                            .foregroundStyle(tierAccent)
                            .tracking(2.5)
                    }

                    Text("CHAIN COMPLETE")
                        .font(.inter(normalize(22), weight: .black))
                        .foregroundStyle(.colorTextDark)
                        .tracking(1)

                    // 🔴 SESSİZ CEZA BİTTİ (2026-08-21) — turnusol T4 DÜRÜST.
                    //
                    // Sunucu bir koşuyu işaretlediğinde skor sıralamaya
                    // eklenmiyor ve streak ilerlemiyor; drop ve ödül devam
                    // ediyor. Bugüne dek oyuncuya ulaşan TEK BİR işaret yoktu
                    // ve "sıralamada neden yokum" sorusunun cevabı hiçbir
                    // ekranda değildi. Prod ölçümü: işaretli oyuncu **1**.
                    //
                    // ⚠ `ranked == false` KONTROLÜ, `!= true` DEĞİL: eski
                    // sunucu alanı göndermez (nil) ve nil "bilinmiyor"dur.
                    // Bilinmeyeni ceza gibi göstermek, kapatılan sessizliğin
                    // aynası olurdu — yalnız KESİN bilgi konuşur.
                    //
                    // ⚠ TÖRENE DOKUNULMADI: zamanlama, spring, ses, ölçek
                    // aynen. Eklenen tek şey bir satır METİN.
                    if result.ranked == false {
                        Text(AppLocale.t("lfa.run.notRanked"))
                            .font(.system(size: normalize(9), weight: .bold, design: .monospaced))
                            .foregroundStyle(Color.brandMuted)
                            .tracking(1.5)
                            .multilineTextAlignment(.center)
                            .padding(.top, normalizeHeight(4))
                            .allowsHitTesting(false)

                        // 🔴 AC-1 · SEBEP — *"sebebini açıkla bana neden did
                        // not count?"* (The Reader, İKİ KEZ sordu).
                        //
                        // Üstteki satır bir yıl boyunca NE olduğunu söyledi,
                        // NEDEN'i söylemedi. Ve ben o soruya bir HİPOTEZLE
                        // cevap verdim — Reader *"emin misin?"* diye sordu ve
                        // **emin değildim**. Sebep o gün sistemde YOKTU;
                        // artık var ve buraya kadar geliyor.
                        //
                        // ⚠ DİL "NE OLDUĞU" DEĞİL "NE YAPMAN GEREKTİĞİ"
                        // üzerine kurulu — bir eşiği ya da ölçüyü ifşa etmek
                        // kapıyı atlatılabilir kılar. Ve ceza artık kalıcı
                        // değil: temiz bir koşu işareti düşürüyor, o yüzden
                        // metin bir SUÇLAMA değil bir YOL gösteriyor.
                        //
                        // ⚠ BİLİNMEYEN KOD SESSİZCE YUTULUR: sunucu yarın
                        // üçüncü bir kod eklerse bu build çökmez, satırı
                        // çizmez. Eski istemciyi yeni bir kodun rehinesi
                        // yapmak, sözleşmenin en pahalı kusurudur.
                        if let sebep = result.rankedReason,
                           sebep == "PACE" || sebep == "CADENCE" {
                            // 🔴 `fixedSize` + `lineLimit(nil)` ZORUNLU — VE
                            // BUNU KANIT KARESİ ÖĞRETTİ (2026-08-31).
                            //
                            // İlk yazımda yalnız `multilineTextAlignment`
                            // vardı ve kare şunu gösterdi:
                            //   "Tempo elin tutabileceğinin ötesine geçti.
                            //    Kendi h…"
                            // Cümle TEK SATIRA sıkışıp KESİLİYORDU — yani
                            // sebebi söylemek için yazılan satır, sebebin
                            // yarısını yutuyordu. Kod doğruydu, LAYOUT yanlış.
                            //
                            // 🪞 Ve bu, kare olmasa GÖRÜLMEZDİ: 10 test ve 6
                            // mutasyon "sebep yükte var mı"yı çiviliyor,
                            // hiçbiri "ekranda OKUNUYOR mu"yu ölçemez.
                            // *Rapor metin değil GÖRÜNTÜDÜR* — bu satır o
                            // yasanın bedelini bir kez daha ödetti
                            // ([[feedback_nobet_sadakati]]).
                            Text(AppLocale.t("lfa.run.notRanked.\(sebep)"))
                                .font(.system(size: normalize(8), weight: .medium, design: .monospaced))
                                .foregroundStyle(Color.brandMuted.opacity(0.7))
                                .tracking(1.0)
                                .multilineTextAlignment(.center)
                                .lineLimit(nil)
                                .fixedSize(horizontal: false, vertical: true)
                                .padding(.horizontal, normalizeWidth(24))
                                .padding(.top, normalizeHeight(2))
                                .allowsHitTesting(false)
                        }
                    }

                    // Chain count duplicate header'dan kaldırıldı — Try Again
                    // band'da `chain #N` capsule olarak tek yerde gösterilir.
                    // UI senkron tek source: resolvedChainCount() helper.
                }
                .padding(.top, normalizeHeight(20))

                // Plan §42 — Try Again brand katmanı (Chain Complete'in
                // İÇİNE entegre). 8 chain link orbital ring + sustained
                // cyan glow pulse + bouncy "TRY AGAIN" hero + rotating
                // motivational message + lifetime attempts counter +
                // "LASER FOCUS AGAIN" tagline footer. Header'dan sonra,
                // stats'tan önce — kart hiyerarşisinin ortasında.
                tryAgainBand
                    .padding(.top, normalizeHeight(2))

                // Plan §29.2 — first-ever-streak celebration capsule.
                // Renders only on the very first streak == 1 result on this
                // device (firstStreakEverShown @AppStorage flag), then never.
                if celebrateFirstStreak {
                    HStack(spacing: normalizeWidth(8)) {
                        Image(systemName: "flame.fill")
                            .font(.system(size: normalize(13), weight: .bold))
                            .foregroundStyle(Color.brandAmber)
                            .shadow(color: Color.brandAmber.opacity(0.6), radius: 8)
                        // GEREK-0283 (2026-08-20) — DOĞRULANAMAYAN İDDİA KALDIRILDI.
                        // Eski metin "FIRST STREAK!" idi: uygulamanın BİLEMEYECEĞİ
                        // bir üstünlük iddiası. Tetikleyici sunucunun `currentStreak
                        // == 1`i + cihaz-yerel tek-atış bayrağı; üçüncü zincirini
                        // kuran ve uygulamayı silip kurmuş bir oyuncu "İLK" ibaresini
                        // yanlış olarak okur. `DAY ONE` ise HER KOŞULDA doğrudur —
                        // streak fiilen 1'dir. Deponun kendi kanonik dili
                        // (`streak.phase.dayOne` · StreakHubView "BEGIN THE CHAIN").
                        // ZeroLaw glifi olduğu için [K] — iki dilde de EN kalır;
                        // altındaki betimleyici satır [Ç] ve artık çevrili.
                        // ⚠ Tören zamanlaması/spring/ölçek/ses AYNEN — yalnız metin.
                        Text(verbatim: "DAY ONE")
                            .font(.inter(normalize(11), weight: .black))
                            .foregroundStyle(.colorTextDark)
                            .tracking(2)
                        Text(AppLocale.t("streak.first.keepAlive"))
                            .font(.inter(normalize(10), weight: .medium))
                            .foregroundStyle(.colorTextDark.opacity(0.6))
                    }
                    .padding(.horizontal, normalizeWidth(14))
                    .padding(.vertical, normalizeHeight(8))
                    .background(
                        Capsule()
                            .fill(Color.brandAmber.opacity(0.12))
                            .overlay(
                                Capsule()
                                    .strokeBorder(Color.brandAmber.opacity(0.4), lineWidth: 0.5)
                            )
                    )
                    .transition(.scale.combined(with: .opacity))
                }

                // MARK: Stats row — monospaced, generous spacing.
                // SCORE & PEAK APS are driven by Animatable count-up (0→final
                // over 0.7s easeOut at T+0.35). STREAK is a day count, not a
                // running tally — count-up metaphor would read as life rolling
                // away, so it stays static. If a backend value can't be parsed
                // numerically we fall back to verbatim string (no animation).
                VStack(spacing: normalizeHeight(8)) {
                    HStack(spacing: 0) {
                        // P2 — kolonlar sırayla iner (Diablo defter dili).
                        Group {
                            if parsedStatNumber(result.displayScore) != nil {
                                animatedStatColumn(
                                    label: AppLocale.t("lfa.omegatsu.stat.score"),
                                    value: scoreDisplay,
                                    formatter: formatScoreNumber,
                                    accent: .colorTextDark
                                )
                            } else {
                                statColumn(
                                    label: AppLocale.t("lfa.omegatsu.stat.score"),
                                    value: result.displayScore,
                                    accent: .colorTextDark
                                )
                            }
                        }
                        .opacity(scoreColOpacity)
                        statDivider
                            .opacity(apsColOpacity)
                        Group {
                            if parsedStatNumber(result.peakAPS) != nil {
                                animatedStatColumn(
                                    label: AppLocale.t("lfa.omegatsu.stat.peakAps"),
                                    value: apsDisplay,
                                    formatter: formatAPSNumber,
                                    accent: Color.tierAncient
                                )
                            } else {
                                statColumn(
                                    label: AppLocale.t("lfa.omegatsu.stat.peakAps"),
                                    value: result.peakAPS,
                                    accent: Color.tierAncient
                                )
                            }
                        }
                        .opacity(apsColOpacity)
                        if let streak = result.currentStreak, streak > 0 {
                            statDivider
                                .opacity(streakColOpacity)
                            statColumn(
                                label: "STREAK",
                                value: "\(streak)d",
                                accent: Color.brandAmber
                            )
                            .opacity(streakColOpacity)
                        }
                    }

                    // Settle mührü — count-up bitişinde doğan DİNAMİK underline
                    // (sökülen statik başlık-altı hairline'ın yerine; yalnız
                    // kazanç mühürlenirken görünür).
                    Rectangle()
                        .fill(tierAccent)
                        .frame(width: normalizeWidth(120), height: 1)
                        .scaleEffect(x: settleScaleX, anchor: .center)
                        .opacity(settleScaleX > 0 ? 0.55 : 0)

                    // Unvan damgası — doktrin tonunda skor bandı copy'si.
                    if titleStampVisible {
                        Text(chainTitle)
                            .font(.system(size: normalize(11), weight: .black, design: .monospaced))
                            .foregroundStyle(chainTitleAccent)
                            .tracking(3)
                            .transition(.scale(scale: 1.3).combined(with: .opacity))
                    }

                    // MVP / PERSONAL BEST (MLBB Dalga 3) — bu zincir tüm-zamanların
                    // skor rekoruysa taçlandır. Yalnız GERÇEK rekorda → nadir/anlamlı;
                    // brandGold DEĞİL (5/5-only kanon) → tier accent'i.
                    if titleStampVisible, isNewPeak {
                        // Denetim fix (build 206) — 9pt fısıltıydı (heat band ile aynı,
                        // MVP anı ayrışmıyordu); nadir gerçek-rekor anı GÖRÜNÜR taçlanır.
                        Text(AppLocale.t("lfa.omegatsu.newPeak"))
                            .font(.system(size: normalize(13), weight: .black, design: .monospaced))
                            .foregroundStyle(chainTitleAccent)
                            .tracking(3)
                            .shadow(color: chainTitleAccent.opacity(0.8), radius: normalize(9))
                            .padding(.horizontal, normalizeWidth(10))
                            .padding(.vertical, normalizeHeight(3))
                            .background(
                                Capsule().strokeBorder(chainTitleAccent.opacity(0.55), lineWidth: 1)
                            )
                            .transition(.scale(scale: 1.35).combined(with: .opacity))
                            .padding(.top, normalizeHeight(4))
                    }

                    // Session Ascension Heat — üst üste kazanç merdiveni. 1. zincirle
                    // 12.-üst-üste apayrı ekranlar (MOBA multi-kill "on fire" hissi).
                    if titleStampVisible, let heatBand {
                        Text(heatBand)
                            .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                            .foregroundStyle(chainTitleAccent)
                            .tracking(2)
                            .padding(.horizontal, normalizeWidth(9))
                            .padding(.vertical, normalizeHeight(3))
                            .background(
                                Capsule().fill(chainTitleAccent.opacity(0.14))
                                    .overlay(Capsule().strokeBorder(chainTitleAccent.opacity(0.45), lineWidth: 0.8))
                            )
                            .shadow(color: chainTitleAccent.opacity(0.5), radius: normalize(6))
                            .transition(.scale(scale: 1.25).combined(with: .opacity))
                            .padding(.top, normalizeHeight(3))
                    }
                    // MARK: 🥇 TME — OTURUŞ SONU ADLANDIRMASI + DURUŞ ŞERİDİ
                    //
                    // V5 §769 isimlendirme yerlerini adıyla veriyor: *"oturuş
                    // sonu → `LFAOmegatsuResultHost` modalı + ark şeridi"*.
                    // §952 de ne EKLENECEĞİNİ: *"`namingLine` + ark şeridi"*.
                    // Bugüne kadar HİÇBİRİ yoktu: TME'nin tören anı boştu ve
                    // oyuncu zihnini eğitirken hiçbir şey hissetmiyordu.
                    //
                    // ⚠ ZAMANLAMAYA DOKUNULMADI. Bu blok kendi `withAnimation`ını,
                    // `asyncAfter`ını, spring'ini KURMAZ — mevcut
                    // `titleStampVisible` fazına biner. Dosyanın altı kez yazdığı
                    // yasak budur ve ihlal edilmedi.
                    //
                    // ⚠ YENİ KAYNAK YOK. Değerler `@AppStorage` köprüsünden gelir
                    // (`TrueMindViewModel` yazar) — host'a `@EnvironmentObject`
                    // sokmak bu deponun kayıtlı AttributeGraph/donma sınıfını
                    // yeniden açardı (dosya başlığı: *"kaynak eklemek YASAK"*).
                    //
                    // ⚠ GÜNDE EN FAZLA BİR (§1042): satır gösterilince günü
                    // işaretler ve aynı gün bir daha konuşmaz. *"Teselli tekrar
                    // edilirse teselli olmaz"* kuralının kardeşi.
                    if titleStampVisible, tmeAdlandirmaGorunur {
                        VStack(spacing: normalizeHeight(3)) {
                            // 🔴 DURUŞ ŞERİDİ — `standRun` RAKAM OLARAK BASILMAZ
                            // (§7), daima ŞEKİL. `lifetime == 0` iken şerit HİÇ
                            // doğmaz: kalıcı karanlık bir pip ayna değil,
                            // erişilemez bir hedeftir (§6b.9).
                            // 🥇 MAKRO ARK — oturuşun ŞEKLİ (V5 §769'un "ark
                            // şeridi"). Duruş şeridinin ÜSTÜNDE: ark oturuşun
                            // NASIL gittiğini, pip şeridi KAÇ KEZ durduğunu
                            // söyler — biri tempo, diğeri sebat.
                            // ⚠ Faz rakam olarak BASILMAZ; dolu çentik sayısı
                            // olarak görünür (§7 · Kural 6 "SAYMA YOK").
                            Text(verbatim: TrueMind.standArc(
                                phase: tmeArkFazi,
                                notchCount: tmeArkCentik
                            ))
                            .font(.system(size: normalize(11), weight: .semibold, design: .monospaced))
                            .tracking(1.2)
                            .foregroundStyle(chainTitleAccent.opacity(0.85))

                            if tmeStandLifetime >= 1 {
                                Text(verbatim: TrueMind.sittingPips(
                                    reached: tmeStandRun,
                                    target: max(tmeStandRun, 1)
                                ))
                                .font(.system(size: normalize(10), weight: .semibold, design: .monospaced))
                                .foregroundStyle(chainTitleAccent.opacity(0.75))
                            }
                            Text(verbatim: tmeNamingLine)
                                .font(.system(size: normalize(10), weight: .medium, design: .monospaced))
                                .tracking(0.4)
                                .foregroundStyle(.colorTextDark.opacity(0.6))
                                .multilineTextAlignment(.center)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(.top, normalizeHeight(5))
                        .padding(.horizontal, normalizeWidth(10))
                        .onAppear { tmeGorulenGun = tmeGunKey }
                    }
                }
                .padding(.horizontal, normalizeWidth(16))

                // MARK: Daily streak bonus pill
                if result.isFirstChainOfDay,
                   let reward = result.dailyP1xReward,
                   reward != "0",
                   let rewardNum = Double(reward), rewardNum > 0 {
                    HStack(spacing: normalizeWidth(6)) {
                        Image(systemName: "sparkle")
                            .font(.system(size: normalize(10), weight: .semibold))
                            .foregroundStyle(Color.brandCyan)
                        Text("daily streak bonus")
                            .font(.inter(normalize(10), weight: .medium))
                            .foregroundStyle(.colorTextDark.opacity(0.55))
                            .tracking(0.5)
                        Text("+\(formatP1xReward(rewardNum)) P1X")
                            .font(.system(size: normalize(11), weight: .bold, design: .monospaced))
                            .foregroundStyle(Color.brandCyan)
                    }
                    .padding(.horizontal, normalizeWidth(12))
                    .padding(.vertical, normalizeHeight(6))
                    .brandChipBackground(accent: Color.brandCyan)
                }

                // MARK: Item drop card — hairline accent, compact.
                // Accent strip moved from inside the HStack to a background
                // `.overlay(alignment: .leading)` so the HStack snaps to its
                // natural intrinsic height. The previous `.frame(maxHeight:
                // .infinity)` on a sibling Rectangle was propagating up and
                // ballooning the card vertically (visible as a tall empty
                // rounded area behind the drop in screenshots).
                if dropRowVisible, let drop = result.drop {
                    let itemTier = TierDisplayInfo.from(internalLevel: drop.level).tier
                    HStack(spacing: normalizeWidth(12)) {
                        TierFrameView(tier: itemTier, size: .small) {
                            // ItemIcon: yerel pixel-art öncelikli — DB imageUrl'leri
                            // temizlendiğinden (placeholder'lar boşaltıldı) AsyncImage
                            // drop kartında boş/buglu görünüyordu.
                            ItemIcon(
                                itemCode: drop.itemCode,
                                imageUrl: drop.imageUrl,
                                contentMode: .fit
                            )
                        }

                        VStack(alignment: .leading, spacing: 3) {
                            Text(formatItemName(drop.itemName, level: drop.level))
                                .font(.inter(normalize(13), weight: .bold))
                                .foregroundStyle(.colorTextDark)
                                .lineLimit(1)
                            Text(drop.tierDisplay)
                                .font(.system(size: normalize(10), weight: .semibold, design: .monospaced))
                                .foregroundStyle(itemTier.nameColor.opacity(0.85))
                        }

                        Spacer(minLength: 0)
                    }
                    .padding(.vertical, normalizeHeight(10))
                    .padding(.leading, normalizeWidth(14))
                    .padding(.trailing, normalizeWidth(14))
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: normalize(10))
                            .fill(Color.white.opacity(0.02))
                            .overlay(alignment: .leading) {
                                Rectangle()
                                    .fill(itemTier.nameColor)
                                    .frame(width: 2)
                            }
                            .overlay(
                                RoundedRectangle(cornerRadius: normalize(10))
                                    .strokeBorder(itemTier.nameColor.opacity(0.18), lineWidth: 0.5)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: normalize(10)))
                    )
                    .padding(.horizontal, normalizeWidth(16))
                    // P2 — drop satırı muhasebe töreninin SON kalemi (T+0.95).
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }

                // Plan §42 — Brand tagline footer. Kartın en altında,
                // mütevazı, brand identity vurgusu.
                Text("LASER FOCUS AGAIN")
                    .font(.system(size: normalize(9), weight: .bold, design: .monospaced))
                    .foregroundStyle(.colorTextDark.opacity(0.35))
                    .tracking(3)
                    .padding(.top, normalizeHeight(8))

                // Z-02 — çıkış sözleşmesinin görünür yüzü: tören oyuncuyu
                // kovalamaz, oda bekler; kapanış oyuncunun dokunuşudur.
                Text(AppLocale.t("lfa.omegatsu.chamberOpen"))
                    .font(.system(size: normalize(8.5), weight: .medium, design: .monospaced))
                    .foregroundStyle(.colorTextDark.opacity(0.5))
                    .tracking(1.2)
                    .padding(.top, normalizeHeight(4))

                Color.clear.frame(height: normalizeHeight(4))
            }
            .padding(.bottom, normalizeHeight(20))
        }
        .frame(maxWidth: normalizeWidth(320))
        .background(
            RoundedRectangle(cornerRadius: normalize(20))
                .fill(Color.deepNavy)
                .overlay(
                    // 2026-05-08 — Stroke clockwise draw-in (1.0s trim 0→1)
                    // ve corner gem signature (4 köşe diamond fade-in)
                    // kaldırıldı, "iPhone gibi minimalist" user direktifi.
                    // Statik full stroke; tier-color vertical gradient,
                    // intensity tier'a göre top-opacity.
                    RoundedRectangle(cornerRadius: normalize(20))
                        .stroke(
                            LinearGradient(
                                colors: [
                                    tierAccent.opacity(intensity.strokeTop),
                                    tierAccent.opacity(0.08)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            ),
                            lineWidth: 0.7
                        )
                )
                .shadow(color: tierAccent.opacity(0.18), radius: 40, y: 8)
                .shadow(color: .black.opacity(0.5), radius: 20, y: 4)
        )
        .padding(.horizontal, normalizeWidth(28))
        // 2026-06-11 — Önceki "pass-through" kararı revize. Modal artık tap'i
        // alır, completeDismiss() tetiklenir. Sonraki tap'ler normal şekilde
        // altındaki LFA tap zone'a düşer (Blade & Soul animation cancel).
    }

    // MARK: - Plan §58 — Try Again Band (sadeleştirilmiş, pixel-art space-age)

    /// Plan §58 — User feedback: "çok karışık, minimalist ol, milyarder
    /// şirketleri örnek al, uzay çağında pixel-art". Mevcut chain orbital
    /// ring (8 link rotation 10s) + sustained glow pulse + 4-layer center
    /// badge KALDIRILDI — pop-up'ı boğuyordu. Yerine sade pixel-art
    /// hierarchy: hero + mantra + counter + 1px hairline divider.
    private var tryAgainBand: some View {
        let cyan = Color.brandCyan
        // P8 — chain# çipi takılı kimlik hattının aksanını taşır (modal
        // nadir render olur; imperatif UserDefaults okuması yeterli).
        let lineAccent = IdentitySet(
            rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""
        )?.accent ?? cyan

        return VStack(spacing: normalizeHeight(10)) {
            // V8 (2026-08-17) — "◇ TRY AGAIN ◇" bir TALİMATTI; referans/24 §3.3'ün
            // adını koyduğu hata: ürünü anlatır ("şu düğmeye bas"), mekanizmayı
            // anlatmaz. "THAT WAS ONE" olan şeyi İSİMLENDİRİR — bir zincir kapandı.
            // ⚠ HERO (:870) ve footer AYNEN kalır: V7'nin coach satırı bu turda
            // BİLEREK alınmadı, yoksa aynı cümle eşzamanlı ÇİFT basılırdı
            // (VERDICTS "küçük 1" tuzağı).
            Text(AppLocale.t("lfa.omegatsu.eyebrow"))
                .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                .foregroundStyle(cyan)
                .tracking(3)

            // Hero "TRY AGAIN" — 24pt mono. 2026-05-08 weight .black → .heavy
            // (iOS-native restraint, hâlâ vurgulu ama "gereksiz kalın" değil).
            Text("TRY AGAIN")
                .font(.system(size: normalize(24), weight: .heavy, design: .monospaced))
                .foregroundStyle(.colorTextDark)
                .tracking(3)
                .shadow(color: cyan.opacity(0.45), radius: 6)
                .scaleEffect(tryAgainHeroScale)
                .opacity(tryAgainHeroOpacity)

            // Rotating motivational message
            Text(tryAgainMessage.isEmpty
                 ? "Every attempt adds to the chain."
                 : tryAgainMessage)
                .font(.system(size: normalize(11), weight: .medium, design: .monospaced))
                .foregroundStyle(.colorTextDark.opacity(0.6))
                .multilineTextAlignment(.center)
                .lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, normalizeWidth(28))
                .opacity(tryAgainHeroOpacity)

            // Chain count counter — UI tek source of truth (Plan §42.11).
            // Pixel-art compact capsule, sharp border 1px.
            // Authenticity D1 (yasa 1) — resolvedChainCount()==0 iken kapsül
            // gizli: az önce chain tamamlamış oyuncuya 'chain #0' basmak gerçek
            // dışıydı (WS payload nil + cache boş yarışı). SADECE görünürlük
            // koşulu — sayaç/mekanik hesabına sıfır dokunuş; veri gelince
            // contentTransition ile zaten dolar.
            if resolvedChainCount() > 0 {
                HStack(spacing: normalizeWidth(5)) {
                    Image(systemName: "link")
                        .font(.system(size: normalize(9), weight: .bold))
                        .foregroundStyle(cyan.opacity(0.75))
                    Text(String(format: AppLocale.t("lfa.chainNumber"), resolvedChainCount()))
                        .font(.system(size: normalize(10), weight: .bold, design: .monospaced))
                        .foregroundStyle(cyan)
                        .tracking(1)
                        .contentTransition(.numericText())
                }
                .padding(.horizontal, normalizeWidth(10))
                .padding(.vertical, normalizeHeight(4))
                .background(
                    Capsule()
                        .fill(cyan.opacity(0.12))
                        .overlay(
                            Capsule()
                                .strokeBorder(lineAccent.opacity(0.4), lineWidth: 0.5)
                        )
                )
                .scaleEffect(tryAgainCounterReveal ? 1.0 : 0.85)
                .opacity(tryAgainCounterReveal ? 1.0 : 0.0)
            }
        }
    }

    // MARK: - Stat column (reusable)

    private func statColumn(label: String, value: String, accent: Color) -> some View {
        VStack(spacing: 4) {
            Text(label)
                .font(.inter(normalize(9), weight: .bold))
                .foregroundStyle(.colorTextDark.opacity(0.4))
                .tracking(1.5)
            // 2026-05-08 — Stat rakamları .black → .heavy (iOS-native restraint).
            Text(value)
                .font(.system(size: normalize(20), weight: .heavy, design: .monospaced))
                .foregroundStyle(accent)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
        .frame(maxWidth: .infinity)
    }

    private var statDivider: some View {
        Rectangle()
            .fill(.colorTextDark.opacity(0.06))
            .frame(width: 0.5, height: normalize(28))
    }

    /// Stat column with continuous count-up. Driven by an Animatable
    /// `CountingText` so the displayed number interpolates frame-by-frame
    /// during the entry animation, not just at start/end.
    private func animatedStatColumn(
        label: String,
        value: Double,
        formatter: @escaping (Double) -> String,
        accent: Color
    ) -> some View {
        VStack(spacing: 4) {
            Text(label)
                .font(.inter(normalize(9), weight: .bold))
                .foregroundStyle(.colorTextDark.opacity(0.4))
                .tracking(1.5)
            CountingText(
                value: value,
                formatter: formatter,
                font: .system(size: normalize(20), weight: .heavy, design: .monospaced),
                color: accent
            )
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Helpers

    /// SAYI POLİTİKASI §7b.2 FACT-6 — bir BAKİYEYE yazılacak ödül miktarı.
    /// Kısaltma kaldırıldı: eski `%.0fK` half-up ile 1.500 P1X'i "2K", 12.499'u
    /// "12K" gösteriyordu (oyuncu ne aldığını YANLIŞ biliyordu). Burası ayrıca
    /// performans SONRASI yüzeydir (§7b.3 R2) — tam sayı zorunlu.
    private func formatP1xReward(_ value: Double) -> String {
        TrueScale.exactAmount(value)
    }

    /// 🔴 KANONİK KAYNAĞA BAĞLANDI (2026-08-24) — bu fonksiyon kendi renk
    /// merdivenini taşıyordu ve dört basamağın BİRİ ayrışmıştı: "Normal"
    /// burada `.brandMuted`, envanterde (`TierDisplayInfo`) ham `.white`.
    /// Aynı item, iki ekran, iki renk. Ve iki merdiven AYNI seviye uzayında
    /// (sunucu `TIER_LEVEL_MAP` ↔ `TierConstants` birebir hizalı).
    ///
    /// Ayrışma artık YAPISAL OLARAK imkânsız: renkler tek kaynaktan
    /// (`TierDisplayInfo.from(dropTier:)`) okunuyor. `.brandMuted` kazandı
    /// çünkü token ve gerekçesi yazılıydı; `.white` bir seçim değil
    /// varsayılandı.
    ///
    /// İki dal kanonun DIŞINDA kalır ve bu bilinçli:
    /// · `"Basic"` bir consumable — item tier merdiveninde yaşamaz.
    /// · `"None"`  drop yok demek — `default`a düşer.
    /// ⚠ `"Basic"`in ham hex'i (`64748B`) korundu: RDL token borcu, ama
    ///   bu turun kapsamı DEĞİL. Kapsamı ölçmeden genişletmek bu planın
    ///   kayıtlı hatası — ayrı kalem olarak durur.
    private func tierColor(_ tier: String) -> Color {
        if let info = TierDisplayInfo.from(dropTier: tier) { return info.color }
        switch tier {
        case "Basic": return Color(hex: "64748B")  // muted slate (token borcu)
        default:      return Color.brandPurple     // "None" + bilinmeyen
        }
    }

    /// Frame-mogging tier intensity. Stroke gradient top opacity + corner
    /// gem opacity scale with rarity. Bottom-of-stroke opacity stays 0.08
    /// across all tiers — restraint anchor. Normal/Basic get NO corner
    /// gems (showsGems=false) — TierFrameView dilini birebir takip ediyoruz.
    private func frameIntensity(_ tier: String) -> (strokeTop: Double, gemOpacity: Double, showsGems: Bool) {
        switch tier {
        case "Primal":  return (0.70, 0.95, true)
        case "Ancient": return (0.60, 0.90, true)
        case "Paragon": return (0.55, 0.85, true)
        case "Normal":  return (0.40, 0.0, false)
        case "Basic":   return (0.30, 0.0, false)
        default:        return (0.40, 0.0, false)
        }
    }

    /// Parses a backend-formatted stat string ("1,234", "13", "42.5") into a
    /// Double. Returns nil if the result has no digits — caller falls back
    /// to verbatim string display in that case.
    private func parsedStatNumber(_ s: String) -> Double? {
        let cleaned = s.filter { $0.isNumber || $0 == "." }
        guard !cleaned.isEmpty else { return nil }
        return Double(cleaned)
    }

    /// SCORE format — thousand separator, no decimals. Locale fixed to
    /// en_US_POSIX so the comma separator is consistent regardless of
    /// device locale (rest of the modal copy is English).
    private func formatScoreNumber(_ v: Double) -> String {
        let n = Int(v.rounded())
        let nf = NumberFormatter()
        nf.numberStyle = .decimal
        nf.locale = Locale(identifier: "en_US_POSIX")
        return nf.string(from: NSNumber(value: n)) ?? "\(n)"
    }

    /// PEAK APS format — plain integer. Backend sends small values (single
    /// or double digit), no grouping needed.
    private func formatAPSNumber(_ v: Double) -> String {
        return "\(Int(v.rounded()))"
    }

    // MARK: - Plan §41 — Tier-Specific Celebration

    /// Tier'a göre 5 ayrı SFX + haptic + flash kompozisyonu. Primal'da
    /// triple-burst haptic ve cinema-grade red flash; Basic'te sadece
    /// soft tap. Player rarity'yi sayı görmeden önce hisseder.
    private func playTierCelebration(tier: String) {
        switch tier {
        case "Primal":
            // Cinema-grade — triple haptic burst + .rare SFX + red flash
            SFXManager.shared.play(.rare, haptic: .heavy)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
                SFXManager.shared.haptic(.heavy)
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
                SFXManager.shared.haptic(.successPop)
            }
            // 2026-05-08 — peak 0.42 → 0.28 softened (minimalist iPhone dili).
            // 2026-05-10 RDL — peak 0.28 → 0.15 softened. Audit'te Primal'da
            // backdrop dim 0.45 + halo 0.70 + flash 0.28 + modal scale + tier
            // stroke aynı frame'de 5 layer compete → brightness flicker
            // ("screen overwhelm" dopamine killer). Sequential layering için
            // halo entry'sine de delay 0.18s eklendi.
            triggerTierFlash(color: Color.brandRed, peak: 0.15)

        case "Ancient":
            // Heavy + late successPop + orange flash
            SFXManager.shared.play(.rare, haptic: .heavy)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.10) {
                SFXManager.shared.haptic(.successPop)
            }
            // 2026-05-08 — peak 0.32 → 0.22 softened.
            // 2026-05-10 RDL — peak 0.22 → 0.13 softened. Aynı sebep (sequential
            // layering, audit faz 1.4).
            triggerTierFlash(color: Color.tierAncient, peak: 0.13)

        case "Paragon":
            // .rare SFX + clean successPop (önceki davranışa yakın)
            SFXManager.shared.play(.rare, haptic: .successPop)

        case "Normal":
            SFXManager.shared.play(.success, haptic: .medium)

        default:  // "Basic" veya bilinmeyen
            SFXManager.shared.play(.success, haptic: .light)
        }
    }

    /// Full-screen tier-renkli flash. ~80ms ease-in peak, ~320ms ease-out
    /// fade. Total 400ms — modal entry'sini ezmez (ki o 400ms spring).
    private func triggerTierFlash(color: Color, peak: Double) {
        // 🔴 GRAFİK AYARI KAPISI (2026-08-24'te eklendi). Ölçüm: bu dosyada
        // `EffectsSettings` SIFIR isabetti — yani tam-ekran flash, oyuncunun
        // Graphics panelindeki "flashes" tercihini ATLIYORDU. Depodaki diğer
        // tam-ekran flash'ların hepsi bu kapıyla korunuyor (ItemDropPopup ·
        // PnLCelebrationOverlay · AchievementCelebrationOverlay). Bir ayarın
        // VAR OLMASI, onu okumayan bir yüzeyde uygulandığı anlamına gelmez.
        guard EffectsSettings.flashesOn else { return }
        tierFlashColor = color
        withAnimation(.easeIn(duration: 0.08)) {
            tierFlashOpacity = peak
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.10) {
            withAnimation(.easeOut(duration: 0.32)) {
                tierFlashOpacity = 0
            }
        }
    }

    // MARK: - Plan §42 — Try Again State Advance + Animation

    /// Mesaj rotation pointer +1, sequential dolaş. Lifetime attempt
    /// counter kavramı KALDIRILDI — kullanıcı UI'ın her yerinde aynı
    /// chain count görsün diye (TopNavigatorBar + StreakHub + pop-up
    /// tek source of truth). Pop-up counter chain count'a aligned.
    private func advanceTryAgainState() {
        let indexKey = "lfaTryAgainMessageIndex"
        let nextIndex = UserDefaults.standard.integer(forKey: indexKey) + 1
        UserDefaults.standard.set(nextIndex, forKey: indexKey)
        // B4 — kazanılmış mantralar rotasyona katılır (havuz büyüdükçe
        // kimlik derinleşir; kazanılan ve satın alınan aynı dili paylaşmaz).
        let pool = Self.tryAgainMessages + MantraVault.earnedTexts()
        tryAgainMessage = pool[nextIndex % pool.count]
    }

    /// Chain count single source of truth. Önce WS payload'tan
    /// (`result.currentChainCount`) dener (anti-cheat flagged user için
    /// nil olabilir); fallback: backend HTTP cache `signalVM.signalProgress`.
    /// Bu pop-up + TopNavigatorBar + StreakHub aynı sayıyı gösterir.
    private func resolvedChainCount() -> Int {
        if let result = lfaStore.omegatsuResult,
           let chain = result.currentChainCount, chain > 0 {
            return chain
        }
        return signalVM.signalProgress?.currentChainCount ?? 0
    }

    /// 2026-05-08 — User direktifi "chain completed minimalistleştir, iPhone
    /// gibi". Frame-mog katmanları (stroke clockwise draw-in, top hairline
    /// scan-sweep, corner gem signature) kaldırıldı. Hero spring damping
    /// softlandı (0.55 → 0.72) — daha az overshoot, iOS-native restraint.
    /// Kalan: hero entry, score/APS count-up, counter reveal flicker.
    private func startTryAgainAnimations(_ result: LFAOmegatsuResult) {
        // Reset (önceki pop-up state'i taşmasın)
        tryAgainHeroScale = 0.6
        tryAgainHeroOpacity = 0
        tryAgainCounterReveal = false
        scoreDisplay = 0
        apsDisplay = 0
        scoreColOpacity = 0
        apsColOpacity = 0
        streakColOpacity = 0
        settleScaleX = 0
        titleStampVisible = false
        dropRowVisible = false

        // T+0.20: Hero entry — softer spring (iOS-native restraint).
        withAnimation(.spring(response: 0.42, dampingFraction: 0.72).delay(0.20)) {
            tryAgainHeroScale = 1.0
            tryAgainHeroOpacity = 1.0
        }

        // P2 MUHASEBE TÖRENİ — kolonlar sırayla iner, her inişte hafif tık.
        let scoreFinal = parsedStatNumber(result.displayScore) ?? 0
        let apsFinal = parsedStatNumber(result.peakAPS) ?? 0
        // MVP / PERSONAL BEST — tüm-zamanların skor rekoru (persisted). Kırıldıysa
        // yeni rekoru yaz + settle'da taçlandır. Erken dismiss'te bile rekor gerçek.
        // Denetim fix (build 206) — İLK gözlemde SESSİZ-SEED: rekor tabanı hiç
        // yazılmamışken (0) ilk skor daima "rekor" olur ve her güncelleme sonrası
        // ilk Omegatsu sahte-MVP taçlanırdı. İlk gözlem tabanı yazar, taç YOK;
        // MVP yalnız GERÇEK aşımda (nadir/anlamlı kalır — baseline sessiz-seed kanonu).
        let priorBest = UserDefaults.standard.double(forKey: "lfaAllTimeBestScore")
        let beatBest = priorBest > 0 && scoreFinal > priorBest
        if scoreFinal > priorBest { UserDefaults.standard.set(scoreFinal, forKey: "lfaAllTimeBestScore") }
        withAnimation(.easeOut(duration: 0.30).delay(0.35)) { scoreColOpacity = 1 }
        withAnimation(.easeOut(duration: 0.30).delay(0.55)) { apsColOpacity = 1 }
        withAnimation(.easeOut(duration: 0.30).delay(0.75)) { streakColOpacity = 1 }
        for t in [0.35, 0.55, 0.75] {
            DispatchQueue.main.asyncAfter(deadline: .now() + t) {
                // Dalga 7 fix — erken dismiss sonrası hayalet titreşim yok.
                guard showOmegatsuResult else { return }
                SFXManager.shared.haptic(.light)
            }
        }
        // Count-up ilk kolonun inişiyle senkron başlar.
        withAnimation(.easeOut(duration: 0.7).delay(0.35)) {
            scoreDisplay = scoreFinal
            apsDisplay = apsFinal
        }

        // T+0.45: chain #N counter reveal — soft spring (less bounce).
        withAnimation(.spring(response: 0.40, dampingFraction: 0.78).delay(0.45)) {
            tryAgainCounterReveal = true
        }

        // T+0.95: drop satırı — törenin son kalemi, alttan iner.
        if result.drop != nil {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.95) {
                guard showOmegatsuResult else { return }
                withAnimation(.spring(response: 0.40, dampingFraction: 0.78)) {
                    dropRowVisible = true
                }
            }
        }

        // T+1.05 (count-up bitişi): settle mührü + unvan damgası + tek
        // successPop — CR trophy count-up'ının "yere iniş" vuruşu.
        // Dalga 7 fix — modal erken kapatıldıysa geç-fire çalışmaz
        // (hayalet successPop + sonraki sunuma state sızıntısı yok).
        let (title, accent) = chainTitleBand(for: scoreFinal)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.05) {
            guard showOmegatsuResult else { return }
            chainTitle = title
            chainTitleAccent = accent
            // Session Ascension Heat — bu zinciri kaydet; 90s penceresinde üst üste
            // zincirler band'i yükseltir (×3 ASCENDING → ×5 UNCHAINED → ×8 UNSTOPPABLE).
            _ = SessionHeatTracker.shared.registerWin()
            heatBand = SessionHeatTracker.shared.bandLabel
            withAnimation(.easeOut(duration: 0.25)) { settleScaleX = 1 }
            withAnimation(.spring(response: 0.35, dampingFraction: 0.65)) {
                titleStampVisible = true
                isNewPeak = beatBest  // gerçek rekor kırıldıysa "NEW PEAK · MVP" taçlanır.
            }
            // ══ MUGETSU ZİRVESİ — BECERİYE BAĞLI, KİMLİĞE DEĞİL ═════════════
            //
            // 🔴 2026-08-24 DÜZELTMESİ. Bu blok `if scoreFinal >= 100, let worn`
            // çift-koşuluydu ve KUŞANMAMIŞ oyuncu `else` dalında yalnız
            // `play(.combo)` — yani HER NORMAL TAP'TE duyduğu tick sesini —
            // alıyordu: sıfır flash, sıfır sweep, sıfır shake.
            //
            // Kapıyı ekleyen commit'in KENDİ mesajı (`4d47c95`) şunu yazıyor:
            //     "MUGETSU … DROP tier'a (zar) DEĞİL, BECERİYE bağlı.
            //      Şanslı common drop'la gelmese bile zirve taçlanır."
            // Niyet BECERİ, uygulama KİMLİK'ti: git diff'e göre görsel flash
            // var olan bir SES kapısına piggyback yapmış, kuşanmamış oyuncuya
            // ulaşmayı hiç tasarlamamıştı. Ve prod ölçümü: hesapların **%92'si
            // kuşanmamış** (25 doğrulanmış hesaptan 2'si — 2026-08-11).
            // Yani commit'in tezi oyuncuların %92'sinde tutmuyordu.
            //
            // Ölçüm ayrıca gösterdi ki dört çıktının ÜÇÜ `worn` GEREKTİRMİYOR:
            //   · triggerTierFlash → parametrik Color (aynı dosyada .brandRed
            //     ve .tierAncient de geçiliyor)
            //   · mugetsuSweep    → rengi `chainTitleAccent`ten alıyor ve O
            //     ZATEN `worn?.accent ?? .brandAmber` fallback'li
            //   · .screenShake    → düz CGFloat; alıcı kendi kapılarını uygular
            // Yalnız `sting` gerçek doktrin bağımlısıydı — ve onun da nötr
            // karşılığı bu depoda YAZILI reçete (LFAPlayView K2):
            //     "fallback artık BUSHIDO taiko DEĞİL nötr mantra vuruşu:
            //      kuşanmamış oyuncuya kazanılmamış bir hattın davulu çalınmaz."
            //
            // Nötr hâl SESSİZ ama VAR (PurchaseScreen nötr kanonu: "kuşanmışın
            // şiddeti kazanılmış bir vurgudur; kuşanmamışta aynı şiddet 'sanki
            // kazanmışsın' der") ⇒ flash peak'i düşük.
            // ⚠ Mekaniğe temas SIFIR: yalnız ses + @State renk/opaklık + bir
            // notification. Rekor yazımı ve SessionHeatTracker bu bloğun DIŞINDA.
            if scoreFinal >= 100 {
                let worn = IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")
                // Kuşanmışsa kendi davulu; değilse nötr mantra vuruşu.
                SFXManager.shared.playEnhanced(worn?.sting ?? ActionSound.mantra, haptic: .successPop)
                // Celebration Hierarchy — EYLEMLE (skor≥100) kazanılan görsel
                // flash; ZAR'a (drop tier) bağlı DEĞİL. Nötr hâl daha sessiz.
                triggerTierFlash(color: worn?.accent ?? .brandCyan, peak: worn == nil ? 0.11 : 0.16)
                // Doctrine Signature Strike (peak) — tam-ekran çapraz imza
                // darbesi. Rengi `chainTitleAccent`ten gelir (zaten nötr-güvenli).
                mugetsuSweep = -1.0
                withAnimation(.easeOut(duration: 0.8)) { mugetsuSweep = 1.0 }
                // Foundations of Feel — MUGETSU zirvesi ekranı SARSAR (skill peak).
                NotificationCenter.default.post(name: .screenShake, object: TraumaScale.mugetsuPeak)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.85) {
                    var t = Transaction(); t.disablesAnimations = true
                    withTransaction(t) { mugetsuSweep = -1.0 }
                }
            }
        }
    }

    /// Skor bandı → doktrin tonunda unvan (The Reader dili; brandGold DEĞİL —
    /// unvan kazanım değil an-damgası, gold yalnız kalıcı kazanımın rengi).
    /// Ryu Etkisi: kuşanılan hat varsa zirve O hattın aksanında yanar ve
    /// MUGETSU o doktrinin adıyla mühürlenir ("MUGETSU · BUSHIDŌ") —
    /// zirve artık nötr değil, kimliğinin sesi. Kazanım iddiası YOK (hat
    /// adı, unvan değil); renk an-damgası (gold değil — kanon korunur).
    /// DİL [K] · i18n:[K] — TÖREN DAMGA SETİ, BİLEREK ÇEVRİLMEZ (2026-08-16).
    /// CLEAN CHAIN · APEX CHAIN · MUGETSU · NEW PEAK · MVP tek bir KAZANILMIŞ
    /// ad merdivenidir ve tepesi MUGETSU ([K], glossary). Alt basamakları
    /// çevirip tepesini bırakmak merdiveni ortadan böler — `ComboTier.label`
    /// (SPARK…ABSOLUTE, F3.1'de açıkça [K]) ile aynı sınıf.
    /// Bir denetim bunları "çevrilmemiş" diye raporlarsa: REDDEDİLİR.
    private func chainTitleBand(for score: Double) -> (String, Color) {
        let worn = IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")
        switch score {
        case ..<40:   return ("CLEAN CHAIN", worn?.accent ?? Color.brandCyan)
        case ..<100:  return ("APEX CHAIN", worn?.accent ?? Color.brandPurple)
        default:
            let word = worn.map { "MUGETSU · \(doctrineDisplayName($0))" } ?? "MUGETSU"
            return (word, worn?.accent ?? Color.brandAmber)
        }
    }

    private func doctrineDisplayName(_ line: IdentitySet) -> String {
        switch line {
        case .bushido: return "BUSHIDŌ"
        case .tempest: return "TEMPEST"
        case .tetsu:   return "TETSU"
        }
    }
}

// CountingText + FrameMogCornerGem moved to
// Components/Common/FrameMogPrimitives.swift — shared across all LFA
// "frame mogged" pop-ups (drop locked banner, item drop refined card,
// achievement celebration). Same visual language, single source.
