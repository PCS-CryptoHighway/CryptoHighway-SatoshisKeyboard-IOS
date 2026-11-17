//
//  SKKokKatmani.swift
//  CryptoHighway · Satoshi's Keyboard kabuğu (M1-B düzeltme · 2026-09-22)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  SK kökünün TÖREN / OVERLAY / YAN ETKİ katmanı. Kök cümle (DURUM tasarım
//  notu): *SK kökü, Classic kökünün oyuncu için yaptığı her şeyi yapar; yalnız
//  kabuğu farklıdır.*
//
//  ═══ KUSUR NEYDİ (orkestra denetimi #21 · #44) ════════════════════════════
//  `SKKokKabuk` B2'de "bedeli yazılı" bir sırayla doğdu: Classic'in 24 tören
//  host'unun hiçbiri, `handleRootAppear`in yan etkilerinin hiçbiri ve zorunlu
//  disclaimer bu kökte YOKTU. B4 anahtarı canlandırdı ve kabuk KALICI — SK'yi
//  seçen oyuncu bir daha `MainTabView` görmeyebilir: paket töreni yok, push
//  deep link'i yok, misafir hesap duvarı yok, cihaz push'a kaydolmuyor,
//  disclaimer hiç çizilmiyor.
//
//  ═══ NEDEN İKİZ LİSTE, NEDEN ORTAK MODIFIER DEĞİL ═════════════════════════
//  Reader hükmü 1b: `MainTabView.swift`e DOKUNULMAZ. Ortak bir katman iki kökü
//  birden sarsaydı Classic'te her tören İKİ KEZ doğardı (kendi zinciri +
//  katman). Katman bu yüzden YALNIZ SK kökünü sarar ve Classic'in sırasını,
//  hizasını birebir izler. İkizliğin bedeli sürüklenmedir: Classic'e bir host
//  eklenip buraya eklenmezse `sk_kok_katmani_guard` KIRMIZI yanar. Bilerek
//  dışarıda kalanlar o nöbetin istisna sözlüğünde, gerekçesiyle.
//
//  ⚠ `private` OLAN DÖRT PARÇANIN İKİZİ BURADA: hesap bağlama köprüsü,
//    Omegatsu saydamlığı, bildirim tostu + barbell FIFO, achievementCTA
//    alıcısı. Davranışları `MainTabView`deki asıllarının aynısıdır; asılları
//    değişirse ikizleri de değişir (nöbet adları sayar, davranışı saymaz —
//    bu sınır yazılı).
//
//  ⚠ KÖK SAFLIĞI: her host kendi yayıncısını kendisi gözler (Classic'teki
//    gibi yaprak). Katmanın kendisi yalnız `lfaStore` (Omegatsu saydamlığı,
//    Classic'teki gibi ayrı bir modifier gövdesinde) ve `disclaimerVM`
//    (yaprakta) okur; SK kökünün gövdesine yeni reaktif kaynak girmez.
//

import SwiftUI

extension View {
    /// SK kökünün tören + overlay + yan etki katmanı. `cekmeceAcik` SK
    /// çekmecesidir — Classic'te `showSidebar`ın oynadığı rolü oynar.
    func skKokKatmani(cekmeceAcik: Binding<Bool>) -> some View {
        modifier(SKKokKatmani(cekmeceAcik: cekmeceAcik))
    }
}

struct SKKokKatmani: ViewModifier {
    @Binding var cekmeceAcik: Bool
    @EnvironmentObject private var router: MainFlowRouter
    /// Kök yan etkileri KÖKÜN ÖMRÜNE bağlı (DENETIM-M1B #52): `onAppear`
    /// kökün her yeniden belirişinde (uyanış çıkışı, tam ekran örtü kapanışı)
    /// koşar ve uzak yapılandırma/deney tazelemesini yineliyordu. Bir kök
    /// örneği = bir kez.
    @State private var kokGoruldu = false

