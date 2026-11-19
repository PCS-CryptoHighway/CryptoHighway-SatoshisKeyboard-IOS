//
//  Profile.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 1.10.2025.
//

import SwiftUI

struct Profile: View {
    @EnvironmentObject private var router: MainFlowRouter
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var friendsVM: FriendsViewModel
    @EnvironmentObject var storeItemsVM: StoreItemsViewModel
    /// Bağlamsal tutorial — ilk Profile girişinde coachmark turu + header ⓘ replay.
    @EnvironmentObject var coachmark: TutorialCoordinator
    @EnvironmentObject var disclaimerVM: DisclaimerViewModel
    /// HIGH WATER'ın beş ölçüsü buradan okunur — `AchievementsViewModel`in
    /// `RecordsLedger.evaluate` çağrısıyla AYNI kaynak (ikinci gerçek yok).
    @EnvironmentObject var signalVM: SignalViewModel
    let context: PageContext

    @StateObject private var vm = ProfileViewModel()
    @ObservedObject private var seasonVM = HighwayPassViewModel.shared

    // WR profil-bagi — kusanilan doktrin (STILL HAND / STORMBORN / UNBROKEN)
    // profil girisinde kimligini tek-atis aksan hairline'i ile duyurur;
    // kusanma yoksa sifir iz, mevcut renk/duzen birebir korunur.
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    private var worn: IdentitySet? { IdentitySet(rawValue: wornRaw) }
    @State private var identityRevealed = false
    /// KAZANIM SİCİLİ satırı açılıp kapanmaz — doğrudan push eder. Binding
    /// yalnız `ProfileItem`in imzasını karşılamak için var (VM'de yer tutmaz).
    @State private var sicilExpanded = false
    /// KANIT KOZMETİKLERİ satırı da açılıp kapanmaz — doğrudan push eder.
    @State private var kanitExpanded = false

    var body: some View {

        ZStack {
            DoctrineAtmosphere(worn: worn)

            VStack(spacing: 0) {
                /// Top-Navigator
                HeaderView(
                    avatarUrl: authVM.user?.avatarUrl ?? ""
                )

                // X60-550: ⓘ üst şeridin ›'sının ÜSTÜNE biniyordu (overlay
                // .trailing); artık profil başlık satırında, dişlinin solunda.
                ProfileHeader(username: authVM.user?.username ?? "—",
                              bilgi: AnyView(CoachmarkReplayButton(screen: .profile))) {
                    router.pushSettings()
                }
                // Baslik worn accent reveal — kimlik satirinin alt kenarinda
                // hat aksani cizgisi girisde soldan cizilir (overlay; duzeni
                // itmez, kusanma yoksa iz yok, tek-atis GPU-only).
                .overlay(alignment: .bottomLeading) {
                    if let worn {
                        Rectangle()
                            .fill(worn.accent)
                            .frame(width: normalizeWidth(132), height: normalizeHeight(2))
                            .scaleEffect(x: identityRevealed ? 1 : 0, anchor: .leading)
                            .shadow(color: worn.accent.opacity(identityRevealed ? 0.5 : 0), radius: 4)
                            .padding(.leading, normalizeWidth(16))
                            .allowsHitTesting(false)
                    }
                }

                ScoreHeading()

                scrollContent()

                Spacer()
            }
        }
        .listenToLiveEquity(using: userVM)
        .onAppear {
            setupView()
            seasonVM.fetchIfStale() // Highway Pass girişi gate'i (available)
            if !disclaimerVM.showFirstLaunchModal { coachmark.startIfNeeded(.profile) }
            // WR kimlik presence — kusanma varsa girisde tek-atis belirir
            // (repeatForever yok; scale/shadow GPU-only).
            if worn != nil {
                withAnimation(RDLMotion.honest(RDLMotion.arrive)) { identityRevealed = true }
            }
        }
        .onChange(of: disclaimerVM.showFirstLaunchModal) { _, showing in
            if !showing { coachmark.startIfNeeded(.profile) }
        }
        .pageTitle(AppLocale.t("page.profile"))
    }
}

