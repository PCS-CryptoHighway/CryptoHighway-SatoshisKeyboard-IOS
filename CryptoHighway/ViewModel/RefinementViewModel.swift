//
//  RefinementViewModel.swift
//  CryptoHighway
//
//  Quantum Forge state management
//

import Foundation
import Combine

@MainActor
final class RefinementViewModel: ObservableObject {

    // MARK: - Item Selection

    @Published var refinableItems: [UserItem] = []

    /// KARAR 105 (Blok 306): Refine Master'ın oyuncuya yazılan adı sunucu
    /// kataloğundan (envanterdeki satırın `name`'i); yoksa kod olduğu gibi.
    /// Forge durum satırı eskiden sabit bitişik "RefineMaster" yazıyordu.
    var refineMasterAdi: String {
        EsyaAdi.goster(refinableItems.first { $0.itemCode == "REFINE_MASTER" }?.name, kod: "REFINE_MASTER")
    }
    @Published var selectedItem: UserItem? = nil
    @Published var preview: RefinementPreviewResponse? = nil

    // MARK: - Sacrifice

    @Published var sacrificeCandidates: [UserItem] = []
    @Published var selectedSacrifice: UserItem? = nil
    @Published var useCopyScroll: Bool = false

    // MARK: - Scrolls

    @Published var copyScrollCount: Int = 0
    @Published var boostScrollCount: Int = 0
    @Published var boostScrollsUsed: Int = 0

    // MARK: - RefineMaster

    @Published var hasRefineMaster: Bool = false
    @Published var refineMasterLevel: Int = 0
    @Published var refineMasterRequired: Int = 0
    @Published var refineMasterSufficient: Bool = false

    // MARK: - UI State

    @Published var isLoading: Bool = false
    @Published var isForging: Bool = false
    @Published var forgeResult: RefinementResultResponse? = nil
    @Published var errorMessage: String? = nil

    // MARK: - Computed

    var effectiveChance: Double {
        guard let preview else { return 0 }
        var chance = preview.baseChance
        // Equal level bonus
        if let sacrifice = selectedSacrifice, let item = selectedItem,
           sacrifice.level == item.level {
            chance += 50.0
        }
        // Boost scrolls
        chance += Double(boostScrollsUsed) * 5.0
        return min(chance, 100.0)
    }

    var hasEqualLevelBonus: Bool {
        guard let sacrifice = selectedSacrifice, let item = selectedItem else { return false }
        return sacrifice.level == item.level
    }

    /// Primal Ancient (level 11010) is the MAX tier — backend rejects with
    /// `ALREADY_MAX_LEVEL`. iOS guards UI side too so the player sees a
    /// "MAX" badge instead of attempting an inevitable failure.
    var isAtMaxLevel: Bool {
        guard let item = selectedItem else { return false }
        return item.level >= TierConstants.ancientMax
    }

    var canForge: Bool {
        guard preview != nil, !isForging else { return false }
        // Primal Ancient block — no further refinement possible.
        if isAtMaxLevel { return false }
        // Need sacrifice OR copy scroll AND RefineMaster gate satisfied.
        // Backend reject (RefineMaster eksik) önceden synthetic forgeResult
        // ile fail-animation tetikliyordu (commit cb91815 öncesi); artık
        // butonu disable edip user'a "RefineMaster +N required" hint'i UI
        // tarafında veriyoruz.
        guard refineMasterSufficient || isRefineMasterExempt else { return false }
        if useCopyScroll {
            return copyScrollCount > 0
        }
        return selectedSacrifice != nil
    }

    var isCopyScrollAllowed: Bool {
        preview?.copyScrollAllowed ?? false
    }

    var isRefineMasterExempt: Bool {
        selectedItem?.itemCode == "REFINE_MASTER"
    }

    // MARK: - Private

    private var cancellables = Set<AnyCancellable>()

    // MARK: - Load Refinable Items

    /// Refineable item codes — mirrors backend ITEM_BLUEPRINTS keys
    /// (`refinement.service.ts` step 1 reject if itemCode not here).
    /// Hardcoded so the iOS client can filter correctly even when the
    /// new `/refinement/refinable-items` backend endpoint is not yet
    /// deployed (deploy lag fallback). Update both files together when
    /// the blueprint set changes.
    private static let refinableItemCodes: Set<String> = [
        "ULTIMATE_MASTER",
        "APS_MASTER",
        "OMEGATSU_MASTER",
        "FIRE_MASTER",
        "ATACK_MASTER",
        "REFINE_MASTER",
        "KEYBOARD",
    ]