    func body(content: Content) -> some View {
        content
            .modifier(SKTorenKatmani1(cekmeceAcik: $cekmeceAcik))
            .modifier(SKTorenKatmani2())
            .modifier(SKOmegatsuSaydamligi())
            .background(AchievementWatcher())
            .background(BalanceDeltaWatcher())
            .overlay { SKBildirimTostuHost() }
            .overlay { SKDisclaimerHost() }
            .modifier(SKCoachmarkKoprusu())
            .overlay { CoachmarkOverlayView() }
            .onAppear {
                guard !kokGoruldu else { return }
                kokGoruldu = true
                SKKokYanEtkileri.kokGorundu(router: router)
            }
            // Classic'in `.traumaShake()` + en sondaki Omegatsu sonucu:
            // dünya sarsılırken tören SABİT kalır (MainTabView sonu, aynı sıra).
            .traumaShake()
            // SK'ye ÖZGÜ üç tören YUVASI (I4-K2) — bugün BOŞ (`EmptyView`).
            // Sarsıntının dışında (tören sabit), Omegatsu sonucunun altında.
            // Dolduran dilim: kesim → M3-Boards · trial → I3-d · piyasa şovu
            // → Manip/Launch. Classic'te karşılıkları yok (`sk_kok_katmani_guard`
            // Classic → SK yönünü ölçer; SK'nin fazlası serbest).
            .overlay(alignment: .center) { SKKesimToreni() }
            .overlay(alignment: .center) { SKDenemeToreni() }
            .overlay(alignment: .center) { SKPiyasaShowYuvasi() }
            .overlay(alignment: .center) { LFAOmegatsuResultHost() }
    }
}

// MARK: - Katman 1 (MainTabView `katman1` ile aynı sıra ve hiza)

private struct SKTorenKatmani1: ViewModifier {
    @Binding var cekmeceAcik: Bool
    @EnvironmentObject private var router: MainFlowRouter

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .center) { GlobalLoadingOverlayHost() }
            .overlay(alignment: .top) { DropMultiplierLockedOverlayHost() }
            .overlay(alignment: .center) { LFAOnegetsuOverlayHost() }
            .overlay(alignment: .center) { AchievementCelebrationHost() }
            .modifier(SKHesapBagiKoprusu(
                cekmeceAcik: $cekmeceAcik,
                openInventory: { router.pushInventory() }
            ))
            .onReceive(NotificationCenter.default.publisher(for: .achievementCTA)) { note in
                guard let route = note.object as? AchievementCTA else { return }
                // Classic'in denetim fix'i birebir: çekmece açıksa rota menünün
                // ARKASINA gömülürdü — önce kapat, sonra yürü.
                if cekmeceAcik {
                    withAnimation(RDLMotion.honest(.easeInOut(duration: 0.3))) { cekmeceAcik = false }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.32) {
                        switch route { case .orderHub: router.pushOrderHub() }
                    }
                } else {
                    switch route { case .orderHub: router.pushOrderHub() }
                }
            }
            // Çekmece açıkken auto-present kartları üstüne binmesin — Classic'in
            // `sideMenuActive` aynası, SK çekmecesi için.
            .onChange(of: cekmeceAcik) { _, acik in CelebrationExclusion.sideMenuActive = acik }
            .onDisappear { CelebrationExclusion.sideMenuActive = false }
            .background { TierAnnouncerWatcher() }
            .overlay(alignment: .center) { RealizePopHost() }
            .overlay(alignment: .center) { PurchaseAscensionHost() }
            .overlay(alignment: .bottom) { PackRevealHost() }
            .overlay(alignment: .bottom) { DojoHandoffHost() }
            .overlay(alignment: .bottom) { OrderContributionToastHost() }
            .overlay(alignment: .bottom) { FounderPeakCardHost() }
            .overlay(alignment: .bottom) { DojoReturnCardHost() }
    }
}

// MARK: - Katman 2 (MainTabView `katman2` ile aynı sıra ve hiza)

