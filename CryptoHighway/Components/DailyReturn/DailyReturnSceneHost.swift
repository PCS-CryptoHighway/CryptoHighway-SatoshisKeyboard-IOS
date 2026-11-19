//
//  DailyReturnSceneHost.swift
//  CryptoHighway
//
//  FAZ-2 — "Günün Ödülü" tam-ekran sahnesi + leaf host.
//
//  Host kuralları (MainTabView tap re-render invariant'ı):
//  - MainTabView'e store observation EKLENMEZ; bu leaf kendi VM'ini observe eder.
//  - Auto-present koşulları (HEPSİ birden): server available && claimable
//    && bugün otomatik gösterilmedi (@AppStorage — SERVER dateKey yazılır,
//    cihaz saati değil; yalnız UX, yetki DEĞİL) && disclaimer kapalı
//    && coachmark pasif && Omegatsu modalı yok (overlay-exclusion zorunlu).
//  - Öncelik: disclaimer > coachmark > daily return.
//  - Flag kapalıyken (available:false) hiçbir koşul tutmaz → EmptyView,
//    SIFIR render (dark-launch garantisi server'dan gelir).
//

import SwiftUI

struct DailyReturnSceneHost: View {
    // KRİTİK PERFORMANS KURALI (2026-07-18 LFA kasma fix'i): bu host
    // lfaStore/disclaimerVM/coachmark OBSERVE ETMEZ — lfaStore tap
    // frekansında yayın yapar ve buradaki her observation LFA oyununda
    // kare başına invalidation üretir. Gate'ler deneme ANINDA imperatif
    // okunur (UserDefaults + router snapshot); router yalnız tab/nav
    // değişiminde yayınlar (nadir — kabul edilebilir).
    @EnvironmentObject var router: MainFlowRouter
    @ObservedObject private var vm = DailyReturnViewModel.shared
    @AppStorage("dailyReturnAutoShownDay") private var autoShownDay = ""
    /// Bloklu denemede sınırlı yeniden deneme sayacı (tek pending slot).
    @State private var retryBudget = 0
    /// X419 — gün devri tiki görünüm ömrünce TEK yayıncı. `body` içinde satır
    /// içi kurulduğunda her gövde değerlendirmesi yeni yayıncı + yeniden abonelik
    /// demekti; gövde 60 sn'den sık değerlendirilirse tik hiç ateşlemez.
    @State private var gunDevriTiki = Timer.publish(every: 60, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            if vm.isScenePresented {
                DailyReturnSceneView()
                    .transition(.opacity.combined(with: .scale(scale: 1.03)))
                    .zIndex(1)
            }
        }
        .animation(RDLMotion.honest(RDLMotion.reveal), value: vm.isScenePresented)
        .onAppear {
            vm.fetchIfStale()
            // Sezon-home cache'ini ISIT — claimed-state Highway Pass proximity
            // nudge'ı (leaf, imperatif okuma) claim anına kadar veriye sahip olsun.
            // Throttle'lı tek-atış; OBSERVATION EKLEMEZ (host'un observation-yok
            // kuralı ve LFA tap-frekans invariant'ı korunur).
            HighwayPassViewModel.shared.fetchIfStale()
            armAutoPresent(after: 0.8)
        }
        .onReceive(
            NotificationCenter.default.publisher(for: UIApplication.willEnterForegroundNotification)
        ) { _ in
            vm.fetchIfStale()
            HighwayPassViewModel.shared.fetchIfStale()
            armAutoPresent(after: 1.0)
        }
        .onChange(of: vm.home) { _, _ in armAutoPresent(after: 0.6) }
        // Foreground'da UTC gece yarısını geçiren oturumlar için devrilme
        // kontrolü (60sn — maliyet önemsiz; devrilme yoksa no-op).
        .onReceive(gunDevriTiki) { _ in
            vm.refetchIfDayRolled()
        }
    }

    /// Denemeyi kurar ve bloklandıysa SINIRLI aralıklı yeniden dener —
    /// yüksek frekanslı store observation'ın yerini alan desen.
    private func armAutoPresent(after delay: TimeInterval) {
        retryBudget = 15 // ~30sn pencere (2sn aralık) — sonra Activity kartı devralır
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
            tryAutoPresent()
        }
    }

    /// ÖLÇÜM ALTYAPISI — `-noAutoDailyReturn` (DEBUG-only, 2026-08-17).
    /// Emsal `-noPushPrompt` (`MainTabView:104`) ile AYNI SINIF ve aynı gerekçe.
    ///
    /// NİYE VAR: bu sahne SUNUCU DURUMUNDAN doğuyor (`home.available` +
    /// `today.claimable`), yani yerel bir "görüldü" bayrağıyla susturulamaz —
    /// `ProbeDefaultsSeed`in kapsamı dışında. Ve claim etmek CANLI VERİYE
    /// yazmak olurdu. Sonuç: claim edilebilir bir gün varken probe TÖREN
    /// yüzeylerine HİÇ ULAŞAMIYOR; slotu her zaman bu sahne alıyor.
    /// Bu ölçüldü (2026-08-17): D-3'ün "sonra" karesini almaya çalıştım ve
    /// kare achievement törenini değil bu sahneyi gösterdi — yani kanıt
    /// DEĞİLDİ (`sim-probe.sh`in kendi uyarısı).
    ///
    /// Bayrak YALNIZ OTOMATİK sunumu bastırır: kart tap'i / bildirim tap'i
    /// (manuel yol) ve claim mantığı aynen çalışır; sunucu durumu, ödül,
    /// streak ve Release davranışı DEĞİŞMEZ. Release'e derlenmez.
    private static var autoDailyReturnSuppressed: Bool = {
        #if DEBUG
        return ProcessInfo.processInfo.arguments.contains("-noAutoDailyReturn")
        #else
        return false
        #endif
    }()

    private func tryAutoPresent() {
        guard !Self.autoDailyReturnSuppressed else { return }
        guard
            let home = vm.home,
            home.available,
            home.today?.claimable == true,
            // KARAR 53 (d): toplanamayacak gün oyunu otomatik bölmez; sahne
            // kart tap'iyle yine açılır ve orada bağlama yolunu söyler.
            home.today?.rewardEligible != false,
            let dateKey = home.today?.dateKey,
            autoShownDay != dateKey,
            !vm.isScenePresented
        else { return } // kalıcı engel/gerek yok — retry kurulmaz

        // Anlık (imperatif) gate'ler — observation YOK:
        // 1) LFA tabındayken ASLA otomatik açılmaz (oyun bölünmez).
        // 2) Omegatsu Chain Complete modalı / coachmark spotlight aktifken
        //    bekle (CelebrationExclusion aynası — modal GLOBAL overlay'dir,
        //    tab değişse de görünür kalır; tab gate'i tek başına yetmez).
        // 3) İlk-kurulum disclaimer'ı henüz kabul edilmediyse bekle.
        // Denetim fix — görünür LFA gameplay tab'ı `.streak` (showLfaTab=false →
        // `.lfa` tag'i kullanılmıyor); eski `.lfa` guard'ı fiilen ölüydü ve
        // first-session LFA landing ile sahne oyunun ÜSTÜNE açılabilirdi.
        let onLfaTab = router.selectedBottomTab == .streak || router.selectedBottomTab == .lfa
        let celebrationBusy = !CelebrationExclusion.quietForAutoPresent
        let disclaimerPending =
            !UserDefaults.standard.bool(forKey: "hasSeenFirstLaunchDisclaimer")

        if onLfaTab || celebrationBusy || disclaimerPending {
            guard retryBudget > 0 else { return }
            retryBudget -= 1
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                tryAutoPresent()
            }
            return
        }

        autoShownDay = dateKey
        vm.requestPresentation(source: "auto")
    }
}

