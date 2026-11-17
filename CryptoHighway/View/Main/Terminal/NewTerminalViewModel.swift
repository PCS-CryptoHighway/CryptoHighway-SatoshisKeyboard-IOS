//
//  NewTerminalViewModel.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 28.01.2026.
//

import Combine
import QuartzCore
import SwiftUI

@MainActor
class NewTerminalViewModel: ObservableObject {
    // MARK: - UI States
    /// 2026-05-03 — User direktifi: BUY action sırasında Limit kilitli olur,
    /// Market zorunlu; SELL action sırasında Market kilitli olur, Limit zorunlu.
    /// (Plan §28 semantic korunur: BUY=Market, SELL=Limit. Yeni: kilit visual
    /// + auto-sync — kullanıcı manuel order-type değiştiremez.)
    /// Default: BUY=true → Market=true (isLimitMode=false).
    @Published var isLimitMode: Bool = false
    @Published var numpadValue: String = "0"
    @Published var limitPriceText: String? = nil
    @Published var limitExpiresAt: String? = nil
    @Published var isTrading: Bool = false

    // Sheet States
    @Published var showSelectPairSheet: Bool = false
    @Published var showPriceSheet: Bool = false
    @Published var showSuccessSheet: Bool = false
    @Published var showErrorSheet: Bool = false
    @Published var errorText: String = ""

    // Logic States
    @Published var isBuyMode: Bool = true {
        didSet {
            // Order type kilit mantığı: BUY → Market, SELL → Limit.
            // (sadece market buy + sadece limit sell — Plan §28 semantic.)
            isLimitMode = !isBuyMode
        }
    }
    @Published var selectedPair: PairData?
    @Published var quoteUserItem: UserItem?
    @Published var baseUserItem: UserItem?
    /// Tek eşya ucu bu çift için YANITLADI mı (okunamaz rolü, 2026-10-08).
    /// `nil` eşya iki ayrı şeydir: uç cevap verdi, satır yok (gerçek 0) ya da
    /// uç okunamadı (bilinmiyor). Ayrım bu bayraklarda; kart okunamayana "—"
    /// basar (StreakHub `okunanSeri` emsali). Nöbet: `okunamaz_sifir_guard` O8.
    @Published var quoteOkundu = false
    @Published var baseOkundu = false

    /// Kartın gösterdiği eşya adedi — okunmadıysa `nil`.
    var baseAdedi: Int? { Self.adet(baseUserItem, okundu: baseOkundu) }
    var quoteAdedi: Int? { Self.adet(quoteUserItem, okundu: quoteOkundu) }

    static func adet(_ esya: UserItem?, okundu: Bool) -> Int? {
        guard okundu else { return nil }
        guard let esya else { return 0 }  // uç YANITLADI, satır yok = gerçek 0
        return esya.availableQuantity
    }
    @Published var lastTimerTriggerDate: Date = Date()

    var cancellables = Set<AnyCancellable>()
    private var timerCancellable: AnyCancellable?

    // MARK: - Initialization & Timer
    init() {
        // ── YAYIN İZİ (2026-09-13) ──────────────────────────────────────
        // Takılmanın adresini bir EKRAN genişliğinden bir YAYINCI
        // genişliğine indirir. Prod ölçümü: takılmanın %78'i `tab.main·diger`
        // adlı İSİMSİZ kovada; isimsiz kova adres değil ALARMDIR.
        // Maliyet: tek `CFTimeInterval` yazımı (sözlük/kilit/ayırma yok).
        // Gerekçenin tamamı `Extensions&Enums/YayinIzi.swift` başlığında.
        objectWillChange
            .sink { YayinIzi.terminalVM = CACurrentMediaTime() }
            .store(in: &cancellables)
        // init'te timer başlatmıyoruz, view onAppear'da başlatacak
    }