private struct SKTorenKatmani2: ViewModifier {
    func body(content: Content) -> some View {
        content
            .overlay {
                ZStack {
                    IdentityClaimCeremonyHost()
                    PushDeepLinkHost()
                }
            }
            .overlay(alignment: .center) { DailyReturnSceneHost() }
            .overlay(alignment: .center) { IdentityRevealHost() }
            .overlay(alignment: .center) { WelcomeCarouselHost() }
            .overlay(alignment: .center) { SetCompletionHost() }
            .overlay(alignment: .center) { DoctrineInvestitureHost() }
    }
}

// MARK: - `private` parçaların ikizleri

/// `MainTabView.OmegatsuTransparencyModifier`in ikizi: Omegatsu sonucu
/// açıkken alttaki kök %8'e söner, tören (katmanın en sonunda) 1.0'da kalır.
/// Coachmark (bağlamsal tur) köprüsü — `MainTabView`in `private`
/// `CoachmarkBridge`ının SK ikizi (2026-09-23, #21 kalıntısı).
///
/// ═══ NEDEN İSTİSNA OLMAKTAN ÇIKTI (ölçüldü) ═══════════════════════════════
/// İstisnanın gerekçesi "çapalar Classic kabuğun öğeleri" idi; değil: çapalar
/// iki kabuğun da barındırdığı CH ekranlarında (ActivityView, CryptoView,
/// LFAPlayView, Wallet, Forge…), turu da o ekranlar `startIfNeeded` ile açar.
/// SK'de overlay YOKKEN tur görünmeden başlıyor ve kimse kapatamıyordu:
/// `CelebrationExclusion.coachmarkActive` oturum boyu `true` ⇒
/// `quietForAutoPresent` `false` ⇒ ona bakan her tören SUSUYORDU
/// (probe `-sk_kok_probe coachmark`: SK'de +12 sn sonra hâlâ `true`, karede tur yok).
///
/// Yalnız çapa akışını taşır (ASENKRON `.onPreferenceChange`, Classic'le aynı
/// yol — 2026-07-15 cihaz donması dersi). Classic'in iki kök tetiği
/// (sekmeye ikinci dokunuş → `.secondTap`, streak riski → `.chainBadge`)
/// Classic kabuğun öğeleridir; SK'de o sekme çubuğu ve rozet yok.
private struct SKCoachmarkKoprusu: ViewModifier {
    @EnvironmentObject private var coachmark: TutorialCoordinator

    func body(content: Content) -> some View {
        content
            .onPreferenceChange(CoachmarkAnchorKey.self) { frames in
                coachmark.updateAnchorFrames(frames)
            }
    }
}

private struct SKOmegatsuSaydamligi: ViewModifier {
    @EnvironmentObject var lfaStore: LFAStore

    func body(content: Content) -> some View {
        content
            .opacity(lfaStore.omegatsuResult != nil ? 0.08 : 1.0)
            .animation(.easeInOut(duration: 0.3), value: lfaStore.omegatsuResult != nil)
    }
}

/// `MainTabView.AccountLinkBridge`in ikizi — misafir duvarı (+ StreakGuard ön
/// kartı + drop→envanter köprüsü). Huni sayımı Classic'teki gibi TEK noktada:
/// sunumun false→true geçişinde. İki kök aynı anda yaşamadığı için çift sayım
/// doğmaz.
private struct SKHesapBagiKoprusu: ViewModifier {
    @State private var goster = false
    @State private var kaynak = "unknown"
    @Binding var cekmeceAcik: Bool
    let openInventory: () -> Void

    func body(content: Content) -> some View {
        content
            .modifier(StreakGuardBridge())
            .onReceive(NotificationCenter.default.publisher(for: .dropOpenInventory)) { _ in
                if cekmeceAcik {
                    withAnimation(RDLMotion.honest(.easeInOut(duration: 0.3))) { cekmeceAcik = false }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.32) { openInventory() }
                } else {
                    openInventory()
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: .presentAccountLink)) { note in
                let gelen = (note.object as? String) ?? "unknown"
                guard !goster else { return }
                kaynak = gelen
                goster = true
                FunnelTelemetry.shared.emit(.guestWallShown, props: ["source": gelen])
            }
            .sheet(isPresented: $goster) {
                LinkAccountSheet(source: kaynak)
            }
    }
}

