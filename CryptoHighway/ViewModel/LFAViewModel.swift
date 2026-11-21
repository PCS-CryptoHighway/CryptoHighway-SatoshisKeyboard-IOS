//
//  LFAViewModel.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 12.12.2025.
//

import Combine
import Foundation

final class LFAViewModel: ObservableObject {
    //MARK: Get LFA Items States
    @Published var items: [LFAGameItem] = []
    #if SK_K4_O7_YAYINSIZ
    // Blok 365 · K4/Ö7-K8 (i) ÖLÇÜM: okuyucusu 0 bayrak yayınsız (`SK_K4_O7_YAYINSIZ`,
    // yalnız xcodebuild satırında). Release'te derlenmez; `#else` ürünün özgün satırı.
    var getLfaIsLoading: Bool = false
    var getLfaItemsError: String? = nil
    #else
    @Published var getLfaIsLoading: Bool = false
    @Published var getLfaItemsError: String? = nil
    #endif

    //MARK: Equipment
    @Published var equippedItems: [EquippedGameItem] = []
    @Published var availableItems: [UserGameItem] = []
    #if SK_K4_O7_YAYINSIZ
    // Blok 365 · K4/Ö7-K8 (i) ÖLÇÜM: okuyucusu 0 bayrak yayınsız (`SK_K4_O7_YAYINSIZ`,
    // yalnız xcodebuild satırında). Release'te derlenmez; `#else` ürünün özgün satırı.
    var isEquipmentLoading: Bool = false
    #else
    @Published var isEquipmentLoading: Bool = false
    #endif
    @Published var isEquipActionLoading: Bool = false

    // MARK: - KUŞANMA DAMGASI (2026-09-14 · indeks:21.197)
    //
    // 🔴 Ekipman ekranında HİÇBİR hareket yoktu (0 withAnimation · 0 transition
    //    · 0 RDLMotion) — eşya yuvaya IŞINLANIYORDU. Ekranın VAR OLMA SEBEBİ
    //    olan an sessizdi.
    //
    // ⚠ Töreni "yuvadaki eşya değişti"ye bağlamak YANLIŞ olurdu: liste her
    //   `onAppear`da sunucudan geliyor, yani nil → eşya geçişi VERİ VARIŞIDIR,
    //   OLAY DEĞİL. Öyle bağlansaydı oyuncu ekranı her açtığında kutlama
    //   görürdü ve kutlama anlamını yitirirdi — "her şey kutlanıyorsa hiçbir
    //   şey kutlanmıyordur".
    //
    // ⇒ Damga yalnız GERÇEK EYLEM başarısında artar ve hangi yuvanın
    //   davrandığını söyler. Görünüm tarafı `(slot, damga)` çiftini tetik
    //   olarak kullanır; öteki yuvalar kımıldamaz.
    @Published private(set) var kusanmaDamgasi: Int = 0
    @Published private(set) var kusanmaSlotu: Int? = nil

    private func kusanmaDamgala(slot: Int) {
        kusanmaSlotu = slot
        kusanmaDamgasi &+= 1
    }

    //MARK: Badge
    @Published var badgeStatus: BadgeStatus?
    @Published var isBadgeLoading: Bool = false
    /// Blok 375 · KARAR 93 — `/lfa/badge` cevap vermediyse NEDEN: `.offline`
    /// (ağ · adres · 5xx · zaman aşımı) · `.kapali` (404) · `.hesap` (oturum yok ·
    /// 401 · 409/403 hesap kodu). `nil` = sorulmadı ya da cevap geldi. Eskiden
    /// hata dalı sessizdi: kart çizilmiyor, THE WAY IN 3 eşyası takılı oyuncuya
    /// KİLİTLİ 0/3 diyordu (mimari not 375 §5).
    /// 🔒 Nöbet: tools/numbers/lfa_rozet_hali_guard.py
    @Published var badgeHali: SKM3KokDurumu?

    private var cancellables = Set<AnyCancellable>()

    #if DEBUG || SK_K4_ABLATION
    // Blok 365 · K4/Ö7-K8 ÖLÇÜM: `objectWillChange` yayın sayacı (`-sk_k4 sayac`);
    // anahtar yoksa abone olmaz. Release'te derlenmez.
    init() {
        SKK4Ablation.lfaGozle(self)
    }
    #endif

