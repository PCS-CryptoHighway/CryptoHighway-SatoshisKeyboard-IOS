//
//  DojoReturnCardHost.swift
//  CryptoHighway
//
//  KALP döngüsü — hurt→train linki. CryptoMarket'te GERÇEK likidasyon (THE HURT)
//  overlay'i söndükten SONRA alttan kayan "The Dōjō Waits" dönüş kartı. Acı bir
//  çıkışsız (dead-end) değil; oyuncuyu eğitim döngüsünün kalbine — LFA dōjō'suna —
//  geri çağırır (eli bile).
//
//  Vizyon: LFA'da eğitil → CryptoMarket'te test → ACI → LFA'ya DÖN → tekrar.
//  Bu kart o son oku (ACI→DÖN) ilk kez GERÇEK navigasyonla kapatır. PnLCelebration
//  zaten "the dōjō was for this" DER ama şimdiye kadar hiçbir yere route etmiyordu.
//
//  Kurallar (FounderPeakCardHost DNA'sı — birebir):
//  - Leaf host; yüksek-frekans store OBSERVE ETMEZ (LFA tap invariant'ı). Yalnız
//    .dojoReturnCandidate bildirimini dinler (nadir); gate'ler deneme ANINDA imperatif.
//  - DÜRÜST: sahte aciliyet/kıtlık YOK. Yalnız GERÇEK likidasyonda tetiklenir
//    (server closeReason == LIQUIDATION → RealizePopHost). Dōjō, blowup'ı önleyecek
//    disiplini GERÇEKTEN eğitir → eğitici toparlanma daveti, harcama dürtüsü DEĞİL
//    (para yolu yok — yalnız tab-switch). "True Mind Education" + "trading is risky"
//    ile birebir hizalı.
//  - Dark pattern YOK: backdrop-tap + swipe-down + "Not now" üçü de kapatır.
//  - Bottom-card = full-screen replay host DEĞİL → replay sting exclusion'ı GEREKMEZ;
//    ama quietForAutoPresent'e tabi (omegatsu/daily/founder/purchase ile çakışmaz) +
//    kendi dojoReturnActive bayrağını yakar (simetrik gate).
//  - Kuşanmasız → nötr (brandCyan dōjō aksanı, sıfır regresyon). brandGold YOK.
//
//  🔒 MÜHÜR — BU HOST BİR "İLK" İDDİASI TAŞIMAZ (2026-08-22)
//
//  Buradaki `firstHurt` bir DEPOLANMIŞ GERÇEK DEĞİL, bildirim yükünden gelen
//  bir kopya seçicisidir (`note.object as? Bool` → `returnLine(worn:firstHurt:)`).
//  Kart oyuncuya "ilk" demez, saymaz, hiçbir bayrak yazmaz; yalnız daveti bir
//  tık daha açık kurar. Bu AYRIM KASITLIDIR ve korunur.
//
//  NEDEN yazılı: "halka" (ring) sistemi — tören yasalarının kullanıcı-başına
//  monotonik sunucu çapası — İKİ DEPODA DA YOKTUR (ölçüm 2026-08-22:
//  `UserRingState|deepestIndex|crossedNow|getRingState` = 0 isabet; VAKUM:
//  `grep -c '^model ' prisma/schema.prisma` = 129, tarama gerçekten koştu).
//  Tek gerçek çapa `PnLCelebrationOverlay`in CİHAZ YEREL `hasSeenFirstLiquidation`
//  bayrağıdır ve iki yönde de yanılır (yeniden kurulumda İKİNCİ KEZ "ilk" der;
//  aynı cihazdaki ikinci hesapta töreni HİÇ oynatmaz). Mührün tamamı
//  `RealizeSpec.firstHurt` tanımındadır.
//
//  ⛔ Dolayısıyla bu karta "THE FIRST FALL" rozeti/başlığı EKLENMEZ ve
//  `firstHurt` burada kalıcılaştırılmaz: çapasız bir "ilk" iddiasını ikinci
//  bir yüzeye kopyalamak, yanlışı iki yerde söylemek olur. Halka kurulduğunda
//  (sunucu alanı + yalnız-sunucu geçiş anı) bu paragraf birlikte güncellenir.
//  NÖBET: `tools/numbers/ilk_iddia_capasi_guard.py`.
//