/// Uygulama içi bildirim tostu + barbell geri bildirimi — `MainTabView`in
/// `handleInAppToast` / `handleBarbellToggled` / iki `drain…` metodunun ve
/// iki overlay'inin ikizi (RDL §FIFO: biri açıkken öbürü bekler).
/// Kendi `@State`ini taşıyan bir YAPRAK: kökün gövdesi tost başına yeniden
/// kurulmaz.
private struct SKBildirimTostuHost: View {
    /// X412: ölçekli punto (`Font.sinirliOlcek`) gövdede hesaplanır; ortam okunmazsa metin boyu canlı değişince donar.
    @Environment(\.dynamicTypeSize) private var dinamikTip
    @State private var tostVar = false
    @State private var baslik = ""
    @State private var mesaj = ""
    @State private var ikon = "info.circle.fill"
    @State private var renk: Color = Color.rdlVurgu
    @State private var derinLink = ""
    @State private var bekleyenTost: PendingToast?
    @State private var bekleyenBarbell: PendingBarbell?
    @State private var barbellVar = false
    @State private var barbellMetni = ""
    @State private var barbellIkonu = ""
    @State private var barbellRengi: Color = Color.rdlVurgu

    var body: some View {
        ZStack {
            tost
            barbell
        }
        .onReceive(NotificationCenter.default.publisher(for: .showInAppToast)) { tostGeldi($0) }
        .onReceive(NotificationCenter.default.publisher(for: .barbellToggled)) { barbellGeldi($0) }
    }

