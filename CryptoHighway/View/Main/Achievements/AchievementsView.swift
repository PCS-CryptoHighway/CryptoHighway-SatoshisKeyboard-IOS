//
//  AchievementsView.swift
//  CryptoHighway
//
//  Sci-fi achievement wall — grid of badges (locked/unlocked) computed
//  from existing user state. Reachable from Profile hub + Side-Navigator.
//
//  Plan §29 retention loop: progress visible = dopamine = retention.
//  User explicit ask: "achivements rozets cerceveler".
//

import SwiftUI

struct AchievementsView: View {
    /// X415 kardeş ölçek: ölçekli punto `Font.sinirliOlcek`ten gelir; gövde metin boyunu OKUR ki boy değişince yeniden çizilsin (X412 kalıbı).
    @Environment(\.dynamicTypeSize) private var dinamikTip
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var signalVM: SignalViewModel

    @StateObject private var vm = AchievementsViewModel()
    /// THE TALLY kanalı — vuruşları İSTEMCİ ÜRETMEZ, kasadan okur.
    @StateObject private var tallyVM = TallyViewModel()
    @State private var selectedCategory: AchievementCategory? = nil

    private let columns: [GridItem] = [
        GridItem(.flexible(), spacing: 8),
        GridItem(.flexible(), spacing: 8),
        GridItem(.flexible(), spacing: 8),
    ]

    // Başarı ekranı girişinde tek-atış reveal state (repeatForever YOK).
    @State private var entered = false