#Preview {
    Profile(context: .terminal)
        .environmentObject(UserViewModel())
        .environmentObject(AuthViewModel())
        .environmentObject(StoreItemsViewModel())
        .environmentObject(FriendsViewModel())
        .environmentObject(SignalViewModel())
}

extension Profile {
    //MARK: ScrollView
    private func scrollContent() -> some View {
        ScrollView(showsIndicators: false) {

            //MARK: Wallet — P1X balance + tap-to-Wallet (rebrand from BTC).
            // Plan §15.4 — primary in-game currency is P1X; legacy BTC was
            // commented out during the rebrand and never restored.
            ProfileItem(
                itemImageName: "Wallet",
                // dalga-8 (h.34): P1X bakiye → sanal $ (÷100), ad görünmez.
                itemTitle: P1XSymbol.dolar(userVM.wallet?.p1xBalance, dil: AppLocale.paraDili),  // okunmadıysa "—"
                buttonVisible: false,
                isExpandable: false,
                isExpanded: $vm.walletExpanded,
                section: .none,
                onTapAction: {
                    router.pushWallet()
                }
            )
            .padding(.top, normalizeHeight(12))
            .coachmarkAnchor("profile.wallet")

            // B5 sergi sahnesi — kimlik hatları + kazanılmış mantralar
            // (self-gating: kimlik yoksa sıfır iz).
            IdentityShowcaseCard()
                .padding(.top, normalizeHeight(12))

            //MARK: Trade / Ask — resmi CH `Profile.swift:80-92` (main 36f8aff3) aynen.
            // E03 (#190): b1169bdf1 satırı «Trade.swift ulaşılamaz» diye sökmüştü; `.trade`
            // dört yerden açılıyor ve eksiltme yasak → satır aynı ad ve aynı yerle döndü.
            ProfileItem(
                itemImageName: "CalendarBlank",
                itemTitle: "Sales / Bid",
                buttonVisible: false,
                isExpanded: $vm.tradeAskExpanded,
                section: vm.tradeAskSection,
                onTapAction: {
                    //MARK: Navigate to Trade
                    router.pushTrade()
                }
            )
            .padding(.top, normalizeHeight(12))

            //MARK: Inventory
            ProfileItem(
                itemImageName: "Storefront",
                itemTitle: "Inventory",
                buttonVisible: false,
                isExpanded: $vm.inventoryExpanded,
                section: vm.inventorySection,
                onTapAction: {
                    router.pushInventory()
                }
            )
            .padding(.top, normalizeHeight(12))
            .coachmarkAnchor("profile.inventory")
            // 26.6 — envanter kartı büyüyerek açılır (iOS 18 zoom; altında no-op).
            .zoomKaynagi(ZoomYeri.inventory)

            //MARK: Kazanım Sicili — envanterin KANIT ikizi
            //
            // Envanter "neyin var" der; sicil "neyi KAZANDIN" der. İkisi
            // yan yana durur ve ayrımı ekranda gösterir: rafa yalnız
            // `EARNED_*` satırlar düşer, satın alınan hiçbir şey düşmez.
            //
            // 🔴 BAŞLIK `SicilMetin.t` İLE ÇÖZÜLÜR, `AppLocale.t` İLE DEĞİL
            // (2026-09-10 ölçümü): rafın anahtarları kendi tablosunda
            // (`Sicil.strings`) durur; `AppLocale.t` yalnız `Localizable`a
            // bakar, orada `sicil.` anahtarı 0 — satır ekranda ham anahtarı
            // ("sicil.title") basıyordu. Build yeşil, kapı adı yok
            // ([[feedback_vakum_basari]]). Nöbet Y8 bu satırı tutar.
            ProfileItem(
                itemImageName: "Storefront",
                itemTitle: SicilMetin.t("sicil.row"),
                buttonVisible: false,
                isExpandable: false,
                isExpanded: $sicilExpanded,
                section: .none,
                onTapAction: {
                    router.pushKazanimSicili()
                }
            )
            .padding(.top, normalizeHeight(12))

            //MARK: Kanıt Kozmetikleri — sicilin GİYDİĞİ şey
            //
            // Sicil "neyi KAZANDIN" der; kanıt kozmetikleri "kazandığın
            // ne GİYİYOR" der: üç raf (yaldız zemini · dönem mührü · dövme
            // izi), üç ayrı besleyici, hiçbiri satılmaz. Kilitli karo
            // şartıyla görünür — hedef gizlenmez.
            ProfileItem(
                itemImageName: "star",
                itemTitle: KanitMetin.t("kanit.row"),
                buttonVisible: false,
                isExpandable: false,
                isExpanded: $kanitExpanded,
                section: .none,
                onTapAction: {
                    router.pushKanitKozmetikleri()
                }
            )
            .padding(.top, normalizeHeight(12))

            // ══ FRIENDS MÜHÜRLENDİ (2026-08-12, skil hükmü) ═══════════════
            //
            // İstemcide arkadaşlık isteği GÖNDEREN yol YOK: `FriendsService`
            // yalnız listeler / kabul eder / reddeder. `POST /friends/requests`
            // sunucuda çalışıyor ama çağıranı yok → kimse gönderemez, kimse
            // alamaz → bu liste YAPISAL OLARAK asla dolamaz.
            //
            // `a5b1ad2` emsali ve skil kuralı: AÇILMAMIŞ SİSTEM YÜZEY OLAMAZ.
            // App Review'a giden bir build'de asla dolmayacak bir bölüm bir
            // soru işaretidir; oyuncu için de boş bir vaat.
            //
            // SİLİNMEDİ, GİZLENDİ ([[feedback-transform-dont-delete]]):
            // `Friends` ekranı, servis ve rota YERİNDE. Gönderme yolu yazıldığı
            // gün bu blok geri açılır — tek satır.
            if FeatureGate.friendsSurfaceEnabled {
                ProfileItem(
                    itemImageName: "Users",
                    itemTitle: "Friends",
                    buttonVisible: false,
                    isExpanded: $vm.friendsExpanded,
                    section: vm.friendsSection,
                    onTapAction: {
                        router.pushFriends()
                    }
                )
                .padding(.top, normalizeHeight(12))
            }

            ProfileItem(
                itemImageName: "email",
                itemTitle: AppLocale.t("chrome.notifications"),
                buttonVisible: false,
                isExpanded: $vm.notificationsExpanded,
                section: vm.notificationsSection,
                badgeCount: userVM.unreadNotificationCount
            ) {
                router.pushNotificationsScreen()
            }
            .padding(.top, normalizeHeight(12))
            .onChange(of: vm.notificationsExpanded) { _, isExpanded in
                if isExpanded {
                    markPreviewNotificationsAsRead()
                }
            }

            //MARK: Subscription
            ProfileItem(
                itemImageName: "Cardholder",
                itemTitle: "Subscription",
                buttonVisible: false,
                isExpandable: false,
                isExpanded: $vm.subscriptionExpanded,
                section: .none,
                onTapAction: {
                    router.pushSubscriptionStatus()
                }
            )
            .padding(.top, normalizeHeight(12))

            //MARK: Showcase
            ProfileItem(
                itemImageName: "star",
                itemTitle: AppLocale.t("profile.item.showcase"),
                buttonVisible: false,
                isExpandable: false,
                isExpanded: $vm.showcaseExpanded,
                section: .none,
                onTapAction: {
                    router.pushShowcaseManagement()
                }
            )
            .padding(.top, normalizeHeight(12))

            //MARK: Statistics
            ProfileItem(
                itemImageName: "ChartBar",
                itemTitle: AppLocale.t("profile.item.statistics"),
                buttonVisible: false,
                isExpandable: false,
                isExpanded: $vm.statisticsExpanded,
                section: .none,
                onTapAction: {
                    router.pushUserStats()
                }
            )
            .padding(.top, normalizeHeight(12))

            //MARK: Rewards
            //
            // SİLİNMEDİ, GİZLENDİ ([[feedback-transform-dont-delete]]):
            // ekran, servis ve rota YERİNDE. Kapının gerekçesi
            // `FeatureGate.rewardsSurfaceEnabled` başlığında yazılı —
            // uç ADMIN kapılı ve o rol seed'de hiç yok, yani her oyuncu
            // 403 alıyordu.
            if FeatureGate.rewardsSurfaceEnabled {
                ProfileItem(
                    itemImageName: "DiamondsFour",
                    // X60-C4: literal «Rewards» Localizable'da anahtar değildi, TR'de EN düşüyordu.
                    itemTitle: AppLocale.t("page.rewards"),
                    buttonVisible: false,
                    isExpandable: false,
                    isExpanded: $vm.rewardsExpanded,
                    section: .none,
                    onTapAction: {
                        router.pushRewards()
                    }
                )
                .padding(.top, normalizeHeight(12))
            }

            //MARK: Highway Pass (FAZ-3) — yalnız aktif sezon varsa görünür
            // (server available:false → giriş yok, çift karanlık).
            if seasonVM.available {
                ProfileItem(
                    itemImageName: "check-badge",
                    // Kanonik ad, iki dilde aynı (Onay 260 notu); `page.highwayPass` ekran başlığıdır.
                    itemTitle: "Highway Pass",
                    buttonVisible: false,
                    isExpandable: false,
                    isExpanded: .constant(false),
                    section: .none,
                    onTapAction: {
                        router.pushHighwayPass()
                    }
                )
                .padding(.top, normalizeHeight(12))
            }

            //MARK: HIGH WATER — beş kişisel en yüksek, hiçbiri düşmez.
            // Başarım kartının HEMEN ÜSTÜNDE duruyor çünkü ikisi ayrı soru
            // sorar: başarım "neyi açtın", yüksek su izi "ne kadar uzağa
            // gittin". İkincisinin cevabı hiçbir zaman geri alınmaz ve
            // burada satın alınabilecek hiçbir şey yoktur.
            HighWaterHall(olculer: HighWaterKaynak.olculer(
                comboTepe: UserDefaults.standard.integer(forKey: "lfaPeakCombo"),
                // Okunmadıysa nil → ölçü `.bilinmiyor` ("—"), "ölçülmedi" değil.
                zincir: signalVM.signalProgress?.longestChainCount,
                apsTepe: (signalVM.signalProgress?.bestPeakAps).map { Int($0.rounded(.down)) },
                oynama: signalVM.signalProgress?.totalExecutions,
                nobet: signalVM.signalProgress?.longestStreak
            ))
            .padding(.top, normalizeHeight(12))

            //MARK: GÜN DEFTERİ — bugün harcanan her hak, dört katmanda.
            // HIGH WATER'ın hemen ALTINDA duruyor çünkü ikisi ardışık iki
            // soruyu sorar: "ne kadar uzağa gittin" (asla düşmez) ve "bugün
            // ne harcadın" (yarın döner). Sırayı bozmak, kalıcı olanı geçici
            // olanın altına gömerdi.
            ProfileItem(
                itemImageName: "Logo",
                itemTitle: DayLedgerMetin.t("dayLedger.row"),
                buttonVisible: false,
                isExpandable: false,
                isExpanded: .constant(false),
                section: .none,
                onTapAction: {
                    router.pushDayLedger()
                }
            )
            .padding(.top, normalizeHeight(12))

            //MARK: KAYIT SALONU — düşüşlerinin dosyası, deseni ve seansı.
            // GÜN DEFTERİ'nin hemen ALTINDA: defter BUGÜNÜ, salon GEÇMİŞİ
            // okur. Salonda satılık hiçbir şey yoktur ve mühür ödeme yapmaz;
            // kazanım ödül değil KAYITTIR.
            ProfileItem(
                itemImageName: "Logo",
                itemTitle: RecordHallMetin.t("recordhall.row"),
                buttonVisible: false,
                isExpandable: false,
                isExpanded: .constant(false),
                section: .none,
                onTapAction: {
                    router.pushRecordHall()
                }
            )
            .padding(.top, normalizeHeight(12))

            //MARK: KAZANIM DOLABI — her kapısı camdan.
            // Kilitli karo soluk çizilmez, gizlenmez, "devre dışı" demez:
            // anahtarını yazar ve seni onu kazandıracak ekrana götürür.
            // Dolap bir mağaza değil bir TABELADIR.
            ProfileItem(
                itemImageName: "Logo",
                // X60-550b: satır ADI basar (öteki ad satırları gibi:
                // THE DAY LEDGER · THE RECORD HALL …); önce alt cümleyi
                // («Every door in here is glass.») başlık diye basıyordu.
                itemTitle: LockerMetin.t("locker.row"),
                buttonVisible: false,
                isExpandable: false,
                isExpanded: .constant(false),
                section: .none,
                onTapAction: {
                    router.pushKazanimDolabi()
                }
            )
            .padding(.top, normalizeHeight(12))

            //MARK: SEFER — oynanmayan varlık, sahadan ÇEKİLEREK getiri üretir.
            // Her yerleştirme aktif güçten GERÇEK bir feragat: seferdeki parça
            // kuşanılamaz. Ne pencereyi kısaltan, ne oranı büyüten, ne slot
            // açan bir ürün vardır.
            ProfileItem(
                itemImageName: "Logo",
                itemTitle: SeferMetin.t("sefer.row"),
                buttonVisible: false,
                isExpandable: false,
                isExpanded: .constant(false),
                section: .none,
                onTapAction: {
                    router.pushSefer()
                }
            )
            .padding(.top, normalizeHeight(12))

            // AV DEFTERİ (THE HUNT) — ulaşamadığın şeyi İŞARETLERSİN; oyun
            // onu unutmaz ve kazanılmış teslim noktasında ödül havuzu o
            // işaretin ailesine yaslanır. Kademe · oran · sıra DEĞİŞMEZ.
            ProfileItem(
                itemImageName: "Logo",
                itemTitle: HuntMetin.t("hunt.row"),
                buttonVisible: false,
                isExpandable: false,
                isExpanded: .constant(false),
                section: .none,
                onTapAction: {
                    router.pushHuntLedger()
                }
            )
            // X60-550b: boşluksuz iki satırdan biri (öteki satırlar 12);
            // SEFER · THE HUNT · SINANMA üçlüsü sıkışık duruyordu.
            .padding(.top, normalizeHeight(12))

            // SINANMA DEFTERİ (THE PROVING) — oyun sana bir sayı söyledi
            // ("şansın %25"); bu defter o sayının TUTUP TUTMADIĞINI gösterir.
            // Burada satılan, telafi edilen, yumuşatılan hiçbir şey yok:
            // gösterilen oran ile yaşanan oran yan yana durur.
            ProfileItem(
                itemImageName: "Logo",
                itemTitle: ProvingMetin.t("proving.row"),
                buttonVisible: false,
                isExpandable: false,
                isExpanded: .constant(false),
                section: .none,
                onTapAction: {
                    router.pushProvingLedger()
                }
            )
            // X60-550b: THE HUNT ile aynı eksik — satır arası 12.
            .padding(.top, normalizeHeight(12))

            //MARK: Achievements — milestone progress teaser. Tap → grid.
            // Plan §29 retention loop: progress bar + count visible at glance.
            AchievementsTeaserCard {
                router.pushAchievements()
            }
            .padding(.top, normalizeHeight(12))

            //MARK: Tutorials — centralized help hub. Plan §29 onboarding
            // gap: dual entry-point (Profile hub + Side-Navigator) so the
            // player always finds guides in one tap.
            ProfileItem(
                itemImageName: "Logo",
                itemTitle: AppLocale.t("chrome.tutorials"),
                buttonVisible: false,
                isExpandable: false,
                isExpanded: $vm.tutorialsExpanded,
                section: .none,
                onTapAction: {
                    router.pushTutorials()
                }
            )
            .padding(.top, normalizeHeight(12))

        }
    }

    //MARK: OnAppear
    private func setupView() {
        DispatchQueue.main.async {
            authVM.getAuthUser()
            storeItemsVM.loadUserStoreItemsFirstPage()
            storeItemsVM.loadUserBidsFirstPage()
            userVM.getUserItems()
            userVM.getUserNotifications(forceRefresh: true)
            userVM.getUnreadNotificationCount()
            friendsVM.loadFirstPage()
        }
    }

    // MARK: - Helper Logic
    private func markPreviewNotificationsAsRead() {
        let previewItems = userVM.notificationsItems.prefix(3)
        for item in previewItems {
            userVM.readNotification(id: item.id)
        }
    }
}
