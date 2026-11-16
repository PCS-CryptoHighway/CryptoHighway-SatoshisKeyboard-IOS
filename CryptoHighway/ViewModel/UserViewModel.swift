//
//  UserViewModel.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 25.09.2025.
//

import Combine
import QuartzCore
import FirebaseAuth
import Foundation

@MainActor
final class UserViewModel: ObservableObject {
    // ═══ ABONESİZ ERİŞİM — TEK GERÇEK KAYNAĞI (2026-08-22 · PK-teknik-02) ═══
    //
    // KUSUR NEYDİ: `MainTabView` kökü bu sınıfa `@EnvironmentObject` ile
    // ABONEYDİ ama 16 `@Published` alanının HİÇBİRİNİ okumuyordu. Dosyadaki
    // tek kullanımı iki adet `getUnreadNotificationCount()` METOT çağrısıydı.
    //
    // NASIL GÖRÜNÜYORDU: hiç görünmüyordu — sessiz kayıp. `wallet` her
    // yenilendiğinde, `unreadNotificationCount` her değiştiğinde SwiftUI
    // 1690 satırlık kökü ve altındaki ~20 overlay host'unu geçersiz kılıyor,
    // oyuncu bunun karşılığında EKRANDA hiçbir şey kazanmıyordu. Var olmak
    // anlamlı olmak değildir: abonelik VARDI, okuma YOKTU.
    //
    // NEDEN BU ÇÖZÜM: bir METODU çağırmak için gözlemci olmak gerekmez.
    // Enjekte edilen örneğin kendisi burada YAYINSIZ bir referans olarak
    // tutulur; çağrı yeri aynı nesneye imperatif erişir, abonelik kurmaz.
    //
    // ⚠ İLK-KAZANIR, ÇÜNKÜ İKİ GERÇEK OLAMAZ: kayıt `init()`te yapılır ve
    // yalnız İLK örnek kazanır. Ölçüldü — uygulamada `UserViewModel()`
    // üretimi TEK yerdedir (`AppCoordinator`, açılışta, stored property);
    // kalan 39 üretimin hepsi `#Preview` gövdesindedir. Son-kazanır olsaydı
    // bir preview örneği canlı örneği gölgeler, unread sayacı iki ayrı
    // nesneden okunurdu. `weak`: sahiplik AppCoordinator'da kalır, ölü
    // referans kendiliğinden boşalır ve sonraki gerçek örnek yerini alır.
    private(set) static weak var shared: UserViewModel?

    @Published var wallet: UserWallet? = nil
    /// 🔴 `didSet` — 5/5 köprüsünün TEK yazma noktası (2026-08-24).
    /// Emsal kanonik: `LFAStore.omegatsuResult`'ın `didSet`i de
    /// `CelebrationExclusion.omegatsuActive`i böyle aynalıyor — türetilmiş
    /// durum kaynağın yanında tek satırda güncellenir, kaçak imkânsız.
    /// Gerekçenin tamamı: `IdentitySet.refreshSetCompleteBridge`.
    @Published var userItems: [UserItem] = [] {
        didSet {
            // 🔴 GÖRÜNÜM SLOTU (indeks:21.6) — hâl AÇIKLIĞI (3/5) ve rütbe
            // (açık · kazanılmış · usta) de envanterden doğar. AYNI `didSet`
            // ikisini birlikte tazeler: ikinci bir tetik yazmak, bir gün
            // ayrışacak İKİNCİ bir tazeleme yolu demekti.
            //
            // SIRA BİLİNÇLİ (2026-09-10, ikinci tur): ÖNCE yürürlük çözülür,
            // SONRA köprü. Ters sırada köprü ESKİ yürürlüğe bakardı — oyuncu
            // bir relic'ini satıp seçimi kapanınca dünya otomatiğe düşer ve
            // köprü o yeni hattı bir sonraki fetch'e kadar görmezdi (altın
            // geç gelir). Köprünün ikinci yazma noktası şeritteki seçimdir
            // (`IdentityAppearanceSlot.sec`) — ikisi de envanteri ELİNDE
            // tutan yerlerdir; üçüncü bir nokta yoktur.
            IdentityAppearanceSlot.kalibiTazele(items: userItems)
            IdentitySet.refreshSetCompleteBridge(items: userItems)
        }
    }
    /// Envanter bütün sayfalarıyla en az bir kez OKUNDU mu (A-18 ölçümü,
    /// 2026-10-01). `userItems.isEmpty` bunu söyleyemez: boş envanter de
    /// gerçek bir cevaptır, okunmamış envanter de boştur. Başarım tabanı
    /// (`AchievementVeriKapisi`) bu bayrağı okur.
    @Published private(set) var envanterTam = false
    /// 🔴 İ3 (2026-08-24) — oyunun TAM katalog aynası. `userItems`ten AYRI:
    /// biri "neye sahibim", diğeri "oyunda ne var". Fark = kilitli vitrin.
    @Published private(set) var itemCatalog: [Item] = []
    private var catalogFetchedAt: Date? = nil
    @Published var goldItem: UserItem? = nil
    /// GOLD ucu (`itemCode=GOLD`) en az bir kez BAŞARIYLA cevap verdi mi.
    /// Sunucu `quantity > 0` süzer (`user.item.service.ts` liste ucu): Gold'u 0
    /// olan oyuncuda GOLD satırı HİÇ gelmez. "Cevap geldi, satır yok" = 0'dır;
    /// "cevap gelmedi" = bilinmiyor. İkisi aynı şekle sahip olamaz.
    @Published private(set) var goldYanitlandi = false

