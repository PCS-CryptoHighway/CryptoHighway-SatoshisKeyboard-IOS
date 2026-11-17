//
//  MarketScreenViewModel.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 12.12.2025.
//

import Combine
import SwiftUI

@MainActor
class MarketScreenViewModel: ObservableObject {

    // MARK: - Market Data State
    @Published var selectedSymbol: String = "BTC"
    @Published var selectedTime: String = "1s"
    // 🔴 `3m` · `5m` · `30m` SUNUCUDA KARŞILIKSIZDI (2026-09-15 zincir sınaması).
    //    Oyuncu "5m"e basıyor, sunucu aralığı tanımıyor ve sessizce 1 GÜNLÜK
    //    grafiği dönüyordu; ekran cevap vermiş gibi görünüyor ama düğmenin
    //    yazdığını göstermiyordu. Tek kaynak: `MarketIntervals`.
    @Published var selectedIntervals: Set<String> = MarketIntervals.varsayilan

    // MARK: - Input State (Leverage, Margin, Price)
    @Published var value: Double = 1  // Leverage
    @Published var coinValue: Double = 1  // Teminat, sanal $ (gönderimde ×100 P1X)
    @Published var limitInput: String = ""
    @Published var marginUsdInput: String = ""
    @Published var selection: Int = 1  // 0: Limit, 1: Market

    // MARK: - Tab & List State
    @Published var orderSelection: Int = 0  // 0: Positions, 1: Orders, 2: Trades

    // MARK: - Search & Sheets State
    @Published var searchFavorite: Bool = false
    @Published var searchText: String = ""
    @Published var searchSelection: Int = 0
    @Published var showIntervals: Bool = false
    @Published var showHarvestInfo: Bool = false
    @Published var showLeverageWarning: Bool = false

    // MARK: - Animation & Overlays
    @Published var timeMachineAnimation: Bool = false
    @Published var attackType: AttackType = .bull
    @Published var currentLeverage: Int = 100
    @Published var attackTriggerID: UUID? = nil

    // MARK: - Private Properties
    private var selectionDebounceTask: Task<Void, Never>?

    // MARK: - Computed Helpers
    var backendSymbol: String {
        let up = selectedSymbol.buyukHarf(.kod)
        return up.hasSuffix("USD") ? up : up + "USD"
    }

    var isLimitOrder: Bool {
        return selection == 0
    }

    // MARK: - User Intent Actions (Logic)

    /// Tüm input alanlarını temizler ve varsayılana döndürür
    func clearInputs() {
        limitInput = ""
        marginUsdInput = ""
        coinValue = 1
        value = 1
        selection = 1  // Reset to Market
    }

    /// Backend formatına çevirici (View içinde helper olarak vardı)
    func toBackend(_ s: String) -> String {
        let up = s.buyukHarf(.kod)
        return up.hasSuffix("USD") ? up : up + "USD"
    }

    /// Tab değişimlerini yönetir (Debounce dahil)
    func handleTabChange(
        to newSelection: Int,
        positionsVM: PositionsViewModel,
        orderVM: OrderViewModel
    ) {
        // Task iptali (Debounce mantığı)
        selectionDebounceTask?.cancel()

        selectionDebounceTask = Task {
            try? await Task.sleep(nanoseconds: 200_000_000)  // 0.2s bekle
            guard !Task.isCancelled else { return }

            // UI güncellemesi zaten @Published ile oldu, şimdi veri çekme zamanı
            performRefreshForTab(
                newSelection,
                positionsVM: positionsVM,
                orderVM: orderVM
            )
        }
    }

    /// Belirtilen Tab için veri yenileme isteği yapar
    func performRefreshForTab(
        _ tabIndex: Int,
        positionsVM: PositionsViewModel,
        orderVM: OrderViewModel,
        force: Bool = false
    ) {
        switch tabIndex {
        case 0:
            positionsVM.refreshPositions(
                targetStatus: "OPEN",
                mode: "MARKET",
                forceRefresh: force
            )
        case 1:
            orderVM.refreshOrders(
                targetStatus: "PENDING",
                mode: "MARKET",
                forceRefresh: force
            )
        case 2:
            positionsVM.refreshPositions(
                targetStatus: "CLOSED",
                mode: "MARKET",
                forceRefresh: force
            )
        default: break
        }
    }

    /// Short veya Long emir oluşturma mantığını yönetir
    func createOrder(
        side: String,
        orderVM: OrderViewModel,
        onSuccess: @escaping () -> Void
    ) {
        // X401 · 33-delta ŞD5: kutuya yazılan dev sayı `Int64(Double)` ile çöküyordu; kesin sınır dışı tutarla istek yok.
        guard let marginP1x = SKTusTakimiGirdisi.kesinP1x(P1XSymbol.p1x(dolarGirdisi: coinValue.rounded(.down))) else { return }
        // bear/bull animasyonu YÖNE bağlı: düşüşten kazanan taraf (ATTACK)
        // bear, diğeri bull. `side` burada gönderilecek HAM ENUM'dur; legacy
        // tablo "ATTACK"i doğru şekilde short çözer (SideFormatter).
        attackType = resolveDirection(direction: nil, side: side).isShort ? .bear : .bull
        currentLeverage = 1
        attackTriggerID = UUID()

        // Parametre Hazırlığı
        let symbol = backendSymbol
        let type = isLimitOrder ? "LIMIT" : "MARKET"
        // dalga-8 (h.34): `coinValue` sanal $ (oyuncunun gördüğü); sunucu
        // `baseEnergy` P1X bekler → ×100.
        let margin = String(marginP1x)
        let price = isLimitOrder ? payloadString(from: limitInput) : nil

        // Emir İsteği
        orderVM.createOrder(
            symbol: symbol,
            side: side,
            type: type,
            mode: "MARKET",
            marginUsd: margin,
            price: price
        ) { [weak self] in
            // Başarılı olursa
            self?.handleOrderSuccess(
                positionsVM: nil,
                orderVM: orderVM,
                userVM: nil
            )
            // Not: UserVM ve PositionsVM parametre olarak gelirse onları da güncelleriz
            // Buradaki callback içinde sadece basit işlemler yapılır, asıl güncelleme handleOrderSuccess'te
            onSuccess()
        }
    }

    /// Emir başarılı olduğunda çalışacak temizlik ve yenileme fonksiyonu
    func handleOrderSuccess(
        positionsVM: PositionsViewModel?,
        orderVM: OrderViewModel?,
        userVM: UserViewModel?
    ) {
        clearInputs()

        Task {
            userVM?.getUserWallet(forceRefresh: true)

            orderVM?.refreshOrders(
                targetStatus: "PENDING",
                mode: "MARKET",
                forceRefresh: true
            )

            positionsVM?.refreshPositions(
                targetStatus: "OPEN",
                mode: "MARKET",
                forceRefresh: true
            )
        }
    }

    // Input String temizleyici (Mevcut kodunuzda global olabilir, buraya örnek ekledim)
    private func payloadString(from input: String) -> String {
        return input.replacingOccurrences(of: ",", with: ".")
    }

    func checkLeverageWarning() {
        let lastShown = UserDefaults.standard.double(
            forKey: "LeverageWarningLastShown"
        )
        let now = Date().timeIntervalSince1970
        let thirtyDaysInSeconds: TimeInterval = 30 * 24 * 60 * 60

        // Eğer hiç kaydedilmemişse (0) veya 30 günden fazla geçmişse göster
        if lastShown == 0 || (now - lastShown) > thirtyDaysInSeconds {
            showLeverageWarning = true
        }
    }
}