    func getLfaItems(onSucces: (() -> Void)? = nil) {
        getLfaIsLoading = true
        getLfaItemsError = nil

        guard let userId = FirebaseAuthService.shared.currentUser?.uid else {
            self.getLfaItemsError = "User not logged in."
            return
        }

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                LFAService.shared.getLFAItems(
                    userId: userId,
                    bearerToken: token
                )
                .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.getLfaIsLoading = false
                self.getLfaItemsError = nil
                switch completion {
                case .finished:
                    onSucces?()
                case .failure(let error):
                    let appError = ErrorMapper.toAppError(error)
                    self.getLfaItemsError = appError.localizedDescription
                }
            } receiveValue: { [weak self] resp in
                guard let self else { return }
                self.items = resp.data
            }
            .store(in: &cancellables)
    }

    // MARK: - Equipment

    func fetchEquippedItems() {
        #if DEBUG || SK_K4_ABLATION
        // Blok 365 · Ö7-e ÖLÇÜM: çağrı sayılır; `esya_tek` açıksa pencerede ikinci
        // çağrı atlanır (varsayılan kapalı → her çağrı koşar). Release'te derlenmez.
        if SKK4Ablation.esyaCagrisi() { return }
        #endif
        guard let userId = FirebaseAuthService.shared.currentUser?.uid else { return }
        isEquipmentLoading = true

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token -> AnyPublisher<(EquippedItemsResponse, [UserItem]), Error> in
                // Fetch equipped items AND user items in parallel to get levels
                Publishers.Zip(
                    LFAService.shared.getEquippedItems(userId: userId, bearerToken: token)
                        .mapError { $0 as Error },
                    UserService.shared.getUserItems(userId: userId, bearerToken: token, limit: 100)
                        .map { $0.data }
                        .mapError { $0 as Error }
                )
                .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isEquipmentLoading = false
                if case .failure = completion { /* silent */ }
            } receiveValue: { [weak self] equipped, userItems in
                // Merge levels from user items into equipped items
                let levelMap = Dictionary(userItems.map { ($0.id, $0.level) }, uniquingKeysWith: { first, _ in first })
                self?.equippedItems = equipped.data.map { item in
                    if item.level == nil || item.level == 0, let realLevel = levelMap[item.id] {
                        return EquippedGameItem(
                            id: item.id, name: item.name, imageUrl: item.imageUrl,
                            itemCode: item.itemCode, equippedSlot: item.equippedSlot,
                            availableQuantity: item.availableQuantity, level: realLevel
                        )
                    }
                    return item
                }
                // LFA slotu taze — kimlik item'ı burada olabilir, doktrini uzlaştır.
                self?.syncWornDoctrine()
            }
            .store(in: &cancellables)
    }

    func fetchAvailableItems() {
        guard let userId = FirebaseAuthService.shared.currentUser?.uid else { return }

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token -> AnyPublisher<([UserGameItem], [UserItem]), Error> in
                Publishers.Zip(
                    LFAService.shared.getAvailableGameItems(userId: userId, bearerToken: token)
                        .map { $0.data }
                        .mapError { $0 as Error },
                    UserService.shared.getUserItems(userId: userId, bearerToken: token, limit: 100)
                        .map { $0.data }
                        .mapError { $0 as Error }
                )
                .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { _ in } receiveValue: { [weak self] gameItems, userItems in
                // Merge levels from user items into game items
                let levelMap = Dictionary(userItems.map { ($0.id, $0.level) }, uniquingKeysWith: { first, _ in first })
                self?.availableItems = gameItems.map { item in
                    if item.level == nil || item.level == 0, let realLevel = levelMap[item.id] {
                        return UserGameItem(id: item.id, name: item.name, imageUrl: item.imageUrl,
                                           itemCode: item.itemCode, availableQuantity: item.availableQuantity,
                                           level: realLevel)
                    }
                    return item
                }
            }
            .store(in: &cancellables)
    }

    func equipItem(userItemId: String, slot: Int, tier: ItemTier? = nil, itemCode: String? = nil, onSuccess: (() -> Void)? = nil) {
        guard let userId = FirebaseAuthService.shared.currentUser?.uid else { return }
        isEquipActionLoading = true

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                LFAService.shared.equipItem(userId: userId, userItemId: userItemId, slot: slot, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isEquipActionLoading = false
                if case .failure(let error) = completion {
                    let appError = ErrorMapper.toAppError(error)
                    NotificationCenter.default.post(
                        name: .showInAppToast,
                        object: nil,
                        userInfo: ["title": AppLocale.t("lfa.equip.failed"), "message": appError.localizedDescription, "icon": "exclamationmark.triangle.fill", "color": RenkHex.hataMercan]
                    )
                }
            } receiveValue: { [weak self] _ in
                // Tier'a göre yükselen seremoni (eskiden sessizdi — yeni ekleme).
                SFXManager.shared.playEquip(tier: tier ?? .standard, itemCode: itemCode)
                // Dojo ambiyans teması — kimlik item'ı kuşanılınca LFA
                // atmosferi hattın dünyasına döner. Ryu Etkisi (The
                // Investiture): hat GEÇİŞİ (none→X / X→Y) sessiz recolor
                // değil, bilinçli tören anıdır — eski değeri okuyup değişimde
                // .doctrineInvested yayınlar (DoctrineInvestitureHost dinler).
                var newLine: String? = nil
                if itemCode?.hasPrefix("BUSHIDO_") == true { newLine = "bushido" }
                else if itemCode?.hasPrefix("TEMPEST_") == true { newLine = "tempest" }
                else if itemCode?.hasPrefix("TETSU_") == true { newLine = "tetsu" }
                if let newLine {
                    // 🔴 GÖRÜNÜM SLOTU (indeks:21.6) — ekipman artık hâli
                    // DOĞRUDAN yazmaz. Oyuncunun seçimi varsa o kazanır;
                    // seçim yoksa bugünkü davranış BİREBİR sürer.
                    // `toren: true` = bu equip akışıdır; değişimde
                    // `.doctrineInvested` yayınlanır (çift-tören kuralı aynen).
                    IdentityAppearanceSlot.otomatikYaz(newLine, toren: true)
                }
                // Endgame ses evrimi — ulaşılan en yüksek tier oturum boyunca
                // ödül/seremoni ailesini derinleştirir (monoton; UI dokusu sabit).
                SFXManager.shared.setProgressionTier(tier ?? .standard)
                // 🔴 ÜÇ DUYU, TEK KOŞUL (2026-09-14 · indeks:21.197) — İKİZ KUSURU.
                //    Aynı jestin CryptoMarket ikizi (`equipCryptoItem`, ~40 satır
                //    aşağıda) BAŞARIDA `HapticManager.fire(.success)` atıyordu;
                //    LFA — yani oyunun KALBİ — atmıyordu. Kulak vardı, dokunuş
                //    yoktu, göz yoktu. Aynı jest iki odada iki farklı oyun gibi
                //    hissediliyordu ([[feedback_ikiz_ekran]]).
                //    ⚠ Ekrandaki `hapticFeedback()` DOKUNUŞTA çalıyor, yani
                //    başarıdan ÖNCE: o titreşim "duydum" der, "oldu" demez.
                HapticManager.fire(.success)
                self?.kusanmaDamgala(slot: slot)
                self?.refreshAfterEquipChange()
                NotificationCenter.default.post(name: .gameActionPerformed, object: nil)
                onSuccess?()
            }
            .store(in: &cancellables)
    }

    func unequipItem(slot: Int, onSuccess: (() -> Void)? = nil) {
        guard let userId = FirebaseAuthService.shared.currentUser?.uid else { return }
        isEquipActionLoading = true

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                LFAService.shared.unequipItem(userId: userId, slot: slot, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isEquipActionLoading = false
                if case .failure(let error) = completion {
                    let appError = ErrorMapper.toAppError(error)
                    NotificationCenter.default.post(
                        name: .showInAppToast,
                        object: nil,
                        userInfo: ["title": AppLocale.t("lfa.unequip.failed"), "message": appError.localizedDescription, "icon": "exclamationmark.triangle.fill", "color": RenkHex.hataMercan]
                    )
                }
            } receiveValue: { [weak self] _ in
                // 🔴 ÇIKARMA ÜÇ DUYUDA DA SESSİZDİ (2026-09-14 · indeks:21.197).
                //    Oyuncu kazandığı gücü söküyor ve oyun HİÇBİR ŞEY söylemiyordu:
                //    ne ses, ne titreşim, ne görüntü. Oysa `sfx_unequip` (fermuar)
                //    pakette ZATEN VAR ve ikiz `unequipCryptoItem` onu çalıyor —
                //    yani ses üretilmişti, yalnız bu odada bağlanmamıştı.
                //    Kayıp da onaylanmalıdır: onaylanmayan kayıp, olmamış gibi
                //    hissedilir ve oyuncu ne taşıdığını unutur.
                //    ⚠ Ton ikizin tonudur: `.rigid` (sert, kısa) — `.success`
                //    DEĞİL; çıkarmak bir kazanım değildir.
                SFXManager.shared.playEnhanced(ActionSound.unequip)
                HapticManager.fire(.rigid)
                self?.kusanmaDamgala(slot: slot)
                self?.refreshAfterEquipChange()
                NotificationCenter.default.post(name: .gameActionPerformed, object: nil)
                onSuccess?()
            }
            .store(in: &cancellables)
    }

    /// Equip/unequip sonrası tüm ilgili verileri yenile. CRYPTO listesi de
    /// tazelenir — kimlik item'ları crypto slotlarında yaşadığı için
    /// fetchCryptoEquippedItems → syncWornDoctrine zinciri çalışsın (bu yol
    /// eksikti: LFA unequip'te doktrin takılı kalıyordu).
    private func refreshAfterEquipChange() {
        fetchEquippedItems()
        fetchAvailableItems()
        fetchBadgeStatus()
        fetchAllBadgeSlots()
        fetchCryptoEquippedItems()
    }

    func equippedItem(forSlot slot: Int) -> EquippedGameItem? {
        equippedItems.first { $0.equippedSlot == slot }
    }

    // MARK: - Computed Equipment Stats for Gameplay

    /// APSMaster: APS bonus limit (default 0 if not equipped)
    var cpsMaxLimit: Double {
        guard let item = equippedItems.first(where: { $0.itemCode == ItemBlueprint.apsMaster.rawValue }),
              let level = item.level else { return 0 }
        return ItemBlueprint.apsMaster.computeStat(level: level)
    }

    /// OmegatsuMaster: Omegatsu multiplier (default 1 if not equipped)
    var mugetsuMultiplier: Double {
        guard let item = equippedItems.first(where: { $0.itemCode == ItemBlueprint.omegatsuMaster.rawValue }),
              let level = item.level else { return 1 }
        return ItemBlueprint.omegatsuMaster.computeStat(level: level)
    }

    /// FireMaster: fire stack limit (nil if not equipped)
    var cpsPerTrigger: Double? {
        guard let item = equippedItems.first(where: { $0.itemCode == ItemBlueprint.fireMaster.rawValue }),
              let level = item.level else { return nil }
        return ItemBlueprint.fireMaster.computeStat(level: level)
    }

    /// Whether APSMaster is equipped
    var hasCPSMaster: Bool {
        equippedItems.contains { $0.itemCode == ItemBlueprint.apsMaster.rawValue }
    }

    // MARK: - Badge
    func fetchBadgeStatus() {
        // KARAR 93 (b): yerel oturum yok → hesap hâli; istek atılmaz.
        guard !LFARozetHali.oturumsuz else { badgeHali = .hesap; return }
        isBadgeLoading = true

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                LFAService.shared.getBadgeStatus(bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isBadgeLoading = false
                if case .failure(let hata) = completion {
                    self?.badgeHali = LFARozetHali.hatadan(hata)
                }
            } receiveValue: { [weak self] response in
                self?.badgeHali = nil
                self?.badgeStatus = response.data
                if let aktif = response.data.activeBadge, let kod = aktif.itemCode {
                    self?.pasifUykusunuBildir(slot: 1, kod: kod, uyuyor: aktif.uyuyor)
                }
            }
            .store(in: &cancellables)
    }

    // MARK: - V3 Badge Slots

    @Published var badgeSlots: [BadgeSlot] = []
    /// Blok 375 · KARAR 93 — `/v3/badges` cevap vermediyse NEDEN (`badgeHali` ile
    /// aynı üç hâl). EQUIPMENT yuvaları ve Terminal THE WAY IN bunu okur.
    @Published var badgeSlotsHali: SKM3KokDurumu?
    #if SK_K4_O7_YAYINSIZ
    // Blok 365 · K4/Ö7-K8 (i) ÖLÇÜM: okuyucusu 0 bayrak yayınsız (`SK_K4_O7_YAYINSIZ`,
    // yalnız xcodebuild satırında). Release'te derlenmez; `#else` ürünün özgün satırı.
    var isBadgeSlotsLoading: Bool = false
    #else
    @Published var isBadgeSlotsLoading: Bool = false
    #endif

    /// X358 tur 13 § 8 — yuva isteği uçuyor mu (yayınsız; Piyasa'nın yeniden deneme döngüsü okur, çizim değil). K4 ölçüm
    /// bayrağı `isBadgeSlotsLoading` ablation'da yayınsızlaşır; davranış onu okumaz.
    private(set) var badgeSlotsUcuyor = false

    func fetchAllBadgeSlots() {
        // KARAR 93 (b): yerel oturum yok → hesap hâli; istek atılmaz.
        guard !LFARozetHali.oturumsuz else { badgeSlotsHali = .hesap; return }
        isBadgeSlotsLoading = true
        badgeSlotsUcuyor = true

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                LFAService.shared.getAllBadgeSlots(bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isBadgeSlotsLoading = false
                self?.badgeSlotsUcuyor = false
                if case .failure(let hata) = completion {
                    self?.badgeSlotsHali = LFARozetHali.hatadan(hata)
                }
            } receiveValue: { [weak self] response in
                self?.badgeSlotsHali = nil
                self?.badgeSlots = response.data
                for slot in response.data {
                    if let kod = slot.selectedPassive {
                        self?.pasifUykusunuBildir(slot: slot.slot, kod: kod, uyuyor: slot.pasifUyuyor)
                    }
                }
                // Badge slotları taze — kimlik item'ı burada olabilir, doktrini uzlaştır.
                self?.syncWornDoctrine()
            }
            .store(in: &cancellables)
    }

    func selectPassive(slot: Int, itemCode: String, onSuccess: (() -> Void)? = nil) {
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                LFAService.shared.selectBadgePassive(slot: slot, itemCode: itemCode, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { completion in
                if case .failure(let error) = completion {
                    let appError = ErrorMapper.toAppError(error)
                    NotificationCenter.default.post(
                        name: .showInAppToast,
                        object: nil,
                        userInfo: ["title": AppLocale.t("lfa.passive.failed"), "message": appError.localizedDescription, "icon": "exclamationmark.triangle.fill", "color": RenkHex.hataMercan]
                    )
                }
            } receiveValue: { [weak self] response in
                if let idx = self?.badgeSlots.firstIndex(where: { $0.slot == slot }) {
                    self?.badgeSlots[idx] = response.data
                }
                // Badge pasifi kimlik item'ı olabilir → doktrini uzlaştır.
                self?.syncWornDoctrine()
                onSuccess?()
            }
            .store(in: &cancellables)
    }

    func badgeSlot(forSlot slot: Int) -> BadgeSlot? {
        badgeSlots.first { $0.slot == slot }
    }

    /// Pasif eşyanın OYUNCUNUN gördüğü adı — sunucunun eşya adı
    /// (envanter ya da kuşanılı listesinden; KARAR 67 sonrası aday zaten
    /// sahip olunan eşyadır). Bulunamazsa stat sözlüğü (`LFAGame.pasifAdi`):
    /// ham kod uydurma adla örtülmez.
    func pasifEsyaAdi(_ kod: String) -> String {
        katalogAdi(kod) ?? LFAGame.pasifAdi(kod)
    }

    /// KARAR 105 — sunucunun bu eşyaya verdiği katalog adı (envanter,
    /// kuşanılı liste ya da rozet yuvaları; üçü de sunucu `Item.name`).
    /// Bulunamazsa `nil`: çağıran kodu gösterir, ad uydurmaz.
    func katalogAdi(_ kod: String) -> String? {
        if let ad = availableItems.first(where: { $0.itemCode == kod })?.name { return ad }
        if let ad = equippedItems.first(where: { $0.itemCode == kod })?.name { return ad }
        return badgeSlots.lazy.flatMap(\.equippedItems).first(where: { $0.itemCode == kod })?.name
    }

    /// KARAR 67 (c) + Server D7 — uyuyan pasif oyuncuya İSTEMCİDE de bir kez
    /// söylenir (zil kaydını sunucu yazar). Aynı (slot, eşya) uykusu için
    /// tek toast; pasif uyanınca işaret silinir, yeniden uyursa yeniden bir kez.
    static func pasifUykuIsareti(slot: Int) -> String { "lfaPasifUykuGoruldu.\(slot)" }

    func pasifUykusunuBildir(slot: Int, kod: String, uyuyor: Bool) {
        let anahtar = Self.pasifUykuIsareti(slot: slot)
        let defaults = UserDefaults.standard
        guard uyuyor else {
            if defaults.string(forKey: anahtar) == kod { defaults.removeObject(forKey: anahtar) }
            return
        }
        guard defaults.string(forKey: anahtar) != kod else { return }
        defaults.set(kod, forKey: anahtar)
        NotificationCenter.default.post(
            name: .showInAppToast,
            object: nil,
            userInfo: [
                "title": AppLocale.t("lfa.passive.asleep.toastTitle"),
                "message": AppLocale.t("lfa.passive.asleep.toastBody", pasifEsyaAdi(kod)),
                "icon": "moon.zzz.fill",
                // Uyku bir HATA değil, bir durumdur → rehber amberi (kırmızı değil).
                "color": RenkHex.statusRehber
            ]
        )
    }

    // MARK: - CryptoMarket Equipment

    @Published var cryptoEquippedItems: [EquippedGameItem] = []
    @Published var cryptoAvailableItems: [UserGameItem] = []
    #if SK_K4_O7_YAYINSIZ
    // Blok 365 · K4/Ö7-K8 (i) ÖLÇÜM: okuyucusu 0 bayrak yayınsız (`SK_K4_O7_YAYINSIZ`,
    // yalnız xcodebuild satırında). Release'te derlenmez; `#else` ürünün özgün satırı.
    var isCryptoEquipLoading: Bool = false
    #else
    @Published var isCryptoEquipLoading: Bool = false
    #endif

    func fetchCryptoEquippedItems() {
        guard let userId = FirebaseAuthService.shared.currentUser?.uid else { return }
        isCryptoEquipLoading = true

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token -> AnyPublisher<(EquippedItemsResponse, [UserItem]), Error> in
                Publishers.Zip(
                    LFAService.shared.getCryptoEquippedItems(userId: userId, bearerToken: token)
                        .mapError { $0 as Error },
                    UserService.shared.getUserItems(userId: userId, bearerToken: token, limit: 100)
                        .map { $0.data }
                        .mapError { $0 as Error }
                )
                .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isCryptoEquipLoading = false
                if case .failure = completion { /* silent */ }
            } receiveValue: { [weak self] equipped, userItems in
                let levelMap = Dictionary(userItems.map { ($0.id, $0.level) }, uniquingKeysWith: { first, _ in first })
                self?.cryptoEquippedItems = equipped.data.map { item in
                    if item.level == nil || item.level == 0, let realLevel = levelMap[item.id] {
                        return EquippedGameItem(
                            id: item.id, name: item.name, imageUrl: item.imageUrl,
                            itemCode: item.itemCode, equippedSlot: item.equippedSlot,
                            availableQuantity: item.availableQuantity, level: realLevel
                        )
                    }
                    return item
                }
                // Kimlik item'ları BURADA (crypto slotları) yaşar; taze veriyle
                // worn doktrini senkronla → item çıkarılınca standart sürüme dön.
                self?.syncWornDoctrine()
            }
            .store(in: &cancellables)
    }

    /// Kuşanılan doktrin = equipli kimlik item'ının (BUSHIDO_/TEMPEST_/TETSU_)
    /// baskın hattı. Kimlik item'ı crypto/LFA/badge slotlarından HERHANGİ
    /// birinde olabilir → ÜÇ liste UNION taranır. Hiç kimlik item'ı equipli
    /// DEĞİLSE identityAmbienceLine TEMİZLENİR → oyun standart nötr sürüme
    /// döner (kullanıcı: "item çıkarınca doktrin takılı kalmasın").
    ///
    /// Üç fetch completion'ından da çağrılır (crypto/LFA/badge). Union güvenli:
    /// item yalnız TEK listede yaşar; hangi fetch tetiklerse o liste TAZE olur,
    /// diğerlerinin bayat kopyası da item'ı içermez (unequip edilmedi = hâlâ
    /// var → koru; edildi = fetch tetikledi → o liste boş → temizle). Önceki
    /// bug (yalnız equippedItems kaynağı) böylece kapanır.
    /// Ownership (userItems) KAYNAK DEĞİL — karar EQUIP durumundan.
    private func syncWornDoctrine() {
        func line(_ code: String?) -> String? {
            guard let code else { return nil }
            if code.hasPrefix("BUSHIDO_") { return "bushido" }
            if code.hasPrefix("TEMPEST_") { return "tempest" }
            if code.hasPrefix("TETSU_") { return "tetsu" }
            return nil
        }
        var counts: [String: Int] = [:]
        // KRİTİK: cryptoEquippedItems/equippedItems backend'de SAHİP OLUNAN
        // HAVUZ (getEquippedGameItems: availableQuantity>0 OR equipped) —
        // equippedSlot != nil olan GERÇEKTEN kuşanılmış (null = sahip ama takılı
        // değil). Ham havuzu taramak felaket: 40 item'da üç doktrin birden bulunur
        // → asla temizlenmez (screenshot: EKİPMAN boş ama worn=bushido bayat).
        // SADECE slot dolu olanları say.
        for item in cryptoEquippedItems where item.equippedSlot != nil {
            if let l = line(item.itemCode) { counts[l, default: 0] += 1 }
        }
        for item in equippedItems where item.equippedSlot != nil {
            if let l = line(item.itemCode) { counts[l, default: 0] += 1 }
        }
        // Badge slotları zaten "seçili pasifler" (havuz değil) — filtre gerekmez.
        for slot in badgeSlots {
            for item in slot.equippedItems {
                if let l = line(item.itemCode) { counts[l, default: 0] += 1 }
            }
        }
        let dominant = counts.max { $0.value < $1.value }?.key
        // 🔴 GÖRÜNÜM SLOTU (indeks:21.6) — bu hesap artık "yürürlükteki hat"
        // DEĞİL, "ekipmanın ÖNERDİĞİ hat"tır. Yürürlüğü tek yer çözer
        // (`IdentityAppearanceSlot.cozumle`): oyuncunun seçimi varsa o kazanır
        // ⇒ eşya slottan çıkınca KAZANILMIŞ HÂL KAYBOLMAZ; seçim yoksa
        // aşağıdaki değer aynen yürürlüğe geçer (kimse fakirleşmez).
        //
        // ⚠ `prev` KIYASI BİLEREK SÖKÜLDÜ: kıyas `identityAmbienceLine`a
        // bakıyordu ve o anahtar artık seçimle ezilebiliyor. Bırakılsaydı
        // "otomatik hat değişti ama yürürlük seçimden geliyor" durumunda bu
        // yol erken döner, otomatik değer bayatlar ve oyuncu seçimini
        // bıraktığında ESKİ dünyaya düşerdi. Kıyas artık çözücünün içinde.
        // Sessiz reconcile — investiture töreni equip akışında (çift-tören yok).
        IdentityAppearanceSlot.otomatikYaz(dominant, toren: false)
    }

    func fetchCryptoAvailableItems() {
        guard let userId = FirebaseAuthService.shared.currentUser?.uid else { return }

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token -> AnyPublisher<([UserGameItem], [UserItem]), Error> in
                Publishers.Zip(
                    LFAService.shared.getCryptoAvailableItems(userId: userId, bearerToken: token)
                        .map { $0.data }
                        .mapError { $0 as Error },
                    UserService.shared.getUserItems(userId: userId, bearerToken: token, limit: 100)
                        .map { $0.data }
                        .mapError { $0 as Error }
                )
                .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { _ in } receiveValue: { [weak self] gameItems, userItems in
                let levelMap = Dictionary(userItems.map { ($0.id, $0.level) }, uniquingKeysWith: { first, _ in first })
                self?.cryptoAvailableItems = gameItems.map { item in
                    if item.level == nil || item.level == 0, let realLevel = levelMap[item.id] {
                        return UserGameItem(id: item.id, name: item.name, imageUrl: item.imageUrl,
                                           itemCode: item.itemCode, availableQuantity: item.availableQuantity,
                                           level: realLevel)
                    }
                    return item
                }
            }
            .store(in: &cancellables)
    }

    func equipCryptoItem(userItemId: String, slot: Int, tier: ItemTier? = nil, itemCode: String? = nil, onSuccess: (() -> Void)? = nil) {
        guard let userId = FirebaseAuthService.shared.currentUser?.uid else { return }
        isEquipActionLoading = true

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                LFAService.shared.equipCryptoItem(userId: userId, userItemId: userItemId, slot: slot, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isEquipActionLoading = false
                if case .failure(let error) = completion {
                    let appError = ErrorMapper.toAppError(error)
                    NotificationCenter.default.post(
                        name: .showInAppToast,
                        object: nil,
                        userInfo: ["title": AppLocale.t("lfa.equip.failed"), "message": appError.localizedDescription, "icon": "exclamationmark.triangle.fill", "color": RenkHex.hataMercan]
                    )
                }
            } receiveValue: { [weak self] _ in
                // Değer anı geri bildirimi — buy/sell/purchase ile aynı standart;
                // equip başarısı sessiz kalmasın (fail path zaten toast atıyor).
                SFXManager.shared.playEquip(tier: tier ?? .standard, itemCode: itemCode)
                // Dojo ambiyans teması — kimlik item'ı kuşanılınca LFA
                // atmosferi hattın dünyasına döner. Ryu Etkisi (The
                // Investiture): hat GEÇİŞİ (none→X / X→Y) sessiz recolor
                // değil, bilinçli tören anıdır — eski değeri okuyup değişimde
                // .doctrineInvested yayınlar (DoctrineInvestitureHost dinler).
                var newLine: String? = nil
                if itemCode?.hasPrefix("BUSHIDO_") == true { newLine = "bushido" }
                else if itemCode?.hasPrefix("TEMPEST_") == true { newLine = "tempest" }
                else if itemCode?.hasPrefix("TETSU_") == true { newLine = "tetsu" }
                if let newLine {
                    // 🔴 GÖRÜNÜM SLOTU (indeks:21.6) — ekipman artık hâli
                    // DOĞRUDAN yazmaz. Oyuncunun seçimi varsa o kazanır;
                    // seçim yoksa bugünkü davranış BİREBİR sürer.
                    // `toren: true` = bu equip akışıdır; değişimde
                    // `.doctrineInvested` yayınlanır (çift-tören kuralı aynen).
                    IdentityAppearanceSlot.otomatikYaz(newLine, toren: true)
                }
                // Endgame ses evrimi — ulaşılan en yüksek tier oturum boyunca
                // ödül/seremoni ailesini derinleştirir (monoton; UI dokusu sabit).
                SFXManager.shared.setProgressionTier(tier ?? .standard)
                HapticManager.fire(.success)
                self?.fetchCryptoEquippedItems()
                self?.fetchCryptoAvailableItems()
                self?.fetchAllBadgeSlots()
                onSuccess?()
            }
            .store(in: &cancellables)
    }

    func unequipCryptoItem(slot: Int, onSuccess: (() -> Void)? = nil) {
        guard let userId = FirebaseAuthService.shared.currentUser?.uid else { return }
        isEquipActionLoading = true

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                LFAService.shared.unequipCryptoItem(userId: userId, slot: slot, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isEquipActionLoading = false
                if case .failure(let error) = completion {
                    let appError = ErrorMapper.toAppError(error)
                    NotificationCenter.default.post(
                        name: .showInAppToast,
                        object: nil,
                        userInfo: ["title": AppLocale.t("lfa.unequip.failed"), "message": appError.localizedDescription, "icon": "exclamationmark.triangle.fill", "color": RenkHex.hataMercan]
                    )
                }
            } receiveValue: { [weak self] _ in
                SFXManager.shared.playEnhanced(ActionSound.unequip)
                HapticManager.fire(.rigid)
                self?.fetchCryptoEquippedItems()
                self?.fetchCryptoAvailableItems()
                self?.fetchAllBadgeSlots()
                onSuccess?()
            }
            .store(in: &cancellables)
    }

    func cryptoEquippedItem(forSlot slot: Int) -> EquippedGameItem? {
        cryptoEquippedItems.first { $0.equippedSlot == slot }
    }

    /// 2026-05-03 — Pozisyon kartında "Long/Short" yerine kullanıcının
    /// equipped CryptoMarket item'ları arasından **en yüksek level'lı** olanın
    /// adı görünür. `EquippedGameItem.displayName` zaten `formatItemName`
    /// üretiyor:
    ///   • Standard +0   → "Keyboard"
    ///   • Paragon  +5   → "Paragon +5 Keyboard"
    ///   • Ancient  +3   → "Ancient +3 Keyboard"
    ///   • Primal Ancient → "Primal Ancient Keyboard"
    /// Slot 3 (keyboard) equipped değilse nil → caller fallback (örn. "Long").
    ///
    /// 2026-05-11 BUG FIX #2: `cryptoEquippedItems` ile `badgeSlots` İKİ
    /// AYRI sistem. `cryptoKeyboardLevel` (line ~466) `badgeSlot(forSlot: 3)`
    /// kaynağını kullanıyor — DOĞRU keyboard'u dönen tek path bu. İlk fix
    /// `cryptoEquippedItems.first { equippedSlot == 3 }` yanlış kaynaktaydı
    /// (nil dönerek fallback "Nx Long" gösterdi).
    /// Bu helper artık `badgeSlot(forSlot: 3).equippedItems.first` üzerinden
    /// keyboard adı + level'ı çekip `formatItemName` ile aynı formatı üretir.
    var highestTierEquippedCryptoLabel: String? {
        guard let slot = badgeSlot(forSlot: 3),
              let item = slot.equippedItems.first
        else { return nil }
        return formatItemName(item.name, level: item.level)
    }

    // MARK: - Crypto Keyboard Level (Slot 3)

    /// Returns the keyboard level equipped in Crypto slot (slot 3).
    /// Keyboard +0 → 1x, +1 → 2x, etc.
    var cryptoKeyboardLevel: Int? {
        guard let slot = badgeSlot(forSlot: 3) else { return nil }
        // Find any equipped keyboard item in slot 3
        return slot.equippedItems.first.map { $0.level }
    }

    /// Leverage multiplier derived from keyboard: level + 1
    var keyboardLeverage: Int {
        (cryptoKeyboardLevel ?? 0) + 1
    }

    /// `highestEquippedCryptoLeverage` KALDIRILDI (2026-05-07). Eskiden
    /// "tüm crypto equipment'ların max level + 1" dönüyordu; ama
    /// CryptoMarket UI klavye slot 3 level + 1 gösteriyordu → iki kaynak
    /// arasında uyumsuzluk vardı (UI yalan söylüyordu). Tek source-of-truth
    /// olarak `keyboardLeverage` kullanılıyor (LongShortSheet + display).

    /// Display string: e.g. "3x (Keyboard +2)"
    var keyboardLeverageDisplay: String {
        guard let level = cryptoKeyboardLevel else { return "1x" }
        return "\(level + 1)x (Keyboard +\(level))"
    }

    /// Whether a keyboard is equipped in crypto slot
    var isKeyboardEquipped: Bool {
        cryptoKeyboardLevel != nil
    }
}

// MARK: - Rozet hâli (Blok 375 · KARAR 93)

/// Rozet/yuva isteği düşünce hangi söz: sınıflama `SKM3KokSiniflama` ile aynı
/// kural (404 kapalı · hesap kodu hesap · gerisi OFFLINE). Söz `SKM3KokDurumu.metin`:
/// yeni dil anahtarı doğmaz.
enum LFARozetHali {
    /// Yerel Firebase oturumu yok → istek atılmaz, hâl `.hesap` (KARAR 93 b).
    static var oturumsuz: Bool { FirebaseAuthService.shared.currentUser == nil }

    static func hatadan(_ e: Error) -> SKM3KokDurumu {
        if case .server(let status, _)? = e as? APIError, status == 404 { return .kapali }
        if SKM3KokSiniflama.hesapIster(e) { return .hesap }
        // Token adımı oturumu bulamadı (`FirebaseAuth.swift` fetchIDToken, kod 401).
        let ns = e as NSError
        if ns.domain == "FirebaseAuthService", ns.code == 401 { return .hesap }
        return .offline
    }
}