// MARK: - Sahne

/// Tam-ekran "Günün Ödülü" — RDL; tüm takvim TAM görünür (loot box yok).
/// 120Hz: repeatForever sıfır; kutlama tek geçişli (~0.8s) koreografi.
struct DailyReturnSceneView: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    // Router — proximity nudge tap'i sahneyi kapatıp Highway Pass'e götürür
    // (money-in conversion). Router yalnız tab/nav değişiminde yayınlar (nadir —
    // host'la aynı kabul; lfaStore/tap frekansı DEĞİL). Host environment'tan iner.
    @EnvironmentObject var router: MainFlowRouter
    @ObservedObject private var vm = DailyReturnViewModel.shared
    /// Burst yalnız 1.4s canlı — sahne açık kaldıkça (claimedAt non-nil)
    /// TimelineView'ın boş 60Hz tick'lerini akıtmasın diye süre dolunca unmount.
    @State private var showBurst = false

    var body: some View {
        ZStack(alignment: .top) {
            Color.rdlDerinlik.ignoresSafeArea()

            StarfieldBackdrop(
                starCount: 70,
                height: normalizeHeight(200),
                accent: .brandGold
            )
            .frame(maxHeight: .infinity, alignment: .top)

            VStack(spacing: 0) {
                header

                ScrollView(showsIndicators: false) {
                    VStack(spacing: normalizeHeight(16)) {
                        streakSection

                        if let track = vm.home?.track {
                            DailyReturnCalendarGrid(
                                track: track,
                                justClaimedDay: vm.justClaimedDay
                            )
                            .padding(.horizontal, normalizeWidth(20))
                        }

                        todayFocusCard

                        // HATA YERİNDE: claim hatası artık sabit CTA'nın hemen
                        // üstünde (`ctaSection`) — 28 günlük ızgaranın altında,
                        // kaydırma içinde ekran dışında kalıyordu.

                        footer
                    }
                    .padding(.top, normalizeHeight(8))
                    .padding(.bottom, normalizeHeight(16))
                }

                ctaSection
            }

            // Claim anı altın patlaması — stateless, one-shot, milestone'la
            // yükselir (gün 28 = nirvana yağmuru). 1.4s sonra unmount → boş
            // TimelineView tick'i zamanında sökülür (idle 60Hz sızıntısı biter).
            if let claimedAt = vm.claimedAt, let day = vm.justClaimedDay, showBurst {
                DailyReturnGoldBurst(startedAt: claimedAt, intensity: burstIntensity(day))
            }
        }
        .task(id: vm.claimedAt) {
            guard vm.claimedAt != nil else { showBurst = false; return }
            showBurst = true
            try? await Task.sleep(nanoseconds: 1_400_000_000)
            showBurst = false
        }
        // YÜKÜMLÜLÜK — footer'daki Order-gerçeği satırından önce standings'i
        // imperatif tazele (45s throttle, ucuz; observation YOK, yalnız metot
        // çağrısı). Sahne yalnız günlük dönüşte açıldığı için fetch dar-kapsamlı;
        // standings genelde Activity'nin OrderPresenceCard'ından zaten sıcak,
        // boşsa footer jenerik kalır (sıfır regresyon).
        .onAppear { OrdersViewModel.shared.fetchIfStale() }
    }

    private func burstIntensity(_ day: Int) -> Int {
        switch day {
        case 28: return 4
        case 21: return 3
        case 7, 14: return 2
        default: return 1
        }
    }

    /// Kuşanılan doktrin — imperatif okuma (observation YOK; sahne yalnız
    /// vm observe eder, DailyReturnActivityCard deseni). Aidiyet sesi:
    /// günlük dönüş = "Order'ın / ustan seni bekliyordu" anı.
    private var wornSet: IdentitySet? {
        IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")
    }

    /// Ryu Etkisi — dünyanın oyuncunun NE YAPTIĞINI bildiği an: statik
    /// "The STORMBORN Returns" yerine GERÇEK ardışık-dönüş nöbet günüyle
    /// spesifik selam. streak.current server-authoritative (kozmetik seri;
    /// ödül matematiğine girmez, streakSection ile aynı kaynak). Guard >= 2:
    /// tek/sıfır günde henüz "nöbet" yolculuğu yok → jenerik selam korunur
    /// (uydurma/anlamsız gün YOK).
    private var headerTitle: String {
        // Z-12 — anahtarlandı (EN+TR lock-step); worn.title [K] EN kalır.
        guard let worn = wornSet else { return AppLocale.t("daily.return.header.plain") }
        let vigil = vm.home?.streak?.current ?? 0
        if vigil >= 2 {
            return AppLocale.t("daily.return.header.vigil", vigil, worn.title)
        }
        return AppLocale.t("daily.return.header.titled", worn.title)
    }

    /// Z-12 CTA kuralı — pass dürtmesi çizilecekse kapanış butonu sessiz
    /// "CONTINUE" kalır (iki aksiyon CTA'sı = zincir kuralı 4 ihlali);
    /// dürtme yoksa buton İLERLETEN tetikleyicidir: "BACK TO THE MAT" →
    /// LFA'ya iner. Nudge'ın kendi guard'ının aynası (imperatif; observe yok);
    /// aşırı-yaklaşım güvenli yöne düşer (şüphede sessiz CONTINUE).
    private var passNudgeVisible: Bool {
        guard let home = HighwayPassViewModel.shared.home, home.available,
              let season = home.season, season.maxTier > 0,
              home.progress != nil else { return false }
        return true
    }

    /// BİRİKİM — kalıcı dönüş hafızası (Return Tenure Ledger). streak KOPSA da
    /// yaşar: header'ın "Day 1" cezasını oyuncunun TÜM sadakat geçmişiyle telafi
    /// eder — dünya kaç kez döndüğünü bilir + hatırlar (ANLATI). n < 2 → henüz
    /// hikâye yolculuğu yok, jenerik dönüş-yarını korunur (uydurma sayı YOK,
    /// koşullu render). streakSection'daki BEST(longest) ile duplikasyon yok:
    /// bu ardışık current DEĞİL, en-uzun-run DEĞİL — tüm-zamanlar TOPLAM dönüş.
    private var returnMemoryLine: String {
        let n = vm.lifetimeReturns
        guard n >= 2 else {
            return wornSet != nil
                ? AppLocale.t("daily.return.memory.seatOrder")
                : AppLocale.t("daily.return.memory.chain")
        }
        // Z-12 — seri KIRILDIYSA hafıza cümlesi kırılmayı da cevaplar:
        // "A break does not erase them." Kayıp mutlak değil; toplam dönüş
        // sayısı yaşamaya devam eder (Z-11'in parkur cümlesiyle aynı damar).
        let broken = (vm.home?.streak?.current ?? 0) == 0
            && (vm.home?.streak?.longest ?? 0) > 0
        let base: String
        if let title = wornSet?.title {
            base = AppLocale.plural("daily.return.memory.titled", title, n)
        } else {
            base = AppLocale.plural("daily.return.memory.plain", n)
        }
        return broken ? base + " " + AppLocale.t("daily.return.memory.breakKept") : base
    }

    /// YÜKÜMLÜLÜK (Octalysis Core 5) — kozmetik Order kelimelerini (header
    /// "◇ THE ORDER AWAITS ◇", returnMemoryLine "Your Order holds your seat")
    /// nihayet GERÇEK Convergence verisiyle destekler. OrdersViewModel.shared
    /// IMPERATİF okunur (wornSet deseni; @ObservedObject YOK → host'un
    /// no-observation invariant'ı korunur — standings @Published ama
    /// property-wrapper'sız erişim SwiftUI'da bağımlılık kaydetmez, tap
    /// frekansında invalidation üretmez). Order'ın Convergence rank'i
    /// SERVER-SIRALI orders dizisinin index'inden türer (OrderPresenceCard /
    /// OrderHubView ile AYNI kaynak); me.rank DEĞİL — o oyuncunun kişisel
    /// leaderboard rank'i, Order'ın Convergence sırası değil. Veri yok /
    /// available değil / Order eşleşmiyor → nil → GİZLİ: mevcut jenerik footer
    /// aynen kalır (sıfır regresyon, DÜRÜST — veri yoksa hiç konuşmaz).
    private var orderObligation: (text: String, accent: Color)? {
        guard
            let s = OrdersViewModel.shared.standings, s.available,
            let me = s.me, let orders = s.orders,
            let idx = orders.firstIndex(where: { $0.order == me.order })
        else { return nil }
        let set = IdentitySet(rawValue: me.order.lowercased())
        let name = set?.title ?? "ORDER"
        let accent = set?.accent ?? .brandCyan
        let rank = idx + 1
        let text = rank == 1
            ? AppLocale.t("daily.order.lead", name)
            : String(format: AppLocale.t("daily.order.rank"), name, rank)
        return (text, accent)
    }

    // MARK: Header

    private var header: some View {
        VStack(spacing: normalizeHeight(6)) {
            HStack {
                Spacer()
                // his:[YOK] — sahne kapatma (xmark); kapanış hareketi geri bildirimdir.
                Button {
                    vm.dismissScene()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: normalize(14), weight: .bold))
                        .foregroundStyle(Color.rdlMetin.opacity(0.7))
                        .frame(width: normalize(36), height: normalize(36))
                        .background(Circle().fill(Color.white.opacity(0.08)))
                }
                .buttonStyle(ScaleButtonStyle())
            }
            .padding(.horizontal, normalizeWidth(16))
            .padding(.top, normalizeHeight(8))

            Text(wornSet != nil ? AppLocale.t("daily.header.order") : AppLocale.t("daily.header.plain"))
                .foregroundStyle(wornSet?.accent ?? Color.brandGold)
                .rdlYazi(.bolum)

            Text(headerTitle)
                .font(.inter(normalize(20), weight: .bold))
                .foregroundStyle(Color.rdlMetin)
                .multilineTextAlignment(.center)
        }
    }

    // MARK: Streak (kozmetik seri — ödül matematiğine girmez)

    private var streakSection: some View {
        HStack(spacing: normalizeWidth(8)) {
            // W8 (F4.2) — kazanılmamış işaret basılmaz: streak 0'da rozet YOK
            // (kazanılmamış T7 + halo "başlamadın" yazısının yanında yalan
            // söylüyordu). Yer tutucu layout'u korur (StreakHub emsali).
            if (vm.home?.streak?.current ?? 0) > 0 {
                StreakBadgeView(
                    streak: vm.home?.streak?.current ?? 0,
                    size: normalize(40),
                    showHalo: true
                )
            } else {
                Color.clear.frame(width: normalize(40), height: normalize(40))
            }

            // ZERO LAW (Doktrin 2. Kural) — "DAY 0" / "BEST 0" yerine kelime.
            // Sahte sayı YOK: sayaç kımıldamadıysa gün-bir eşiği bildirilir.
            let cur = vm.home?.streak?.current ?? 0
            let best = vm.home?.streak?.longest ?? 0

            VStack(alignment: .leading, spacing: 2) {
                Text(cur > 0 ? AppLocale.t("daily.returnStreak.day", cur)
                             : AppLocale.t("daily.returnStreak.zero", ZeroLaw.dayOne))
                    .font(.monoOlcekli(normalize(12), relativeTo: .footnote, weight: .black))
                    .foregroundStyle(Color.rdlMetin)
                    .tracking(1)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .contentTransition(.numericText())
                    .accessibilityLabel(ZeroLaw.daysVoice(cur, noun: AppLocale.t("a11y.noun.dayReturnStreak")))

                Text(AppLocale.t("daily.returnStreak.best", best > 0 ? "\(best)" : ZeroLaw.unmarked))
                    .foregroundStyle(Color.rdlAltinMetin.opacity(0.8))
                    .rdlYazi(.bolum)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .accessibilityLabel(ZeroLaw.recordVoice(best, label: AppLocale.t("a11y.noun.bestReturnStreak")))

                // Z-11 — kayıp MUTLAK değil: seri sıfırlansa da PARKUR
                // kaldığı günden sürer. Yalnız gerçekten sıfırlanan oyuncuya
                // (cur==0, best>0) ve sayılar sunucu gerçeğinden.
                if cur == 0, best > 0,
                   let day = vm.home?.today?.cycleDay,
                   let total = vm.home?.track?.count, total > 0 {
                    Text(AppLocale.t("daily.return.trackKept", day, total))
                        .font(.inter(normalize(10), weight: .medium))
                        .foregroundStyle(Color.rdlMetin.opacity(0.65))
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                }
            }
            Spacer()
        }
        .padding(.horizontal, normalizeWidth(20))
        .padding(.top, normalizeHeight(6))
    }

    // MARK: Bugün odak kartı

    @ViewBuilder
    private var todayFocusCard: some View {
        if let today = vm.home?.today,
           let slot = vm.home?.track?.first(where: { $0.day == today.cycleDay }) {
            VStack(spacing: normalizeHeight(8)) {
                if let item = slot.items.first {
                    ItemIcon(itemCode: item.itemCode, imageUrl: nil, size: normalize(44))
                    if slot.gold > 0 {
                        // i18n:[K] — "+N GOLD" nesir değil, KANONİK BİRİM
                        // etiketi. `Gold` F3.1'de [K]; sayı+birim ikilisinin
                        // TR karşılığı yoktur ve olsaydı para dilini bölerdi.
                        Text("+\(slot.gold) GOLD")
                            .font(.system(size: normalize(13), weight: .black, design: .monospaced))
                            .foregroundStyle(Color.rdlAltinMetin)
                            .contentTransition(.numericText())
                    }
                } else {
                    // i18n:[K] — yukarıdaki mührün ikizi (büyük punto varyantı).
                    Text("+\(slot.gold) GOLD")
                        .font(.system(size: normalize(24), weight: .black, design: .monospaced))
                        .foregroundStyle(Color.rdlAltinMetin)
                        .contentTransition(.numericText())
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, normalizeHeight(12))
            .holoFrame(accent: .orange, label: AppLocale.t("dailyReturn.chip.day", today.cycleDay))   // EN DAY 3 · TR GÜN 3
            .padding(.horizontal, normalizeWidth(20))
        }
    }

    // MARK: CTA

    @ViewBuilder
    private var ctaSection: some View {
        VStack(spacing: normalizeHeight(8)) {
            // HATA YERİNDE (Kasa `durumSatiri` emsali): `errorMessage` yalnız
            // `claim()`ten gelir; ret, basılan CLAIM'in hemen üstünde söylenir.
            if let error = vm.errorMessage {
                errorCard(error)
            }
            if let today = vm.home?.today {
                if today.toplanabilir {
                    Button {
                        hapticFeedback()
                        vm.claim()
                    } label: {
                        Group {
                            if vm.isClaiming {
                                ProgressView().tint(Color.inkOnGold)
                            } else {
                                Text(AppLocale.t("daily.claimDay", today.cycleDay))
                                    .font(.system(size: normalize(14), weight: .black, design: .monospaced))
                                    .tracking(1.5)
                            }
                        }
                        .foregroundStyle(Color.inkOnGold)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, normalizeHeight(16))
                        .background(
                            RoundedRectangle(cornerRadius: normalize(12))
                                .fill(
                                    LinearGradient(
                                        colors: [Color.brandGold, Color.brandAmber],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                        )
                    }
                    .buttonStyle(LFAPressStyle())
                    .disabled(vm.isClaiming)
                } else if today.baglamaGerekli {
                    // KARAR 53 (d/e): sunucu bu hesabın toplamasını reddeder →
                    // CLAIM çizilmez; ödül duvarının tek metni + bağlama yolu.
                    SKOdulDuvari(kaynak: "daily_return")
                } else {
                    claimedState
                }
            }
        }
        .padding(.horizontal, normalizeWidth(20))
        .padding(.bottom, normalizeHeight(20))
        .padding(.top, normalizeHeight(8))
    }

    private var claimedState: some View {
        VStack(spacing: normalizeHeight(8)) {
            HStack(spacing: normalizeWidth(6)) {
                Image(systemName: "checkmark.seal.fill")
                    .foregroundStyle(Color.brandCyan)
                Text(AppLocale.t("daily.return.claimed"))
                    .font(.inter(normalize(13), weight: .semibold))
                    .foregroundStyle(Color.rdlMetin.opacity(0.85))
            }

            // Countdown pill — yalnız sahne görünürken tiklar (kozmetik;
            // claimability her zaman server alanından).
            //
            // KADANS (PK-teknik-21): bir sonraki claim genellikle SAATLER
            // ötede (00:00 UTC). Saniyede bir uyanmak "19:23:45"→"19:23:44"
            // dışında hiçbir şey üretmiyordu; sahne açık kaldıkça saf pil
            // yakıyordu. Kadans artık kalan süreden türer — son 5 dakikada
            // yine saniyelik, yani gece yarısına inişte hiçbir saniye atlanmaz.
            SKSayacTakvimi(.countdown(secondsLeft: vm.secondsUntilNextClaim())) { context in
                Text(vm.countdownText(now: context.date))
                    .font(.system(size: normalize(12), weight: .black, design: .monospaced))
                    .foregroundStyle(Color.rdlAltinMetin)
                    .skHarfAraligi(1.5)
                    .padding(.horizontal, normalizeWidth(12))
                    .padding(.vertical, normalizeHeight(6))
                    .background(Capsule().fill(Color.white.opacity(0.06)))
                    .skTekSatir()
                    .accessibilityLabel(vm.countdownSesli(now: context.date))   // X347: VoiceOver kısaltmasız süre
            }

            // MONEY IN — günlük habit → GÖRÜNÜR pass momentum köprüsü. Leaf: Highway
            // Pass VM OBSERVE EDİLMEZ (imperatif .shared.home). Karanlık/veri-yok/max →
            // hiç çizilmez (nötr). Tap: sahneyi kapat + Highway Pass'e git (conversion).
            HighwayPassProximityNudge {
                SFXManager.shared.playEnhanced(.step, haptic: .light)
                vm.dismissScene()
                router.pushHighwayPass()
            }

            Button {
                SFXManager.shared.playEnhanced(.step, haptic: .light)
                vm.dismissScene()
                // Z-12 — dürtmesiz halde CTA vaadini TESLİM eder: söz "mata
                // dön"se varış mat'tır (söz-varış kopukluğu yasağı, C-18 dersi).
                if !passNudgeVisible { router.pushLFAPlay() }
            } label: {
                // 🔴 G5 — BİR EKRANIN BİR TANE "ŞİMDİ BUNU YAP"I OLUR
                //    (2026-09-14). Gün tahsil edilebilirken bu ekran İKİ tam
                //    genişlikte DOLU tuş basıyordu: altın "CLAIM DAY N" ve
                //    camgöbeği "CONTINUE". İkisi de aynı ağırlıkta bağırıyor,
                //    oyuncu seçmek zorunda kalıyordu — ve seçim bir maliyettir.
                //    Oysa sıra bellidir: ÖNCE kazandığını al, SONRA devam et.
                //
                //    ⚠ Tuş KALDIRILMADI — ikincilleştirildi. Kaldırmak bir
                //      çıkışı yok ederdi (ESC kuralı); ikincilleştirmek
                //      SIRAYI söyler. Tahsil bitince (ya da tahsil edilecek
                //      bir şey yokken) bu tuş TEK birincil olur ve dolar.
                let ikincil = vm.home?.today?.claimable == true
                Text(passNudgeVisible
                    ? AppLocale.t("daily.return.cta.continue")
                    : AppLocale.t("daily.return.cta.backToMat"))
                    .font(.system(size: normalize(14), weight: .black, design: .monospaced))
                    .tracking(1.5)
                    .foregroundStyle(ikincil ? Color.brandCyan : Color.inkOnAccent)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, normalizeHeight(12))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(12))
                            .fill(ikincil ? Color.clear : Color.brandCyan)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(12))
                            .strokeBorder(Color.brandCyan.opacity(ikincil ? 0.55 : 0),
                                          lineWidth: 1)
                    )
            }
            .buttonStyle(LFAPressStyle())
        }
    }

    // MARK: Hata + Footer

    private func errorCard(_ message: String) -> some View {
        VStack(spacing: normalizeHeight(8)) {
            Text(message)
                .font(.inter(normalize(11), weight: .medium))
                .foregroundStyle(Color.brandRed.opacity(0.9))
                .multilineTextAlignment(.center)

            Button {
                hapticFeedback()
                vm.claim()
            } label: {
                Text(AppLocale.t("daily.tryAgain"))
                    .font(.inter(normalize(12), weight: .bold))
                    .foregroundStyle(Color.brandCyan)
            }
            .buttonStyle(ScaleButtonStyle())
        }
        .padding(.horizontal, normalizeWidth(20))
    }

    private var footer: some View {
        VStack(spacing: normalizeHeight(4)) {
            // BİRİKİM — jenerik "return tomorrow" satırı yerine kalıcı dönüş
            // hafızası (Return Tenure Ledger). "Return tomorrow" nudge'ı zaten
            // claimedState + countdown pill'de var; bu slot artık geçmişi taşır.
            Text(returnMemoryLine)
                .font(.inter(normalize(11), weight: .medium))
                .foregroundStyle(Color.rdlSoluk)

            // YÜKÜMLÜLÜK — GERÇEK Order-gerçeği tek satır: "Order'ın bugün sana
            // muhtaç." Server-authoritative Convergence standings'ten okunur;
            // veri yoksa GİZLİ (koşullu render → sıfır regresyon). Peak dönüş
            // anında DailyReturn → Orders → LFA döngüsünü tek nefeste kurar;
            // sahnenin kozmetik Order kelimelerini nihayet Order GERÇEĞİYLE
            // eşler (mevcut durum aslında daha az dürüst — Order der, göstermez).
            if let ob = orderObligation {
                Text(ob.text)
                    .font(.inter(normalize(10), weight: .semibold))
                    .foregroundStyle(ob.accent.opacity(0.85))
            }

            // Ryu — ustanın kendi sözü seni dönüşte karşılar (aidiyet;
            // kuşanılan doktrinin doctrineLine'ı, worn accent). Statik metin,
            // yeni efekt yok; aşağıdaki transparency satırı guardrail korunur.
            if let worn = wornSet {
                Text(worn.doctrineLine)
                    .font(.inter(normalize(10), weight: .semibold))
                    .foregroundStyle(worn.accent.opacity(0.75))
            }

            // Şeffaflık satırı — deterministik tablo, sürpriz yok (guardrail).
            Text(AppLocale.t("daily.transparency"))
                .font(.inter(normalize(10), weight: .regular))
                .foregroundStyle(Color.rdlSolukIkincil)
        }
        .multilineTextAlignment(.center)
        .padding(.horizontal, normalizeWidth(24))
        .padding(.top, normalizeHeight(4))
    }
}

