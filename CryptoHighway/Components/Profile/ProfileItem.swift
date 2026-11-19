import SwiftUI

struct ProfileItem: View {
    @EnvironmentObject private var router: MainFlowRouter
    @EnvironmentObject var storeItemsVM: StoreItemsViewModel
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var friendsVM: FriendsViewModel

    enum Section {
        case wallet, tradeAsk, inventory, friends, notifications, none
    }

    var itemImageName: String = "Link"
    var itemTitle: String = ""
    /// 🔴 VARSAYILAN `false` (2026-09-14, A8 taraması).
    ///
    /// Eskiden `true` idi ve bu, kimsenin İSTEMEDİĞİ bir varsayılandı:
    /// ölçüldü, **18 çağrının 18'i de `false` geçiyor**, ağaçta `true` geçen
    /// TEK bir çağrı yok. Yani varsayılan, hiçbir çağıranın istemediği hâli
    /// üretiyordu.
    ///
    /// ⚠ NİYE ÖNEMLİ: `onAttach` varsayılanı BOŞ kapanış. Biri `buttonVisible`ı
    ///   geçmeyi unutsaydı ekrana "Attach" düğmesi düşerdi; o düğme önce
    ///   `hapticFeedback()` çalıp SONRA hiçbir şey yapmazdı. Bu deponun kendi
    ///   dersi: *"Ölü bir tuşa his eklemek onu CANLI hissettirir."*
    ///   Güvenli varsayılan, o kazayı YAPISAL olarak imkânsız kılar.
    var buttonVisible: Bool = false
    var color: Color = Color.rdlKazancCH
    var onAttach: () -> Void = {}
    var isExpandable: Bool = true
    @Binding var isExpanded: Bool
    var section: Section
    let imageSelection: [String] = ["CaretDownFill", "cryptohighway"]
    var badgeCount: Int = 0
    var onTapAction: () -> Void = {}
    // K4 tekrar kapısı — wallet bölümünde iki para yan yana ilk kez
    // listelenir; kural satırı tık = CurrencyPrimerSheet.
    @State private var showCurrencyPrimer = false

