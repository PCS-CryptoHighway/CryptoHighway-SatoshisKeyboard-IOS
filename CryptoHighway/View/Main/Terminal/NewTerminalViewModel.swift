//
//  NewTerminalViewModel.swift
//  CryptoHighway
//
//  Plan §28 — Marketplace Buy Redesign — Market-Buy Only.
//  Item-Tab is now StoreItem-based (UserItem driven). Quote is always GOLD.
//
//  - BUY: market-buy (system fills cheapest available orders).
//  - SELL: create a sell-order (user sets price + quantity).
//
//  Fully decoupled from MarketPlaceViewModel/PairData (legacy /marketplace/*
//  routes are gated by LFA_ONLY_LAUNCH).
//

import Combine
import SwiftUI

@MainActor
class NewTerminalViewModel: ObservableObject {
    // MARK: - UI States
    @Published var numpadValue: String = "0"
    @Published var priceInput: String = ""        // Sell-mode: GOLD per unit
    @Published var isTrading: Bool = false

    // Sheet States
    @Published var showSelectPairSheet: Bool = false
    @Published var showSuccessSheet: Bool = false
    @Published var showOrderSuccessSheet: Bool = false
    @Published var showErrorSheet: Bool = false
    @Published var errorText: String = ""

    // Logic States
    @Published var isBuyMode: Bool = true
    @Published var selectedItem: UserItem?
    @Published var lastTimerTriggerDate: Date = Date()

    var cancellables = Set<AnyCancellable>()
    private var timerCancellable: AnyCancellable?

    // MARK: - Initialization & Timer
    init() {
        // Timer'ı View onAppear başlatır.
    }

    func startTimer() {
        stopTimer()
        self.lastTimerTriggerDate = Date()
        timerCancellable = Timer.publish(every: 5, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.lastTimerTriggerDate = Date()
                self?.refreshDataTriggered()
            }
    }

    func stopTimer() {
        timerCancellable?.cancel()
        timerCancellable = nil
    }

    /// View tarafından sağlanan periyodik refresh callback.
    /// Caller storeItemsVM listings + userItems refresh edebilir.
    var onRefresh: (() -> Void)?

    private func refreshDataTriggered() {
        onRefresh?()
    }

    // MARK: - Calculation Logic

    /// Maksimum numpad değeri:
    /// - Sell mode: kullanıcının elindeki availableQuantity.
    /// - Buy mode: practical olarak sınırsız (Int.max → numpad 8 hane sınırı UI'dan).
    func maxQty() -> Int {
        if isBuyMode {
            // Buy mode'da elimizde availability bilgisi yok — open-ended bırak.
            // Numpad kendi 8-hane limit'iyle clamp edilir.
            return 99_999_999
        } else {
            return max(0, selectedItem?.availableQuantity ?? 0)
        }
    }

    // MARK: - Helper Logic

    func reset() {
        numpadValue = "0"
        priceInput = ""
    }

    // MARK: - Actions

    func handleItemSelection(_ item: UserItem) {
        selectedItem = item
        saveSelectedItemId(item.id)
        reset()
        showSelectPairSheet = false
    }

    /// SELL — listing oluştur (price + qty, currency = GOLD).
    func submitSell(
        storeItemsVM: StoreItemsViewModel,
        userVM: UserViewModel,
        onSuccess: @escaping () -> Void
    ) {
        guard !isTrading else { return }
        guard let item = selectedItem else { return }
        guard let qty = Int(numpadValue), qty > 0,
              qty <= item.availableQuantity
        else { return }
        guard let priceVal = Double(priceInput), priceVal > 0 else { return }

        isTrading = true

        storeItemsVM.createStoreItem(
            userItemId: item.id,
            price: priceInput,
            quantity: qty,
            note: nil
        ) { [weak self] in
            guard let self else { return }
            userVM.getUserWallet(forceRefresh: true) {
                userVM.getUserItems(forceRefresh: true)
                self.showOrderSuccessSheet = true
                self.numpadValue = "0"
                self.priceInput = ""
                self.isTrading = false
                onSuccess()
            }
        }
    }

    /// BUY — market-buy (cheapest cascading fill).
    func submitMarketBuy(
        storeItemsVM: StoreItemsViewModel,
        userVM: UserViewModel,
        onSuccess: @escaping () -> Void
    ) {
        guard !isTrading else { return }
        guard let item = selectedItem else { return }
        guard let qty = Int(numpadValue), qty > 0 else { return }

        isTrading = true

        storeItemsVM.marketBuy(
            itemCode: item.itemCode,
            level: item.level,
            referenceStoreItemId: nil,
            quantity: qty
        ) { [weak self] _ in
            guard let self else { return }
            userVM.getUserWallet(forceRefresh: true) {
                userVM.getUserItems(forceRefresh: true)
                self.showSuccessSheet = true
                self.numpadValue = "0"
                self.isTrading = false
                onSuccess()
            }
        }
    }

    // MARK: - Persistence

    private let lastSelectedItemKey = "LastSelectedItemId"

    private func saveSelectedItemId(_ id: String) {
        UserDefaults.standard.set(id, forKey: lastSelectedItemKey)
    }

    func restoreLastSelectedItem(availableItems: [UserItem]) -> UserItem? {
        guard
            let savedId = UserDefaults.standard.string(
                forKey: lastSelectedItemKey
            )
        else {
            return nil
        }
        return availableItems.first { $0.id == savedId }
    }
}