import SwiftUI

struct DojoReturnCardHost: View {
    @EnvironmentObject var router: MainFlowRouter
    @State private var isPresented = false
    @State private var firstHurt = false
    // Z-12 — aradan geçen süre İSİMLENDİRİLİR (suçlamaz): son chain damgası
    // yerel gerçek; 2+ günse tek soluk satır. Veri yoksa satır hiç çizilmez.
    @AppStorage("lfaLastChainTs") private var lastChainTs: Double = 0
    /// 🔒 SÜRE MATEMATİĞİ DOĞRUDUR — UTC'ye ÇEVRİLMEYECEK (2026-08-17).
    ///
    /// Bu satır bir K1 sınıfı kusur SANILDI ve UTC'ye çevrildi; ölçüm
    /// ÇÜRÜTTÜ ve değişiklik GERİ ALINDI. Kayda geçer, çünkü aynı yanlış
    /// düzeltme bir sonraki denetimde tekrar önerilecektir.
    ///
    /// REFERANSI EKRANDAKİ CÜMLE BELİRLER, ve cümle bir SÜRE iddiasıdır:
    ///     EN "%d DAYS AWAY"  ·  TR "%d GÜN ARADAN SONRA"
    /// "N gün uzaktaydın" — takvim atlaması değil, GEÇEN SÜRE. UTC gün farkı
    /// bunu ABARTIR:
    ///     pazartesi 23:59 zincir · çarşamba 00:01 dönüş
    ///       gerçek yokluk ≈ **24 saat** (1 gün)
    ///       UTC gün farkı  = **2**  → ekranda "2 DAYS AWAY" = YANLIŞ
    /// Yani UTC'ye çevirmek kusuru düzeltmez, cümleyi yalancı yapar.
    ///
    /// ⚖ KURAL — GÜN SAYISI, REFERANSININ SAATİNDE ÖLÇÜLÜR (tam metni
    /// `DayClock.swift` başlığında): sunucunun PUANLADIĞI şeyi sayıyorsan UTC
    /// (`MainTabView.streakAtRisk` · `StreakHubView.computeActivityPhase` —
    /// K1 orada haklıydı, seri UTC'de kesiliyor); oyuncunun YAŞADIĞI süreyi
    /// söylüyorsan süre matematiği (burası). İkisini karıştırmak, K1'in
    /// kapattığı hatanın AYNA GÖRÜNTÜSÜDÜR.
    ///
    /// ⓘ Ve doktrin belgesinin (`CHAIN_NESTING_VERDICTS.md:79`) `lastChainTs`
    /// şikâyeti BU SATIR İÇİN DEĞİL: orada eleştirilen şey, cihaz-yerel
    /// damganın FAZ 1.7 YÖNLENDİRME KAPISINA tek kaynak yapılmasıydı
    /// (yeniden kurulumda 0 → o gün antrenman yapan oyuncu yine yönlendirilir).
    /// O genişletmeye HAYIR hükmü verildi — gerekçesi `MainTabView`
    /// `handleRootAppear` içindeki mühürde.
    private var daysAway: Int {
        guard lastChainTs > 0 else { return 0 }
        return Int((Date().timeIntervalSince1970 - lastChainTs) / 86_400)
    }
    @State private var retryBudget = 0

