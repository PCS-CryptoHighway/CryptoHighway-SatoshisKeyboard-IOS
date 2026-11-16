//
//  FounderPeakCardHost.swift
//  CryptoHighway
//
//  MONEY IN peak-end hunisi — ilk KÂRLI kapanışın duygusal zirvesinde,
//  PnL kutlaması söndükten sonra ALTTAN kayan Founder kartı.
//
//  Kurallar:
//  - Host yüksek-frekans store OBSERVE ETMEZ (LFA tap invariant'ı);
//    founderVM/peakVM yayınları nadir. Gate'ler deneme ANINDA imperatif.
//  - Dark pattern YOK: "Maybe later" + backdrop-tap + swipe-down üçü de
//    kapatır; pencere sayacı GERÇEK (server-authoritative).
//  - founderFirstWinNudgeShown bayrağı yalnız kart FİİLEN sunulunca yakılır
//    (bloklu deneme hakkı sonraki kârlı kapanışa devreder).
//

import SwiftUI

struct FounderPeakCardHost: View {
    @EnvironmentObject var router: MainFlowRouter
    @ObservedObject private var peakVM = FounderPeakViewModel.shared
    @ObservedObject private var founderVM = FounderOfferViewModel.shared
    @State private var retryBudget = 0

    var body: some View {
        ZStack(alignment: .bottom) {
            if peakVM.isPresented {
                // Backdrop — tap ile kapanır.
                Color.rdlOrtu.opacity(0.45)
                    .ignoresSafeArea()
                    // his:[YOK] — arka plana dokunup kapatma — kolay çıkış.
                    .onTapGesture { peakVM.dismiss(reason: "backdrop") }
                    .transition(.opacity)

                FounderPeakCardView()
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .zIndex(1)
            }
        }
        // 15.4 · VoiceOver kaçış (iki parmak Z): arka plana dokunmanın erişilebilir ikizi
        .accessibilityAction(.escape) { if peakVM.isPresented { peakVM.dismiss(reason: "escape") } }
        .animation(.spring(response: 0.42, dampingFraction: 0.85), value: peakVM.isPresented)
        .onReceive(
            NotificationCenter.default.publisher(for: .founderFirstWinCandidate)
        ) { _ in
            guard !UserDefaults.standard.bool(forKey: "founderFirstWinNudgeShown") else { return }
            founderVM.fetchIfStale()
            retryBudget = 15
            schedulePresentAttempt(after: 0.8)
        }
    }

    private func schedulePresentAttempt(after delay: TimeInterval) {
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
            tryPresent()
        }
    }

    private func tryPresent() {
        guard !UserDefaults.standard.bool(forKey: "founderFirstWinNudgeShown"),
              !peakVM.isPresented
        else { return }

        // Kalıcı uygunluk: teklif gerçekten açık ve pencere canlı mı?
        guard let offer = founderVM.offer, offer.available, let pack = offer.pack,
              (founderVM.remainingSeconds() ?? 1) > 0
        else {
            // Teklif henüz fetch'lenmemiş olabilir — bütçeyle yeniden dene.
            retryScheduleIfBudget()
            return
        }

        // Anlık ortam gate'leri (imperatif — observation YOK):
        let disclaimerPending =
            !UserDefaults.standard.bool(forKey: "hasSeenFirstLaunchDisclaimer")
        let busy = !CelebrationExclusion.quietForAutoPresent
        let dailySceneOpen = DailyReturnViewModel.shared.isScenePresented
        let onLfaTab = router.selectedBottomTab == .lfa

        if disclaimerPending || busy || dailySceneOpen || onLfaTab {
            retryScheduleIfBudget()
            return
        }

        UserDefaults.standard.set(true, forKey: "founderFirstWinNudgeShown")
        peakVM.present(pack: pack)
    }

    private func retryScheduleIfBudget() {
        guard retryBudget > 0 else { return }
        retryBudget -= 1
        schedulePresentAttempt(after: 2.0)
    }
}