// MARK: - Highway Pass proximity nudge (günlük dönüş → görünür sezon momentum)
//
// Ryu / MONEY IN — günlük dönüş habit'ini GÖRÜNÜR pass ilerlemesine (Core 2:
// tier momentum) ve KAPANAN sezon penceresine (Core 6) bağlar; premium pass
// conversion pull'unu günlük ritme köprüler. Leaf: HighwayPassViewModel OBSERVE
// EDİLMEZ — `.shared.home` IMPERATİF okunur (düz property read subscription
// kurmaz; MainTabView tap re-render invariant'ı + host'un observation-yok kuralı
// korunur). Host onAppear/foreground fetchIfStale ile cache'i ısıtır → claim
// round-trip'i veriyi hazır eder. Yeni full-screen host YOK → karşılıklı
// exclusion gate gerekmez (inline card).
//
// DÜRÜSTLÜK: tüm değerler server-gerçeği (progress.tier / xpIntoTier /
// xpForNextTier / season.endsAt / tiers). Daily-return claim HXP GRANT ETMEZ —
// DailyReturnReward DTO'sunda HXP alanı yok — bu yüzden "Today's return +X HXP"
// satırı GÖSTERİLMEZ (yanıltıcı olurdu); yalnız dürüst durum/proximity nudge'ı.
// brandGold satılana KULLANILMAZ → accent kuşanılan doktrin ya da amber.
// Karanlık/veri-yok/max-out → hiç çizilmez (nötr, sıfır regresyon).
private struct HighwayPassProximityNudge: View {
    let onOpen: () -> Void

