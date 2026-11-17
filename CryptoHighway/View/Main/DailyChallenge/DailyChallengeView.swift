//
//  DailyChallengeView.swift
//  CryptoHighway
//
//  Plan §16.3 — Daily LFA Challenge dedicated page.
//
//  Each UTC day a different modifier rotates through the LFA
//  experience. Reachable from Side-Navigator → Daily → Daily-Challenge.
//
//  Phase 1 (this commit): READ-ONLY. Shows today's modifier, countdown
//  to next reset, and a "Play Today's Challenge" CTA → navigates to
//  the LFA Play screen. Completion tracking + reward grant comes in
//  Phase 2 (post-launch).
//

import SwiftUI

struct DailyChallengeView: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var authVM: AuthViewModel
    // Sinyal ağı adım 1 — paylaşılan tek gerçek (defter de aynı örneği okur).
    @ObservedObject private var vm = DailyChallengeViewModel.shared

    // Ryu Etkisi — Daily Operation atmosferi kuşanılan doktrinde; yoksa amber.
    @AppStorage("identityAmbienceLine") private var identityLineRaw: String = ""
    private var identityAccent: Color { Color.brandCyan }

    // Sayaç tik'i countdownCard içindeki TimelineView LEAF'inde (P7 dersi:
    // yalnız Text tiklar, ekran gövdesi statik). Timer.publish + @State kaldırıldı.
    // Kadans sabit 1Hz DEĞİL — kalan süreden türer (CountdownCadence).

    /// Kadans kaynağı — `vm.resetCountdown`ın türediği ISO'nun ta kendisi;
    /// ikinci bir "saat" icat edilmedi. Çözülemezse nil → saniyelik (bilinmeyen
    /// aceledir; SYNCING hâli bir dakika donmaz).
    private var resetDeadline: Date? {
        vm.challenge.flatMap { TimeWindow.parse($0.resetsAt) }
    }

    var body: some View {
        ZStack {
            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))

            VStack(spacing: 0) {

                ScrollView(showsIndicators: false) {
                    // 🔴 ÜST ŞERİT ARTIK KAYIYOR — READER TALİMATI (2026-09-15):
                    //    *"top navigatörünü de ... VIP sayfasındaki gibi kayınca kaysın."*
                    //    VIP ölçüldü: onun SABİT üst şeridi YOK, gövdesinin tamamı
                    //    `ScrollView`in içinde. Yani bu bir mekanizma EKLEMEK değil,
                    //    sabit `VStack` çivisini KALDIRMAKTIR — alt navigatörde de aynı
                    //    ders çıkmıştı: *"bir tek biz eklemeyi unutmuşuz gibi."*
                    //    Şerit içeriğin İLK ÇOCUĞU: aynı görünür, artık kımıldıyor.
                    HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")
                    ZStack(alignment: .top) {
                        // Sci-fi starfield backdrop behind the hero
                        StarfieldBackdrop(
                            starCount: 70,
                            height: normalizeHeight(220),
                            accent: identityAccent,
                        )

                        VStack(spacing: normalizeHeight(20)) {
                            heroSection
                                .padding(.top, normalizeHeight(8))
                            if let challenge = vm.challenge {
                                modifierCard(challenge.modifier)
                                progressCard
                                countdownCard
                                // İÇ-A6 (2026-09-04) — haftalık ray YALNIZ sunucu
                                // `upcoming` verdiğinde; eski sunucu göndermez →
                                // kart hiç doğmaz (uydurma hafta çizilmez).
                                if let upcoming = challenge.upcoming, !upcoming.isEmpty {
                                    weekRailCard(today: challenge, upcoming: upcoming)
                                }
                                rulesCard
                                // marketOffer present iken Take Today's Position
                                // primary CTA + LFA play secondary text-link.
                                // Diğer durumda eski Play Today's Challenge butonu.
                                if challenge.marketOffer != nil {
                                    takePositionButton
                                    playSecondaryLink
                                } else {
                                    playButton
                                }
                            } else if vm.isLoading {
                                ProgressView().tint(Color.rdlVurgu)
                                    .padding(.top, normalizeHeight(40))
                            } else if let error = vm.errorMessage {
                                errorCard(error)
                            }
                            // ALT ŞERİT AÇIKLIĞI — elle yazılmış 40pt yüzen
                            // sekme şeridini KARŞILAMIYOR ve KURALLAR kartı
                            // onun arkasında kesiliyordu (ölçüm:
                            // karne/probe/daily.png). Ölçü tek yerde.
                            Spacer().frame(height: AltSeritAcikligi.pay)
                        }
                        .padding(.horizontal, normalizeWidth(16))
                        .padding(.top, normalizeHeight(16))
                    }
                }
            }
        }
        .onAppear {
            // X333 — HAZIR SİNYALİ (yönlendiricinin perde sözleşmesi, `MainFlowRouter.triggerNavLoading`): itilen öteki
            // ekranlar bunu `.pageTitle` ile verir (`PageTitleModifier`); bu sayfa başlığı elle yazdığı için vermiyordu →
            // 120 ms'lik süre doluyor, yükleme perdesi kurulmuş sayfayı örtüyordu (`TF-2017-kanit/x333-hiz/OLCUM.md` § 8).
            router.dismissNavLoading()
            vm.fetchToday()
            vm.fetchStatus()
            // Plan §59 — Page title sol-üst Top-Navigator'un yukarısında.
            router.pageTitle = AppLocale.t("page.dailyChallenge")
        }
        .onReceive(NotificationCenter.default.publisher(for: .gameActionPerformed)) { _ in
            vm.fetchStatus()
        }
        .navigationTitle(AppLocale.t("chrome.dailyChallenge"))
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Hero — Sci-fi mission briefing aesthetic

    private var heroSection: some View {
        VStack(spacing: normalizeHeight(8)) {
            // Plan §58 sade rewrite — 5 katman (3 ring + 8 rotating ticks +
            // satellite dot + sustained 12s rotation) → 2 katman (single
            // hairline ring + central glyph). Pixel-art space-age, sustained
            // animation 0. iPhone Air 120fps korumalı.
            ZStack {
                // Single hairline ring — pixel-art sharp 1px doktrin stroke
                Circle()
                    .stroke(identityAccent.opacity(0.45), lineWidth: 1)
                    .frame(width: normalize(110), height: normalize(110))

                // Inner radial glow — subtle, opacity azaltıldı 0.45 → 0.30
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [identityAccent.opacity(0.30), .clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: normalize(45),
                        )
                    )
                    .frame(width: normalize(90), height: normalize(90))

                // Central glyph
                Image(systemName: "calendar.badge.clock")
                    .font(.system(size: normalize(40), weight: .light))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.brandGold, Color.tierAncient],
                            startPoint: .top,
                            endPoint: .bottom,
                        )
                    )
                    .shadow(color: Color.brandAmber.opacity(0.6), radius: 8)
            }
            .frame(height: normalize(120))

            // HUD-style header
            Text(AppLocale.t("daily.op.title"))
                .foregroundStyle(Color.brandAmber)
                .rdlYazi(.bolum)

            Text(AppLocale.t("daily.ch.todayModifier"))
                .font(.inter(normalize(20), weight: .bold))
                .foregroundStyle(Color.rdlMetin)

            Text(AppLocale.t("daily.ch.subtitle"))
                .font(.inter(normalize(12), weight: .medium))
                .foregroundStyle(Color.rdlMetin.opacity(0.6))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, normalizeWidth(24))
        }
        .padding(.top, normalizeHeight(8))
    }

    // MARK: - Modifier Card (HoloFrame wrapped)

    private func modifierCard(_ modifier: DailyChallengeModifier) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            HStack(spacing: normalizeWidth(8)) {
                ZStack {
                    Circle()
                        .stroke(Color.brandAmber.opacity(0.4), lineWidth: 1)
                        .frame(width: normalize(40), height: normalize(40))
                    Image(systemName: iconForModifier(modifier.id))
                        .font(.system(size: normalize(16), weight: .bold))
                        .foregroundStyle(Color.brandAmber)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text("MODIFIER")
                        .foregroundStyle(Color.brandAmber.opacity(0.7))
                        .rdlYazi(.satir)
                    Text(verbatim: modifier.gosterilenAd)
                        .font(.inter(normalize(20), weight: .bold))
                        .foregroundStyle(Color.rdlMetin)
                }
                Spacer()
                // 🔴 BU ROZET YALAN SÖYLÜYORDU (2026-08-22).
                //
                // Eski hâli `"+\(Int(bonusMultiplier * 100))%"` basıyordu.
                // Ama `bonusMultiplier` sunucuda EK-YÜZDE değil ÇARPAN:
                //     rewardP1x = round(DAILY_REWARD_BASE_P1X × bonusMultiplier)
                // Yani 0.5 "+%50 bonus" değil, taban ödülün YARISI demek.
                // Ölçüldü (base 100 P1X, 7 modifier):
                //     FIRE_ONLY   0.5  →  50 P1X   ekranda "+50%"
                //     NO_DASH     0.75 →  75 P1X   ekranda "+75%"
                //     BOSS_RUSH   1.0  → 100 P1X   ekranda "+100%"
                //     PRECISION   1.0  → 100 P1X   ekranda "+100%"
                //     STREAK_DAY  0.75 →  75 P1X   ekranda "+75%"
                // Yedi modifier'ın BEŞİ taban ödülün altında ya da eşit —
                // ama hepsi altın renkli bir "+" rozetiyle bonus vaat
                // ediyordu. Sunucunun config yorumu da aynı yanılgıyı
                // taşıyor (*"0.5 = +50%"*) ve ayrıca düzeltildi.
                //
                // ⚠ ÖDÜL DEĞİŞMEDİ. Çarpanı "1 + bonus" gibi okumak ekonomiyi
                // oynatırdı (50 → 150) ve o bir KALİBRASYON kararıdır —
                // §4.10.A'ya göre Reader'ın alanı. Burada yalnız GÖSTERİM
                // sunucunun gerçeğine hizalandı.
                //
                // ZERO LAW (Doktrin 2. Kural) — nötr çarpan (×1) bir rozet
                // değildir; ödülü değiştirmeyen modifier çip basmaz.
                if modifier.bonusMultiplier != 1.0 && modifier.bonusMultiplier > 0 {
                    Text(verbatim: carpanMetni(modifier.bonusMultiplier))
                        .font(.system(size: normalize(13), weight: .black, design: .monospaced))
                        // Altın YALNIZ gerçek bonusa: tabanın altındaki bir
                        // çarpan ödül vaadi değildir, o rengi hak etmez.
                        .foregroundStyle(modifier.bonusMultiplier > 1.0
                            ? Color.brandGold
                            : Color.rdlMetin.opacity(0.65))
                        .contentTransition(.numericText())
                        .padding(.horizontal, normalizeWidth(8))
                        .padding(.vertical, normalizeHeight(4))
                        .brandChipBackground(accent: modifier.bonusMultiplier > 1.0
                            ? Color.brandGold
                            : Color.rdlMetin.opacity(0.35))
                }
            }

            Text(verbatim: modifier.gosterilenAciklama)
                .font(.inter(normalize(13), weight: .regular))
                .foregroundStyle(Color.rdlMetin.opacity(0.75))
                .fixedSize(horizontal: false, vertical: true)

            // ZERO LAW (Doktrin 2. Kural) — hedefsiz (0) bir "TARGET CHAIN"
            // satırı basılmaz; hedef yoksa satır hiç görünmez.
            if modifier.targetScore > 0 {
                HStack(spacing: 6) {
                    Image(systemName: "scope")
                        .font(.system(size: normalize(11), weight: .bold))
                        .foregroundStyle(Color.brandCyan)
                    Text(AppLocale.t("daily.ch.targetChain"))
                        .foregroundStyle(Color.rdlSoluk)
                        .rdlYazi(.satir)
                    Text("\(modifier.targetScore)")
                        .font(.monoOlcekli(normalize(13), relativeTo: .footnote, weight: .black))
                        .foregroundStyle(Color.rdlMetin)
                        .contentTransition(.numericText())
                }
                .padding(.top, normalizeHeight(2))
            }
        }
        .padding(normalize(12))
        .frame(maxWidth: .infinity, alignment: .leading)
        // 🔴 HAM KİMLİK EKRANDAYDI (2026-09-13, `karne/probe/daily.png`).
        //    Etiket `OP-DOUB` yazıyordu: `modifier.id`in ilk dört harfi.
        //    Kartın içindeki gerçek ad "Above the Line" — yani köşedeki damga
        //    ne oyuncunun okuyabileceği bir şey ne de o adla ilgili.
        //    Komşu çerçeveler kelime taşıyor (PROGRESS · TIMER · THIS WEEK ·
        //    RULES); tek aykırı buydu.
        //    ⚠ YENİ KELİME İCAT EDİLMEDİ: `daily.op.short` ZATEN var, zaten
        //      çevrili ve kardeş kart (`DailyChallengeActivityCard`) onu
        //      kullanıyor — "DAILY OP" / "GÜNLÜK OP".
        .holoFrame(accent: .orange, label: AppLocale.t("daily.op.short"))
    }

    // MARK: - Progress + Claim Card (Phase 2)
    //
    // Backend `/daily-challenge/status` döner: currentChain, targetChain,
    // hasMet, claimed, rewardP1x. UI 3 farklı state gösterir:
    //   - threshold not met → progress bar + "X / Y chains" hint
    //   - met but not claimed → big "CLAIM REWARD" button
    //   - claimed → "Reward claimed today" success state

    private var progressCard: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            HStack(spacing: normalizeWidth(8)) {
                Image(systemName: "scope")
                    .font(.system(size: normalize(14), weight: .bold))
                    .foregroundStyle(Color.brandCyan)
                Text(AppLocale.t("daily.op.progress"))
                    .foregroundStyle(Color.brandCyan)
                    .rdlYazi(.bolum)
                Spacer()
                if let s = vm.status {
                    // ZERO LAW (Doktrin 2. Kural) — günün başında "0 / 12"
                    // değil; hedef korunur, sıfır glifi basılmaz.
                    Text(s.currentChain > 0
                         ? "\(s.currentChain) / \(s.targetChain)"
                         : "\(ZeroLaw.notYet) / \(s.targetChain)")
                        .font(.monoOlcekli(normalize(12), relativeTo: .footnote, weight: .black))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .foregroundStyle(Color.rdlMetin)
                        .contentTransition(.numericText())
                        .accessibilityLabel(s.currentChain > 0
                            ? AppLocale.plural("a11y.chains.of", s.currentChain, s.targetChain)
                            : AppLocale.t("a11y.chains.zero", s.targetChain))
                }
            }

            // Progress bar — GeometryReader inner-only ZStack (Streak'te
            // §39 cycle-source pattern'inin proactive uygulaması). Parent
            // animation/onChange zincirinden izole.
            if let s = vm.status {
                let fraction = progressFraction(s)
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.rdlMetin.opacity(0.06))
                        .frame(height: normalize(8))

                    GeometryReader { geo in
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: s.hasMet
                                        ? [Color.brandGold, Color.tierAncient]
                                        : [Color.brandCyan, Color.brandBlue],
                                    startPoint: .leading,
                                    endPoint: .trailing,
                                )
                            )
                            .frame(width: max(2, geo.size.width * fraction), height: normalize(8))
                    }
                    .frame(height: normalize(8))
                }

                // State-specific footer
                if s.claimed {
                    claimedFooter(rewardP1x: s.rewardP1x)
                } else if s.baglamaGerekli {
                    // KARAR 53 (d/e): sunucu bu hesabın toplamasını reddeder →
                    // CLAIM çizilmez; ödül duvarının tek metni + bağlama yolu.
                    SKOdulDuvari(kaynak: "daily_challenge")
                } else if s.hasMet {
                    claimButton(rewardP1x: s.rewardP1x)
                    // AKIŞ TUZAĞI FIX (2026-08-09) — claim hatası yalnız
                    // challenge == nil boş-durum dalında render ediliyordu;
                    // CLAIM butonu challenge != nil iken yaşadığından
                    // ErrorMapper metni ölü koddu. Hata butonun dibinde.
                    if let err = vm.errorMessage {
                        claimErrorLine(err)
                    }
                } else {
                    Text(AppLocale.plural("daily.ch.reachTarget", s.targetChain))
                        .font(.inter(normalize(11), weight: .medium))
                        .foregroundStyle(Color.rdlSoluk)
                        .fixedSize(horizontal: false, vertical: true)
                    // KARAR 53 (d): şart emekten ÖNCE görünür.
                    if s.rewardEligible == false {
                        SKOdulDuvari(kaynak: "daily_challenge")
                    }
                }
            } else {
                Text(AppLocale.t("daily.ch.loadingProgress"))
                    .font(.inter(normalize(11), weight: .medium))
                    .foregroundStyle(Color.rdlSoluk)
            }
        }
        .padding(normalize(12))
        .holoFrame(accent: .cyan, label: AppLocale.t("daily.ch.frame.progress"))
    }

    private func progressFraction(_ s: DailyChallengeStatus) -> Double {
        guard s.targetChain > 0 else { return 0 }
        return min(1.0, Double(s.currentChain) / Double(s.targetChain))
    }

    private func claimButton(rewardP1x: Int) -> some View {
        Button {
            hapticFeedback()
            vm.claim()
        } label: {
            HStack(spacing: 8) {
                if vm.isClaiming {
                    ProgressView().tint(Color.rdlZemin)
                } else {
                    Image(systemName: "gift.fill")
                    // dalga-8 (h.34): ödül P1X → sanal $ (÷100); dize %d → %@.
                    Text(String(format: AppLocale.t("daily.ch.claimCta"), P1XSymbol.dolar(Double(rewardP1x), dil: AppLocale.paraDili)))
                        .tracking(1.5)
                }
            }
            .font(.system(size: normalize(14), weight: .black, design: .monospaced))
            .foregroundStyle(Color.inkOnGold)
            .frame(maxWidth: .infinity)
            .padding(.vertical, normalizeHeight(12))
            .background(
                LinearGradient(
                    colors: [Color.brandGold, Color.tierAncient],
                    startPoint: .leading,
                    endPoint: .trailing,
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: normalize(8)))
            .shadow(color: Color.brandGold.glowShadow(), radius: 8)
        }
        .disabled(vm.isClaiming)
        .padding(.top, normalizeHeight(4))
    }

    /// Claim hatası satırı — dosyanın kendi hata grameri (errorCard minyatürü);
    /// ödül kaybolmadı, sebep + retry butonu (buton zaten yerinde duruyor).
    private func claimErrorLine(_ msg: String) -> some View {
        HStack(alignment: .top, spacing: normalizeWidth(6)) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: normalize(11)))
                .foregroundStyle(Color.rdlZararCH)
            Text(msg)
                .font(.inter(normalize(11), weight: .medium))
                .foregroundStyle(Color.rdlZararCH)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, normalizeHeight(2))
        .transition(.opacity)
    }

    private func claimedFooter(rewardP1x: Int) -> some View {
        HStack(spacing: 6) {
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: normalize(13), weight: .bold))
                .foregroundStyle(Color.brandCyan)
            Text(String(format: AppLocale.t("daily.ch.claimed"), P1XSymbol.dolar(Double(rewardP1x), dil: AppLocale.paraDili)))
                .font(.inter(normalize(12), weight: .bold))
                .foregroundStyle(Color.brandCyan)
            Spacer()
        }
        .padding(.top, normalizeHeight(4))
    }

    // MARK: - Countdown Card (HoloFrame wrapped)

    private var countdownCard: some View {
        HStack(spacing: normalizeWidth(12)) {
            ZStack {
                Circle()
                    .stroke(Color.brandBlue.opacity(0.4), lineWidth: 1)
                    .frame(width: normalize(36), height: normalize(36))
                Image(systemName: "timer")
                    .font(.system(size: normalize(16), weight: .bold))
                    .foregroundStyle(Color.brandBlue)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(AppLocale.t("daily.op.nextRotation"))
                    .foregroundStyle(Color.brandBlue.opacity(0.8))
                    .rdlYazi(.satir)
                // Leaf — yalnız bu Text tiklar (kanonik TimeWindow deseni).
                // KADANS (PK-teknik-21): reset saatler ötedeyken saniyelik
                // uyanmanın karşılığı yoktu; kadans kalan süreden türer,
                // son 5 dakikada yine saniyelik (hiçbir saniye atlanmaz).
                SKSayacTakvimi(.countdown(deadline: resetDeadline)) { _ in
                    // ZERO LAW — saat çözülene kadar "—" değil durum.
                    Text(vm.resetCountdown ?? AppLocale.t("daily.card.syncing"))   // iOS Blok 171: önce sabit EN (kart ikizi 163)
                        .font(.system(size: normalize(20), weight: .black, design: .monospaced))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .foregroundStyle(Color.rdlMetin)
                        .contentTransition(.numericText())
                        .skKendiKatmani()   // X347 (X256 emsali): yuvarlanan sayaç rakamı kendi katmanında
                        .accessibilityLabel(vm.resetCountdownSesli ?? AppLocale.t("daily.card.syncing"))   // X347: VoiceOver kısaltmasız süre
                }
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text("UTC")
                    .foregroundStyle(Color.brandBlue)
                    .rdlYazi(.bolum)
                Text("00:00")
                    .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .medium))
                    .foregroundStyle(Color.rdlSolukIkincil)
            }
        }
        .padding(normalize(12))
        .holoFrame(accent: .cyan, label: AppLocale.t("daily.ch.frame.timer"))
    }

    // MARK: - Week Rail (İÇ-A6, 2026-09-04)
    //
    // Sunucu `getModifierForDate` = `dayKey % 7` → hafta SABİT bir rotasyondur
    // ve herkese aynıdır (bir TAKVİM, bir vaat değil). Ray yalnız GÖSTERİM:
    // ikon + modifier adı + gün adı. `targetScore`/çarpan burada BASILMAZ —
    // hedef ve kese bugünün kartında, tek yerde; ray "yarın daha çok öder"
    // diye bir cazibe kurmaz (karanlık vaat yasağı). Modifier `id` literali
    // yok: ikon eşlemesi `iconForModifier` tek kaynak.
    // Nöbet: tools/numbers/haftalik_ray_guard.py

    private func weekRailCard(today: DailyChallengeData, upcoming: [UpcomingDayDTO]) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: normalizeWidth(8)) {
                weekRailCell(date: today.date, modifier: today.modifier, isToday: true)
                ForEach(upcoming, id: \.date) { day in
                    weekRailCell(date: day.date, modifier: day.modifier, isToday: false)
                }
            }
            .padding(.horizontal, normalizeWidth(2))
        }
        .padding(normalize(12))
        .holoFrame(accent: .cyan, label: AppLocale.t("daily.ch.weekRail"))
    }

    /// Tek ray hücresi. Bugün vurgulu (amber halka + dolgu); diğer günler
    /// sessiz. Gün adı çözülemezse satır hiç basılmaz (uydurma gün yok).
    private func weekRailCell(date: String, modifier: DailyChallengeModifier, isToday: Bool) -> some View {
        let accent: Color = isToday ? Color.brandAmber : Color.brandCyan
        return VStack(spacing: normalizeHeight(6)) {
            if let gun = WeekRailFormat.gunAdi(date) {
                Text(gun)
                    .foregroundStyle(isToday ? accent : Color.rdlMetin.opacity(0.5))
                    .rdlYazi(.satir)
            }
            ZStack {
                Circle()
                    .stroke(accent.opacity(isToday ? 0.7 : 0.3), lineWidth: 1)
                    .frame(width: normalize(32), height: normalize(32))
                Image(systemName: iconForModifier(modifier.id))
                    .font(.system(size: normalize(14), weight: .bold))
                    .foregroundStyle(isToday ? accent : Color.rdlMetin.opacity(0.7))
            }
            Text(verbatim: modifier.gosterilenAd)
                .font(.inter(normalize(9), weight: isToday ? .bold : .medium))
                .foregroundStyle(Color.rdlMetin.opacity(isToday ? 0.95 : 0.6))
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(width: normalize(64))
        .padding(.vertical, normalizeHeight(8))
        .background(
            RoundedRectangle(cornerRadius: normalize(8))
                .fill(isToday ? accent.opacity(0.10) : Color.clear)
        )
    }

    // MARK: - Rules

    private var rulesCard: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            Text(AppLocale.t("daily.ch.protocol"))
                .foregroundStyle(Color.brandCyan)
                .rdlYazi(.bolum)
            ruleRow(icon: "globe", text: AppLocale.t("daily.ch.rule1"))
            ruleRow(icon: "scope", text: AppLocale.t("daily.ch.rule2"))
            ruleRow(icon: "trophy.fill", text: AppLocale.t("daily.ch.rule3"))
            ruleRow(icon: "arrow.clockwise", text: AppLocale.t("daily.ch.rule4"))
        }
        .padding(normalize(12))
        .frame(maxWidth: .infinity, alignment: .leading)
        .holoFrame(accent: .cyan, label: AppLocale.t("daily.ch.rules"))
    }

    private func ruleRow(icon: String, text: String) -> some View {
        HStack(spacing: normalizeWidth(8)) {
            Image(systemName: icon)
                .font(.system(size: normalize(13), weight: .semibold))
                .foregroundStyle(Color.brandCyan)
                .frame(width: normalize(20))
            Text(text)
                .font(.inter(normalize(12), weight: .medium))
                .foregroundStyle(Color.rdlMetin.opacity(0.75))
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
    }

    // MARK: - Play Button

    private var playButton: some View {
        Button {
            // Sahne-açma enerji sting'i (feeling) — LFAPlayView'in KENDİ
            // tap sesleri değişmez; bu yalnız navigasyon girişi.
            SFXManager.shared.playEnhanced(.login, haptic: .light)
            // Plan §44 — BottomTab.lfa tab bar'dan kaldırıldı (showLfaTab=false).
            // Eski `selectedBottomTab = .lfa` defunct'tu. LFAPlayView push
            // destination olarak kayıtlı; `router.pushLFA()` ile gameplay
            // sayfasına direct navigate.
            router.pushLFA()
        } label: {
            HStack(spacing: normalizeWidth(8)) {
                Image(systemName: "play.fill")
                Text(AppLocale.t("daily.ch.playCta"))
                    .tracking(1)
            }
            .font(.inter(normalize(14), weight: .black))
            .foregroundStyle(Color.inkOnGold)
            .frame(maxWidth: .infinity)
            .padding(.vertical, normalizeHeight(12))
            .background(
                LinearGradient(
                    colors: [Color.brandAmber, Color.brandGold],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: normalize(12)))
            .shadow(color: Color.brandAmber.opacity(0.3), radius: 12, y: 2)
        }
        .buttonStyle(LFAPressStyle())
    }

    // MARK: - Error

    private func errorCard(_ msg: String) -> some View {
        VStack(spacing: normalizeHeight(8)) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: normalize(24)))
                .foregroundStyle(Color.rdlZararCH)
            Text(AppLocale.t("daily.ch.loadError"))
                .font(.inter(normalize(14), weight: .bold))
                .foregroundStyle(Color.rdlMetin)
            Text(msg)
                .font(.inter(normalize(11), weight: .medium))
                .foregroundStyle(Color.rdlSoluk)
                .multilineTextAlignment(.center)
            Button {
                hapticFeedback()   // 12.0 · yeniden deneme
                vm.fetchToday()
            } label: {
                Text(AppLocale.t("daily.ch.retry"))
                    .font(.inter(normalize(13), weight: .bold))
                    .foregroundStyle(Color.rdlVurgu)
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.vertical, normalizeHeight(8))
                    .background(Capsule().stroke(Color.rdlVurgu, lineWidth: 1))
                    .skTekSatir()
            }
        }
        .padding(.top, normalizeHeight(40))
    }

    // MARK: - Modifier Icon Map

    /// Çarpanı okunur biçimde yazar (KARAR 62 c, sonda ASCII `x`): 1.5 → EN
    /// "1.5x" · TR "1,5x", 2.0 → "2x", 0.75 → "0.75x" · "0,75x". Gereksiz
    /// ".0" kuyruğu basılmaz — sayı kendi ölçeğini söylesin. Tek biçimleyici
    /// `SKSayi.carpan` (K6 · I-K6-5).
    private func carpanMetni(_ v: Double) -> String {
        SKSayi.carpan(v, dil: AppLocale.paraDili, hane: 0...2)
    }

    private func iconForModifier(_ id: String) -> String {
        switch id {
        case "FIRE_ONLY":     return "flame.fill"
        case "NO_DASH":       return "hand.tap.fill"
        case "BOSS_RUSH":     return "scope"
        case "DOUBLE_SPEED":  return "bolt.fill"
        case "TIMED_FRENZY":  return "stopwatch.fill"
        case "PRECISION":     return "target"
        case "STREAK_DAY":    return "calendar.badge.checkmark"
        default:              return "sparkles"
        }
    }

    // MARK: - Take Today's Position — Pro tab navigate
    //
    // 2026-05-05 — User spec (revize): "direkt olarak gercekte var olan
    // CryptoMarket in kendi pozisyon yerine hair girili pozisyonla navige
    // olmasi ve ozgurce edit yapabilmesi cunku gercekte zaten olan yerin
    // oraya navige olmaliyiz." Custom sheet YOK; mevcut Pro/CryptoMarket
    // sayfasının LongShortSheet'i pre-armed olarak otomatik açılır,
    // user oradan size/leverage/side hepsini özgürce edit eder.

    private var takePositionButton: some View {
        Button {
            guard let offer = vm.challenge?.marketOffer else { return }
            // 'Pozisyon armed' — neon lazer atışı (feeling).
            SFXManager.shared.playEnhanced(.tradeOpen, haptic: .medium)
            // Router state arm et — Pro tab'a switch yapınca CryptoView
            // observe ediyor, LongShortSheet otomatik açılıyor.
            router.proSelectedCoin = offer.coin
            router.proPendingMarketOffer = offer
            router.selectedBottomTab = .pro
            router.activeTab = .pro
        } label: {
            HStack(spacing: normalizeWidth(8)) {
                Image(systemName: "chart.line.uptrend.xyaxis")
                Text(AppLocale.t("daily.op.takePosition"))
                    .tracking(1)
            }
            .font(.inter(normalize(14), weight: .black))
            .foregroundStyle(Color.rdlVurguUstu)
            .frame(maxWidth: .infinity)
            .padding(.vertical, normalizeHeight(12))
            .background(
                LinearGradient(
                    colors: [Color.brandCyan, Color.brandBlue],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: normalize(12)))
            .shadow(color: Color.brandCyan.opacity(0.3), radius: 12, y: 2)
        }
        .buttonStyle(LFAPressStyle())
    }

    /// LFA gameplay'i tercih edenler için secondary text-link.
    private var playSecondaryLink: some View {
        Button {
            hapticFeedback()
            router.pushLFA()
        } label: {
            HStack(spacing: 6) {
                Image(systemName: "scope")
                    .font(.system(size: normalize(11), weight: .bold))
                Text(AppLocale.t("daily.op.playLfa"))
                    .font(.inter(normalize(12), weight: .bold))
                Image(systemName: "chevron.right")
                    .font(.system(size: normalize(10), weight: .bold))
            }
            .foregroundStyle(Color.brandAmber.opacity(0.85))
            .padding(.vertical, normalizeHeight(8))
        }
        .buttonStyle(LFAPressStyle())
    }
}