// MARK: - Kart

private struct FounderPeakCardView: View {
    // Leaf-host invariant'ı korunur: signalVM YALNIZ kart view'de (host değil),
    // kart yalnız present iken var → MainTabView observation'ı büyümez, LFA tap
    // re-render'ı etkilenmez. signalProgress LFA tap frekansında değişmez.
    @EnvironmentObject private var signalVM: SignalViewModel
    @ObservedObject private var peakVM = FounderPeakViewModel.shared
    @ObservedObject private var founderVM = FounderOfferViewModel.shared

    var body: some View {
        VStack(spacing: normalizeHeight(12)) {
            // Satın alma başarısı artık global TAÇ TÖRENİ (PurchaseAscension) —
            // sahne-içi makbuz kaldırıldı; buy() success peak card'ı dismiss eder.
            if let pack = peakVM.packSnapshot {
                offerContent(pack)
            }
        }
        .padding(.horizontal, normalizeWidth(20))
        .padding(.top, normalizeHeight(16))
        .padding(.bottom, normalizeHeight(24))
        .frame(maxWidth: .infinity)
        .background(
            UnevenRoundedRectangle(
                topLeadingRadius: normalize(24),
                topTrailingRadius: normalize(24)
            )
            .fill(Color.rdlDerinlik)
            .overlay(
                UnevenRoundedRectangle(
                    topLeadingRadius: normalize(24),
                    topTrailingRadius: normalize(24)
                )
                .strokeBorder(
                    LinearGradient(
                        colors: [Color.kervanAltini.opacity(0.6), Color.brandAmber.opacity(0.3)],
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    lineWidth: 1.4
                )
            )
        )
        .gesture(
            DragGesture(minimumDistance: 24)
                .onEnded { value in
                    if value.translation.height > 40 {
                        peakVM.dismiss(reason: "swipe")
                    }
                }
        )
        // GERÇEK founding sicilini garanti et — kart nadir açılır; tek GET,
        // silent-fail (CharacterHeroCard ile aynı desen). Yükleniyse fallback
        // vow gösterilir, veri dönünce sicil satırına yükselir.
        .onAppear { signalVM.fetchSignalProgress() }
    }

    // MARK: Teklif içeriği

    @ViewBuilder
    private func offerContent(_ pack: FounderPackDTO) -> some View {
        // Tutamaç çizgisi (swipe ipucu)
        Capsule()
            .fill(Color.white.opacity(0.2))
            .frame(width: normalizeWidth(36), height: 4)

        HStack(spacing: normalizeWidth(6)) {
            Image(systemName: "crown.fill")
                .font(.system(size: normalize(16), weight: .black))
            // FOUNDER İSİM ÇARPIŞMASI FIX'İ (inceleme kararı #1, build 232):
            // "kurucu/founder" YALNIZ ilk-10.000 ÜCRETSİZ hediyesinin adıdır
            // (mağaza vaadi + early-user grant). Ücretli $4.99 pack'in aynı
            // adı taşıması en ağır güven riskiydi: oyuncu "founder" sözünü
            // iki zıt şeyde okuyordu. Ücretli yüzeyin dili GENESIS.
            Text(LocalizedStringKey("genesis.window.open"))
                .rdlYazi(.eylem)
        }
        .foregroundStyle(Color.kervanAltini)

        Text(pack.name)
            .font(.inter(normalize(20), weight: .bold))
            .foregroundStyle(Color.rdlMetin)

        Text(FounderOfferViewModel.contentsLine(pack))
            .font(.inter(normalize(12), weight: .medium))
            .foregroundStyle(Color.rdlSolukIkincil)
            .multilineTextAlignment(.center)

        // MONEY IN — Ryu: pre-purchase AİDİYET vaadi, artık GERÇEK SİCİL ile.
        // Kuşanılan doktrin varsa Founder claim boş bir slogan değil — o kimliğin
        // sesiyle oyuncunun KENDİ biriken rekorunu kuruluşa mühürler: en uzun
        // nöbet · en derin chain · zirve efor · toplam oyun (hepsi all-time
        // yüksek-su-işareti, signalVM.signalProgress; StreakHub/Chronicle ile aynı
        // kaynak). ≥2 gerçek deed varsa sicil satırı çizilir ("dünya SENİN
        // hikâyeni founding'e kazır"); veri fakirse statik vow'a düşer (sıfır
        // regresyon). GÜÇ/DEĞER/İNDİRİM/aciliyet iddiası YOK; yalnız tanınma.
        // accent = worn.accent (doktrin hex), brandGold DEĞİL. Statik metin —
        // yeni efekt yok. Kimlik yoksa render olmaz (anonim kart aynen korunur).
        if let worn = IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "") {
            let ledger = Self.foundingLedger(signalVM.signalProgress)
            let record = ledger.count >= 2 ? ledger.joined(separator: "  ·  ") : Self.foundingVow(worn)
            VStack(spacing: normalizeHeight(2)) {
                HStack(spacing: normalizeWidth(4)) {
                    Image(systemName: "shoeprints.fill")
                        .font(.system(size: normalize(9), weight: .black))
                    // Hüküm süpürmesi: satın alma 'isminin kaydı' vaadi taşıyamaz —
                    // şerit zaten YÜRÜNMÜŞ yolu (ledger) gösteriyor; başlık ona döndü.
                    Text(AppLocale.t("founder.peak.roadWalked"))
                        .rdlYazi(.satir)
                }
                .foregroundStyle(worn.accent)

                (Text(worn.title).foregroundColor(worn.accent)
                    + Text("  ·  \(record)").foregroundColor(worn.accent.opacity(0.55)))
                    .rdlYazi(.satir)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            .padding(.vertical, normalizeHeight(6))
            .padding(.horizontal, normalizeWidth(12))
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: normalize(8))
                    .fill(worn.accent.opacity(0.08))
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(8))
                            .strokeBorder(worn.accent.opacity(0.25), lineWidth: 1)
                    )
            )
        }

        // GERÇEK geri sayım — server-authoritative pencere.
        //
        // KADANS (PK-teknik-21): pencere saatler ötedeyken saniyelik tik
        // hiçbir fark üretmiyordu. Kadans artık kalan süreden türer; son 5
        // dakikada saniyelik olduğu için aşağıdaki `remaining <= 0` dalı
        // (peakVM.dismiss) en fazla 1 sn gecikmeyle ateşlenir — bitiş
        // davranışı AYNEN korunur.
        SKSayacTakvimi(.countdown(secondsLeft: founderVM.remainingSeconds())) { context in
            let remaining = founderVM.remainingSeconds(now: context.date) ?? 0
            HStack(spacing: normalizeWidth(4)) {
                Image(systemName: "hourglass")
                    .font(.system(size: normalize(10), weight: .bold))
                Text(AppLocale.t("founder.left", FounderOfferViewModel.countdownText(remaining)))
                    .font(.system(size: normalize(12), weight: .black, design: .monospaced))
                    .skHarfAraligi(1)   // `.tracking` ile aynı çizim; tek satır ölçeri görür (X25)
                    .skTekSatir()   // X347: «23 sa 59 dk KALDI» kırılmaz
                    .accessibilityLabel(AppLocale.t("founder.left", FounderOfferViewModel.countdownSesli(remaining)))
            }
            .foregroundStyle(Color.brandAmber)
            .onChange(of: remaining <= 0) { _, expired in
                if expired { peakVM.dismiss(reason: "expired") }
            }
        }

        if let error = founderVM.errorMessage {
            Text(error)
                .font(.inter(normalize(10), weight: .medium))
                .foregroundStyle(Color.brandRed.opacity(0.9))
                .multilineTextAlignment(.center)
        }

        // CTA
        Button {
            hapticFeedback()
            founderVM.buy()
        } label: {
            Group {
                if founderVM.isPurchasing {
                    ProgressView().tint(Color.inkOnAccent)
                } else {
                    Text(AppLocale.t("founder.claimCta", founderVM.displayPrice))
                        .font(.system(size: normalize(14), weight: .black, design: .monospaced))
                        .tracking(1)
                }
            }
            .foregroundStyle(Color.inkOnAccent)
            .frame(maxWidth: .infinity)
            .padding(.vertical, normalizeHeight(12))
            .background(
                RoundedRectangle(cornerRadius: normalize(12))
                    .fill(
                        LinearGradient(
                            colors: [Color.brandAmberBright, Color.brandAmber],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
            )
        }
        .buttonStyle(LFAPressStyle())
        .disabled(founderVM.isPurchasing)

        // Kolay çıkış — dark pattern yok.
        // his:[YOK] — 'belki sonra' — SATIN ALMA reddi; burada his eklemek reddi bir olaya çevirir ve baskı hissi üretir.
        Button {
            peakVM.dismiss(reason: "later")
        } label: {
            Text(AppLocale.t("founder.peak.maybeLater"))
                .font(.inter(normalize(13), weight: .semibold))
                .foregroundStyle(Color.rdlSoluk)
                .padding(.vertical, normalizeHeight(6))
        }
        .buttonStyle(ScaleButtonStyle())
    }

    // MARK: Kuruluş vaadi (doktrin sesi — aidiyet, güç değil)

    /// Kuşanılan doktrine göre Founder claim'in AİDİYET anlamı. Kanon unvan
    /// sesleriyle uyumlu (STILL HAND / STORMBORN / UNBROKEN); güç/değer/indirim
    /// iddiası içermez — yalnız tanınma/kuruluşa kazınma. Statik metin.
    // DİL [K] · i18n:[K] — BİLEREK ÇEVRİLMEZ: ustanın sesi; CaravanSection.voice ve
    // IdentitySet.doctrineLine ile aynı sınıf. Kartın ÇEVRESİ Türkçedir.
    private static func foundingVow(_ set: IdentitySet) -> String {
        switch set {
        case .bushido: return "the still hand is carved into the founding"
        case .tempest: return "the storm remembers who stood first"
        case .tetsu:   return "the forge marks its founders in iron"
        }
    }

    /// GERÇEK founding sicili — kuşanılan kimliğin biriken HİKÂYESİ. Statik vow
    /// yerine oyuncunun KENDİ all-time yüksek-su-işaretlerini founding'e mühürler:
    /// en uzun nöbet · en derin chain · zirve efor · toplam oyun. Her segment
    /// yalnız gerçek backend değeri >0 ise eklenir (signalProgress; veri yoksa
    /// segment yok). CharacterHeroCard "chronicle" ile aynı alanlar/kaynak.
    private static func foundingLedger(_ sp: SignalProgress?) -> [String] {
        guard let sp else { return [] }
        var deeds: [String] = []
        if sp.longestStreak > 0 { deeds.append(AppLocale.t("founder.stat.watch", "\(sp.longestStreak)")) }
        // Ham İngilizce «\(c) CHAINS» (c > 0 → «1 CHAINS», TR'de de İngilizce) yerelleşti: EN tekil/çoğul, TR «ZİNCİR».
        if let c = sp.longestChainCount, c > 0 { deeds.append(AppLocale.plural("founder.stat.chains", "\(c)", c)) }
        if let a = sp.bestPeakAps, a > 0 { deeds.append(AppLocale.t("founder.stat.peakAps", Int(a.rounded(.down)))) }
        if sp.totalExecutions > 0 { deeds.append(AppLocale.plural("founder.stat.plays", formatToShortNumber(sp.totalExecutions, dil: AppLocale.paraDili), sp.totalExecutions)) }
        return deeds
    }
}