    @ViewBuilder private var tost: some View {
        VStack {
            if tostVar {
                // `Button` (Classic'te `.onTapGesture` + düğme rolü): basılı
                // durum ve VoiceOver düğme rolü kendiliğinden gelir
                // (`tap_jesti_guard`).
                Button {
                    hapticFeedback()
                    if !derinLink.isEmpty { PushDeepLinkRouter.shared.handle(derinLink) }
                    tostuKapat()
                } label: {
                    ToastMessageView(title: baslik, message: mesaj, icon: ikon, accentColor: renk)
                }
                    .buttonStyle(.plain)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) { tostuKapat() }
                    }
                    .highPriorityGesture(
                        DragGesture(minimumDistance: 10).onEnded { d in
                            if d.translation.height < -10 {
                                SFXManager.shared.haptic(.light)
                                tostuKapat()
                            }
                        }
                    )
            }
            Spacer(minLength: 0)
        }
        // X411 · 38. denetim Ş3: tost üst camın ALTINDA belirir (çubuğu örtmez) — `SKUstCamOlcusu`.
        .padding(.top, SKUstCamOlcusu.ortak.boy)
    }

    @ViewBuilder private var barbell: some View {
        if barbellVar {
            VStack(spacing: normalizeHeight(6)) {
                // Dinamik Tip (`dinamik_tip_guard`): Classic'in sabit 24/13
                // puntosu yerine ölçeklenen yazı — varsayılan boyutta metin
                // aynı (gövde ailesi 13 · kalın), ikon `.title2`.
                Image(systemName: barbellIkonu)
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(barbellRengi)
                Text(barbellMetni)
                    .font(.rdlAile(TemaYonetici.yazi.govde, normalize(13), relativeTo: .footnote, weight: .bold))
                    .foregroundStyle(Color.rdlMetin)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, normalizeWidth(24))
            .padding(.vertical, normalizeHeight(16))
            .background(
                RoundedRectangle(cornerRadius: normalize(16))
                    .fill(Color.rdlDerinlik.opacity(0.95))
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(16))
                            .stroke(barbellRengi.opacity(0.3), lineWidth: 1)
                    )
                    .shadow(color: barbellRengi.opacity(0.2), radius: 12)
            )
            .transition(.scale.combined(with: .opacity))
        }
    }

    private func tostuKapat() {
        guard tostVar else { return }
        withAnimation(RDLMotion.honest(.easeInOut(duration: 0.25))) { tostVar = false }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.30) { bekleyenBarbelliAc() }
    }

    private func tostGeldi(_ n: Notification) {
        guard let u = n.userInfo, let t = u["title"] as? String, let m = u["message"] as? String else { return }
        let i = (u["icon"] as? String) ?? "info.circle"
        let r: Color = (u["color"] as? String).map { Color(hex: $0) } ?? Color.rdlVurgu
        if barbellVar {
            bekleyenTost = PendingToast(title: t, message: m, icon: i, color: r)
            return
        }
        baslik = t; mesaj = m; ikon = i; renk = r
        derinLink = (u["deepLink"] as? String) ?? ""
        SFXManager.shared.play(.combo, haptic: .selectionChange)
        withAnimation(RDLMotion.honest(.spring(response: 0.45, dampingFraction: 0.78))) { tostVar = true }
        UserViewModel.shared?.getUnreadNotificationCount()
    }

    private func barbellGeldi(_ n: Notification) {
        // X284 · Onay 286 (1a)(1b): bildirim uygulama dilinde (Classic `handleBarbellToggled` ile aynı anahtarlar).
        // X294 · Onay 289 (2): metin cevaptan (`BarbellBildirimi`; açık kalan satır → «Barbell Hâlâ AÇIK»).
        guard let sonuc = BarbellBildirimi.cozumle(n.userInfo) else { return }
        let metin = sonuc.metin, acik = sonuc.acik
        let i = acik ? "bolt.shield.fill" : "xmark.shield.fill"
        let r: Color = acik ? Color.brandCyan : Color.rdlZararCH
        if tostVar {
            bekleyenBarbell = PendingBarbell(text: metin, icon: i, color: r)
            return
        }
        barbelliGoster(metin, i, r, sonra: bekleyenTostuAc)
    }

    private func barbelliGoster(_ metin: String, _ i: String, _ r: Color, sonra: (() -> Void)?) {
        hapticFeedback()
        barbellMetni = metin; barbellIkonu = i; barbellRengi = r
        withAnimation(RDLMotion.honest(.spring(response: 0.4, dampingFraction: 0.7))) { barbellVar = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            withAnimation(RDLMotion.honest(.easeOut(duration: 0.3))) { barbellVar = false }
            if let sonra {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { sonra() }
            }
        }
    }

    private func bekleyenBarbelliAc() {
        guard let b = bekleyenBarbell else { return }
        bekleyenBarbell = nil
        barbelliGoster(b.text, b.icon, b.color, sonra: nil)
    }

    private func bekleyenTostuAc() {
        guard let t = bekleyenTost else { return }
        bekleyenTost = nil
        baslik = t.title; mesaj = t.message; ikon = t.icon; renk = t.color
        SFXManager.shared.play(.combo, haptic: .selectionChange)
        withAnimation(RDLMotion.honest(.spring(response: 0.45, dampingFraction: 0.78))) { tostVar = true }
        UserViewModel.shared?.getUnreadNotificationCount()
    }
}

// MARK: - Zorunlu disclaimer (#44)

/// `DisclaimerModal` SK kökünde — Classic'teki AYNI yol: `.overlay { if }`.
/// `disclaimer_kapanmaz_guard`ın çivisi (sheet/cover/popover YOK) burada da
/// geçerlidir; overlay'in sistem düzeyinde kapatma jesti yoktur.
/// Kapanınca bağlamsal push izni sorulur (Classic'in `onChange`inin aynısı).
private struct SKDisclaimerHost: View {
    @EnvironmentObject private var disclaimerVM: DisclaimerViewModel