    var body: some View {
        ZStack(alignment: .bottom) {
            if isPresented {
                // Backdrop — tap ile kapanır (dark pattern yok).
                Color.black.opacity(0.45)
                    .ignoresSafeArea()
                    // his:[YOK] — arka plana dokunup kapatma — kolay çıkış, dark pattern yok; ek his çıkışı bir olaya çevirir.
                    .onTapGesture { dismiss(reason: "backdrop") }
                    .transition(.opacity)

                card
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .zIndex(1)
            }
        }
        // 15.4 · VoiceOver kaçış (iki parmak Z): arka plana dokunmanın erişilebilir ikizi
        .accessibilityAction(.escape) { if isPresented { dismiss(reason: "escape") } }
        .animation(.spring(response: 0.42, dampingFraction: 0.85), value: isPresented)
        .onReceive(
            NotificationCenter.default.publisher(for: .dojoReturnCandidate)
        ) { note in
            // Kart görünürken yeni likidasyon gelirse copy'yi ortada değiştirme.
            guard !isPresented else { return }
            firstHurt = (note.object as? Bool) ?? false
            retryBudget = 12
            // ADAYLIK — "tetik oranı"nın PAYDASI. `dedupe` şart: retry döngüsü
            // aynı adaylığı 12 kez sayarsa oran uydurma olur.
            FunnelTelemetry.shared.emit(
                .dojoReturn,
                props: ["k": "candidate", "d": String(daysAway)],
                dedupe: "dojoReturn.candidate"
            )
            schedulePresentAttempt(after: 0.6)
        }
        // Denetim fix — kart açıkken achievement kutlaması gelirse (full-screen,
        // yüksek öncelik) kart SESSİZCE kapanır; üst üste iki sunum olmaz.
        // Yeni notification yok (.achievementUnlocked mevcut eksen).
        .onReceive(
            NotificationCenter.default.publisher(for: .achievementUnlocked)
        ) { _ in
            if isPresented { dismiss(reason: "achievement") }
        }
        // Denetim fix — host sökülürse (nadir: force-logout vb.) statik bayrak
        // sızmasın; auto-present kapıları kilitli kalmasın.
        .onDisappear {
            if isPresented {
                CelebrationExclusion.dojoReturnActive = false
                isPresented = false
            }
        }
    }

    // MARK: - Kart