    func startTimer() {
        stopTimer() // Önce varsa durdur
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

    // View'den tetiklenecek refresh aksiyonu (MarketplaceVM'e erişim View üzerinden sağlanacaksa callback kullanılabilir veya dependency injection yapılabilir)
    var onRefresh: (() -> Void)?

    private func refreshDataTriggered() {
        onRefresh?()
    }

    // MARK: - Calculation Logic

    func calculateMaxNumpadValue(
        snapshot: PairSnapshotData?,
        wallet: UserWallet?
    ) -> Int {
        guard let snapshot = snapshot else { return 0 }

        if isBuyMode {
            if isLimitMode {
                // Limit Order Buy Logic
                guard let pair = selectedPair else { return 0 }
                let price =
                    Double(snapshot.lastPrice ?? "0") ?? Double(pair.lastPrice ?? "0")
                    ?? 0
                if price <= 0 { return max(0, snapshot.availableForSale) }

                // 🔴 SESSİZ KAYIP (2026-09-09) — burada ham `== "USD"` vardı.
                // Sunucu 2026-04-11'den beri `"P1X"` gönderiyor ⇒ koşul ASLA
                // tutmuyordu ve P1X çiftinde `quoteUserItem` de hiç dolmuyor
                // (`quoteItemId` null). quoteBalance = 0 → affordable = 0 →
                // MAX/%75/%50 SIFIR, üstelik `clampNumpad` oyuncunun YAZDIĞI
                // miktarı sessizce 0'a eziyordu. Sebep burasıydı; clamp
                // yalnızca sonucu taşıyordu — eşiğe DOKUNULMADI.
                let quoteBalance: Double = {
                    if P1XSymbol.isSoftCurrency(pair.quoteAsset) {
                        return Double(wallet?.usdBalance ?? "0") ?? 0
                    } else {
                        return Double(quoteUserItem?.availableQuantity ?? 0)
                    }
                }()

                // 33-delta ŞE1: çıplak `Int(Double)` dev bakiye / küçük fiyatta tuzak; üst sınır kesin sınıra kırpılır.
                let affordableByWallet = SKTusTakimiGirdisi.tavanliTam(quoteBalance / price)
                return max(
                    0,
                    min(snapshot.availableForSale, affordableByWallet)
                )
            } else {
                // Merchant Buy Logic
                return max(0, snapshot.availableForSale)
            }
        } else {
            // Sell Logic
            let userBase = baseUserItem?.availableQuantity ?? 0
            return max(0, min(userBase, snapshot.availableForBuy))
        }
    }

    func clampNumpad(snapshot: PairSnapshotData?, wallet: UserWallet?) {
        // GERÇEK fix (görsel tur 2) — BİLİNMEYEN max'a karşı clamp YOK:
        // snapshot nil ya da seçili pair'e ait değilken max 0 hesaplanıyor ve
        // kullanıcının yazdığı miktar sessizce "0"a eziliyordu (input dolu +
        // önizleme 0 + Buy aktif). Bilinmeyen ≠ sıfır. Gerçek sınırlama geçerli
        // snapshot'la aynen sürer; submit-anı validasyonu (executeInstantTrade
        // guard'ları) zaten ayrıca korur. Mantık değişmedi — yalnız tetik.
        guard let snapshot, snapshot.tradePairId == selectedPair?.id else {
            return
        }
        let maxVal = calculateMaxNumpadValue(snapshot: snapshot, wallet: wallet)
        let current = Int(numpadValue) ?? 0
        let clamped = min(max(current, 0), maxVal)

        if clamped != current {
            numpadValue = String(clamped)
        }
    }

    // MARK: - Helper Logic

    func reset() {
        numpadValue = "0"
        baseUserItem = nil
        quoteUserItem = nil
        baseOkundu = false
        quoteOkundu = false
        limitPriceText = nil
        limitExpiresAt = nil
    }

    /// PriceSheet açıldığında varsayılan fiyatı hesaplar
    func getInitialPriceForLimit(snapshot: PairSnapshotData?) -> String {
        if let override = limitPriceText {
            return override
        } else if let snapshot = snapshot,
            let pair = selectedPair,
            snapshot.tradePairId == pair.id
        {
            return snapshot.lastPrice ?? "0"
        } else {
            return selectedPair?.lastPrice ?? "0"
        }
    }

    // MARK: - Actions

    func handlePairSelection(_ pair: PairData) {
        selectedPair = pair
        saveSelectedPairId(pair.id)
        reset()
        showSelectPairSheet = false
    }

    func validateAndExecuteTrade(
        marketplaceVM: MarketPlaceViewModel,
        userVM: UserViewModel,
        onSuccess: @escaping () -> Void
    ) {
        guard !isTrading else { return }
        isTrading = true
        if isLimitMode {
            createLimitOrder(marketplaceVM: marketplaceVM, userVM: userVM)
        } else {
            executeInstantTrade(
                marketplaceVM: marketplaceVM,
                userVM: userVM,
                onSuccess: onSuccess
            )
        }
    }

    /// İŞLEV #1 — guard düşüşleri konuşur: hafif haptik + toast (üç-duyu
    /// error seremonisi DEĞİL; azar değil, yol gösterme — integrity dili).
    /// Toast global host'ta render edilir (MainTabView .showInAppToast).
    private func postTradeGuardToast(title: String, message: String) {
        HapticManager.fire(.warning)
        NotificationCenter.default.post(
            name: .showInAppToast,
            object: nil,
            userInfo: [
                "title": title,
                "message": message,
                "icon": "scalemass.fill",
                "color": Color.statusRehberHex,
            ]
        )
    }

    private func executeInstantTrade(
        marketplaceVM: MarketPlaceViewModel,
        userVM: UserViewModel,
        onSuccess: @escaping () -> Void
    ) {
        guard let qty = Int(numpadValue), qty > 0,
            let pair = selectedPair,
            let snapshot = marketplaceVM.pairSnapshot,
            // Denetim fix (build 207) — STALE-SNAPSHOT guard: pair değişiminde
            // eski snapshot'la YANLIŞ pair'e trade atılabiliyordu; snapshot,
            // seçili pair'e ait değilse işlem reddedilir (yeni fetch bekler).
            snapshot.tradePairId == pair.id
        else {
            // İŞLEV #1 — sessiz no-op yasak: buy sesi çalıp hiçlik dönmesi
            // güven kırar. Kullanıcı-hatası ağır error-sheet değil, dürüst
            // toast + self-heal (gerçek server hataları handleError'da kalır).
            if (Int(numpadValue) ?? 0) <= 0 {
                postTradeGuardToast(
                    title: AppLocale.t("terminal.err.amount.title"),
                    message: AppLocale.t("terminal.err.amount.body")
                )
            } else {
                postTradeGuardToast(
                    title: AppLocale.t("terminal.err.price.title"),
                    message: AppLocale.t("terminal.err.price.body")
                )
                if let pair = selectedPair {
                    marketplaceVM.getPairSnapshot(pairId: pair.id)
                }
            }
            isTrading = false
            return
        }
        // GERÇEK GÖNDERİM ANI — tüm kapılar geçti, istek çıkıyor.
        // (Olay dokunmada değil BURADA: reddedilen tap gönderim değildir.)
        AnalyticsManager.shared.track(
            "trade_submit", props: ["surface": "terminal", "kind": "market"]
        )
        let tradePairId = snapshot.tradePairId

        let completion = {
            // KALICI-KİLİT fix — reset getUserWallet onSuccess'ine gömülüydü;
            // cüzdan fetch'i düşerse buton sonsuza kilitli kalıyordu. Kilit
            // trade cevabı işlendiği anda çözülür; yenilemeler aynen sürer.
            self.isTrading = false
            userVM.getUserWallet(forceRefresh: true) {
                userVM.getUserItems(forceRefresh: true)
                self.showSuccessSheet = true
                marketplaceVM.getPairs()
                onSuccess()  // View tarafında quote yenileme vb.
            }
        }

        if isBuyMode {
            marketplaceVM.buyAnItem(
                tradePairId: tradePairId,
                quantity: qty,
                onSuccess: completion
            )
        } else {
            marketplaceVM.sellAnItem(
                tradePairId: tradePairId,
                quantity: qty,
                onSuccess: completion
            )
        }
    }

    private func createLimitOrder(
        marketplaceVM: MarketPlaceViewModel,
        userVM: UserViewModel
    ) {
        guard let pair = selectedPair else {
            // İŞLEV #1 — pair yokken sessiz dönüş yerine yol gösterme.
            postTradeGuardToast(
                title: AppLocale.t("terminal.err.pair.title"),
                message: AppLocale.t("terminal.err.pair.body")
            )
            isTrading = false
            return
        }

        let side = isBuyMode ? "BUY" : "SELL"
        let price =
            limitPriceText
            ?? (marketplaceVM.pairSnapshot?.tradePairId == pair.id
                ? marketplaceVM.pairSnapshot?.lastPrice : nil)
            ?? pair.lastPrice

        guard let price, !price.isEmpty, let qty = Int(numpadValue), qty > 0
        else {
            // İŞLEV #1 — limit guard'ları da konuşur (qty=0 / fiyat boş ayrımı).
            if (Int(numpadValue) ?? 0) <= 0 {
                postTradeGuardToast(
                    title: AppLocale.t("terminal.err.amount.title"),
                    message: AppLocale.t("terminal.err.amount.body")
                )
            } else {
                postTradeGuardToast(
                    title: AppLocale.t("terminal.err.limit.title"),
                    message: AppLocale.t("terminal.err.limit.body")
                )
            }
            isTrading = false
            return
        }

        // GERÇEK GÖNDERİM ANI (limit dalı) — market dalıyla AYNI sözleşme.
        // `kind` ayrımı taşınıyor ki huni market/limit karışımını çözebilsin.
        AnalyticsManager.shared.track(
            "trade_submit", props: ["surface": "terminal", "kind": "limit"]
        )
        let expiresAt = limitExpiresAt ?? "2099-12-31T23:59:59Z"

        marketplaceVM.createOrder(
            tradePairId: pair.id,
            side: side,
            type: "LIMIT",
            price: price,
            quantity: qty,
            expiresAt: expiresAt
        ) {
            // Kanonik $+5 dili — "Order created" modal sheet yerine merkez pop
            // (auto-dismiss; obje yok, pür onay). Reset'ler korunur.
            NotificationCenter.default.post(
                name: .realizePop,
                object: RealizePayload(
                    heroText: AppLocale.t("trade.order.created"),
                    subtitle: AppLocale.t("trade.limit.standing"),
                    magnitude: .medium,
                    tone: .gain,
                    sound: .confirm
                )
            )
            userVM.getUserWallet(forceRefresh: true)
            userVM.getUserItems(forceRefresh: true)
            self.numpadValue = "0"
            self.limitPriceText = nil
            marketplaceVM.getPairSnapshot(pairId: pair.id)
            self.isTrading = false
        }
    }

    // MARK: - Persistence

    private let lastSelectedPairKey = "LastSelectedPairId"

    private func saveSelectedPairId(_ id: String) {
        UserDefaults.standard.set(id, forKey: lastSelectedPairKey)
    }

    func restoreLastSelectedPair(availablePairs: [PairData]) -> PairData? {
        guard
            let savedId = UserDefaults.standard.string(
                forKey: lastSelectedPairKey
            )
        else {
            return nil
        }
        return availablePairs.first { $0.id == savedId }
    }
    
    func calculatePriceInfo(
        pairSnapShot: PairSnapshotData?,
        marketQuote: MarketQuoteData?
    ) -> PriceInfoDisplayData {
        guard let pair = self.selectedPair else {
            return PriceInfoDisplayData(rate: "-", impact: "-", minReceived: "-")
        }
        
        let baseName = pair.baseItemName
        // PARA İŞARETİ (P1XSymbol.swift) — rate/minReceived satırlarının BİRİMİ.
        // "1 CHAOS BLADE = 12,000 USD" yanlış birim söylüyordu; hesap aynı.
        // Karşılaştırma ham `== "USD"` idi: bugün KAZA ESERİ doğru sonuç
        // veriyordu (false → `quoteItemName` zaten 'P1X' geliyor). Ölü ama
        // yanlış bir mandal, ilk şema değişiminde sessizce yanlışa döner.
        // dalga-8 (h.34): yumuşak para kotası sanal $ (÷100, "$12.34"); ITEM
        // kotası adet + adı. Sayı ve birim tek yerden (`kotaTutari`).
        let kotaDolar = P1XSymbol.isSoftCurrency(pair.quoteAsset)
        let quoteName = pair.quoteItemName ?? pair.quoteAsset
        let kotaTutari = { (ham: String) -> String in
            kotaDolar ? P1XSymbol.dolar(ham, dil: AppLocale.paraDili) : "\(formattedPrice(ham, dil: AppLocale.paraDili)) \(quoteName)"
        }

        let priceString = pairSnapShot?.lastPrice ?? pair.lastPrice ?? "0"

        let rateText = "1 \(baseName) = \(kotaTutari(priceString))"
        
        var impactText = SKSayi.yuzde(0, dil: AppLocale.paraDili, hane: 2)   // EN 0.00% · TR %0,00
        
        if let lastPriceStr = pairSnapShot?.lastPrice ?? pair.lastPrice,
           let lastPrice = Double(lastPriceStr),
           lastPrice > 0,
           let totalStr = marketQuote?.estimatedTotal,
           let totalAmount = Double(totalStr),
           let quantity = Int(self.numpadValue),
           quantity > 0 {
            let effectivePrice = totalAmount / Double(quantity)
            let diffPercent = ((effectivePrice - lastPrice) / lastPrice) * 100
            
            if abs(diffPercent) > 0.001 {
                impactText = SKSayi.yuzde(diffPercent, dil: AppLocale.paraDili, hane: 2)   // EN +0.12% · TR +%0,12
            }
        }
        
        let totalVal = marketQuote?.estimatedTotal ?? "0"
        let minReceivedText = kotaTutari(totalVal)
        
        return PriceInfoDisplayData(rate: rateText, impact: impactText, minReceived: minReceivedText)
    }
}