    var body: some View {
        VStack(spacing: 0) {
            headerRow

            if isExpanded {
                sectionView
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .background(
            // X60-F C5: kart köşesi tek kaynaktan (RDLOlcu.kartKosesi).
            RoundedRectangle(cornerRadius: RDLOlcu.kartKosesi)
                .foregroundStyle(Color.rdlGirdi)
                .animation(.easeInOut(duration: 0.3), value: isExpanded)
                .padding(.horizontal, normalizeWidth(16))
        )
        .clipped()
        .contentShape(Rectangle())
    }

    // MARK: - Header (Nested Button yok!)
    private var headerRow: some View {
        HStack {
            Image(itemImageName)
                .resizable()
                .renderingMode(.template)
                .frame(width: normalizeWidth(16), height: normalizeWidth(16))
                .foregroundStyle(Color.rdlSolukIkincil)

            Text(LocalizedStringKey(itemTitle))
                .font(.inter(normalize(16), weight: .bold))
                .foregroundStyle(Color.rdlMetin)

            Spacer()

            if buttonVisible {
                Button {
                    hapticFeedback()
                    onAttach()
                } label: {
                    Text("Attach")
                        .font(.inter(normalize(12), weight: .bold))
                        .foregroundStyle(Color.rdlZemin)
                        .padding(.vertical, normalizeHeight(2))
                        .padding(.horizontal, normalizeWidth(8))
                        .background(
                            RoundedRectangle(cornerRadius: normalize(8))
                                .foregroundStyle(color)
                        )
                }
                .buttonStyle(LFAPressStyle())
            }

            if badgeCount > 0 {
                Text(verbatim: RozetSayisi.metin(badgeCount, tavan: RozetSayisi.bildirimTavani))
                    .font(.inter(normalize(10), weight: .bold))
                    .foregroundStyle(Color.rdlMetin)
                    // X60-F C3: rozet sabit çerçeve — satır yüksekliğini o belirlemez.
                    .padding(.horizontal, normalizeWidth(4))
                    .frame(minWidth: 20, minHeight: 20)
                    .background(Capsule().fill(Color.red))
                    .padding(.leading, normalizeWidth(4))
            }

            if isExpandable {
                Button {
                    hapticFeedback()
                    withAnimation(RDLMotion.honest(.bouncy)) {
                        isExpanded.toggle()
                    }
                } label: {
                    Image("CaretDown")
                        .resizable()
                        .renderingMode(.template)
                        .frame(
                            width: normalizeWidth(16),
                            height: normalizeWidth(16)
                        )
                        .foregroundStyle(Color.rdlSolukIkincil)
                        .rotationEffect(.degrees(isExpanded ? -180 : 0))
                }
                .buttonStyle(LFAPressStyle())
            }

        }
        .padding(.horizontal, normalizeWidth(24))
        .padding(.vertical, normalizeHeight(6))
        // X60-F C3: bütün satırlar aynı yükseklikte ve dokunma alanı ≥ 44 pt.
        .frame(minHeight: RDLOlcu.dokunmaTabani)
        .contentShape(Rectangle())
        .onTapGesture {
            // B · KÖPRÜ — Profil satırlarının ORTAK affordance'ı. Buraya konması
            // bilinçli: 11 çağrı yerinin hiçbiri kendi hissini taşımıyor
            // (ölçüldü), tek yerde vermek çift-his riskini de kapatır.
            SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
            onTapAction()
        }
        .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun
    }

    // MARK: - Section Switch (küçük parçalara bölündü)
    @ViewBuilder
    private var sectionView: some View {
        switch section {
        case .wallet: walletSection
        case .tradeAsk: tradeAskSection
        case .inventory: inventorySection
        case .friends: friendsSection
        case .notifications: notificationsSection
        case .none: EmptyView()
        }
    }

    // MARK: - Wallet
    private var walletSection: some View {
        VStack {
            HStack {
                Text("Balance")
                    .font(.inter(normalize(16), weight: .medium))
                    .foregroundStyle(Color.rdlSolukIkincil)
                Spacer()
                // dalga-8 (h.34): P1X bakiye → sanal $ (÷100), ad görünmez.
                // Cüzdan okunmadıysa "—" (`dolar(String?)`), "$0.00" uydurulmaz.
                Text(P1XSymbol.dolar(userVM.wallet?.p1xBalance, dil: AppLocale.paraDili))
                    .font(.inter(normalize(16), weight: .bold))
                    .foregroundStyle(Color.rdlMetin)
                    .contentTransition(.numericText())
            }
            .padding(.horizontal, normalizeWidth(16))

            HStack {
                Text("GOLD")
                    .font(.inter(normalize(16), weight: .medium))
                    .foregroundStyle(Color.rdlSolukIkincil)
                Spacer()
                Text(verbatim: userVM.goldMetni)
                .font(.inter(normalize(16), weight: .bold))
                .foregroundStyle(Color.rdlMetin)
                .contentTransition(.numericText())
            }
            .padding(.horizontal, normalizeWidth(16))

            // K4 kural satırı — ScoreHeading reçetesi (7pt mono, sessiz):
            // iki bakiye üst üste listelendi, kural bir dokunuş altında.
            Button {
                hapticFeedback()
                showCurrencyPrimer = true
            } label: {
                Text(LocalizedStringKey("currency.rule.strip"))
                    .font(.system(size: normalize(7), weight: .black, design: .monospaced))
                    .tracking(1)
                    .foregroundStyle(Color.rdlSolukIkincil)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .frame(maxWidth: .infinity)
                    .contentShape(Rectangle())
            }
            .buttonStyle(LFAPressStyle())
            .accessibilityLabel(Text(LocalizedStringKey("currency.rule.title")))
            .padding(.horizontal, normalizeWidth(16))
            .padding(.top, normalizeHeight(2))
        }
        .padding(.horizontal, normalizeWidth(8))
        .padding(.bottom, normalizeHeight(8))
        .sheet(isPresented: $showCurrencyPrimer) {
            CurrencyPrimerSheet()
        }
    }

    // MARK: - Trade & Ask
    private var tradeAskSection: some View {
        VStack(spacing: normalizeHeight(8)) {
            //MARK: CryptoHighway akışı eklendiğinde gelecek.
            //            UnderlineSegmentedImagePicker(
            //                selection: $imageSelectionNumber,
            //                items: imageSelection
            //            )
            if storeItemsVM.isLoadingUserItemsFirstPage
                && storeItemsVM.userStoreItems.isEmpty
            {
                ProgressView().tint(Color.rdlAmberCH)
                    .padding(.top, normalizeHeight(12))
            } else if storeItemsVM.userStoreItems.isEmpty {
                // Adım 6 altın standart — "No Sales Yet!" sebepsiz ve çıkışsızdı;
                // sıfır satışta alttaki "common.seeAll" da boş listeye götüren ölü
                // butondu. Tek yönlendiren buton: pazarı aç.
                EmptyListView(
                    title: AppLocale.t("sales.empty.title"),
                    subtitle: AppLocale.t("sales.empty.reason"),
                    actionTitle: AppLocale.t("sales.empty.cta"),
                    // E03 (#190): «Pazarı aç» metni Trade'e gidiyordu (metin ≠ varış);
                    // varış artık pazarın kendisi.
                    action: { router.pushMarket() }
                )
            } else {
                // 🔴 İÇ KAP SÖKÜLDÜ (2026-09-15 · hüküm 21.241 · kapsam taraması)
                //    `Profile`ın kendi dikey kabının İÇİNDE ikinci bir dikey kap
                //    vardı. İçerik `.prefix(3)` ile SINIRLI olduğu için o kap hiç
                //    kaydırmıyordu — ama jesti kuruyor ve parmağı ÇALIYORDU.
                //    Sinyal'de Reader'ın hissettiği kusurun aynısı (dördüncü nüsha).
                //    ⚠ Görüntü DEĞİŞMEZ: içerik zaten sığıyordu.
                LazyVStack(spacing: normalizeHeight(8)) {
                    ForEach(storeItemsVM.userStoreItems.prefix(3)) { item in
                        TradeItem(
                            tradeText:
                                "\(item.name)",
                            quantity: item.quantity,
                            // dil-rol 10-07: fiyat sabit "5000 USD" idi (uydurma sayı + ham kod).
                            price: P1XSymbol.tutar(item.price, birim: item.currency, dil: AppLocale.paraDili),
                            closeTrade: {
                                router.pushTrade()
                            }
                        )
                    }
                }
            }

            if !storeItemsVM.userStoreItems.isEmpty {
                UnderlineButton(text: "common.seeAll") {
                    router.pushTrade()
                }
            }
        }
    }

    // MARK: - Inventory
    private var inventorySection: some View {
        VStack(spacing: normalizeHeight(8)) {
            if userVM.isLoading {
                ProgressView().tint(Color.rdlAmberCH)
                    .padding(.top, normalizeHeight(12))
            } else if userVM.userItems.isEmpty {
                // ÜÇÜNCÜ İKİZ (2026-08-25) — aynı desen, üçüncü kez: bu kart
                // "No Items Yet!" diye tek bir satır yazıyordu; SEBEP yok,
                // yönlendiren kapı yok. Kanonik ikizi `Inventory` ekranında ve
                // dört parçayı da taşıyor (glif · başlık · sebep · buton).
                // Kart bir ÖNİZLEMEDİR, o yüzden butonu tekrarlamaz — ama
                // SEBEBİ söylemek zorundadır (GEREK-2493): oyuncu neden boş
                // olduğunu burada da öğrenir, tam ekranda yeniden öğrenmez.
                VStack(spacing: normalizeHeight(4)) {
                    Text(AppLocale.t("empty.inventory.title"))
                        .font(.inter(normalize(12), weight: .regular))
                        .foregroundStyle(Color.rdlSolukIkincil)

                    Text(AppLocale.t("empty.inventory.body"))
                        .font(.inter(normalize(12), weight: .regular))
                        .foregroundStyle(Color.rdlSolukIkincil)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, normalizeHeight(12))
            } else {
                // 🔴 İÇ KAP SÖKÜLDÜ (2026-09-15 · hüküm 21.241 · kapsam taraması)
                //    `Profile`ın kendi dikey kabının İÇİNDE ikinci bir dikey kap
                //    vardı. İçerik `.prefix(3)` ile SINIRLI olduğu için o kap hiç
                //    kaydırmıyordu — ama jesti kuruyor ve parmağı ÇALIYORDU.
                //    Sinyal'de Reader'ın hissettiği kusurun aynısı (dördüncü nüsha).
                //    ⚠ Görüntü DEĞİŞMEZ: içerik zaten sığıyordu.
                LazyVStack(spacing: normalizeHeight(8)) {
                    ForEach(Array(userVM.userItems.prefix(3))) {
                        item in
                        InventoryItem(
                            imageName: item.imageUrl,
                            itemCode: item.itemCode,
                            title: item.name,
                            description: item.description
                        )
                    }
                }
            }

            UnderlineButton(text: "common.seeAll") {
                router.pushInventory()
            }
        }
    }

    // MARK: - Friends
    private var friendsSection: some View {
        VStack(spacing: normalizeHeight(8)) {
            if friendsVM.isLoadingFirstPage {
                ProgressView().tint(Color.rdlAmberCH)
                    .padding(.top, normalizeHeight(12))
            } else if friendsVM.friends.isEmpty {
                // 🔴 GEREK-0065 (2026-08-25) — BURASI OLMAYAN BİR MEKANİK VAAT
                // EDİYORDU: "Add players you meet to get **matchmaking
                // bonuses**." Oyunda eşleştirme bonusu diye bir şey YOK; ve
                // dahası, istek GÖNDERME yolu da yok (`FeatureGate` kaydı:
                // istemcide gönderen yol bulunmuyor) — yani ekran oyuncudan
                // yapması İMKÂNSIZ bir şey istiyor, karşılığında uydurma bir
                // ödül vaat ediyordu.
                //
                // ⚠ VE YALAN ÇEVRİLMİŞTİ — ölçüm bunu düzeltti: ilk teşhisim
                // "ham EN literal" idi, YANLIŞTI. Dize tabloda İKİ VARYANTLA ve
                // İKİ DİLDE duruyordu ("…eşleştirme bonusları kazan." ve
                // "…daha hızlı ekip kurmak için…"). Yani kusur çeviri eksikliği
                // değil; uydurma mekanik özenle Türkçeye de taşınmıştı.
                //
                // ⚠ VE DÜRÜST İKİZİ ZATEN YAZILIYDI ([[feedback_ikiz_ekran]]):
                // `Friends.swift` aynı boşluğu `friends.empty.*` NOKTA-anahtarıyla
                // DOĞRU anlatıyor ("Sending friend requests is not in the app").
                // Bu kart ise kendi CÜMLE-anahtarını yazmıştı — F3.2'nin
                // yasakladığı desen, ve mükerrer dize ailesinin doğum yeri.
                // Yeni dize YAZILMADI; kanonik çift kullanıldı, ölü kalanlar
                // aynı commit'te tablodan SİLİNDİ (yalan tabloda kalırsa bir
                // sonraki yüzey onu yeniden kullanır).
                VStack {
                    Text(LocalizedStringKey("friends.empty.title"))
                        .font(.inter(normalize(12), weight: .medium))
                        .foregroundStyle(Color.rdlSolukAcik)

                    Text(LocalizedStringKey("friends.empty.reason"))
                        .font(.inter(normalize(12), weight: .medium))
                        .foregroundStyle(Color.rdlSolukAcik)
                        .multilineTextAlignment(.center)
                        .padding(.top, normalizeHeight(4))
                }
            } else {
                // 🔴 İÇ KAP SÖKÜLDÜ (2026-09-15 · hüküm 21.241 · kapsam taraması)
                //    `Profile`ın kendi dikey kabının İÇİNDE ikinci bir dikey kap
                //    vardı. İçerik `.prefix(3)` ile SINIRLI olduğu için o kap hiç
                //    kaydırmıyordu — ama jesti kuruyor ve parmağı ÇALIYORDU.
                //    Sinyal'de Reader'ın hissettiği kusurun aynısı (dördüncü nüsha).
                //    ⚠ Görüntü DEĞİŞMEZ: içerik zaten sığıyordu.
                LazyVStack(spacing: normalizeHeight(8)) {
                    ForEach(Array(friendsVM.friends.prefix(3))) {
                        item in
                        FriendsItem(username: item.username, avatarUrl: item.avatarUrl)
                    }
                }
            }
            // Bkz. `FeatureGate.friendsSurfaceEnabled` — gönderme yolu
            // olmadan bu giriş gidilecek bir yer vaat ediyor.
            if FeatureGate.friendsSurfaceEnabled {
                UnderlineButton(text: "common.seeAll") {
                    router.pushFriends()
                }
            }
        }
    }

    //MARK: - Notifications
    private var notificationsSection: some View {
        VStack(spacing: normalizeHeight(8)) {
            if userVM.isNotificationsLoading {
                ProgressView().tint(Color.rdlAmberCH)
                    .padding(.top, normalizeHeight(12))
            } else if userVM.notificationsItems.isEmpty {
                // AYNI KUSURUN İKİZİ (2026-08-25) — arkadaş bloğuyla birebir
                // aynı desen: bu kart kendi CÜMLE-anahtarını yazmış, ithal
                // ekranı (`Notifications.swift`) ise kanonik `notif.list.empty.*`
                // NOKTA-anahtarını kullanıyor. İki dize ailesi, aynı boşluk.
                // Ve buradaki kopya SEBEP söylemiyordu — üstelik cümlesi
                // bozuktu: "…here when they are any". Kanonik gövde ise ne
                // geleceğini SAYIYOR: "Streak hatırlatmaları, leaderboard
                // kazançları ve sistem güncellemeleri burada görünür."
                // Boş durum yasası (GEREK-2493) sebep ister; cümle-anahtar
                // onu vermiyordu, nokta-anahtar veriyor.
                VStack {
                    Text(AppLocale.t("notif.list.empty.title"))
                        .font(.inter(normalize(12), weight: .medium))
                        .foregroundStyle(Color.rdlSolukAcik)

                    Text(AppLocale.t("notif.list.empty.body"))
                        .font(.inter(normalize(12), weight: .medium))
                        .foregroundStyle(Color.rdlSolukAcik)
                        .multilineTextAlignment(.center)
                        .padding(.top, normalizeHeight(4))
                }
            } else {
                // 🔴 İÇ KAP SÖKÜLDÜ (2026-09-15 · hüküm 21.241 · kapsam taraması)
                //    `Profile`ın kendi dikey kabının İÇİNDE ikinci bir dikey kap
                //    vardı. İçerik `.prefix(3)` ile SINIRLI olduğu için o kap hiç
                //    kaydırmıyordu — ama jesti kuruyor ve parmağı ÇALIYORDU.
                //    Sinyal'de Reader'ın hissettiği kusurun aynısı (dördüncü nüsha).
                //    ⚠ Görüntü DEĞİŞMEZ: içerik zaten sığıyordu.
                LazyVStack(spacing: normalizeHeight(8)) {
                    ForEach(Array(userVM.notificationsItems.prefix(3))) {
                        item in
                        let notificationType = NotificationType(rawValue: item.topic.buyukHarf(.kod)) ?? .system
                        NotificationsItem(
                            imageName: notificationType.iconName,
                            notificationName: NotificationType.satirEtiketi(item.topic),
                            sentAt: item.sentAt,
                            title: item.title,
                            description: item.body
                        )
                        .padding(.leading, normalizeWidth(24))
                    }
                }
            }
            UnderlineButton(text: "common.seeAll") {
                //MARK: Router
                router.pushNotificationsScreen()
            }
        }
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