    private var card: some View {
        let worn = IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")
        // Dōjō/LFA aksanı — kuşanılıysa doktrin sesi, yoksa marka cyan. brandGold DEĞİL
        // (kazanılmadı); brandRed DEĞİL (acı geçti, bu sakin toparlanma daveti).
        let accent = worn?.accent ?? .brandCyan
        let line = Self.returnLine(worn: worn, firstHurt: firstHurt)

        return VStack(spacing: normalizeHeight(12)) {
            // Tutamaç çizgisi (swipe ipucu)
            Capsule()
                .fill(Color.white.opacity(0.2))
                .frame(width: normalizeWidth(36), height: 4)

            // Başlık şeridi
            HStack(spacing: normalizeWidth(6)) {
                Image(systemName: "scope")
                    .font(.system(size: normalize(14), weight: .black))
                Text(AppLocale.t("dojo.return.waits"))
                    .font(.system(size: normalize(11), weight: .black, design: .monospaced))
                    .tracking(1.4)
            }
            .foregroundStyle(accent)

            // Z-12 — aradan geçen gün, davetin üstünde soluk mono (2+ gün).
            if daysAway >= 2 {
                Text(AppLocale.t("dojo.return.daysAway", daysAway))
                    .font(.system(size: normalize(9), weight: .bold, design: .monospaced))
                    .tracking(1.5)
                    .foregroundStyle(.white.opacity(0.4))
            }

            // Tek satır dönüş daveti (worn doktrin aksanı / firstHurt varyantı).
            Text(line)
                .font(.inter(normalize(13), weight: .semibold))
                .foregroundStyle(.white.opacity(0.82))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, normalizeWidth(8))

            // Worn unvan mührü (kuşanılıysa — "eli bile" o kimliğin sesiyle).
            if let worn {
                Text(worn.title)
                    .font(.system(size: normalize(10), weight: .heavy, design: .monospaced))
                    .tracking(3)
                    .foregroundStyle(accent.opacity(0.7))
            }

            // CTA — dōjō'ya GERÇEK route (tek buton, KANITLANMIŞ tab-switch).
            Button {
                enterDojo()
            } label: {
                Text(AppLocale.t("dojo.return.enter"))
                    .font(.system(size: normalize(14), weight: .black, design: .monospaced))
                    .tracking(1)
                    .foregroundStyle(Color.inkOnAccent)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, normalizeHeight(14))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(14))
                            .fill(accent)
                    )
            }
            .buttonStyle(LFAPressStyle())

            // Kolay çıkış — dark pattern yok.
            // his:[YOK] — 'şimdi değil' — reddi ödüllendirmek de cezalandırmak da yanlış; kapanış sessiz kalır.
            Button {
                dismiss(reason: "later")
            } label: {
                Text(AppLocale.t("dojo.return.notNow"))
                    .font(.inter(normalize(13), weight: .semibold))
                    .foregroundStyle(.white.opacity(0.55))
                    .padding(.vertical, normalizeHeight(6))
            }
            .buttonStyle(ScaleButtonStyle())
        }
        .padding(.horizontal, normalizeWidth(20))
        .padding(.top, normalizeHeight(18))
        .padding(.bottom, normalizeHeight(28))
        .frame(maxWidth: .infinity)
        .background(
            UnevenRoundedRectangle(
                topLeadingRadius: normalize(24),
                topTrailingRadius: normalize(24)
            )
            .fill(Color.deepNavy)
            .overlay(
                UnevenRoundedRectangle(
                    topLeadingRadius: normalize(24),
                    topTrailingRadius: normalize(24)
                )
                .strokeBorder(accent.opacity(0.35), lineWidth: 1.2)
            )
        )
        .gesture(
            DragGesture(minimumDistance: 24)
                .onEnded { value in
                    if value.translation.height > 40 {
                        dismiss(reason: "swipe")
                    }
                }
        )
    }

    // MARK: - Present gating (imperatif — observation YOK)

    private func schedulePresentAttempt(after delay: TimeInterval) {
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
            tryPresent()
        }
    }

    private func tryPresent() {
        guard !isPresented else { return }

        // Denetim fix (HIGH, build 205) — zaten dōjō'daysa davet GEREKSİZ ve
        // retry ile "LFA'dan çıkınca takip eden kart" olurdu (davet→takip,
        // dark-pattern kokusu). Retry DEĞİL, adayı DÜŞÜR.
        if router.selectedBottomTab == .streak {
            // Aday DÜŞTÜ (retry değil): oyuncu zaten dōjō'da, davet gereksiz.
            FunnelTelemetry.shared.emit(
                .dojoReturn, props: ["k": "in_dojo"], dedupe: "dojoReturn.in_dojo"
            )
            return
        }

        let disclaimerPending =
            !UserDefaults.standard.bool(forKey: "hasSeenFirstLaunchDisclaimer")
        // Denetim fix (HIGH) — coronation + achievement quietForAutoPresent'te
        // DEĞİL (replay-eksenli ayrı flag'ler); DojoHandoffHost ile aynı hizada
        // açıkça bekle → taç töreni/achievement üstüne bottom-card binmez.
        let busy = !CelebrationExclusion.quietForAutoPresent
            || CelebrationExclusion.purchaseAscensionActive
            || CelebrationExclusion.achievementActive
        let dailySceneOpen = DailyReturnViewModel.shared.isScenePresented

        if disclaimerPending || busy || dailySceneOpen {
            // Kaybın NEREDE olduğunu ayırır: kart gösterilmediyse sebebi
            // "aday yoktu" mu, "meşguldü" mü? İkisi farklı iş kalemidir.
            FunnelTelemetry.shared.emit(
                .dojoReturn, props: ["k": "busy"], dedupe: "dojoReturn.busy"
            )
            retryScheduleIfBudget()
            return
        }

        CelebrationExclusion.dojoReturnActive = true
        SFXManager.shared.haptic(.light)
        // "Tetik oranı" = shown / candidate — PAYI burasıdır.
        FunnelTelemetry.shared.emit(
            .dojoReturn, props: ["k": "shown", "d": String(daysAway)],
            dedupe: "dojoReturn.shown"
        )
        isPresented = true
    }

    private func retryScheduleIfBudget() {
        guard retryBudget > 0 else { return }
        retryBudget -= 1
        schedulePresentAttempt(after: 2.0)
    }

    // MARK: - Actions

    private func dismiss(reason: String) {
        FunnelTelemetry.shared.emit(.dojoReturn, props: ["k": "dismiss"])
        CelebrationExclusion.dojoReturnActive = false
        isPresented = false
    }

    private func enterDojo() {
        hapticFeedback()
        // Kartın DEĞERİ = enter / shown. Tetik oranından AYRI bir sorudur:
        // biri "kart görünebiliyor mu", diğeri "görününce işe yarıyor mu".
        FunnelTelemetry.shared.emit(.dojoReturn, props: ["k": "enter"])
        CelebrationExclusion.dojoReturnActive = false
        isPresented = false
        // KANITLANMIŞ tab-switch (DailyChallenge "Take Today's Position" deseni:
        // selectedBottomTab + activeTab). .streak = LFAPlayView = dōjō. Path'i
        // temizle → LFAPlayView kökünde (eğitim ekranı) aç.
        router.streakPath.removeAll()
        router.selectedBottomTab = .streak
        router.activeTab = .streak
    }

    // MARK: - Copy (doktrin sesi — aidiyet/eğitim, güç değil; statik metin)

    /// Dōjō dönüş daveti. firstHurt (ilk likidasyon = vizyonun öğretme anı) daha
    /// açık/güçlü; sonraki düşüşler sade. Kuşanılan doktrinin sesiyle (kanon unvan
    /// tonlarıyla uyumlu); sahte aciliyet/güç/değer iddiası YOK — yalnız çağrı.
    /// Z-12 HÜKMÜ (2026-08-14): bu havuz [K] · i18n:[K] — dōjō koç sesi (K4 kararının
    /// kardeşi), Localizable'a girmez; kuşanmış/kuşanmamış iki dal ZATEN var.
    // i18n:[K-BLOK] — DOKTRİN SESİ, fonksiyonun TAMAMI. Bu sekiz satır
    // betimleyici chrome DEĞİL, ustanın sesidir: "Stillness is speed." zaten
    // `MantraVault.earnable`ın mushin mantrasıdır ve orada [K] mühürlüdür.
    // F3.1: kazanılmış/doktrin dili tek dilde konuşur. Denetim "çevrilmemiş"
    // derse REDDEDİLİR.
    // ⚠ MÜHÜR FONKSİYONUN DIŞINDA DURUR: içeriden konulduğunda blok, ilk
    // `if` gövdesinde kapanıyor ve ikinci `switch` kapsam dışında kalıyordu
    // (ölçüldü — 8 satırın 4'ü hâlâ sayılıyordu).
    private static func returnLine(worn: IdentitySet?, firstHurt: Bool) -> String {
        if firstHurt {
            switch worn {
            case .bushido: return "The still hand is trained, not born. Return to the dōjō and sharpen it."
            case .tempest: return "The storm broke you. In the dōjō you learn to become it. Return."
            case .tetsu:   return "Iron is folded by the hammer that hurt it. Return to the forge."
            case nil:      return "Out here it costs. That is why the dōjō exists — go sharpen the hand."
            }
        }
        switch worn {
        case .bushido: return "Sharpen the hand. Stillness is speed."
        case .tempest: return "Sharpen the hand. Be the storm."
        case .tetsu:   return "Sharpen the hand at the forge."
        case nil:      return "Sharpen the hand. The dōjō waits."
        }
    }
}