    func loadRefinableItems() {
        guard let userId = FirebaseAuthService.shared.currentUser?.uid else { return }
        isLoading = true

        // Try backend GET /refinement/refinable-items; on any failure fall
        // back to the user's full inventory filtered by the hardcoded
        // refinableItemCodes set so the page works even before the new
        // endpoint is deployed.
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token -> AnyPublisher<[UserItem], Error> in
                RefinementService.shared.getRefinableItems(userId: userId, bearerToken: token)
                    .map { $0.data }
                    .mapError { $0 as Error }
                    .catch { _ -> AnyPublisher<[UserItem], Error> in
                        UserService.shared.getUserItems(userId: userId, bearerToken: token, limit: 100)
                            .map { response in
                                response.data.filter { item in
                                    Self.refinableItemCodes.contains(item.itemCode)
                                    && item.availableQuantity > 0
                                }
                            }
                            .mapError { $0 as Error }
                            .eraseToAnyPublisher()
                    }
                    .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure(let error) = completion {
                    self?.errorMessage = ErrorMapper.toAppError(error).localizedMessage
                }
            } receiveValue: { [weak self] items in
                self?.refinableItems = items
            }
            .store(in: &cancellables)
    }

    // MARK: - Select Item & Load Preview

    func selectItem(_ item: UserItem) {
        selectedItem = item
        selectedSacrifice = nil
        useCopyScroll = false
        boostScrollsUsed = 0
        forgeResult = nil
        errorMessage = nil
        loadPreview(userItemId: item.id)
        loadSacrificeCandidates(userItemId: item.id)
        loadScrollInventory()
        loadRefineMasterCheck(userItemId: item.id)
    }

    private func loadPreview(userItemId: String) {
        isLoading = true

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                RefinementService.shared.getPreview(userItemId: userItemId, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure = completion {
                    // Fallback: generate preview from backend formulas
                    self?.generateLocalPreview()
                }
            } receiveValue: { [weak self] response in
                self?.preview = response
                self?.refineMasterRequired = response.refineFireRequired
            }
            .store(in: &cancellables)
    }

    /// Generate a local preview using backend-matching formulas
    private func generateLocalPreview() {
        guard let item = selectedItem else { return }
        let currentLevel = item.level
        let nextLevel = currentLevel + 1
        let currentInfo = TierDisplayInfo.from(internalLevel: currentLevel)
        let nextInfo = TierDisplayInfo.from(internalLevel: nextLevel)
        let targetLevel = nextLevel

        // P1X Cost: targetLevel × 1,000,000,000
        let p1xCost = Double(targetLevel) * 1_000_000_000

        // GOLD Cost: targetLevel
        let goldCost = targetLevel

        // 🔴 SUNUCUYA BİREBİR HİZALANDI (2026-08-21, envanter [141]).
        //
        // Bu blok "matches backend" diyordu ama DÖRT NOKTADA sapıyordu ve
        // sapmaların üçü oyuncuya YANLIŞ MALİYET gösteriyordu:
        //
        //  (a) `distFromParagon` +1 fazla sayılıyordu. Sunucu
        //      (`refinement.service.ts` `calcBaseChance`):
        //          dist = level - STANDARD_MAX ; dist <= 0 → 99
        //      İstemci `- standardMax + 1` diyordu → level 11'de istemci
        //      98,9252 gösterirken sunucu 99,0 uyguluyordu. Her seviyede
        //      0,0748 puanlık sabit sapma.
        //  (b) `copyScrollAllowed` — sunucu: `isStandard && !isTransitionToParagon`
        //      (`isTransitionToParagon = currentLevel === 9`). İstemci yalnız
        //      `< standardMax` diyordu → **+9→+10 geçişinde oyuncu "Copy
        //      Scroll kullanabilirsin" görüyor, sunucu REDDEDİYORDU.**
        //  (c) `requiresSacrifice` — sunucu KOŞULSUZ `true`. İstemci
        //      `>= standardMax` diyordu → Standard seviyede oyuncu "feda
        //      gerekmez" görüyor, sunucu feda istiyordu.
        //  (d) `refineFireRequired` — sunucu KOŞULSUZ `currentLevel`.
        //      İstemci Ancient altında `0` diyordu.
        //
        // ⚠ Bu gövde bir FALLBACK'tir: yalnız `/refinement/preview` isteği
        // DÜŞTÜĞÜNDE çalışır. Ama düştüğünde oyuncu bu sayılara bakarak
        // karar veriyor — "nadiren görünür" bir yalan yine yalandır.
        //
        // ⚠ Sabitler iki tarafta da eşit ve bu nöbetle çivili:
        //   standardMax 10 ↔ STANDARD_MAX 10 · paragonMax 1010 ↔ PARAGON_MAX 1010
        let baseChance: Double = {
            if currentLevel < TierConstants.standardMax {
                return 100.0
            }
            let distFromParagon = currentLevel - TierConstants.standardMax
            if distFromParagon <= 0 {
                return 99.0
            }
            return max(99.0 - Double(distFromParagon - 1) * 0.0748, 25.0)
        }()

        let isStandard = currentLevel < TierConstants.standardMax
        // +9 → +10 geçişi: Standard'ın son adımı ama Copy Scroll KABUL EDİLMEZ.
        let isTransitionToParagon = currentLevel == TierConstants.standardMax - 1
        // Sunucu koşulsuz feda ister — istemci de öyle söyler.
        let requiresSacrifice = true
        let copyScrollAllowed = isStandard && !isTransitionToParagon
        let refineFireRequired = currentLevel

        let preview = RefinementPreviewResponse(
            currentLevel: currentLevel,
            nextLevel: nextLevel,
            currentTier: currentInfo.tier.rawValue,
            nextTier: nextInfo.tier.rawValue,
            currentDisplayLevel: currentInfo.displayLevel ?? 0,
            nextDisplayLevel: nextInfo.displayLevel ?? 0,
            baseChance: baseChance,
            p1xCost: p1xCost,
            goldCost: goldCost,
            requiresSacrifice: requiresSacrifice,
            copyScrollAllowed: copyScrollAllowed,
            refineFireRequired: refineFireRequired,
            minSacrificeLevel: currentLevel,
            minSacrificeTier: currentInfo.tier.rawValue
        )

        self.preview = preview
        self.refineMasterRequired = refineFireRequired
    }

    // MARK: - Load Sacrifice Candidates

    /// Backend rule mirror (refinement.service.ts getSacrificeCandidates):
    ///   Standard target → only items at the EXACT same level
    ///   Paragon/Ancient/Primal → items at tier-floor (+0) OR same level
    /// Equal-level sacrifice grants a +50% bonus, tier-floor doesn't.
    /// Eski fallback `level <= target.level` her şeyi gösteriyordu →
    /// user Ancient +1 hedefliyorken Standard +4 / Paragon +0 / Standard
    /// +0 picker'da çıkıyordu, hepsi backend reject olur, dead UX.
    private static func tierFloorLevel(for level: Int) -> Int {
        if level < TierConstants.standardMax { return level }              // Standard: same level
        if level < TierConstants.paragonMax  { return TierConstants.standardMax }  // Paragon → 10
        if level < TierConstants.ancientMax  { return TierConstants.paragonMax }   // Ancient → 1010
        return TierConstants.ancientMax                                     // Primal → 11010
    }

    private static func acceptableSacrificeLevels(for targetLevel: Int) -> Set<Int> {
        let floor = tierFloorLevel(for: targetLevel)
        if targetLevel < TierConstants.standardMax {
            return [targetLevel]                  // Standard: exact match only
        }
        if floor == targetLevel {
            return [targetLevel]                  // Already on the floor (e.g. Paragon +0)
        }
        return [floor, targetLevel]               // Floor (no bonus) OR same level (+50%)
    }

    private func loadSacrificeCandidates(userItemId: String) {
        guard let userId = FirebaseAuthService.shared.currentUser?.uid else { return }

        // Try backend GET /refinement/sacrifice-candidates/:userItemId
        // (correct rules: Standard exact level / Paragon+ tier-floor or
        // same level). On failure fall back to filtering user's inventory
        // by matching itemCode + the SAME acceptable-level set the backend
        // uses. Picker artık sadece backend'in kabul edeceği seviyeleri
        // gösteriyor.
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { [weak self] token -> AnyPublisher<[UserItem], Error> in
                let target = self?.selectedItem
                return RefinementService.shared.getSacrificeCandidates(userItemId: userItemId, bearerToken: token)
                    .map { $0.data }
                    .mapError { $0 as Error }
                    .catch { _ -> AnyPublisher<[UserItem], Error> in
                        UserService.shared.getUserItems(userId: userId, bearerToken: token, limit: 100)
                            .map { response in
                                guard let target else { return [] }
                                let acceptable = Self.acceptableSacrificeLevels(for: target.level)
                                return response.data.filter { item in
                                    guard item.itemCode == target.itemCode,
                                          item.availableQuantity > 0,
                                          acceptable.contains(item.level) else { return false }
                                    // Same-stack only valid when quantity >= 2
                                    // (one burns as sacrifice, one stays as target).
                                    if item.id == userItemId {
                                        return item.availableQuantity >= 2
                                    }
                                    return true
                                }
                                // Same level (equal-bonus) önce, sonra tier-floor
                                .sorted { ($0.level == target.level ? 0 : 1) < ($1.level == target.level ? 0 : 1) }
                            }
                            .mapError { $0 as Error }
                            .eraseToAnyPublisher()
                    }
                    .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { _ in } receiveValue: { [weak self] items in
                self?.sacrificeCandidates = items
            }
            .store(in: &cancellables)
    }

    // MARK: - Load Scroll Inventory

    private func loadScrollInventory() {
        guard let userId = FirebaseAuthService.shared.currentUser?.uid else { return }

        // Try backend GET /refinement/scrolls (exact itemCode lookup);
        // on failure fall back to client-side filter by exact itemCode
        // (matches backend constants) so the +/- stepper is clamped
        // correctly during the deploy gap.
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token -> AnyPublisher<ScrollInventoryResponse, Error> in
                RefinementService.shared.getScrollInventory(userId: userId, bearerToken: token)
                    .mapError { $0 as Error }
                    .catch { _ -> AnyPublisher<ScrollInventoryResponse, Error> in
                        UserService.shared.getUserItems(userId: userId, bearerToken: token, limit: 100)
                            .map { response in
                                let copy = response.data.first { $0.itemCode == "REFINEMENT_COPY_SCROLL" }?.availableQuantity ?? 0
                                let boost = response.data.first { $0.itemCode == "REFINEMENT_BOOST_SCROLL" }?.availableQuantity ?? 0
                                return ScrollInventoryResponse(copyScrolls: copy, boostScrolls: boost)
                            }
                            .mapError { $0 as Error }
                            .eraseToAnyPublisher()
                    }
                    .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { _ in } receiveValue: { [weak self] response in
                self?.copyScrollCount = response.copyScrolls
                self?.boostScrollCount = response.boostScrolls
            }
            .store(in: &cancellables)
    }

    /// Backend GET /refinement/refine-master-check/:userItemId
    /// Pre-submit gate: user'ın RefineMaster level'ı target.level >=
    /// olmalı. canForge bu check'e bağlı — Forge butonu eksiklik varsa
    /// disable, "RefineMaster +N required" hint görünür.
    private func loadRefineMasterCheck(userItemId: String) {
        guard let userId = FirebaseAuthService.shared.currentUser?.uid else { return }

        // Backend endpoint preferred; fallback computes the gate locally
        // by reading the user's RefineMaster from inventory and comparing
        // to the selected item's level. RefineMaster's own refinement is
        // exempt (matches backend refineItem step 2).
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { [weak self] token -> AnyPublisher<RefineFireCheckResponse, Error> in
                let target = self?.selectedItem
                return RefinementService.shared.getRefineMasterCheck(userItemId: userItemId, bearerToken: token)
                    .mapError { $0 as Error }
                    .catch { _ -> AnyPublisher<RefineFireCheckResponse, Error> in
                        UserService.shared.getUserItems(userId: userId, bearerToken: token, limit: 100)
                            .map { response in
                                guard let target else {
                                    return RefineFireCheckResponse(hasRefineMaster: false, refineMasterLevel: 0, requiredLevel: 0, sufficient: false)
                                }
                                if target.itemCode == "REFINE_MASTER" {
                                    return RefineFireCheckResponse(hasRefineMaster: true, refineMasterLevel: target.level, requiredLevel: 0, sufficient: true)
                                }
                                let rfm = response.data.first { $0.itemCode == "REFINE_MASTER" }
                                let rfmLevel = rfm?.level ?? 0
                                let required = target.level
                                return RefineFireCheckResponse(
                                    hasRefineMaster: rfm != nil,
                                    refineMasterLevel: rfmLevel,
                                    requiredLevel: required,
                                    sufficient: rfm != nil && rfmLevel >= required
                                )
                            }
                            .mapError { $0 as Error }
                            .eraseToAnyPublisher()
                    }
                    .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { _ in } receiveValue: { [weak self] response in
                guard let self else { return }
                self.hasRefineMaster = response.hasRefineMaster
                self.refineMasterLevel = response.refineMasterLevel
                self.refineMasterRequired = response.requiredLevel
                self.refineMasterSufficient = response.sufficient
            }
            .store(in: &cancellables)
    }

    // MARK: - Toggle Copy Scroll

    func toggleCopyScroll() {
        guard isCopyScrollAllowed else { return }
        useCopyScroll.toggle()
        if useCopyScroll {
            selectedSacrifice = nil
        }
    }

    // MARK: - Boost Scrolls +/-

    func incrementBoost() {
        guard boostScrollsUsed < 5, boostScrollsUsed < boostScrollCount else { return }
        boostScrollsUsed += 1
    }

    func decrementBoost() {
        guard boostScrollsUsed > 0 else { return }
        boostScrollsUsed -= 1
    }

    // MARK: - FORGE

    func forge() {
        guard let item = selectedItem, !isForging else { return }

        let body = RefinementRequest(
            userItemId: item.id,
            sacrificeUserItemId: useCopyScroll ? nil : selectedSacrifice?.id,
            useCopyScroll: useCopyScroll,
            boostItemCount: boostScrollsUsed
        )

        isForging = true
        forgeResult = nil
        errorMessage = nil

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                RefinementService.shared.refine(body: body, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isForging = false
                if case .failure(let error) = completion {
                    // Pre-flight reject (HTTP 4xx — insufficient gold,
                    // RefineMaster missing, sacrifice not eligible, etc.).
                    // ESKİ DAVRANIŞ: synthetic `forgeResult` with success=false
                    // → user "GUARANTEED 100%" gördüğü halde fail animation
                    // izliyordu (user complaint: "%100 yazdigi halde fail").
                    // Yeni davranış: forgeResult'ı sentetik doldurMA → fail
                    // animation tetiklenmez; errorMessage set + toast ile
                    // pre-flight reject'in gerçek sebebi user'a iletilir.
                    let appError = ErrorMapper.toAppError(error)
                    let mapped = self.mapRefinementError(appError)
                    self.errorMessage = mapped
                    NotificationCenter.default.post(
                        name: .showInAppToast,
                        object: nil,
                        userInfo: [
                            "title": AppLocale.t("errors.refinement.unavailableTitle"),
                            "message": mapped,
                            "icon": "exclamationmark.triangle.fill",
                            "color": RenkHex.hataMercan,
                        ]
                    )
                }
            } receiveValue: { [weak self] result in
                self?.forgeResult = result
                // ISKA DA BİR HARCAMADIR (2026-08-12, ADIM 2 ön koşulu).
                //
                // Tazeleme `if result.success` içindeydi. Ama ıskada da:
                // P1X + Gold alınır (`refinement.service.ts:336-362`), feda
                // item'ı TÜKETİLİR, Boost Parşömenleri YANAR. Yani başarısız
                // denemeden sonra ekran oyuncunun ARTIK SAHİP OLMADIĞI feda
                // item'ını ve parşömenleri listelemeye devam ediyordu —
                // oyuncu onları ikinci kez seçebiliyor, sunucu reddediyordu.
                //
                // Bedelin ödendiği her dalda defter yeniden okunur.
                self?.loadRefinableItems()
                NotificationCenter.default.post(name: .gameActionPerformed, object: nil)
            }
            .store(in: &cancellables)
    }

    // MARK: - Reset after animation

    func resetForgeState() {
        if let result = forgeResult, let item = selectedItem {
            // Hedef item BAŞARIDA seviye atlar, ISKADA aynı seviyede kalır —
            // ama İKİ dalda da feda item'ı ve parşömenler tükendi. Bu yüzden
            // yeniden seçim (feda adayları + parşömen envanteri + önizleme)
            // artık iki dalda da koşar; aksi hâlde oyuncu az önce yanan
            // parşömenleri hâlâ seçilebilir görüyordu (ADIM 2 ön koşulu).
            let updatedItem = refinableItems.first { $0.id == item.id }
            if let updatedItem {
                selectItem(updatedItem)
            } else if result.success {
                selectedItem = nil
                preview = nil
            }
            // Iskada item listede bulunamadıysa (yarış) seçim KORUNUR —
            // hedef hâlâ oyuncunun; sessizce silmek yanlış olurdu.
        }
        forgeResult = nil
        errorMessage = nil
        selectedSacrifice = nil
        useCopyScroll = false
        boostScrollsUsed = 0
    }

    // MARK: - Error Mapping (FAZ 8 + Plan §35 launch polish)
    // Backend artık her HttpError için explicit code dönüyor
    // (refinement.service.ts), iOS ErrorMapper backendErrorMap entries
    // ile doğru AppErrorCode + i18n key map'liyor. Bu method launch için
    // anlamlı, action-oriented copy üretir — generic "An unknown error
    // occurred" toast'ı yerine spesifik yönlendirici mesaj.

    private func mapRefinementError(_ error: AppError) -> String {
        switch error.code {
        case .insufficientGold:
            return AppLocale.t("forge.err.gold")
        case .insufficientUSD:
            // Backend withDrawFunds uses INSUFFICIENT_USD; for refinement
            // this is the P1X cost on the player's side.
            return AppLocale.t("forge.err.p1x")
        case .alreadyMaxLevel:
            return AppLocale.t("forge.err.maxLevel")
        case .refineMasterInsufficient:
            if hasRefineMaster {
                return String(format: AppLocale.t("forge.err.masterLow"), refineMasterRequired, refineMasterLevel)
            } else {
                return String(format: AppLocale.t("forge.err.masterNone"), refineMasterRequired)
            }
        case .sacrificeRequired:
            return AppLocale.t("forge.err.pickSacrifice")
        case .sacrificeNotFound:
            return AppLocale.t("forge.err.sacNotFound")
        case .sacrificeTypeMismatch:
            return AppLocale.t("forge.err.sacType")
        case .sacrificeSameStack:
            return AppLocale.t("forge.err.sacSameStack")
        case .sacrificeLevelInvalid:
            return AppLocale.t("forge.err.sacLevel")
        case .copyScrollNotAllowed:
            return AppLocale.t("forge.err.copyScope")
        case .copyScrollInsufficient:
            return AppLocale.t("forge.err.copyOut")
        case .boostScrollInsufficient:
            return AppLocale.t("forge.err.boostOut")
        case .insufficientItem:
            return AppLocale.t("forge.err.quantity")
        case .notRefineable:
            return AppLocale.t("forge.err.notRefinable")
        case .targetItemNotFound:
            return AppLocale.t("forge.err.itemNotFound")
        default:
            break
        }

        // Sunucunun iki dilli oyuncu cümlesi (KARAR 85) ham EN `message`tan
        // ÖNCE gelir: ör. pazardaki kopya (Server 425b `ITEM_RESERVED_ON_MARKET`,
        // onay 110) TR'de İngilizce düşmesin.
        if let soz = error.sunucuSozu, !soz.isEmpty {
            return soz
        }

        // Defensive fallback — backend may add new codes that aren't yet
        // mapped. Read raw response message if available; otherwise show
        // the localized key. Never let a generic "Bad Request" reach the
        // user for the Forge flow.
        if let apiError = error.original as? APIError,
           case let .server(_, serverMessage) = apiError,
           let serverMessage = serverMessage,
           let data = serverMessage.data(using: .utf8),
           let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
           let raw = json["message"] as? String,
           !raw.isEmpty {
            return raw
        }

        return error.localizedMessage
    }
}
