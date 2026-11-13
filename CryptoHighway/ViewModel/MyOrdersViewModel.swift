import Combine
import Foundation

/// "EMİRLERİM" — oyuncunun varlığını KİLİTLEYEN her şeyin tek defteri.
///
/// ─────────────────────────────────────────────────────────────────────────
/// 🔴 NEDEN VAR (2026-08-17)
///
/// Prod ölçümü: 91 BUY emrinin **91'inde `expiresAt` YOK**; bir emirde
/// 10 P1X **5 gündür** kilitli. Bid-yönetim ekranı `Profile.swift:125-129`
/// kararıyla ulaşılamaz ölü koda düşmüştü → oyuncu parasını göremiyor,
/// iptal edemiyor, süresi de dolmuyordu.
///
/// Sunucu tarafı ZATEN hazırdı (`GET/DELETE /marketplace/deployments`);
/// eksik olan yüzeydi. Motor kararı (`referans/24` §7/§3.1/§3.3): BUY ve
/// SELL **tek yüzeyde** toplanır — oyuncunun sorusu *"teklifim ne oldu"*
/// değil **"param nerede"**.
@MainActor
final class MyOrdersViewModel: ObservableObject {
    static let shared = MyOrdersViewModel()

    @Published private(set) var orders: [MarketOrder] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    /// Çift-ateş kilidi — aynı emre iki iptal isteği gitmez.
    @Published private(set) var cancellingId: String?

    private var cancellables = Set<AnyCancellable>()
    private var lastFetch: Date?
    /// Defter tazeleme fırtınası yasak — PulseLedger emsali 60 sn.
    private let staleAfter: TimeInterval = 60
    /// X162: yalnız EN SON çıkan okuma yazar; uçuşta gelen `force` atılmaz.
    private var sira = SKYanitSirasi()
    /// X162: geri çekilen emir → çekildiği andaki son istek numarası; o ve önceki
    /// okumaların yanıtı çekilen emri deftere geri getirmez.
    private var iptalDamgasi: [String: Int] = [:]

    private init() {}

    /// Yalnız AÇIK emirler — kapanmışın rezervi zaten iade edilmiştir.
    var openOrders: [MarketOrder] { orders.filter(\.isOpen) }

    /// Sinyal defterine akan sayı. 0 ise şerit HİÇ çizilmez (ZeroLaw).
    var openCount: Int { openOrders.count }

    func fetchIfStale(force: Bool = false) {
        if !force, let last = lastFetch, Date().timeIntervalSince(last) < staleAfter { return }
        load(force: force)
    }

    func load(force: Bool = false) {
        guard !isLoading || force else { return }
        let n = sira.basla()
        isLoading = true
        errorMessage = nil

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                MarketPlaceService.shared.getMyOrders(bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self, self.sira.yazar("", n) else { return }
                self.isLoading = false
                if case .failure(let error) = completion {
                    self.errorMessage = ErrorMapper.toAppError(error).localizedMessage
                }
            } receiveValue: { [weak self] resp in
                guard let self, self.sira.yazar("", n) else { return }
                self.orders = resp.data.filter {
                    !SKYanitSirasi.canliKalir(canliDamga: self.iptalDamgasi[$0.id], yanitNo: n)
                }
                self.lastFetch = Date()
                PulseLedger.shared.setOpenOrders(self.openCount)
            }
            .store(in: &cancellables)
    }

    /// Emri geri çeker. Rezerv iadesini SUNUCU yapar (`cancelMarketDeployment`);
    /// istemci ikinci bir iade denemez — çift iade olurdu.
    func cancel(id: String, onSuccess: (() -> Void)? = nil, onFailure: ((String) -> Void)? = nil) {
        guard cancellingId == nil else { return }
        cancellingId = id

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                MarketPlaceService.shared.cancelOrder(bearerToken: token, orderId: id)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.cancellingId = nil
                if case .failure(let error) = completion {
                    // Sessiz asılma yasak — başarısızlık çağırana söylenir.
                    onFailure?(ErrorMapper.toAppError(error).localizedMessage)
                } else {
                    // Geri çekme nötr bir eylem: soft-pop, kutlama DEĞİL.
                    SFXManager.shared.playEnhanced(.dismiss, haptic: .light)
                    onSuccess?()
                }
            } receiveValue: { [weak self] _ in
                guard let self else { return }
                self.iptalDamgasi[id] = self.sira.sonNo()
                self.orders.removeAll { $0.id == id }
                PulseLedger.shared.setOpenOrders(self.openCount)
            }
            .store(in: &cancellables)
    }
}