    private struct Nudge { let icon: String; let line: String; let sub: String; let accent: Color }

    var body: some View {
        Group {
            if let model = resolve() {
                Button(action: onOpen) {
                    HStack(spacing: normalizeWidth(8)) {
                        Image(systemName: model.icon)
                            .font(.system(size: normalize(13), weight: .bold))
                            .foregroundStyle(model.accent)
                            .frame(width: normalize(18))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(model.sub)
                                .foregroundStyle(model.accent.opacity(0.85))
                                .rdlYazi(.satir)
                            Text(model.line)
                                .font(.inter(normalize(11), weight: .semibold))
                                .foregroundStyle(Color.rdlMetin.opacity(0.9))
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        Spacer(minLength: 0)
                        Image(systemName: "chevron.right")
                            .font(.system(size: normalize(11), weight: .bold))
                            .foregroundStyle(Color.rdlSolukIkincil)
                    }
                    .padding(.horizontal, normalizeWidth(12))
                    .padding(.vertical, normalizeHeight(12))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(12))
                            .fill(Color.white.opacity(0.05))
                            .overlay(
                                RoundedRectangle(cornerRadius: normalize(12))
                                    .strokeBorder(model.accent.opacity(0.35), lineWidth: 0.8)
                            )
                    )
                }
                .buttonStyle(ScaleButtonStyle())
            }
        }
    }

    // MARK: Resolve — imperatif (HighwayPassViewModel OBSERVE EDİLMEZ)

    /// Kuşanılan doktrin accent'i (worn) ya da amber — brandGold DEĞİL (earned-only).
    private var accent: Color {
        IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")?.accent ?? Color.brandAmber
    }

    private func resolve() -> Nudge? {
        guard let home = HighwayPassViewModel.shared.home, home.available,
              let season = home.season, season.maxTier > 0,
              let progress = home.progress
        else { return nil }
        let ac = accent

        // 1) Sezon GERÇEKTEN kapanıyor (endsAt ≤48h & >0) — HighwayPassView.isFinalWindow
        //    aynası; dürüst aciliyet: claim edilmemiş tier'lar reset'te kilitlenir.
        if let closeText = closingText(season.endsAt) {
            return Nudge(
                icon: "hourglass",
                line: String(format: AppLocale.t("daily.nudge.closing"), closeText, progress.tier),
                sub: AppLocale.t("daily.nudge.closing.sub"),
                accent: ac
            )
        }

        // 2) Premium proximity — bir üst tier'da (progress.tier+1) sahip olunmayan
        //    PREMIUM ödül varsa "1 tier from X" (server tiers'tan gerçek ödül adı).
        // SATILAMAYANIN DÜRTMESİ OLMAZ (2026-08-12): bu dürtme oyuncuyu
        // premium şeride bir tier uzakta olduğuna ikna ediyor — ama şerit
        // satın alınamıyorsa bu, gidilemeyecek bir kapının reklamıdır.
        // `hasPremium` "tanımlı mı", `premiumPurchasable` "satılıyor mu".
        if season.premiumPurchasable == true, !progress.premium,
           let reward = premiumRewardName(home.tiers, at: progress.tier + 1) {
            return Nudge(
                icon: "lock.open.fill",
                line: AppLocale.t("daily.nudge.proximity", reward),
                // i18n:[K] — ÜRÜN ADI (sezon pass SKU'su). Çevrilmez.
                sub: "HIGHWAY PASS",
                accent: ac
            )
        }

        // 3) Tier momentum — görünür ilerleme (default; sezon aktifken hep).
        if progress.tier >= season.maxTier || progress.xpForNextTier <= 0 {
            return Nudge(
                icon: "flag.checkered",
                line: AppLocale.t("daily.nudge.top", progress.tier),
                // i18n:[K] — ÜRÜN ADI (sezon pass SKU'su). Çevrilmez.
                sub: "HIGHWAY PASS",
                accent: ac
            )
        }
        let remaining = max(0, progress.xpForNextTier - progress.xpIntoTier)
        return Nudge(
            icon: "chevron.up.circle.fill",
            line: AppLocale.t("daily.nudge.momentum", progress.tier, remaining, progress.tier + 1),
            // i18n:[K] — ÜRÜN ADI (sezon pass SKU'su). Çevrilmez.
            sub: "HIGHWAY PASS",
            accent: ac
        )
    }

    /// endsAt ≤48h & >0 iken dürüst kalan-süre metni; değilse nil (HighwayPassView
    /// isFinalWindow ile aynı 48h eşiği). <1h → "within the hour", <24h → "in Xh",
    /// değilse → "in Nd" (yukarı yuvarlanır: 1 veya 2). Sahte tarih/uzatma yok.
    private func closingText(_ iso: String) -> String? {
        let withFractional = ISO8601DateFormatter()
        withFractional.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        let plain = ISO8601DateFormatter()
        guard let end = withFractional.date(from: iso) ?? plain.date(from: iso) else { return nil }
        let secs = end.timeIntervalSinceNow
        guard secs > 0, secs <= 48 * 3600 else { return nil }
        if secs < 3600 { return AppLocale.t("daily.closing.hour") }
        if secs < 86400 { return AppLocale.t("daily.closing.hours", Int(secs / 3600)) }
        return AppLocale.t("daily.closing.days", Int((secs / 86400).rounded(.up)))
    }

    /// progress.tier+1'deki sahip-olunmayan PREMIUM ödülün kısa adı (server tiers;
    /// node görselindeki gösterimle aynı öncelik: +Gold > label > yok).
    private func premiumRewardName(_ tiers: [SeasonTierDTO]?, at tier: Int) -> String? {
        guard let t = tiers?.first(where: { $0.tier == tier && $0.track == "PREMIUM" }),
              !t.claimed else { return nil }
        if t.deltaGold > 0 { return "+" + formattedQuantity(t.deltaGold, dil: AppLocale.paraDili) + " Gold" }
        if let label = t.label, !label.isEmpty { return label }
        return nil
    }
}