/// Haftalık ray gün adı biçimleyicisi (İÇ-A6). Sunucunun günü UTC gündür
/// (`YYYY-MM-DD`, gece yarısı UTC'de döner — kartın sayacı da UTC der), bu
/// yüzden gün adı UTC takviminden okunur; dil ise OYUNCUNUN UYGULAMA DİLİ
/// (`AppLocale.code` — cihaz dili değil; karışık dilli panel yasağı,
/// bkz. AppLocale.swift başlığı). Biçimleyiciler dil koduna göre önbelleklidir;
/// ray başına yeniden kurulmaz.
private enum WeekRailFormat {
    private static let isoGun: DateFormatter = {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = TimeZone(identifier: "UTC")
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()
    private static var gunAdiCache: [String: DateFormatter] = [:]

    static func gunAdi(_ isoDay: String) -> String? {
        guard let d = isoGun.date(from: isoDay) else { return nil }
        let kod = AppLocale.code
        let f: DateFormatter
        if let c = gunAdiCache[kod] {
            f = c
        } else {
            let yeni = DateFormatter()
            yeni.locale = Locale(identifier: kod)
            yeni.timeZone = TimeZone(identifier: "UTC")
            yeni.setLocalizedDateFormatFromTemplate("EEE")
            gunAdiCache[kod] = yeni
            f = yeni
        }
        let s = f.string(from: d)
        return s.isEmpty ? nil : s
    }
}

