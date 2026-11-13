//
//  PositionsViewModel.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 31.10.2025.
//

import Combine
import Foundation

@MainActor
final class PositionsViewModel: ObservableObject {

    // MARK: - Dependencies
    private let repository = PositionsRepository.shared

    // MARK: - State (Status-based caching)
    @Published private(set) var openPositions: [Position] = []
    @Published private(set) var closedPositions: [Position] = []
    @Published var harvestPreviewData: HarvestProfitsPreviewData?

    // Loading states per status
    @Published var isLoadingOpen = false
    @Published var isLoadingClosed = false
    @Published var isLoadingMore = false
    @Published var isClosingAllPositions = false
    @Published var isHarvestProfitsPreview = false
    @Published var isPostHarvestProfit = false

    // Errors
    @Published var getPositionsError: String?
    @Published var addPositionError: String?
    /// TP/SL yazıldı ve seviye ŞU AN zaten geçilmiş — pozisyon bir sonraki
    /// tick'te kapanacak. Sunucu bunu yalnız ÖLÇÜLMÜŞ fiyatla söyler; fiyat
    /// bilinmiyorsa alanı hiç göndermez (bilinmiyor ≠ false) ⇒ uyarı da yok.
    @Published var addPositionNotice: String?
    @Published var closePositionError: String?
    @Published var isAddingPosition = false
    @Published var isClosingPosition = false
    @Published var closeAllPositionsError: String?
    @Published var harvestProfitsPreviewError: String?
    @Published var postHarvestProfitError: String?

    // Pagination per status
    private var openCursor: String?
    private var closedCursor: String?
    private var canLoadMoreOpen = true
    private var canLoadMoreClosed = true
    private var pageSize = 20

    // Seen IDs per status
    private var seenOpenIds = Set<String>()
    private var seenClosedIds = Set<String>()

    /// 2026-05-11 — Open positions ID snapshot (auto-close detection).
    /// setPositions(OPEN) sırasında diff yapılır; bu set'ten kaybolan ID'ler
    /// CLOSED listesinden eşleştirilip closeReason != USER ise
    /// `.positionClosed` Notification post edilir (LIQUIDATION/TPSL feedback
    /// bridge). USER closeReason'ları manual close akışı zaten post ediyor.
    private var lastKnownOpenIds: Set<String> = []
    /// X159: pozisyon başına son CANLI PnL (WS fiyatından istemci hesabı ya da WS `pnlUpdates`) ve anı.
    /// `/positions` yanıtı (`PositionsRepository` 30 sn önbellek) bu taze iken PnL'i ezmez (`CanliOncelik.secim`).
    /// X165: `asOf` = yayının fiyat anı (K3 yaşı); WS fiyatından istemci hesabında (CH_13) yok.
    private var canliPnl: [String: (pnl: String, an: TimeInterval, asOf: String?)] = [:]

    private var cancellables = Set<AnyCancellable>()

    // MARK: - Init
    init() {
        subscribeToPositionUpdates()
        subscribeToMarketPrices()
        subscribeOpenPositionsToPriceTick()
    }

    /// 2026-05-02 — Saliesine fiyat akışı için PriceTickService driver.
    /// Open position varsa AND Pro tab visible iken 500ms polling çalışır.
    /// `openPositions.isEmpty` değiştiğinde PriceTickService bilgilendirilir;
    /// gereksiz polling olmaz, şarj minimum.
    private func subscribeOpenPositionsToPriceTick() {
        $openPositions
            .map { !$0.isEmpty }
            .removeDuplicates()
            .receive(on: DispatchQueue.main)
            .sink { hasPositions in
                PriceTickService.shared.setHasOpenPositions(hasPositions)
                // 🔥 THE HEATER — Terminal'in yaşayan dünyası bu satırdan
                // besleniyor. Yeni bir boru DEĞİL: bu akış zaten
                // `removeDuplicates()` ile kaba, saniyede bir kez bile
                // tetiklenmiyor. Köprü yalnız DEĞİŞİMDE yazıyor.
                HeaterPhaseBridge.setHasOpenPositions(hasPositions)
            }
            .store(in: &cancellables)
    }

