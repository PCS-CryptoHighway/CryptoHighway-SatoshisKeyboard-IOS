import Foundation
import Combine

final class LeaderBoardViewModel: ObservableObject {
    @Published var items: [LeaderBoardData] = []
    @Published var isLoadingFirstPage = false
    @Published var isLoadingMore = false
    @Published var canLoadMore = true
    @Published var errorMessage: String?
    
    private var title: String = "market"  // Default
    private var queries: [String]? = nil
    private var cancellables = Set<AnyCancellable>()

    // MARK: - 🥇 ÖDÜL ÖNİZLEMESİ + CANLILIK (2026-08-31, canlı şikâyetle)

    /// Bu tahtada NE KAZANILIR. `nil` → henüz sorulmadı · `active:false` →
    /// soruldu ve ödül YOK. **İkisi aynı şey değildir** ve ekran ikisini ayırır
    /// ([[feedback_vakum_basari]]: "cevap yok" ile "soru sorulamadı" aynı
    /// şekle sahip olamaz).
    ///
    /// 🔴 The Reader: *"ne ödül alacaklarını bile bilmiyorlar."*
    @Published var rewardPreview: LeaderboardRewardPreview?

    private var rewardCancellables = Set<AnyCancellable>()
    private var liveTimer: Timer?

    deinit { liveTimer?.invalidate() }

    init() {
        subscribeToGameActions()
    }

    /// 2026-05-02 — Position close/realize sonrası leaderboard cache 5dk TTL
    /// içinde bayat kalıyordu (sıralama eski). `gameActionPerformed`
    /// notification'ı her game action'da yayınlanır (PositionsViewModel
    /// closePosition, harvest, vb.) → cache invalidate + refresh.
    private func subscribeToGameActions() {
        NotificationCenter.default.publisher(for: .gameActionPerformed)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                guard let self else { return }
                LeaderBoardRepository.shared.invalidate(title: self.title, queries: self.queries)
                self.loadFirstPage(forceRefresh: true)
            }
            .store(in: &cancellables)
    }

    // MARK: - Public API
    
    /// Filtreleri dışarıdan ver; otomatik yeniler
    func setFilters(title: String, queries: [String]?) {
        self.title = title
        self.queries = queries
        refresh()
    }
    
    /// İlk sayfa
    func loadFirstPage(forceRefresh: Bool = false, limit: Int = 20) {
        guard !isLoadingFirstPage else { return }
        errorMessage = nil
        isLoadingFirstPage = true
        
        LeaderBoardRepository.shared.fetchFirstPage(title: title, limit: limit, queries: queries, forceRefresh: forceRefresh)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isLoadingFirstPage = false
                if case .failure(let err) = completion {
                    let appError = ErrorMapper.toAppError(err)
                    self.errorMessage = appError.localizedMessage
                }
            } receiveValue: { [weak self] output in
                guard let self else { return }
                self.items = output.items
                self.canLoadMore = (output.nextCursor?.isEmpty == false)
            }
            .store(in: &cancellables)
    }
    
    /// Sonraki sayfa
    func loadMore(limit: Int = 20) {
        guard canLoadMore, !isLoadingMore else { return }
        errorMessage = nil
        isLoadingMore = true
        
        LeaderBoardRepository.shared.fetchNextPage(title: title, limit: limit, queries: queries)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isLoadingMore = false
                if case .failure(let err) = completion {
                    if let repoErr = err as? LeaderBoardRepository.LeaderBoardRepositoryError,
                       case .noMorePages = repoErr {
                        self.canLoadMore = false
                    } else {
                        let appError = ErrorMapper.toAppError(err)
                        self.errorMessage = appError.localizedMessage
                    }
                }
            } receiveValue: { [weak self] output in
                guard let self else { return }
                // Repo zaten merge+dedup yaptı; yine de güvenli kalalım:
                self.items = Self.dedup(self.items + output.items, by: \.id)
                self.canLoadMore = (output.nextCursor?.isEmpty == false)
            }
            .store(in: &cancellables)
    }
    
    /// Pull-to-refresh vb.
    func refresh(limit: Int = 20) {
        LeaderBoardRepository.shared.invalidate(title: title, queries: queries)
        loadFirstPage(forceRefresh: true, limit: limit)
    }
    
    // MARK: - Helpers
    private static func dedup<T, K: Hashable>(_ items: [T], by keyPath: KeyPath<T, K>) -> [T] {
        var seen = Set<K>()
        var result: [T] = []
        result.reserveCapacity(items.count)
        for item in items {
            let key = item[keyPath: keyPath]
            if seen.insert(key).inserted {
                result.append(item)
            }
        }
        return result
    }
}