    var body: some View {
        ZStack {
            if disclaimerVM.showFirstLaunchModal {
                DisclaimerModal()
                    .transition(.opacity)
            }
        }
        .onAppear {
            // Classic `handleRootAppear`: disclaimer daha önce kabul edildiyse
            // ve şu an açık değilse push izni bağlamla sorulur. Koşul
            // disclaimer'ı okuduğu için kökte değil, onu zaten gözleyen bu
            // yaprakta.
            let goruldu = UserDefaults.standard.bool(forKey: "hasSeenFirstLaunchDisclaimer")
            if goruldu && !disclaimerVM.showFirstLaunchModal && !SKKokYanEtkileri.pushSorusuBastirildi {
                SKKokYanEtkileri.pushIzniniBaglamlaIste()
            }
        }
        .onChange(of: disclaimerVM.showFirstLaunchModal) { onceki, simdi in
            guard onceki, !simdi, !SKKokYanEtkileri.pushSorusuBastirildi else { return }
            SKKokYanEtkileri.pushIzniniBaglamlaIste()
        }
    }
}

// MARK: - Kök yan etkileri (`handleRootAppear`in SK'ye ait olanları)

/// `MainTabView.handleRootAppear`in oyuncu için yaptığı işlerin SK karşılığı.
/// Classic'e ÖZGÜ olanlar (ilk oturumda LFA'ya iniş, Classic sekme çubuğu,
/// erken destekçi tostu) bilerek yok — liste `sk_kok_katmani_guard`da.
@MainActor
enum SKKokYanEtkileri {
    /// Süreç başına bir kez (Classic'in `appOpenTracked`inin ikizi).
    /// ⚠ ÖLÇÜM NOTU: bir oturumda Classic → SK (ya da tersi) canlı değişimi
    ///   `app_open`ı ikinci kez basabilir — iki kökün bayrağı ayrı, çünkü
    ///   Classic'inki `private static` ve 1b gereği okunamaz. Değişim seyrek
    ///   ve oyuncunun kendi dokunuşu; çift sayım yazılı.
    private static var appOpenSayildi = false

    /// DEBUG `-noPushPrompt` — Classic'in `pushPromptSuppressed`inin ikizi
    /// (karne çekimini sistem alert'i kaplamasın). RELEASE'te her zaman false.
    static let pushSorusuBastirildi: Bool = {
        #if DEBUG
        return ProcessInfo.processInfo.arguments.contains("-noPushPrompt")
        #else
        return false
        #endif
    }()

    static func kokGorundu(router: MainFlowRouter) {
        #if DEBUG || SK_ISITMA_OLCUM
        // Blok 356 ölçüm yuvası: ısıtma penceresinde kök yan etkisi sayımı (Release'te yok).
        SKIsitmaSayaci.ortak.say(.kokGorundu)
        #endif
        // `perf.ekran` burada YAZILMAZ (DENETIM-M1B #56): "tab.<Classic sekmesi>"
        // damgası SK dünyasını söylemiyordu. SK kökü dünya adıyla yazar
        // (`SKKokKabuk.perfEkranYaz`: açılışta + dünya değişiminde).
        RemoteConfigManager.shared.refresh()
        ExperimentManager.shared.refresh()
        FunnelTelemetry.shared.emit(.reachedGame, dedupe: "reached_game")
        if !appOpenSayildi {
            appOpenSayildi = true
            AnalyticsManager.shared.track("app_open")
        }
        PulseLedger.shared.activate()
        // Ray ve çekmecedeki sunucu kapıları (I4-K2): 1.3 bu kaynakları
        // çekmece açılışında tazeliyordu; SK'de ray kökte görünür, kök
        // belirişinde bir kez (her biri kendi frenini taşır).
        SKKapiDurumu.ortak.tazele()
    }

    static func pushIzniniBaglamlaIste() {
        NotificationsDevicesViewModel.shared?.requestPermissionAndRegister(onNotDetermined: {
            NotificationCenter.default.post(name: .streakGuardAsk, object: nil)
        })
    }
}