    /// GOLD BAKİYESİ — TEK KAYNAK (elle doğrulama K3, 2026-10-02: Gold 0 üç
    /// yerde üç biçimdi: üst çubuk "-", Caravan onayı "—", OFFERS "0").
    /// `nil` = sunucu henüz söylemedi · `0` = söyledi, Gold yok (para yüzeyi:
    /// 0 gerçek değerdir, `ZeroLaw` kapsamı dışı).
    var goldBakiyesi: Int? {
        if let goldItem { return goldItem.availableQuantity }
        return goldYanitlandi ? 0 : nil
    }

    /// Oyuncunun Gold'unu basan HER yüzey bu metni basar (rol kuralı; nöbet
    /// `gold_bakiye_bicimi_guard`): bilinen → `TrueScale.exact` ("0" dahil),
    /// bilinmeyen → `ZeroLaw.unknownTight` ("—").
    var goldMetni: String { goldBakiyesi.map { TrueScale.exact($0, dil: AppLocale.paraDili) } ?? ZeroLaw.unknownTight }

    /// Envanterdeki bir eşyanın KULLANILABİLİR adedi — okunmadıysa `nil`
    /// (okunamaz rolü, 2026-10-08): "envanter okundu, satır yok" = 0 (Server
    /// liste ucu `quantity > 0` süzer) · "envanter okunmadı" = bilinmiyor.
    /// GOLD tek kaynaktan (`goldBakiyesi`, K3 — ilk sayfa GOLD'u taşımayabilir).
    /// Nöbet: `okunamaz_sifir_guard` O3/O7.
    func esyaAdedi(_ kod: String) -> Int? {
        if kod == "GOLD" { return goldBakiyesi }
        guard envanterTam else { return nil }
        return userItems.first(where: { $0.itemCode == kod })?.availableQuantity ?? 0
    }
    @Published var notificationsItems: [NotificationsData] = []
    /// X300 · B62: zil ile çekmecenin BİLDİRİMLER işareti TEK sayıdan okur — her yazım (sunucu sayısı · «tümünü oku» /
    /// «tümünü sil» sıfırı) defter köprüsüne de gider; eskiden sıfırlar köprüye gitmiyor, iki rozet ayrışıyordu.
    @Published var unreadNotificationCount: Int = 0 {
        didSet { PulseLedger.shared.setUnreadNotices(unreadNotificationCount) }
    }
    @Published var showReauthAlert: Bool = false
    @Published var reauthError: String? = nil

    public var cancellables = Set<AnyCancellable>()
    /// X162: envanter («items») ve GOLD satırı («gold») yalnız EN SON çıkan okumanın yanıtıyla yazılır.
    private var ogeSira = SKYanitSirasi()

    // MARK: - Wallet refresh debounce + switch-latest
    //
    // RDL §wallet integrity (2026-05-10) — Hızlı ardışık `refreshAfterAction()`
    // çağrıları (NotificationCenter.gameActionPerformed, manual tap, vs.)
    // paralel HTTP istek doğuruyordu. Packet reorder durumunda eski response
    // sonradan dönüp wallet'ı stale değerle overwrite edebiliyordu.
    //
    // Fix: PassthroughSubject + debounce(300ms) + switchToLatest. Window
    // içinde gelen istekler birleştirilir, en son emit kazanır, eski
    // request publisher'ları cancel edilir. onSuccess callback son emit'in
    // tamamlanma anında tetiklenir.
    private struct WalletRefreshRequest {
        let forceRefresh: Bool
        let onSuccess: (() -> Void)?
    }
    private let walletRefreshSubject = PassthroughSubject<WalletRefreshRequest, Never>()
    private var walletRefreshCancellable: AnyCancellable?

