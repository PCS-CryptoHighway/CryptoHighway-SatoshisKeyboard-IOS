//
//  SKKapiDurumu.swift
//  CryptoHighway · Satoshi's Keyboard kabuğu · sunucu kapılarının CANLI hâli (I4-K2)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  `SKCipKapisi`nin (SKDunya.swift, saf tablo) yedi kapısından hangisinin
//  şu an KAPALI olduğu. Okunan şey 1.3'ün okuduğunun aynısı — yeni kural
//  uydurulmaz (`SideMenuView` · `GamesHubView` · `FeatureGate`):
//    · CLASH · MINERIFT → uzak bayrak (`FeatureGate.*SurfaceEnabled`,
//      `GET /config/flags`, varsayılan REDDET)
//    · FIGHT ARENA · ORDERS · HIGHWAY PASS · LIVE EVENTS · VIP → sunucunun
//      `available` alanı (`available:false` → kapalı; veri gelmemişse de
//      kapalı: karanlık tarafta güvenli yön, `PulseLedger` ilkesi)
//    · DAILY QUESTS (KARAR 61) → `QuestHomeViewModel.home.available` — ajan
//      panelinin `gorevlerAcik` kapısıyla aynı kaynak
//
//  ═══ NEDEN YAPRAK NESNE ═══════════════════════════════════════════════════
//  Ray satırı ve çekmece bunu gözler; kök gözlemez (build 214 kuralı). Kaynak
//  view-model'lerin yayınları burada birleşir ve YALNIZ küme değişince yayın
//  doğar — bir fetch, satırları yeniden kurmaz. Yayın `willSet`te gelir; ölçüm
//  bir sonraki döngüde okunur ki yeni değer yerleşmiş olsun.
//

import Combine
import Foundation

@MainActor
final class SKKapiDurumu: ObservableObject {
    static let ortak = SKKapiDurumu()

    /// Şu an KAPALI kapılar.
    @Published private(set) var kapali: Set<SKCipKapisi>

    private var abonelik = Set<AnyCancellable>()

    private init() {
        kapali = Self.olc()
        let yayinlar: [AnyPublisher<Void, Never>] = [
            RemoteConfigManager.shared.objectWillChange.map { _ in () }.eraseToAnyPublisher(),
            FightArenaViewModel.shared.objectWillChange.map { _ in () }.eraseToAnyPublisher(),
            OrdersViewModel.shared.objectWillChange.map { _ in () }.eraseToAnyPublisher(),
            HighwayPassViewModel.shared.objectWillChange.map { _ in () }.eraseToAnyPublisher(),
            LiveEventsViewModel.shared.objectWillChange.map { _ in () }.eraseToAnyPublisher(),
            VIPViewModel.shared.objectWillChange.map { _ in () }.eraseToAnyPublisher(),
            QuestHomeViewModel.shared.objectWillChange.map { _ in () }.eraseToAnyPublisher(),
        ]
        Publishers.MergeMany(yayinlar)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] in self?.yenile() }
            .store(in: &abonelik)
    }

    /// Kapı kapalı mı (kapısız hedef her zaman açık).
    func kapali(_ hedef: SKCipHedefi) -> Bool {
        guard let k = SKCipKapisi.kapi(hedef) else { return false }
        return kapali.contains(k)
    }

    /// Kaynakları tazele — kök belirişinde ve çekmece açılışında (1.3
    /// `SideMenuView`in açılış tazelemesi; hepsi kendi frenini taşır).
    func tazele() {
        FightArenaViewModel.shared.fetchIfStale()
        OrdersViewModel.shared.fetchIfStale()
        HighwayPassViewModel.shared.fetchIfStale()
        LiveEventsViewModel.shared.fetchIfStale()
        VIPViewModel.shared.fetchIfStale()
        QuestHomeViewModel.shared.fetchIfStale()
    }

    private func yenile() {
        let yeni = Self.olc()
        if yeni != kapali { kapali = yeni }
    }

    /// Ölçüm — `sk_kabuk_sozlesme_guard` Y9 her kapının BURADA okunduğunu sayar.
    static func olc() -> Set<SKCipKapisi> {
        var k = Set<SKCipKapisi>()
        if !FeatureGate.clashSurfaceEnabled { k.insert(.clash) }
        if !FeatureGate.riftSurfaceEnabled { k.insert(.rift) }
        if !FightArenaViewModel.shared.isAvailable { k.insert(.fightArena) }
        if !OrdersViewModel.shared.available { k.insert(.orders) }
        if !HighwayPassViewModel.shared.available { k.insert(.highwayPass) }
        if !LiveEventsViewModel.shared.available { k.insert(.liveEvents) }
        if !VIPViewModel.shared.available { k.insert(.vip) }
        if !FeatureGate.trainSurfaceEnabled { k.insert(.train) }
        // KARAR 61: ajan panelinin kapısıyla aynı kaynak; okunmamış (`nil`) da
        // kapalı sayılır — karanlık tarafta güvenli yön (yukarıdaki beşiyle aynı).
        if QuestHomeViewModel.shared.home?.available != true { k.insert(.gunlukGorevler) }
        return k
    }
}