    // Kuşanılan kimlik hattının accent'i; kuşanılmamışsa nil → nötr
    // (mevcut renkler BİREBİR korunur, yeni hardcoded renk eklenmez).
    // REAKTİF (@AppStorage) — doktrin temizlenince accent anında nötrlenir.
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    private var identityAccent: Color? {
        IdentitySet(rawValue: wornRaw)?.accent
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
                        StarfieldBackdrop(
                            starCount: 60,
                            height: normalizeHeight(200),
                            accent: Color.brandPurple
                        )

                        VStack(spacing: normalizeHeight(20)) {
                            heroSection

                            // THE TALLY — 22 sayacın ilk kez bir KASAYA
                            // bağlandığı yer. Başarım ekranı o sayaçların evi;
                            // çetele burada durmasaydı oyuncu aynı sayıyı iki
                            // ayrı yerde farklı biçimde okurdu.
                            TallySeridi(
                                defter: tallyVM.defter,
                                okunuyor: tallyVM.okunuyor,
                                cekmeIstegi: { dugum in
                                    tallyVM.cek(dugum: dugum.sira)
                                }
                            )

                            categoryFilters
                            achievementsGrid
                            Spacer().frame(height: normalizeHeight(40))
                        }
                        .padding(.horizontal, normalizeWidth(16))
                        .padding(.top, normalizeHeight(16))
                    }
                }
            }
        }
        .navigationTitle(AppLocale.t("chrome.achievements"))
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { tallyVM.oku() }
        .onAppear {
            vm.recompute(userVM: userVM, signalVM: signalVM)
            // 🔴 VERİ YOKSA İSTENİR. Bu ekran doğrudan açılabiliyor (bildirim ·
            //    derin bağlantı · probe) ve `signalProgress` o an boş olabilir.
            //    Boş veriyle "kilitli" çizmek, oyuncunun KAZANDIĞI rozeti
            //    kilitli göstermektir.
            if signalVM.signalProgress == nil { signalVM.fetchSignalProgress() }
            // X311 · G28: sayacın iki kaynağı da aynı kuralla — okunmamışsa istenir
            // (ölçüldü: SK çipinden açılışta envanter / cüzdan okunmamış kalıyor, sayaç «—»).
            if !userVM.envanterTam { userVM.getUserItems() }
            if userVM.wallet == nil { userVM.getUserWallet() }
            guard !entered else { return }
            withAnimation(RDLMotion.honest(RDLMotion.arrive)) { entered = true }
        }
        // 🔴 İKİZ EKRAN (2026-09-13, karne/probe/achievements.png).
        //
        // `recompute` YALNIZ `onAppear`da koşuyordu. Veri sonradan gelirse
        // ızgara BİR DAHA hesaplanmıyordu ⇒ 661 zinciri ve 23 günlük rekoru
        // olan hesapta ZİNCİR ve SERİ rozetlerinin HEPSİ kilitli görünüyordu.
        // İmza temizdi: açılan dokuz rozetin dokuzu da `userVM`den, kilitli
        // kalanların hepsi `signalVM`den besleniyordu.
        //
        // ⚠ AYNI KUSUR PROFİLDEKİ ÖZET KARTINDA build 206'da KAPATILMIŞTI
        //   (`AchievementsTeaserCard`: "async veri gelince yeniden hesapla").
        //   Kapatılan kusur İKİZİNDE yaşadı — ve ikizi, oyuncunun rozetlerine
        //   BAKTIĞI asıl ekrandı ([[feedback_ikiz_ekran]]).
        //
        // Tetikler TÜKETİLEN alanları izler: ızgara `longestStreak` ve
        // `longestChainCount` okur (kalıcı alanlar), `currentStreak` DEĞİL.
        // Okunmayan bir alanı izleyen tetik bir süstür.
        .onChange(of: signalVM.signalProgress?.longestStreak ?? -1) { _, _ in
            vm.recompute(userVM: userVM, signalVM: signalVM)
        }
        .onChange(of: signalVM.signalProgress?.longestChainCount ?? -1) { _, _ in
            vm.recompute(userVM: userVM, signalVM: signalVM)
        }
        .onChange(of: userVM.userItems.count) { _, _ in
            vm.recompute(userVM: userVM, signalVM: signalVM)
        }
        // X311 · G28: tüketilen HER girdi (envanter tamamlandı · cüzdan · APS · adet / seviye).
        .onChange(of: AchievementsViewModel.girdiImzasi(userVM: userVM, signalVM: signalVM)) { _, _ in
            vm.recompute(userVM: userVM, signalVM: signalVM)
        }
        .pageTitle(AppLocale.t("page.achievements"))
    }

    // MARK: - Hero

    private var heroSection: some View {
        VStack(spacing: normalizeHeight(8)) {
            ZStack {
                Circle()
                    .stroke(Color.brandPurple.opacity(0.4), lineWidth: 1)
                    .frame(width: normalize(110), height: normalize(110))
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color.brandPurple.opacity(0.4), .clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: normalize(45)
                        )
                    )
                    .frame(width: normalize(96), height: normalize(96))
                Image(systemName: "rosette")
                    .font(.system(size: normalize(40), weight: .light))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.brandPurple, Color.brandBlue],
                            startPoint: .top, endPoint: .bottom
                        )
                    )
                    .shadow(color: Color.brandPurple.opacity(0.6), radius: 8)
                    // Kimlik kuşanılmışsa girişte accent hâle belirir (tek-atış).
                    .shadow(
                        color: (identityAccent ?? .clear).opacity(entered ? 0.5 : 0),
                        radius: entered ? normalize(10) : 0
                    )
            }

            Text(AppLocale.t("ach.ui.eyebrow"))
                .foregroundStyle(Color.brandPurple)
                .rdlYazi(.bolum)

            // Kuşanılmış doktrin varsa kazanılmış ustalık unvanı sergiyi taçlandırır:
            // sergi = oyuncunun kimlik duvarı, sadece rozet ızgarası değil. Statik,
            // worn accent (brandGold TOKEN'ı DEĞİL — unvan yalnız 5/5 set kuşanınca
            // gelir, kazanılmış). Kuşanma yoksa hiç render edilmez → nötr. Ek motion
            // yok; heroSection'ın tek-atış reveal'ine (entered opacity/offset) dahil.
            if let worn = IdentitySet(rawValue: wornRaw) {
                Text(worn.title)
                    .font(.monoOlcekli(normalize(13), relativeTo: .footnote, weight: .black))
                    .foregroundStyle(worn.accent)
                    .tracking(3)
                    .shadow(color: worn.accent.opacity(0.35), radius: normalize(6))
                    .padding(.top, normalizeHeight(2))
                    .accessibilityLabel(AppLocale.t("a11y.masteryTitle", worn.title))
            }

            // ZERO LAW (Doktrin 2. Kural) — sınav duvarının tepesi yeni
            // oyuncuda "0 / 42 unlocked" diyordu. Sayaç kımıldamadıysa rakam
            // değil kelime; hedef korunur, sahte ilerleme uydurulmaz.
            // X311 · G28: üç kaynak okunmadan sayı yok — «—» (sıfır iddiası değil).
            Text(String(format: AppLocale.t("ach.ui.unlocked"),
                        !vm.veriHazir ? ZeroLaw.unknownTight
                            : vm.totalUnlocked > 0 ? "\(vm.totalUnlocked)" : ZeroLaw.notYet,
                        "\(vm.totalCount)"))
                .font(.inter(normalize(16), weight: .bold))
                .foregroundStyle(Color.rdlMetin)
                .accessibilityLabel(vm.veriHazir
                    ? ZeroLaw.countVoice(vm.totalUnlocked, label: AppLocale.t("a11y.noun.achievementsUnlocked"))
                    : ZeroLaw.unknown)

            ProgressView(value: vm.veriHazir && vm.totalCount > 0 ? Double(vm.totalUnlocked) / Double(vm.totalCount) : 0)
                .tint(Color.brandPurple)
                .frame(maxWidth: normalizeWidth(220))
                .padding(.top, normalizeHeight(4))
        }
        .padding(.top, normalizeHeight(8))
        // Tek-atış giriş reveal: hafif yükseliş + belirginleşme (repeatForever YOK).
        .opacity(entered ? 1 : 0)
        .offset(y: entered ? 0 : normalizeHeight(8))
    }

    // MARK: - Category Filters

    private var categoryFilters: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: normalizeWidth(8)) {
                allChip
                ForEach(AchievementCategory.allCases) { cat in
                    categoryChip(cat)
                }
            }
        }
    }

    private var allChip: some View {
        Button {
            hapticFeedback()
            withAnimation(RDLMotion.honest(.easeOut(duration: 0.18))) { selectedCategory = nil }
        } label: {
            let isActive = selectedCategory == nil
            // ZERO LAW — çip sayacı sıfırken ileri bakan sıkı biçim ("TO 42").
            Text("\(AppLocale.t("ach.ui.all"))  ·  \(vm.totalUnlocked > 0 ? "\(formattedQuantity(vm.totalUnlocked, dil: AppLocale.paraDili))/\(formattedQuantity(vm.totalCount, dil: AppLocale.paraDili))" : ZeroLaw.toTarget(vm.totalCount))")
                .font(.inter(normalize(11), weight: isActive ? .black : .semibold))
                .foregroundStyle(isActive ? Color.rdlZemin : Color.brandPurple)
                .padding(.horizontal, normalizeWidth(12))
                .padding(.vertical, normalizeHeight(6))
                .background(
                    Capsule()
                        .fill(isActive ? Color.brandPurple : Color.brandPurple.opacity(0.12))
                )
                .skTekSatir()
        }
        .buttonStyle(LFAPressStyle())
    }

    private func categoryChip(_ cat: AchievementCategory) -> some View {
        Button {
            hapticFeedback()
            withAnimation(RDLMotion.honest(.easeOut(duration: 0.18))) { selectedCategory = cat }
        } label: {
            let isActive = selectedCategory == cat
            HStack(spacing: 6) {
                Image(systemName: cat.icon)
                    .font(.system(size: normalize(11), weight: .semibold))
                // ZERO LAW — kategori çipi "Combat · 0/6" yerine "Combat · TO 6".
                let catUnlocked = vm.unlockedCount(for: cat)
                let catTotal = vm.totalCount(for: cat)
                Text("\(cat.displayName)  ·  \(catUnlocked > 0 ? "\(formattedQuantity(catUnlocked, dil: AppLocale.paraDili))/\(formattedQuantity(catTotal, dil: AppLocale.paraDili))" : ZeroLaw.toTarget(catTotal))")
                    .font(.inter(normalize(11), weight: isActive ? .black : .semibold))
                    .skTekSatir()
            }
            .foregroundStyle(isActive ? Color.rdlZemin : Color(hex: cat.color))
            .padding(.horizontal, normalizeWidth(12))
            .padding(.vertical, normalizeHeight(6))
            .background(
                Capsule()
                    .fill(isActive ? Color(hex: cat.color) : Color(hex: cat.color).opacity(0.12))
            )
        }
        .buttonStyle(LFAPressStyle())
    }

    // MARK: - Grid

    private var filtered: [Achievement] {
        guard let cat = selectedCategory else { return vm.achievements }
        return vm.achievements.filter { $0.category == cat }
    }

    private var achievementsGrid: some View {
        LazyVGrid(columns: columns, spacing: normalizeHeight(8)) {
            ForEach(filtered) { ach in
                badgeCard(ach)
            }
        }
    }

    // MARK: - Badge Card

    private func badgeCard(_ ach: Achievement) -> some View {
        // Dalga 5 (CR 'az kaldı' dersi) — %75+ ilerlemiş kilitli rozet,
        // %0 kilitliyle aynı görünmez: kategori accent'i geri gelir +
        // statik trim halkası ilerlemeyi gösterir. Baskı yok, yalnız
        // "eşiğe yaklaştın" sinyali (tamamen statik).
        // Okunmamış ilerleme (nil) hiçbir eşiğe "yakın" değildir (okunamaz rolü).
        let ratio = ach.threshold > 0 ? Double(ach.progress ?? 0) / Double(ach.threshold) : 0
        let nearThreshold = !ach.unlocked && ratio >= 0.75
        let color = ach.unlocked
            ? Color(hex: ach.category.color)
            : (nearThreshold ? Color(hex: ach.category.color).opacity(0.9) : Color.gray)
        let bgOpacity = ach.unlocked ? 0.12 : (nearThreshold ? 0.08 : 0.04)
        let strokeOpacity = ach.unlocked ? 0.4 : (nearThreshold ? 0.3 : 0.15)

        return VStack(spacing: normalizeHeight(8)) {
            ZStack {
                // Hexagonal-like frame using rotated squares
                if ach.unlocked {
                    Circle()
                        .stroke(color.opacity(0.3), lineWidth: 0.8)
                        .frame(width: normalize(60), height: normalize(60))
                }
                // Eşik-yakını: statik ilerleme halkası (trim = progress).
                if nearThreshold {
                    Circle()
                        .trim(from: 0, to: min(ratio, 1))
                        .stroke(color.opacity(0.5), lineWidth: 1)
                        .rotationEffect(.degrees(-90))
                        .frame(width: normalize(60), height: normalize(60))
                }
                RoundedRectangle(cornerRadius: normalize(8))
                    .fill(color.opacity(bgOpacity))
                    .frame(width: normalize(54), height: normalize(54))
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(8))
                            .stroke(color.opacity(strokeOpacity), lineWidth: 1)
                    )

                if ach.unlocked {
                    Image(systemName: ach.icon)
                        .font(.system(size: normalize(20), weight: .semibold))
                        .foregroundStyle(color)
                        .shadow(color: color.opacity(0.4), radius: 4)
                } else {
                    Image(systemName: "lock.fill")
                        .font(.system(size: normalize(16), weight: .semibold))
                        .foregroundStyle(
                            nearThreshold
                                ? color.opacity(0.7)
                                : Color.rdlMetin.opacity(0.3)
                        )
                }
            }
            .frame(height: normalize(70))

            Text(ach.title)
                .font(.inter(normalize(11), weight: .bold))
                .foregroundStyle(ach.unlocked ? Color.rdlMetin : Color.rdlMetin.opacity(0.4))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .frame(maxWidth: .infinity)

            // Progress sub-line
            if ach.unlocked {
                Text(AppLocale.t("ach.ui.unlockedMark"))
                    .foregroundStyle(color)
                    .rdlYazi(.satir)
            } else {
                // ZERO LAW — kilitli rozet ızgarası bir "0/N" duvarıydı.
                // Dokunulmamış rozet hedefini gösterir: "TO 10".
                // OKUNAMAZ (2026-10-08) — kaynak okunmadıysa (nil) "—": "TO 10 /
                // Not started" okunmamış oyuncuya söylenmez.
                Text(ach.progress.map { $0 > 0 ? "\(formattedQuantity($0, dil: AppLocale.paraDili))/\(formattedQuantity(ach.threshold, dil: AppLocale.paraDili))" : ZeroLaw.toTarget(ach.threshold) }
                     ?? ZeroLaw.unknownTight)
                    .font(.monoOlcekli(normalize(9), relativeTo: .caption2, weight: .semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .foregroundStyle(
                        nearThreshold ? color.opacity(0.85) : Color.rdlMetin.opacity(0.45)
                    )
                    .accessibilityLabel(ach.progress.map { $0 > 0
                        ? AppLocale.t("a11y.target.of", $0, ach.threshold)
                        : AppLocale.t("a11y.target.zero", ach.threshold) } ?? AppLocale.t("sk.m3.durum.soruluyor"))
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, normalizeHeight(8))
        .padding(.horizontal, normalizeWidth(6))
        .background(
            RoundedRectangle(cornerRadius: normalize(12))
                .fill(Color.rdlCukur(0.25))
                .overlay(
                    RoundedRectangle(cornerRadius: normalize(12))
                        .stroke(color.opacity(strokeOpacity * 0.6), lineWidth: 0.5)
                )
        )
        // Tek-atış giriş reveal: kartlar hafifçe belirir (repeatForever YOK).
        .opacity(entered ? 1 : 0)
        .scaleEffect(entered ? 1 : 0.96)
    }
}