    init() {

        // ── YAYIN İZİ (2026-09-13) ──────────────────────────────────────
        // Takılmanın adresini bir EKRAN genişliğinden bir YAYINCI
        // genişliğine indirir. Prod ölçümü: takılmanın %78'i `tab.main·diger`
        // adlı İSİMSİZ kovada; isimsiz kova adres değil ALARMDIR.
        // Maliyet: tek `CFTimeInterval` yazımı (sözlük/kilit/ayırma yok).
        // Gerekçenin tamamı `Extensions&Enums/YayinIzi.swift` başlığında.
        objectWillChange
            .sink { YayinIzi.userVM = CACurrentMediaTime() }
            .store(in: &cancellables)
        // İLK-KAZANIR kayıt (bkz. `shared` başlığı). `Self.shared == nil`
        // koşulu iki hâli birden karşılar: hiç kayıt yapılmamış olması ve
        // kaydedilen örneğin ölmüş olması (`weak` boşalır).
        if Self.shared == nil { Self.shared = self }
        walletRefreshCancellable = walletRefreshSubject
            .debounce(for: .milliseconds(300), scheduler: DispatchQueue.main)
            .map { [weak self] request -> AnyPublisher<(UserWallet?, (() -> Void)?), Never> in
                guard let self = self,
                      let userId = FirebaseAuthService.shared.currentUser?.uid
                else {
                    return Just((nil, request.onSuccess)).eraseToAnyPublisher()
                }
                self.isLoading = true
                self.errorMessage = nil
                return UserRepository.shared
                    .fetchUserWallet(userId: userId, forceRefresh: request.forceRefresh)
                    .map { wallet -> (UserWallet?, (() -> Void)?) in (wallet, request.onSuccess) }
                    .catch { [weak self] error -> AnyPublisher<(UserWallet?, (() -> Void)?), Never> in
                        let appError = ErrorMapper.toAppError(error)
                        DispatchQueue.main.async { self?.errorMessage = appError.localizedMessage }
                        return Just((nil, request.onSuccess)).eraseToAnyPublisher()
                    }
                    .eraseToAnyPublisher()
            }
            .switchToLatest()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] (wallet, onSuccess) in
                guard let self = self else { return }
                self.isLoading = false
                if let wallet = wallet {
                    self.wallet = wallet
                    // 🔴 GÖZLEMSİZ KÖPRÜ (2026-08-24) — boss fazı sıcak yolu.
                    // `OnegetsuOverlay` P1X'i bilmek zorunda ama ona bir
                    // `@EnvironmentObject` vermek, saniyede 30 dokunuş alan
                    // bir yüzeye kalıcı gözlem eklemek olurdu (AttributeGraph
                    // dersi: MainTabView köküne senkron reaktif kaynak YOK).
                    // Emsal `PulseLedger`ın @AppStorage köprüsü: değer düşük
                    // frekansta YAZILIR, sıcak yolda yalnız OKUNUR.
                    UserDefaults.standard.set(
                        Double(wallet.p1xBalance) ?? 0,
                        forKey: LFAStore.p1xKopruAnahtari
                    )
                    onSuccess?()
                }
            }
    }

    // MARK: - Refresh After Action
    /// Call this after any user action that changes balance/positions.
    /// Also posts a global notification so other ViewModels (positions, signals) can refresh.
    func refreshAfterAction() {
        getUserWallet(forceRefresh: true)
        getUserItems(forceRefresh: true)
        NotificationCenter.default.post(name: .gameActionPerformed, object: nil)
    }

    ///State
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil

    //MARK: Notifications States
    @Published var isNotificationsLoading: Bool = false
    @Published var notificationsErrorMessage: String? = nil

    //MARK: Delete Auth User States
    @Published var isDeleteAuthUserLoading: Bool = false
    @Published var deleteAuthUserError: String? = nil
    /// Silme hatası İKİ AYRI HÂLDİ, tek alert'te konuşuyordu (2026-08-17):
    ///
    ///   `false` → BACKEND silme düştü. Hiçbir şey silinmedi, hesap sağlam;
    ///            ilerleten aksiyon "yeniden dene".
    ///   `true`  → backend SİLDİ, Firebase kalıntısı sürüyor. Oyuncu artık
    ///            sunucuda karşılığı olmayan bir oturumda: her istek düşer.
    ///            "Yeniden dene" burada YANLIŞ cevap — ilerleten aksiyon
    ///            ÇIKIŞ'tır (aynı dosyadaki reauth istemi bu dersi zaten
    ///            taşıyor, `AccountInfo:285-291`).
    ///
    /// Ayrım olmadan alert ikisine de "Hata → OK" diyordu; ikinci hâlde bu
    /// bir çıkmazdır.
    @Published var deleteStrandedAfterDataWipe: Bool = false
    /// requiresRecentLogin tetiklendiğinde mevcut provider'ları tutar.
    /// View bu listeye bakarak hangi reauth UI'ını göstereceğine karar verir.
    @Published var reauthProviderIDs: [String] = []

    /// Wallet refresh — debounce 300ms + switchToLatest pattern (init'de
    /// kurulmuş subject pipeline). Hızlı ardışık çağrılar tek HTTP isteğe
    /// yoğunlaşır; eski response sonradan dönerse cancel edilir, stale
    /// overwrite imkânsız. onSuccess en son tamamlanan emit'te tetiklenir.
    func getUserWallet(
        forceRefresh: Bool = false,
        onSuccess: (() -> Void)? = nil
    ) {
        guard FirebaseAuthService.shared.currentUser?.uid != nil else {
            self.errorMessage = "User not logged in"
            self.isLoading = false
            return
        }
        walletRefreshSubject.send(
            WalletRefreshRequest(forceRefresh: forceRefresh, onSuccess: onSuccess)
        )
    }

    func getUserItems(itemId: String? = nil, forceRefresh: Bool = false) {
        // X162: 51 çağrı yeri + `refreshAfterAction` + WS `sk:wallet` dürtüsü üst üste
        // okuma çıkarır; yalnız EN SON çıkan envanter okuması yazar. GOLD satırı da
        // ancak bu okumadan sonra tek satırlık GOLD okuması çıkmadıysa yazılır.
        let n = ogeSira.basla("items")
        let ng = ogeSira.basla("gold")
        isLoading = true
        errorMessage = nil

        guard let userId = FirebaseAuthService.shared.currentUser?.uid else {
            self.errorMessage = "User not logged in"
            self.isLoading = false
            return
        }

        UserRepository.shared.fetchUserItemsFirstPage(
            userId: userId,
            itemId: itemId,
            limit: 100,
            forceRefresh: forceRefresh
        )
        .receive(on: DispatchQueue.main)
        .sink { [weak self] completion in
            guard let self = self, self.ogeSira.yazar("items", n) else { return }
            self.isLoading = false
            if case .failure(let error) = completion {
                let appError = ErrorMapper.toAppError(error)
                self.errorMessage = appError.localizedMessage
            }
        } receiveValue: { [weak self] items in
            guard self?.ogeSira.yazar("items", n) == true else { return }
            self?.userItems = items
            if itemId == nil { self?.envanterTam = true }
            if let gold = items.first(where: { $0.itemCode == "GOLD" }), self?.ogeSira.yazar("gold", ng) == true {
                self?.goldItem = gold
            }
        }
        .store(in: &cancellables)
    }

    /// 🔴 İ3 (2026-08-24) — katalog, `PulseLedger`/`CosmeticViewModel` deseninde
    /// `fetchIfStale` ile çekilir: 41 kalemlik statik-ağırlıklı liste her
    /// ekran açılışında yeniden istenmez, TTL boyunca bellekte kalır.
    func getItemCatalogIfStale(maxAge: TimeInterval = 300) {
        if let t = catalogFetchedAt, Date().timeIntervalSince(t) < maxAge, !itemCatalog.isEmpty {
            return
        }
        guard FirebaseAuthService.shared.currentUser != nil else { return }
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                ItemsService.shared.getAllItems(bearerToken: token).mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { _ in
                // Sessiz başarısızlık: katalog yalnız KİLİTLİ vitrin için
                // kullanılır, sahip olunanı ASLA gizlemez — hata olursa
                // bölüm hiç görünmez, envanterin geri kalanı bozulmaz.
            } receiveValue: { [weak self] resp in
                self?.itemCatalog = resp.data
                self?.catalogFetchedAt = Date()
            }
            .store(in: &cancellables)
    }

    /// GOLD bakiyesini getirir — SAYFA SINIRINDAN BAĞIMSIZ.
    ///
    /// 🔴 ESKİ HÂL SESSİZ PARA KAYBIYDI (2026-09-13). Burası envanterin İLK
    ///    SAYFASINI (limit 100) çekip içinde `itemCode == "GOLD"` arıyordu.
    ///    Sayfa `createdAt DESC` sıralı ve GOLD her hesabın EN ESKİ
    ///    satırlarından biri ⇒ 100'den çok satırı olan HER oyuncuda GOLD ilk
    ///    sayfada yoktur. Sonucu `karne/probe/myorders.png`de görüldü: üst
    ///    şerit "GOLD -" derken aynı ekranın gövdesi "Gold 1,045,368" diyordu.
    ///
    /// ⚠ BU BİR SAYI KUSURU DEĞİL PARA YOLU KUSURU: `HeaderGoldCoin.isLowGold`
    ///   (< 10) `goldItem` nil iken DAİMA false döner ⇒ düşük-Gold çapası ve
    ///   `pushPurchase(tab:.gold)` yolu envanteri büyük oyuncuda HİÇ
    ///   ateşlenmiyordu. "Kimse tıklamadı" ile "kod hiç koşmadı" aynı şekle
    ///   sahipti ([[feedback_vakum_basari]]).
    ///
    /// Sunucu filtresi zaten vardı (`?query=item.itemCode==GOLD`); eksik olan
    /// tek şey onu SORMAKTI. Kanıt: tests/item/gold-cipi-nobeti.test.ts (5/5).
    /// `forceRefresh`: önbellekteki envanteri ATLAR, tek satırlık ucu okur
    /// (`itemCode=GOLD`, önbelleksiz) — SK üst çubuğunun açılış tazelemesi
    /// (uyanışta kazanılan gold önbellekte yoktu; SKUstBar 2026-09-26).
    func fetchGoldItem(forceRefresh: Bool = false) {
        if !forceRefresh, let gold = userItems.first(where: { $0.itemCode == "GOLD" }) {
            goldItem = gold
            return
        }
        guard let userId = FirebaseAuthService.shared.currentUser?.uid else { return }
        let n = ogeSira.basla("gold")   // X162: yalnız EN SON çıkan GOLD okuması yazar
        UserRepository.shared.fetchUserItemByCode(userId: userId, itemCode: "GOLD")
            .receive(on: DispatchQueue.main)
            .sink { _ in
                // Sessiz başarısızlık: çip "—" kalır. Uydurma sayı basmak,
                // bilmediğini söylemekten kötüdür.
            } receiveValue: { [weak self] gold in
                // Satır yoksa Gold 0'dır (sunucu süzgeci) — eski bakiye ekranda
                // KALMAZ (23 → 0 düşüşünde "23" kalıyordu).
                guard self?.ogeSira.yazar("gold", n) == true else { return }
                self?.goldItem = gold
                self?.goldYanitlandi = true
            }
            .store(in: &cancellables)
    }

    func fetchSingleItem(itemId: String) -> AnyPublisher<UserItem?, Never> {
        fetchSingleItemOkuma(itemId: itemId).map { $0.esya }.eraseToAnyPublisher()
    }

    /// Tek eşya OKUMASI (okunamaz rolü, 2026-10-08): `okundu: false` = uç
    /// cevap vermedi (hata) · `okundu: true` + `esya: nil` = eşya yok (gerçek 0).
    /// `fetchSingleItem` ikisini `nil`de birleştiriyordu; Terminal kartı bu
    /// yüzden okunamayanı 0 basıyordu.
    func fetchSingleItemOkuma(itemId: String) -> AnyPublisher<(esya: UserItem?, okundu: Bool), Never> {
        return Future<(esya: UserItem?, okundu: Bool), Never> { promise in
            // Repository'deki fonksiyonu kullanıyoruz
            UserRepository.shared.fetchUserItemsFirstPage(
                userId: FirebaseAuthService.shared.currentUser?.uid ?? "",
                itemId: itemId,  // Sadece bu ID'yi istiyoruz
                limit: 1
            )
            .receive(on: DispatchQueue.main)
            .sink { completion in
                if case .failure = completion {
                    promise(.success((esya: nil, okundu: false)))  // okunamadı ≠ yok
                }
            } receiveValue: { items in
                // Dizi tek elemanlı döneceği için ilkini alıyoruz
                promise(.success((esya: items.first, okundu: true)))
            }
            .store(in: &self.cancellables)
        }
        .eraseToAnyPublisher()
    }

    //MARK: Notifications

    func getUserNotifications(forceRefresh: Bool = false) {
        isNotificationsLoading = true
        notificationsErrorMessage = nil

        guard let userId = FirebaseAuthService.shared.currentUser?.uid else {
            self.notificationsErrorMessage = "User not logged in"
            self.isNotificationsLoading = false
            return
        }

        UserRepository.shared.fetchUserNotificationsFirstPage(
            userId: userId,
            limit: 20,
            forceRefresh: forceRefresh
        )
        .receive(on: DispatchQueue.main)
        .sink { [weak self] completion in
            guard let self = self else { return }
            self.isNotificationsLoading = false
            if case .failure(let error) = completion {
                let appError = ErrorMapper.toAppError(error)
                self.notificationsErrorMessage = appError.localizedMessage
            }
        } receiveValue: { [weak self] items in
            self?.notificationsItems = items
        }
        .store(in: &cancellables)

    }

    func getUnreadNotificationCount() {
        guard let userId = FirebaseAuthService.shared.currentUser?.uid else {
            return
        }

        UserRepository.shared.fetchUnreadNotificationCount(userId: userId)
            .receive(on: DispatchQueue.main)
            .sink { completion in
                if case .failure = completion {
                    // fetch unread count failed
                }
            } receiveValue: { [weak self] count in
                // C-10 — defter yaprağına köprü (Notifications satırı rozeti) `unreadNotificationCount.didSet`te (X300).
                self?.unreadNotificationCount = count
            }
            .store(in: &cancellables)
    }

    func readAllNotifications() {
        guard let userId = FirebaseAuthService.shared.currentUser?.uid else {
            return
        }

        UserRepository.shared.readAllUserNotifications(userId: userId)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                if case .failure(let error) = completion {
                    let appError = ErrorMapper.toAppError(error)
                    self?.notificationsErrorMessage = appError.localizedMessage
                }
            } receiveValue: { [weak self] success in
                if success {
                    // Tümünü okuduğumuz için sayacı sıfırlıyoruz
                    self?.unreadNotificationCount = 0
                    // Listeyi yenilemek isterseniz:
                    self?.getUserNotifications(forceRefresh: true)
                    self?.getUnreadNotificationCount()
                }
            }
            .store(in: &cancellables)
    }

    func readNotification(id: String) {
        guard let userId = FirebaseAuthService.shared.currentUser?.uid else {
            return
        }

        UserRepository.shared.readUserNotification(
            userId: userId,
            notificationId: id
        )
        .receive(on: DispatchQueue.main)
        .sink { completion in
            if case .failure = completion {
                // read notification failed
            }
        } receiveValue: { [weak self] success in
            if success {
                self?.getUnreadNotificationCount()
            }
        }
        .store(in: &cancellables)
    }

    // MARK: Delete All Notifications
    func deleteAllNotifications() {
        isNotificationsLoading = true

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                NotificationDeliveryService.shared.deleteAllNotifications(bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isNotificationsLoading = false
                if case .failure(let error) = completion {
                    let appError = ErrorMapper.toAppError(error)
                    self?.notificationsErrorMessage = appError.localizedDescription
                }
            } receiveValue: { [weak self] _ in
                self?.notificationsItems = []
                self?.unreadNotificationCount = 0
                self?.getUserNotifications(forceRefresh: true)
                self?.getUnreadNotificationCount()
            }
            .store(in: &cancellables)
    }

    //MARK: Delete Auth User
    /// `appleKodu`: Apple-bağlı hesapta silme anında TAZE authorizationCode üretir
    /// (`AuthViewModel.tazeAppleYetkiKodu`); nil ise SIWA iptali atlanır (yalnız
    /// çağıran kimlik ekranı olmayan yollar için).
    func deleteAuthUser(
        appleKodu: (() async throws -> String)? = nil,
        onSuccess: (() -> Void)? = nil
    ) {
        isDeleteAuthUserLoading = true
        deleteAuthUserError = nil
        // Bayat bayrak yanlış çıkış kapısı çizer: yeni denemede sıfırlanır.
        deleteStrandedAfterDataWipe = false

        guard let id = FirebaseAuthService.shared.currentUser?.uid else {
            // SESSİZ KİLİT — bayrak true bırakılırsa Apply kilidi sonsuza
            // dek kapalı kalır (bkz. updateAuthUser emsali).
            isDeleteAuthUserLoading = false
            return
        }

        FunnelTelemetry.shared.authStep(.accountDelete, .enter)

        // 0. SIWA İPTALİ (2026-09-05, HAT ⑯ · 18.9) — Apple-bağlı hesapta ÖNCE ve
        // Firebase kullanıcısı hâlâ oturumdayken: `revokeToken` idToken ister,
        // sunucu DELETE ise Firebase hesabını da siler. Vazgeçme = silme
        // yapılmaz, hiçbir şey silinmedi. Yetki/revoke düşerse silme sürer
        // (telemetrili). Bkz. Service/SiwaIptal.swift.
        if FirebaseAuthService.shared.currentUserProviderIDs.contains("apple.com"),
            !siwaIptalTamam, let appleKodu
        {
            Task { @MainActor [weak self] in
                guard let self else { return }
                let sonuc = await SiwaIptal.calistir(kodAl: appleKodu)
                if sonuc == .vazgecti {
                    self.isDeleteAuthUserLoading = false
                    // Sessiz dönüş "silme hiçbir şey yapmıyor" görünürdü; 1001 kullanıcı
                    // iptali olmayabilir de. Tek cümle: doğrulama olmadı, hesap duruyor.
                    self.deleteAuthUserError = AppLocale.t("account.delete.appleNotVerified")
                    return
                }
                // Sunucu silmesi düşüp oyuncu "Retry" derse Apple sayfası bir daha
                // açılmasın, grant yeniden doğup ikinci kez iptal edilmesin.
                if sonuc == .tamam { self.siwaIptalTamam = true }
                self.sunucuSil(id: id, onSuccess: onSuccess)
            }
            return
        }
        sunucuSil(id: id, onSuccess: onSuccess)
    }

    /// Bu oturumda Apple grant'ı zaten iptal edildi (silme zincirinin sunucu adımı
    /// düşüp yeniden denendiğinde ikinci Apple istemi/iptal olmasın).
    private var siwaIptalTamam = false

    // 1. Backend'den silmeyi dene
    private func sunucuSil(id: String, onSuccess: (() -> Void)?) {
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                UserService.shared.deleteAuthUser(id: id, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else { return }

                switch completion {
                case .finished:
                    // Backend silindi, şimdi Firebase'den silelim
                    self.deleteFirebaseAccount(onSuccess: onSuccess)
                case .failure(let error):
                    // 2026-09-04 (F18.2): 404 = sunucu satırı ZATEN YOK — önceki
                    // deneme 204 döndü ama yanıt kaybolduysa (ya da sunucu
                    // silmiş, Firebase de gitmişse) burası "hesap sağlam,
                    // yeniden dene" diyordu; oysa DB + Firebase gitmişti.
                    // Zaten-silinmiş = başarı: Firebase adımına devam.
                    if let api = error as? APIError, case .server(let status, _) = api,
                        status == 404
                    {
                        self.deleteFirebaseAccount(onSuccess: onSuccess)
                        return
                    }
                    self.isDeleteAuthUserLoading = false
                    // Backend silme DÜŞTÜ → hiçbir şey silinmedi, hesap sağlam.
                    self.deleteStrandedAfterDataWipe = false
                    self.deleteAuthUserError =
                        ErrorMapper.toAppError(error).localizedMessage
                }
            } receiveValue: { _ in
            }
            .store(in: &cancellables)
    }

    // Yardımcı Fonksiyon: Firebase Silme
    private func deleteFirebaseAccount(onSuccess: (() -> Void)?) {
        // SIWA iptali ARTIK BURADA DEĞİL (2026-09-05, HAT ⑯ · 18.9): girişte
        // saklanan kod bayattı ve Firebase kullanıcısı sunucu tarafından zaten
        // silinmişti → eski `revokeToken` iki nedenle düşüyordu. İptal
        // `deleteAuthUser` başında, taze kodla (SiwaIptal). Tek yer.
        performFirebaseDelete(onSuccess: onSuccess)
    }

    // KARAR (2026-08-10, submission denetimi MED/low): silme sırası BİLİNÇLİ
    // backend-önce. Ters sıra (Firebase-önce) daha kötü: Firebase silinip
    // backend düşerse oturumsuz-ama-DB'li hayalet doğar (T0-8d yetim sınıfı).
    // Backend-önce düşerse Firebase oturumu durur, kullanıcı hatayı görür
    // (deleteAuthUserError alert'i) ve yeniden dener; requiresRecentLogin
    // reauth yolu ayrıca korur. Kabul edilmiş asimetri — değiştirme.
    private func performFirebaseDelete(onSuccess: (() -> Void)?) {
        // MİSAFİR B6 — anonim mi, SİLMEDEN ÖNCE okunur (silme başarılıysa
        // currentUser nil olur, sonradan sorulamaz).
        let wasAnonymous = FirebaseAuthService.shared.currentUser?.isAnonymous == true
        FirebaseAuthService.shared.deleteAccount()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else { return }

                switch completion {
                case .finished:
                    self.finishFirebaseDelete(
                        wasAnonymous: wasAnonymous, onSuccess: onSuccess)

                case .failure(let error):
                    let nsError = error as NSError

                    // 🔴 "HESAP YOK" ARTIK BAŞARIDIR (2026-08-22).
                    //
                    // Sunucu `deleteUser` bu turda Firebase hesabını KENDİSİ
                    // siliyor (istemciye bırakılan silme, silme değil dilekti:
                    // uygulama kapanırsa ya da oyuncu alert'i kapatırsa uid
                    // Firebase'de kalıyordu). Sonuç olarak buradaki İKİNCİ
                    // çağrı artık normal şartlarda `userNotFound` (17011) ile
                    // döner.
                    //
                    // Kod bunu bilmeseydi `else` dalına düşerdi ve dal
                    // `deleteStrandedAfterDataWipe = true` yazıyor — yani
                    // hesabı SORUNSUZ silinmiş oyuncuya "veri gitti, oturum
                    // kaldı" hata alert'i gösterilirdi. Silmenin BAŞARILI
                    // olduğu an, silmenin başarısız olduğu anla aynı görünürdü.
                    //
                    // ⚠ KAPSAM DAR TUTULDU: yalnız `userNotFound`. "Token
                    // süresi doldu" gibi belirsiz kodlar burada BAŞARI
                    // sayılmaz — onlar hesabın hâlâ var olduğu anlamına
                    // gelebilir ve mahsur uyarısı orada hâlâ doğrudur.
                    if nsError.code == AuthErrorCode.userNotFound.rawValue {
                        self.finishFirebaseDelete(
                            wasAnonymous: wasAnonymous, onSuccess: onSuccess)
                        return
                    }

                    // KOD 17014: Recent Login Required
                    if nsError.code
                        == AuthErrorCode.requiresRecentLogin.rawValue
                    {
                        // MİSAFİR B6 — anonim dalda reauth sheet AÇILMAZ:
                        // providerData BOŞTUR, açılan sheet de boştur; Firebase
                        // hesabı silinemez ama backend satırı ZATEN silinmiştir.
                        // Doğru davranış: bastır + işaretleri temizle + signOut
                        // (onSuccess) — hayalet anonim uid sunucuda kaydı
                        // olmadığı için zararsızdır (R11).
                        if wasAnonymous {
                            self.isDeleteAuthUserLoading = false
                            GuestSession.isAutoRecoverySuppressed = true
                            GuestSession.clearDeviceMarkers()
                            onSuccess?()
                            return
                        }
                        self.isDeleteAuthUserLoading = false
                        // Provider listesini kaydet; view hangi reauth UI'ını göstereceğine baksın
                        self.reauthProviderIDs = FirebaseAuthService.shared.currentUserProviderIDs
                        self.showReauthAlert = true
                    } else {
                        self.isDeleteAuthUserLoading = false
                        // Buraya GELMENİN ÖN KOŞULU backend silmenin BAŞARILI
                        // olmasıdır (bu fonksiyon yalnız ondan sonra çağrılır).
                        // Yani veri gitti, oturum kaldı → MAHSUR.
                        self.deleteStrandedAfterDataWipe = true
                        self.deleteAuthUserError =
                            ErrorMapper.toAppError(error).localizedMessage
                    }
                }
            } receiveValue: { _ in
            }
            .store(in: &cancellables)
    }

    /// Firebase hesabının ARTIK OLMADIĞI hâlin TEK çıkışı.
    ///
    /// İki yol buraya varır ve ikisi de aynı gerçeği anlatır: silme başarıyla
    /// tamamlandı (`.finished`), ya da hesabı sunucu zaten silmişti
    /// (`userNotFound`). Aynı üç adım iki yerde ayrı ayrı yazılsaydı biri
    /// güncellenip diğeri unutulurdu — özellikle `GuestSession` bastırması:
    /// unutulan dalda silinen misafir bir sonraki açılışta taze 3000 P1X ile
    /// DİRİLİRDİ.
    private func finishFirebaseDelete(wasAnonymous: Bool, onSuccess: (() -> Void)?) {
        isDeleteAuthUserLoading = false
        FunnelTelemetry.shared.authStep(.accountDelete, .ok)
        if wasAnonymous {
            // B6 — silmek silmektir: bu açılışta otomatik misafir yaratımı
            // bastırılır + cihaz işaretleri temizlenir (silinen hesap taze
            // 3000 P1X ile DİRİLEMEZ).
            GuestSession.isAutoRecoverySuppressed = true
            GuestSession.clearDeviceMarkers()
        }
        onSuccess?()
    }

    // UI'dan OAuth Credential Gelince Çağrılacak Fonksiyon (Apple / Google)
    func confirmOAuthReauthAndDelete(
        credential: AuthCredential,
        onSuccess: (() -> Void)? = nil
    ) {
        isDeleteAuthUserLoading = true
        reauthError = nil

        FirebaseAuthService.shared.reauthenticate(with: credential)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else { return }
                switch completion {
                case .finished:
                    self.deleteFirebaseAccount(onSuccess: onSuccess)
                case .failure:
                    self.isDeleteAuthUserLoading = false
                    // N-07 (2026-08-11): sabit Türkçe → anahtar (EN+TR).
                    self.reauthError = AppLocale.t("errors.auth.reauthFailed")
                }
            } receiveValue: { _ in }
            .store(in: &cancellables)
    }

    // UI'dan Şifre Gelince Çağrılacak Fonksiyon
    func confirmReauthAndDelete(
        password: String,
        onSuccess: (() -> Void)? = nil
    ) {
        isDeleteAuthUserLoading = true
        reauthError = nil

        FirebaseAuthService.shared.reauthenticateAsync(password: password)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else { return }

                switch completion {
                case .finished:
                    // Reauth başarılı! Şimdi tekrar silmeyi deniyoruz.
                    // Backend zaten silinmişti, direkt Firebase'i siliyoruz.
                    self.deleteFirebaseAccount(onSuccess: onSuccess)

                case .failure:
                    self.isDeleteAuthUserLoading = false
                    // N-07 (2026-08-11): sabit Türkçe → anahtar (EN+TR).
                    self.reauthError = AppLocale.t("errors.auth.reauthWrongPassword")
                    // error silently handled
                }
            } receiveValue: { _ in
            }
            .store(in: &cancellables)
    }

    nonisolated func cancelAllRequests() {
        // cancellables'a doğrudan erişemeyiz, Task kullanmalıyız
        Task { @MainActor [weak self] in
            self?.cancellables.forEach { $0.cancel() }
            self?.cancellables.removeAll()
        }
    }

    // MARK: - Strategy Mode

    @Published var isTogglingStrategy: Bool = false

    func updateStrategyMode(
        _ mode: String,
        onSuccess: (() -> Void)? = nil,
        onFailure: (() -> Void)? = nil
    ) {
        isTogglingStrategy = true
        // X294: cevabın açık kalan satır sayısı (eski Server alanı göndermez → 0 → bugünkü bildirim).
        var acikKalan = 0

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                WalletService.shared.updateStrategyMode(mode: mode, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isTogglingStrategy = false
                switch completion {
                case .finished:
                    // Refresh data
                    self.getUserWallet(forceRefresh: true)
                    self.getUserItems(forceRefresh: true)
                    // Notify all listeners
                    NotificationCenter.default.post(name: .gameActionPerformed, object: nil)
                    // Barbell-specific feedback — X294: metin cevaba göre (`BarbellBildirimi.cozumle`);
                    // kapatma istendi ama satır açık kaldıysa `stillOpen` taşınır, anahtar BARBELL kalır.
                    let isActivated = mode == "BARBELL"
                    var bilgi: [String: Any] = ["activated": isActivated]
                    if !isActivated && acikKalan > 0 { bilgi["stillOpen"] = acikKalan }
                    NotificationCenter.default.post(
                        name: .barbellToggled,
                        object: nil,
                        userInfo: bilgi
                    )
                    onSuccess?()
                case .failure:
                    onFailure?()
                }
            } receiveValue: { [weak self] response in
                acikKalan = response.data.acikKalanSayisi
                self?.wallet?.strategyMode = response.data.strategyMode
            }
            .store(in: &cancellables)
    }

    // deinit'te artık güvenle çağırabilirsiniz
    deinit {
        cancelAllRequests()
    }
}
