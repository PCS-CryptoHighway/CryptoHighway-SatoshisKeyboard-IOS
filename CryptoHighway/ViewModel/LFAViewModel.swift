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
    @Published var getLfaIsLoading: Bool = false
    @Published var getLfaItemsError: String? = nil

    //MARK: Equipment
    @Published var equippedItems: [EquippedGameItem] = []
    @Published var availableItems: [UserGameItem] = []
    @Published var isEquipmentLoading: Bool = false
    @Published var isEquipActionLoading: Bool = false

    //MARK: Badge
    @Published var badgeStatus: BadgeStatus?
    @Published var isBadgeLoading: Bool = false

    private var cancellables = Set<AnyCancellable>()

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

    func equipItem(userItemId: String, slot: Int, onSuccess: (() -> Void)? = nil) {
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
                        userInfo: ["title": "Equip Failed", "message": appError.localizedDescription, "icon": "exclamationmark.triangle.fill", "color": "FF6467"]
                    )
                }
            } receiveValue: { [weak self] _ in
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
                        userInfo: ["title": "Unequip Failed", "message": appError.localizedDescription, "icon": "exclamationmark.triangle.fill", "color": "FF6467"]
                    )
                }
            } receiveValue: { [weak self] _ in
                self?.refreshAfterEquipChange()
                NotificationCenter.default.post(name: .gameActionPerformed, object: nil)
                onSuccess?()
            }
            .store(in: &cancellables)
    }

    /// Equip/unequip sonrası tüm ilgili verileri yenile
    private func refreshAfterEquipChange() {
        fetchEquippedItems()
        fetchAvailableItems()
        fetchBadgeStatus()
        fetchAllBadgeSlots()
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
                if case .failure = completion { /* silent */ }
            } receiveValue: { [weak self] response in
                self?.badgeStatus = response.data
            }
            .store(in: &cancellables)
    }

    // MARK: - V3 Badge Slots

    @Published var badgeSlots: [BadgeSlot] = []
    @Published var isBadgeSlotsLoading: Bool = false

    func fetchAllBadgeSlots() {
        isBadgeSlotsLoading = true

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                LFAService.shared.getAllBadgeSlots(bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isBadgeSlotsLoading = false
                if case .failure = completion { /* silent */ }
            } receiveValue: { [weak self] response in
                self?.badgeSlots = response.data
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
                        userInfo: ["title": "Passive Failed", "message": appError.localizedDescription, "icon": "exclamationmark.triangle.fill", "color": "FF6467"]
                    )
                }
            } receiveValue: { [weak self] response in
                if let idx = self?.badgeSlots.firstIndex(where: { $0.slot == slot }) {
                    self?.badgeSlots[idx] = response.data
                }
                onSuccess?()
            }
            .store(in: &cancellables)
    }

    func badgeSlot(forSlot slot: Int) -> BadgeSlot? {
        badgeSlots.first { $0.slot == slot }
    }

    // MARK: - CryptoMarket Equipment

    @Published var cryptoEquippedItems: [EquippedGameItem] = []
    @Published var cryptoAvailableItems: [UserGameItem] = []
    @Published var isCryptoEquipLoading: Bool = false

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
            }
            .store(in: &cancellables)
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

    func equipCryptoItem(userItemId: String, slot: Int, onSuccess: (() -> Void)? = nil) {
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
                        userInfo: ["title": "Equip Failed", "message": appError.localizedDescription, "icon": "exclamationmark.triangle.fill", "color": "FF6467"]
                    )
                }
            } receiveValue: { [weak self] _ in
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
                        userInfo: ["title": "Unequip Failed", "message": appError.localizedDescription, "icon": "exclamationmark.triangle.fill", "color": "FF6467"]
                    )
                }
            } receiveValue: { [weak self] _ in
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
    ///   • Ancient  +9000 → "Ancient +8990 Keyboard"
    ///   • Primal Ancient → "Primal Ancient Keyboard"
    /// Hiçbir item equipped değilse nil → caller fallback (örn. "Long").
    var highestTierEquippedCryptoLabel: String? {
        cryptoEquippedItems
            .max(by: { ($0.level ?? 0) < ($1.level ?? 0) })?
            .displayName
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

    /// 2026-05-04 — Pro pozisyon açma sheet'inde leverage display'i için
    /// equipped CryptoMarket item'ları arasından **en yüksek level'lı**
    /// olanın level + 1 değeri. Hiç equipped item yoksa 1x default.
    /// `highestTierEquippedCryptoLabel`'in level karşılığı; ikisi paralel
    /// kullanılır (label kart subtitle, leverage Pro pozisyon hesabı).
    var highestEquippedCryptoLeverage: Int {
        let maxLevel = cryptoEquippedItems
            .compactMap { $0.level }
            .max() ?? 0
        return maxLevel + 1
    }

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