// MARK: - 🥇 ÖDÜL ÖNİZLEMESİ + CANLILIK (2026-08-31, canlı şikâyetle)

extension LeaderBoardViewModel {

    /// Ödül önizlemesini sorar. Hata dalında `rewardPreview` DEĞİŞMEZ —
    /// uydurma bir `active:false` yazmak, "ödül yok" ile "soruyu soramadım"ı
    /// aynı şeye çevirirdi (sunucuda kaçındığımız kusurun istemci ikizi).
    func loadRewardPreview(leaderboardId: String, periodType: String) {
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                LeaderBoardsService.shared
                    .getRewardPreview(
                        leaderboardId: leaderboardId,
                        periodType: periodType,
                        bearerToken: token
                    )
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { _ in
                // ⚠ HATA SESSİZ ama `rewardPreview` DEĞİŞMEZ: uydurma bir
                // `active:false` yazmak, "ödül yok" ile "soruyu soramadım"ı
                // aynı şeye çevirirdi — tam da sunucuda kaçındığımız kusur.
            } receiveValue: { [weak self] response in
                self?.rewardPreview = response.data
            }
            .store(in: &rewardCancellables)
    }

    /// Sıralama ekranı GÖRÜNÜRKEN periyodik tazeleme.
    ///
    /// 🔴 The Reader: *"saliselik güncellenmesi ve gerçekten çalışması
    /// gerekiyor."* Bugün sıralama yalnız oyuncunun KENDİ hareketinde
    /// tazeleniyordu (`gameActionPerformed`) — yani **başkalarının** ilerlemesi
    /// hiç görünmüyordu ve tahta ölü duruyordu.
    ///
    /// ⚠ NEDEN "SALİSELİK" DEĞİL — VE BU BİR EKSİKLİK DEĞİL BİR ÖLÇÜM:
    /// LFA skoru her dokunuşta değişiyor (30 APS'e kadar). Her değişimi
    /// yayınlamak saniyede onlarca fanout demektir ve bu deponun kayıtlı
    /// performans bütçesini (120Hz · main thread 8.33ms) doğrudan yer.
    /// Ayrıca **sıralama `feedback_lfa_locked`'ın DONUK listesindedir** —
    /// mekaniğe dokunulmaz. ⇒ Ekran açıkken sabit aralıklı tazeleme: tahta
    /// canlı görünür, hot path'e tek bir yeni yayın eklenmez.
    ///
    /// ⚠ Ve yalnız GÖRÜNÜRKEN: `onDisappear` timer'ı söker. Arka planda
    /// dönen bir timer, kayıtlı `repeatForever`/pil dersinin ağ karşılığıdır.
    func startLiveRefresh(every seconds: TimeInterval = 10) {
        stopLiveRefresh()
        liveTimer = Timer.scheduledTimer(withTimeInterval: seconds, repeats: true) { [weak self] _ in
            guard let self else { return }
            // `forceRefresh` — 5 dk TTL'li cache canlılığı yutardı.
            self.loadFirstPage(forceRefresh: true)
        }
    }

    func stopLiveRefresh() {
        liveTimer?.invalidate()
        liveTimer = nil
    }
}