    private func subscribeToPositionUpdates() {
        let service = RealTimeCenter.shared.service

        // 2026-05-11 — WebSocket position cache invalidation tetikleyince
        // OPEN + CLOSED paralel refresh: setPositions(OPEN) diff yapıp
        // kaybolan ID'leri CLOSED listesinde eşleştirir (closeReason için).
        service.positionsReadyUpdates
            .throttle(for: .seconds(5), scheduler: DispatchQueue.main, latest: true)
            .sink { [weak self] in
                self?.refreshPositions(targetStatus: "OPEN", forceRefresh: true)
                self?.refreshPositions(targetStatus: "CLOSED", forceRefresh: true)
            }
            .store(in: &cancellables)

        service.positionsDirtyUpdates
            .throttle(for: .seconds(5), scheduler: DispatchQueue.main, latest: true)
            .sink { [weak self] in
                self?.refreshPositions(targetStatus: "OPEN", forceRefresh: true)
                self?.refreshPositions(targetStatus: "CLOSED", forceRefresh: true)
            }
            .store(in: &cancellables)

        // Any game action (barbell toggle, order create, signal execute, etc.)
        NotificationCenter.default.publisher(for: .gameActionPerformed)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.repository.invalidateAll()
                self?.refreshPositions(targetStatus: "OPEN", mode: "MARKET", forceRefresh: true)
                self?.refreshPositions(targetStatus: "CLOSED", mode: "MARKET", forceRefresh: true)
            }
            .store(in: &cancellables)
    }

    // MARK: - Client-Side PNL Calculation from Market Prices
    private func subscribeToMarketPrices() {
        // Path 1: WS market:price_update (backend push). Bazı backend
        // konfigürasyonlarında bu event hiç fire etmiyor — log'larda
        // görünmüyordu. Path 2 fallback olarak çalışır.
        RealTimeCenter.shared.service.marketPriceUpdates
            .receive(on: DispatchQueue.main)
            .sink { [weak self] prices in
                self?.recalculatePnL(with: prices, canli: true)
            }
            .store(in: &cancellables)

        // Path 2: PriceStore.shared.tickers — CryptoView periodic polling
        // (3sn) marketVM.start → 24 s ticker `PriceStore.manualUpdate` ile fiyat
        // saklar (grafik noktası yazılmaz — KARAR 97, Blok 258).
        // Bu observer poll-driven update'i PnL hesabına bağlar; kullanıcı
        // fiyat değişiyor ama PnL statik kalıyor şikayetini çözer.
        PriceStore.shared.$tickers
            .receive(on: DispatchQueue.main)
            .sink { [weak self] tickers in
                var prices: [String: Double] = [:]
                for (sym, data) in tickers {
                    let clean = sym
                        .replacingOccurrences(of: "USDT", with: "")
                        .replacingOccurrences(of: "USD", with: "")
                    prices[clean] = data.price
                }
                self?.recalculatePnL(with: prices)
            }
            .store(in: &cancellables)
    }

    /// `canli`: fiyat WS'ten (X159: PnL'in anı kaydedilir); depo yolu yoklama yedeği de taşıyabilir.
    private func recalculatePnL(with prices: [String: Double], canli: Bool = false) {
        guard !openPositions.isEmpty else { return }
        var updated = false
        for i in openPositions.indices {
            let pos = openPositions[i]
            // Symbol format: SOLUSD → SOL
            let sym = pos.symbol.replacingOccurrences(of: "USD", with: "")
            guard let currentPrice = prices[sym] else { continue }
            // Blok 455-b (K19-1 c): satırın kuralı Server'ınki — SK_1 NET
            // (ücret + kayma + ödünç) Server'dan kalır, istemci yazmaz; CH_13
            // ödenecek tutar (brüt − settledP1x). Eskiden ikisi de brüt
            // (fiyat farkı × teminat × kaldıraç) ile eziliyordu. Yön dalı
            // (`resolveDirection`) kuralın içinde, aynen.
            guard let newPnlStr = KlasikPnlKurali.canliPnl(pos, fiyat: currentPrice) else { continue }
            if canli { canliPnl[pos.id] = (newPnlStr, Date().timeIntervalSince1970, nil) }

            if openPositions[i].pnlUsd != newPnlStr {
                openPositions[i].pnlUsd = newPnlStr
                updated = true
            }
        }
        if updated {
            objectWillChange.send()
            // Broadcast total uPNL for Top-Navigator indicator
            let totalPnl = openPositions.reduce(0.0) { $0 + (Double($1.pnlUsd) ?? 0) }
            NotificationCenter.default.post(
                name: .uPnlUpdated,
                object: nil,
                userInfo: Self.uPnlBilgisi(totalPnl, openPositions)
            )
        }
    }

    /// `.uPnlUpdated` yükü: toplam + X165 toplamın yaşı (en eski bilinen satır anı; yoksa anahtar yok).
    private static func uPnlBilgisi(_ totalPnl: Double, _ satirlar: [Position]) -> [String: Any] {
        var bilgi: [String: Any] = ["totalPnl": totalPnl]
        if let an = PnlYas.toplamAn(satirlar.map(\.pnlAsOf)) { bilgi["asOfAn"] = an }
        return bilgi
    }

    // MARK: - Public Accessors
    func positions(forStatus status: String) -> [Position] {
        switch status {
        case "OPEN": return openPositions
        case "CLOSED": return closedPositions
        default: return []
        }
    }

    func isLoading(forStatus status: String) -> Bool {
        switch status {
        case "OPEN": return isLoadingOpen
        case "CLOSED": return isLoadingClosed
        default: return false
        }
    }

    var isRefreshing: Bool {
        isLoadingOpen || isLoadingClosed
    }

    var isLoadingGetPositions: Bool {
        isLoadingOpen || isLoadingClosed
    }

    // Legacy compatibility - filter from appropriate array
    var positions: [Position] {
        openPositions + closedPositions
    }

    // MARK: - Refresh (with cache)
    func refreshPositions(
        targetStatus: String? = nil,
        mode: String? = "MARKET",
        forceRefresh: Bool = false,
        onSuccess: (() -> Void)? = nil
    ) {
        guard let status = targetStatus else { return }

        // Re-entrancy guard: zaten bu status için yükleme yapılıyorsa çık
        guard !isLoading(forStatus: status) else {
            return
        }

        // Set loading state
        setLoading(true, for: status)
        getPositionsError = nil

        // Reset pagination
        setCursor(nil, for: status)
        setCanLoadMore(true, for: status)
        clearSeenIds(for: status)

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { [repository, pageSize] token in
                repository.fetchPositions(
                    bearerToken: token,
                    status: status,
                    mode: mode,
                    limit: pageSize,
                    cursor: nil,
                    forceRefresh: forceRefresh
                )
                .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.setLoading(false, for: status)

                if case .failure(let error) = completion {
                    let appError = ErrorMapper.toAppError(error)
                    self.getPositionsError = appError.localizedMessage
                } else {
                    onSuccess?()
                }
            } receiveValue: { [weak self] result in
                guard let self else { return }

                var uniquePositions: [Position] = []
                var tempSeenIds = Set<String>()

                for position in result.positions {
                    if !tempSeenIds.contains(position.id) {
                        tempSeenIds.insert(position.id)
                        uniquePositions.append(position)
                    }
                }

                // Persist updated seen IDs and update state
                self.setSeenIds(tempSeenIds, for: status)
                self.setPositions(uniquePositions, for: status)
                self.setCursor(result.cursor, for: status)
                self.setCanLoadMore(result.cursor != nil, for: status)

                // Broadcast uPNL on initial load — X159: birleşmiş liste (taze canlı PnL korunmuş).
                if status == "OPEN" {
                    let totalPnl = self.openPositions.reduce(0.0) { $0 + (Double($1.pnlUsd) ?? 0) }
                    NotificationCenter.default.post(
                        name: .uPnlUpdated,
                        object: nil,
                        userInfo: Self.uPnlBilgisi(totalPnl, self.openPositions)
                    )
                }
            }
            .store(in: &cancellables)
    }

    // MARK: - Load More (pagination)
    func loadMorePositions(
        targetStatus: String? = nil,
        mode: String? = "MARKET",
        onSuccess: (() -> Void)? = nil
    ) {
        guard let status = targetStatus else { return }
        if isRefreshing { return }
        guard getCanLoadMore(for: status), !isLoadingMore else { return }

        isLoadingMore = true
        getPositionsError = nil

        let cursor = getCursor(for: status)

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { [repository, pageSize] token in
                repository.fetchPositions(
                    bearerToken: token,
                    status: status,
                    mode: mode,
                    limit: pageSize,
                    cursor: cursor,
                    forceRefresh: false
                )
                .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isLoadingMore = false

                if case .failure(let error) = completion {
                    let appError = ErrorMapper.toAppError(error)
                    self.getPositionsError = appError.localizedMessage
                } else {
                    onSuccess?()
                }
            } receiveValue: { [weak self] result in
                guard let self else { return }
                
                Task.detached(priority: .userInitiated) {
                    let newPositions = result.positions
                    
                    await MainActor.run {
                        var currentSeen = self.getSeenIds(for: status)
                        var newUniquePositions: [Position] = []

                        for position in newPositions {
                            if !currentSeen.contains(position.id) {
                                currentSeen.insert(position.id)
                                newUniquePositions.append(position)
                            }
                        }

                        self.setSeenIds(currentSeen, for: status)
                        self.appendPositions(newUniquePositions, for: status)
                        self.setCursor(result.cursor, for: status)
                        self.setCanLoadMore(result.cursor != nil, for: status)
                    }
                }
            }
            .store(in: &cancellables)
    }

    // MARK: - Close Position (invalidate cache)
    func closePosition(id: String, onSuccess: (() -> Void)? = nil) {
        guard let index = openPositions.firstIndex(where: {$0.id == id}) else {return}
        let removedPosition = openPositions[index]
        
        openPositions.remove(at: index)

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                PositionsService.shared.closePosition(
                    id: id,
                    bearerToken: token
                )
                .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isClosingPosition = false

                switch completion {
                case .finished:
                    // ✅ Cache'i invalidate et
                    self.repository.invalidateOnMutation()
                    NotificationCenter.default.post(name: .gameActionPerformed, object: nil)
                    onSuccess?()
                case .failure(let error):
                    // Denetim fix (build 207) — kör rollback: eşzamanlı refresh
                    // pozisyonu zaten geri getirdiyse çift ID + index taşması
                    // olabiliyordu; dedupe + clamp'li geri-al.
                    if !self.openPositions.contains(where: { $0.id == removedPosition.id }) {
                        self.openPositions.insert(
                            removedPosition,
                            at: min(index, self.openPositions.count)
                        )
                    }
                    let appError = ErrorMapper.toAppError(error)
                    self.closePositionError = appError.localizedMessage
                }
            } receiveValue: { _ in
            }
            .store(in: &cancellables)
    }

    // MARK: - Update TP/SL on an existing position - invalidate cache
    // FIX (audit MEDIUM): eski ad 'addPosition' yanıltıcıydı (yeni pozisyon AÇMIYOR,
    // mevcut pozisyonun TP/SL'ini günceller). updateTpSl olarak yeniden adlandırıldı.
    func updateTpSl(
        id: String,
        takeProfitPrice: String?,
        stopLossPrice: String?,
        onSuccess: (() -> Void)? = nil
    ) {
        addPositionError = nil
        addPositionNotice = nil
        isAddingPosition = true

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                PositionsService.shared.addOrder(
                    id: id,
                    takeProfitPrice: takeProfitPrice,
                    stopLossPrice: stopLossPrice,
                    bearerToken: token
                )
                .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isAddingPosition = false

                switch completion {
                case .finished:
                    // ✅ Cache'i invalidate et
                    self.repository.invalidateOnMutation()
                    NotificationCenter.default.post(name: .gameActionPerformed, object: nil)
                    onSuccess?()
                case .failure(let error):
                    let appError = ErrorMapper.toAppError(error)
                    self.addPositionError = appError.localizedMessage
                }
            } receiveValue: { [weak self] response in
                guard let self else { return }
                // Zaten geçilmiş seviye REDDEDİLMEZ ("buradaysa çıkar" meşru
                // bir niyettir) ama SÖYLENİR: pozisyonun sessizce kaybolması
                // haber değildir.
                if response.data.willTriggerImmediately == true {
                    self.addPositionNotice =
                        "This level is already reached — your position will close on the next tick."
                }
            }
            .store(in: &cancellables)
    }

    func closeAllPositions(side: String? = nil, onSuccess: (() -> Void)? = nil)
    {
        closeAllPositionsError = nil
        isClosingAllPositions = true

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                PositionsService.shared.closeAllPosition(
                    bearerToken: token,
                    side: side
                )
                .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isClosingAllPositions = false

                switch completion {
                case .finished:
                    self.repository.invalidateOnMutation()

                    self.openPositions.removeAll()

                    NotificationCenter.default.post(name: .gameActionPerformed, object: nil)
                    onSuccess?()

                case .failure(let error):
                    let appError = ErrorMapper.toAppError(error)
                    self.closeAllPositionsError = appError.localizedMessage
                }
            } receiveValue: { _ in
                // CloseAllPositionResponse şu an boş, o yüzden burada bir iş yok.
            }
            .store(in: &cancellables)
    }

    //MARK: Harvest Profits Preview
    func getHarvestProfitsPreview(onSuccess: (() -> Void)? = nil) {
        // Re-entrancy kapısı — istek uçarken her tap yeni istek atıyordu.
        guard !isHarvestProfitsPreview else { return }
        isHarvestProfitsPreview = true
        harvestProfitsPreviewError = nil

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                PositionsService.shared.harvestProfitsPreview(
                    bearerToken: token
                )
                .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isHarvestProfitsPreview = false
                self.harvestProfitsPreviewError = nil
                switch completion {
                case .finished:
                    onSuccess?()
                case .failure(let error):
                    let appError = ErrorMapper.toAppError(error)
                    self.harvestProfitsPreviewError = appError.localizedMessage
                }
            } receiveValue: { [weak self] resp in
                guard let self else { return }
                self.harvestPreviewData = resp.data
            }
            .store(in: &cancellables)
    }

    //MARK: Post Harvest Profit
    func postHarvestProfits(onSuccess: (() -> Void)? = nil) {
        // Çift-submit kapısı — Confirm spam'i sunucuya çifte harvest atabiliyordu.
        guard !isPostHarvestProfit else { return }
        isPostHarvestProfit = true
        postHarvestProfitError = nil

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                PositionsService.shared.harvestProfits(bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isPostHarvestProfit = false
                self.postHarvestProfitError = nil
                switch completion {
                case .finished:
                    NotificationCenter.default.post(name: .gameActionPerformed, object: nil)
                    onSuccess?()
                case .failure(let error):
                    let appError = ErrorMapper.toAppError(error)
                    self.postHarvestProfitError = appError.localizedMessage
                }
            } receiveValue: { _ in
                //
            }
            .store(in: &cancellables)
    }

    // MARK: - PnL Updates (real-time)
    func applyPnL(update: PnlUpdate) {
        let pnlString = NSDecimalNumber(decimal: update.pnl).stringValue

        // Check OPEN positions
        if let i = openPositions.firstIndex(where: {
            $0.id == update.positionId
        }) {
            var p = openPositions[i]
            p.pnlUsd = pnlString
            // X165 (K3): yaş yayının fiyat anından; an yoksa (CH_13 eski biçim) yaş iddia edilmez.
            p.pnlAsOf = update.asOf
            openPositions[i] = p
            canliPnl[update.positionId] = (pnlString, Date().timeIntervalSince1970, update.asOf)
            // X165: üst bar uPnL'inin kaynağı da yayındır (SK_1 satırı istemcide hesaplanmaz; 455).
            let totalPnl = openPositions.reduce(0.0) { $0 + (Double($1.pnlUsd) ?? 0) }
            NotificationCenter.default.post(
                name: .uPnlUpdated,
                object: nil,
                userInfo: Self.uPnlBilgisi(totalPnl, openPositions)
            )
        }
    }

    // MARK: - Private Helpers
    private func setLoading(_ loading: Bool, for status: String) {
        switch status {
        case "OPEN": isLoadingOpen = loading
        case "CLOSED": isLoadingClosed = loading
        default: break
        }
    }

    private func setPositions(_ positions: [Position], for status: String) {
        switch status {
        case "OPEN":
            // 2026-05-11 — Auto-close detection diff.
            // Kaybolan ID'ler liquidation/TPSL ile kapanmış olabilir;
            // manual close zaten `.positionClosed` post ediyor (USER reason).
            // Burada sadece USER OLMAYAN closeReason'ları detect edip post.
            let newIds = Set(positions.map { $0.id })
            let removedIds = lastKnownOpenIds.subtracting(newIds)
            lastKnownOpenIds = newIds
            // X159: yanıt (30 sn önbellek olabilir) taze canlı PnL'i ezmez; canlı susunca yanıt yedek.
            canliPnl = canliPnl.filter { newIds.contains($0.key) }
            let simdi = Date().timeIntervalSince1970
            openPositions = positions.map { pos in
                var p = pos
                let c = canliPnl[pos.id]
                p.pnlUsd = CanliOncelik.secim(yanit: pos.pnlUsd, canli: c?.pnl, canliAn: c?.an, simdi: simdi)
                // X165: yaş, seçilen değerin yaşıdır (canlı kaldıysa yayının anı, yanıt yazdıysa `pnlAsOf`).
                p.pnlAsOf = CanliOncelik.secim(yanit: pos.pnlAsOf, canli: c.map { $0.asOf }, canliAn: c?.an, simdi: simdi)
                return p
            }
            if !removedIds.isEmpty {
                handleAutoClosedPositions(ids: removedIds)
            }
        case "CLOSED":
            closedPositions = positions
        default: break
        }
    }

    /// 2026-05-11 — Liquidation/TPSL event bridge.
    /// CLOSED listesinde eşleşen pozisyonlar için `.positionClosed`
    /// Notification post eder; USER manual close akışı kendi başına post
    /// ettiği için bunlar atlanır (dedup). closedPositions cache geriden
    /// gelirse sessiz skip (sonraki tick'te yakalar).
    private func handleAutoClosedPositions(ids: Set<String>) {
        for id in ids {
            guard let pos = closedPositions.first(where: { $0.id == id }) else {
                continue  // CLOSED cache henüz yetişmedi; sonraki refresh tick'inde yakalar
            }
            let reason = (pos.closeReason ?? "USER").buyukHarf(.kod)
            // USER/MANUAL → manual close akışı zaten post etti, skip (çift overlay yok)
            guard reason != "USER", reason != "MANUAL" else { continue }
            let pnl = Double(pos.pnlUsd) ?? 0
            let pct = pnlPercent(pnlUsd: pos.pnlUsd, marginUsd: pos.marginUsd)
            NotificationCenter.default.post(
                name: .positionClosed,
                object: PnLClosePayload(
                    pnlUsd: pnl,
                    pnlPercent: pct,
                    symbol: pos.symbol,
                    side: pos.side,
                    closeReason: reason,
                    positionId: pos.id   // WS detail ile çift pop'u dedup eder
                )
            )
        }
    }

    private func appendPositions(_ positions: [Position], for status: String) {
        switch status {
        case "OPEN": openPositions.append(contentsOf: positions)
        case "CLOSED": closedPositions.append(contentsOf: positions)
        default: break
        }
    }

    private func getCursor(for status: String) -> String? {
        switch status {
        case "OPEN": return openCursor
        case "CLOSED": return closedCursor
        default: return nil
        }
    }

    private func setCursor(_ cursor: String?, for status: String) {
        switch status {
        case "OPEN": openCursor = cursor
        case "CLOSED": closedCursor = cursor
        default: break
        }
    }

    private func getCanLoadMore(for status: String) -> Bool {
        switch status {
        case "OPEN": return canLoadMoreOpen
        case "CLOSED": return canLoadMoreClosed
        default: return false
        }
    }

    private func setCanLoadMore(_ canLoad: Bool, for status: String) {
        switch status {
        case "OPEN": canLoadMoreOpen = canLoad
        case "CLOSED": canLoadMoreClosed = canLoad
        default: break
        }
    }

    private func getSeenIds(for status: String) -> Set<String> {
        switch status {
        case "OPEN": return seenOpenIds
        case "CLOSED": return seenClosedIds
        default: return Set()
        }
    }

    private func addSeenId(_ id: String, for status: String) {
        switch status {
        case "OPEN": seenOpenIds.insert(id)
        case "CLOSED": seenClosedIds.insert(id)
        default: break
        }
    }

    private func setSeenIds(_ ids: Set<String>, for status: String) {
        switch status {
        case "OPEN": seenOpenIds = ids
        case "CLOSED": seenClosedIds = ids
        default: break
        }
    }

    private func clearSeenIds(for status: String) {
        switch status {
        case "OPEN": seenOpenIds.removeAll()
        case "CLOSED": seenClosedIds.removeAll()
        default: break
        }
    }

    // MARK: - Lifecycle
    nonisolated func cancelAllRequests() {
        Task { @MainActor [weak self] in
            self?.cancellables.forEach { $0.cancel() }
            self?.cancellables.removeAll()
        }
    }

    deinit {
        cancelAllRequests()
    }
}

extension PositionsViewModel {
    var openSignalPositions: [Position] {
        openPositions.filter { $0.source == "SIGNAL" }
    }
}
