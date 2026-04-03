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

    //MARK: Combo Claims States
    @Published var comboClaimsLoading: Bool = false
    @Published var comboClaimsError: String? = nil

    //MARK: Submit Score States
    @Published var submitScoreLoading: Bool = false
    @Published var submitScoreError: String? = nil
    
    //MARK: Get LFA User Stats
    @Published var lfaUserStatsLoading: Bool = false
    @Published var lfaUserStatsError: String? = nil
    @Published var lfaUserStats: LFAStats?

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

    func comboClaims(combo: Int, onSuccess: (() -> Void)? = nil) {
        comboClaimsLoading = true
        comboClaimsError = nil

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                LFAService.shared.comboClaims(combo: combo, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.comboClaimsLoading = false
                self.comboClaimsError = nil
                switch completion {
                case .finished:
                    onSuccess?()
                case .failure(let error):
                    let appError = ErrorMapper.toAppError(error)
                    self.comboClaimsError = appError.localizedDescription
                }
            } receiveValue: { _ in
                //
            }
            .store(in: &cancellables)
    }
    
    func sumbitScore(score: Int, mr: Double, onSuccess: (()->Void)? = nil){
        submitScoreLoading = true
        submitScoreError = nil
        
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                LFAService.shared.submitScore(score: score, mr: mr, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.submitScoreLoading = false
                self.submitScoreError = nil
                switch completion {
                case .finished:
                    onSuccess?()
                case .failure(let error):
                    let appError = ErrorMapper.toAppError(error)
                    self.submitScoreError = appError.localizedDescription
                }
            } receiveValue: { _ in
                //
            }
            .store(in: &cancellables)
    }
    
    func getLFAUserStats(onSuccess: (()->Void)? = nil){
        lfaUserStatsLoading = true
        lfaUserStatsError = nil
        
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                LFAService.shared.getLfaUserStats(bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.lfaUserStatsLoading = false
                self.lfaUserStatsError = nil
                switch completion {
                case .finished:
                    onSuccess?()
                case .failure(let error):
                    let appError = ErrorMapper.toAppError(error)
                    self.lfaUserStatsError = appError.localizedDescription
                }
            } receiveValue: { [weak self] resp in
                guard let self else { return }
                self.lfaUserStats = resp.data
            }
            .store(in: &cancellables)
    }

    // MARK: - Equipment

    func fetchEquippedItems() {
        guard let userId = FirebaseAuthService.shared.currentUser?.uid else { return }
        isEquipmentLoading = true

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                LFAService.shared.getEquippedItems(userId: userId, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isEquipmentLoading = false
                if case .failure = completion { /* silent */ }
            } receiveValue: { [weak self] response in
                self?.equippedItems = response.data
            }
            .store(in: &cancellables)
    }

    func fetchAvailableItems() {
        guard let userId = FirebaseAuthService.shared.currentUser?.uid else { return }

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                LFAService.shared.getAvailableGameItems(userId: userId, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { _ in } receiveValue: { [weak self] response in
                self?.availableItems = response.data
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
                        userInfo: ["title": "Equip Failed", "message": appError.localizedDescription]
                    )
                }
            } receiveValue: { [weak self] _ in
                self?.fetchEquippedItems()
                self?.fetchAvailableItems()
                self?.fetchBadgeStatus()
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
                        userInfo: ["title": "Unequip Failed", "message": appError.localizedDescription]
                    )
                }
            } receiveValue: { [weak self] _ in
                self?.fetchEquippedItems()
                self?.fetchAvailableItems()
                self?.fetchBadgeStatus()
                onSuccess?()
            }
            .store(in: &cancellables)
    }

    func equippedItem(forSlot slot: Int) -> EquippedGameItem? {
        equippedItems.first { $0.equippedSlot == slot }
    }

    // MARK: - Computed Equipment Stats for Gameplay

    /// CPS_MASTER: max CPS cap (default 5 if not equipped)
    var cpsMaxLimit: Double {
        guard let item = equippedItems.first(where: { $0.itemCode == ItemBlueprint.cpsMaster.rawValue }),
              let level = item.level else { return 5 }
        return ItemBlueprint.cpsMaster.computeStat(level: level)
    }

    /// MUGETSU_MASTER: burst mode multiplier (default 2x if not equipped)
    var mugetsuMultiplier: Double {
        guard let item = equippedItems.first(where: { $0.itemCode == ItemBlueprint.mugetsuMaster.rawValue }),
              let level = item.level else { return 2 }
        return ItemBlueprint.mugetsuMaster.computeStat(level: level)
    }

    /// ITM_104: bonus CPS per trigger (nil if not equipped = no effect)
    var cpsPerTrigger: Double? {
        guard let item = equippedItems.first(where: { $0.itemCode == ItemBlueprint.itm104.rawValue }),
              let level = item.level else { return nil }
        return ItemBlueprint.itm104.computeStat(level: level)
    }

    /// Whether CPS_MASTER is equipped (enables CPS mechanic)
    var hasCPSMaster: Bool {
        equippedItems.contains { $0.itemCode == ItemBlueprint.cpsMaster.rawValue }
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
}
