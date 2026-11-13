import Foundation
import Combine
import SwiftUI

final class LeaderBoardViewModel: ObservableObject {
    /// 🆕 F25.7 — GEÇİLME ANI: canlı yenilemede sıran DÜŞTÜYSE (birisi seni geçti)
    /// tek atışlık kayıt. *"It is going to hurt more"*un sıralamadaki hâli —
    /// kutlama değil, kardeş gramer; satış tetiklemez (T10: zorluk satılamaz).
    struct GecilmeAni: Identifiable, Equatable {
        let id = UUID()
        let ad: String
        let eskiSira: Int
        let yeniSira: Int
    }
    @Published var gecilme: GecilmeAni?

    @Published var items: [LeaderBoardData] = []
    @Published var isLoadingFirstPage = false
    @Published var isLoadingMore = false
    @Published var canLoadMore = true
    @Published var errorMessage: String?
    
    private var title: String = "market"  // Default
    private var queries: [String]? = nil
    private var cancellables = Set<AnyCancellable>()
    /// X162: ilk sayfa sırası — yalnız EN SON çıkan isteğin yanıtı yazar;
    /// `loadMore` yanıtı da yalnız arada yeni ilk sayfa çıkmadıysa eklenir.
    private var ilkSira = SKYanitSirasi()

    // MARK: - 🥇 ÖDÜL ÖNİZLEMESİ + CANLILIK (2026-08-31, canlı şikâyetle)

    /// Bu tahtada NE KAZANILIR. `nil` → henüz sorulmadı · `active:false` →
    /// soruldu ve ödül YOK. **İkisi aynı şey değildir** ve ekran ikisini ayırır
    /// ([[feedback_vakum_basari]]: "cevap yok" ile "soru sorulamadı" aynı
    /// şekle sahip olamaz).
    ///
    /// 🔴 The Reader: *"ne ödül alacaklarını bile bilmiyorlar."*
    @Published var rewardPreview: LeaderboardRewardPreview?

    /// 🆕 F25.6 — ÜSTÜNDEKİ İNSAN: kendi sıran + hemen üstündeki oyuncu + çiğ tık
    /// farkı. Sunucu yalnız ilk sayfada ve kimlikli çağrıda verir; `nil` ⇒ bu
    /// dönem tahtada değilsin — ekran satır ÇİZMEZ (uydurma sayı yasak). Canlı
    /// sıralama sinyali `loadFirstPage(forceRefresh:)` çağırdığı için taptıkça
    /// yenilenir: yeni gözlem kaynağı doğmaz.
    @Published var me: LeaderBoardMe?

    /// 🔴 26.6 — ŞERİDİN KİMLİĞİ: `rewardPreview` hangi tahtanın/dönemin
    /// CEVABI (2026-09-10). Bir cevap tek başına saklandığında hangi SORUnun
    /// cevabı olduğunu taşımaz; taşımayınca da yabancı bir tahtanın ödül
    /// kademeleri ekranda yaşamaya devam eder.
    ///
    /// İki işi birden yapar:
    ///   · **Yaşlanma kapısı** — `setFilters` bunu da düşürür, böylece eski
    ///     tahtanın kademeleri BİR KARE bile çizilmez.
    ///   · **Geç cevap kapısı** — istek uçarken oyuncu tahtayı değiştirirse
    ///     dönen cevabın anahtarı artık tutmaz ve cevap YUTULUR. (Sıra
    ///     garantisi olmayan iki ağ isteğinde "son çıkan son yazar" değildir;
    ///     [[feedback_koruma_zamanlamaya_birakilmaz]].)
    private(set) var rewardKey: String?

    /// Tahta + dönem ikilisinin tek anahtarı. Elle birleştirilmez: iki yerde
    /// iki biçim bir gün ayrışır ([[glossary_naming]]).
    static func rewardKey(_ leaderboardId: String, _ periodType: String) -> String {
        "\(leaderboardId)|\(periodType)"
    }

    private var rewardCancellables = Set<AnyCancellable>()
    /// Canlı sıralama aboneliği — ekran kapanınca sökülür.
    private var liveCancellables = Set<AnyCancellable>()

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
        // F25.6/25.7 — tahta/dönem değişince kendi sıran sıfırlanır: iki farklı
        // tahtanın sıraları kıyaslanıp sahte "geçildin" doğmasın.
        me = nil
        gecilme = nil
        // 🔴 26.6 — ÖDÜL ŞERİDİ DE TAHTAYA AİTTİR (2026-09-10).
        //
        // Ölçüm: bu satırın yokluğunda `loadRewardPreview` YALNIZ `.onAppear`de
        // koşuyordu; filtre değişince şerit yerinde kalıyor ve ÖNCEKİ tahtanın
        // kademelerini çizmeye devam ediyordu. iOS'ta seçilebilen 4 tahta × 3
        // dönem = 12 ikilinin 10'unda ekran YANLIŞ ödül vaat ediyordu; 6'sında
        // (streak ×3 · mindLeague ×3) sunucu `active:false` derken ekran
        // OLMAYAN bir ödülü söz veriyordu.
        //
        // VM zaten aynı disiplini `me` ve `gecilme` için uyguluyordu — şerit
        // o disiplinin DIŞINDA bırakılmıştı ([[feedback_ikiz_ekran]]).
        rewardPreview = nil
        rewardKey = nil
        refresh()
    }
    
    /// İlk sayfa
    ///
    /// X162: uçuş sürerken gelen `forceRefresh` («değişti»: canlı sıralama
    /// sinyali · game action · tahta/dönem değişimi) ATILMAZ — yeni istek çıkar,
    /// uçuştaki eski yanıt yazmaz. Önceden atılıyordu: tahta değişince önceki
    /// tahtanın uçuştaki sıralaması yeni filtrenin altında son hâl oluyordu.
    func loadFirstPage(forceRefresh: Bool = false, limit: Int = 20) {
        guard !isLoadingFirstPage || forceRefresh else { return }
        let n = ilkSira.basla()
        errorMessage = nil
        isLoadingFirstPage = true
        
        LeaderBoardRepository.shared.fetchFirstPage(title: title, limit: limit, queries: queries, forceRefresh: forceRefresh)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self, self.ilkSira.yazar("", n) else { return }
                self.isLoadingFirstPage = false
                if case .failure(let err) = completion {
                    let appError = ErrorMapper.toAppError(err)
                    self.errorMessage = appError.localizedMessage
                }
            } receiveValue: { [weak self] output in
                guard let self, self.ilkSira.yazar("", n) else { return }
                self.items = output.items
                self.canLoadMore = (output.nextCursor?.isEmpty == false)
                let onceki = self.me
                self.me = output.me
                // F25.7 — sıran DÜŞTÜYSE ve üstünde artık biri varsa: geçildin.
                // Aynı tahta/dönem (setFilters sıfırlar); tek atış; ad GERÇEK
                // satırdan (sahte rakip yok).
                if let o = onceki, let y = output.me, y.rank > o.rank, let ust = y.above {
                    withAnimation(RDLMotion.honest(RDLMotion.reveal)) {
                        self.gecilme = GecilmeAni(ad: ust.gorunenAd, eskiSira: o.rank, yeniSira: y.rank)
                    }
                }
            }
            .store(in: &cancellables)
    }

    /// Sonraki sayfa
    func loadMore(limit: Int = 20) {
        guard canLoadMore, !isLoadingMore else { return }
        // X162: bu sayfa hangi ilk sayfanın devamı — arada yeni ilk sayfa çıkarsa yanıt eklenmez.
        let nesil = ilkSira.sonNo()
        errorMessage = nil
        isLoadingMore = true
        
        LeaderBoardRepository.shared.fetchNextPage(title: title, limit: limit, queries: queries)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isLoadingMore = false
                guard self.ilkSira.yazar("", nesil) else { return }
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
                guard let self, self.ilkSira.yazar("", nesil) else { return }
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
        let anahtar = Self.rewardKey(leaderboardId, periodType)

        // 🔴 26.6 — AYNI SORU İKİ KEZ SORULMAZ. Bu ekranda iki çağrı kapısı
        // var (`.onAppear` + `applyFilters`); anahtar olmadan ilk açılışta
        // AYNI GET iki kez uçardı. Ve `.onAppear` yeniden koştuğunda (ekrana
        // geri dönüş) cevap zaten elde ise ağ hiç dürtülmez.
        // ⚠ Bu bir önbellek DEĞİL: `setFilters` anahtarı düşürdüğü için tahta
        //   değişince soru MUTLAKA yeniden sorulur.
        guard rewardKey != anahtar else { return }
        rewardKey = anahtar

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
            .sink { [weak self] completion in
                // ⚠ HATA SESSİZ ama `rewardPreview` DEĞİŞMEZ: uydurma bir
                // `active:false` yazmak, "ödül yok" ile "soruyu soramadım"ı
                // aynı şeye çevirirdi — tam da sunucuda kaçındığımız kusur.
                //
                // ⚠ ANCAK ANAHTAR DÜŞER (26.6): aksi hâlde bir kez düşen istek
                // ekran boyunca BİR DAHA sorulamazdı — "sorulmadı" ile
                // "soruldu ve düştü" aynı şekle sahip olurdu
                // ([[feedback_vakum_basari]]). Yalnız HÂLÂ bizim sorumuzsa:
                // araya yeni bir tahta girdiyse onun anahtarını silmeyiz.
                if case .failure = completion, self?.rewardKey == anahtar {
                    self?.rewardKey = nil
                }
            } receiveValue: { [weak self] response in
                guard let self else { return }
                // 🔴 GEÇ CEVAP YUTULUR (26.6): istek uçarken oyuncu tahtayı
                // değiştirmiş olabilir. `setFilters` anahtarı düşürdüğü için
                // eşleşme tutmaz ve YABANCI kademeler ekrana basılmaz.
                // Bu bir yarış değil bir SIRA sorunudur: iki ağ isteğinin
                // dönüş sırası garanti değildir.
                guard self.rewardKey == anahtar else { return }
                self.rewardPreview = response.data
            }
            .store(in: &rewardCancellables)
    }

    /// 🥇 SIRALAMA ANINDA CANLI — WS aboneliği (2026-08-31).
    ///
    /// 🔴 The Reader, birebir: *"10 saniye tazeleme saçmalığı nedir. Bir oyuncu
    /// bir skor elde ettiyse — realized PnL, LFA skoru, günlük streak, ne
    /// yaparsa — leaderboards should **INSTANTLY** record that, salise bile
    /// fazla. AUTHENTICITY is True power."*
    ///
    /// 🪞 VE HAKLIYDI. İlk yazımda 10 sn'lik bir `Timer` koydum ve *"her tap'te
    /// fanout 120Hz bütçesini yer"* diye gerekçelendirdim. Ölçüm o gerekçeyi
    /// ÇÜRÜTTÜ: LFA skoru sıralamaya her dokunuşta değil **KOŞU BİTİŞİNDE**
    /// yazılıyor (`lfa.socket.ts` → *"LFA Boss Slain"*) — yayın seyrek ve ucuz.
    /// Ve `feedback_lfa_locked` **mekaniği** dondurur, **görünürlüğü değil**.
    /// ⇒ Timer SÖKÜLDÜ. Bir yama, eksik bir mekanizmanın yerine geçemez.
    ///
    /// ⚠ Gelen kare bir SİNYALDİR, liste değil: sunucu "değişti" der, istemci
    /// KENDİ filtresiyle çeker. Aksi hâlde iki katmanda iki sıralama doğardı.
    /// ⚠ `onDisappear` aboneliği söker — kapalı ekran için ağ trafiği yok.
    func startLiveRefresh() {
        stopLiveRefresh()
        RealTimeCenter.shared.service.subscribeLeaderboard()
        RealTimeCenter.shared.service.leaderboardUpdates
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                guard let self else { return }
                // Cache 5 dk TTL taşıyor — `forceRefresh` olmadan canlılık yutulur.
                LeaderBoardRepository.shared.invalidate(title: self.title, queries: self.queries)
                self.loadFirstPage(forceRefresh: true)
            }
            .store(in: &liveCancellables)
    }

    func stopLiveRefresh() {
        liveCancellables.removeAll()
        RealTimeCenter.shared.service.unsubscribeLeaderboard()
    }

    // MARK: - 🆕 F25.9 · KAPANIŞ TÖRENİ

    /// Yeni bir MÜHÜR düştüyse (sunucu `sealedAt`, son görülenden yeni) tek-atış
    /// tören. Mühür SUNUCUDAN gelir; istemci yalnız "gördüm" işaretini tutar.
    /// Tören mevcut `AchievementCelebrationHost`a gider — üç tören yasası
    /// (omegatsuResult · onDisappear · ekran başına tek `.ceremony`) orada.
    /// İlk görüşte tören YOK: taban çizilir (bayat bir mühür yeni gibi
    /// kutlanmaz); sonraki mühürler kutlanır. Tarih satın alınamaz; CTA yok.
    private static let muhurGorulduKey = "lfa.seal.lastSeenAt"

    func muhurKontrol(userId: String) {
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                StatisticsService.shared
                    .getStatistics(userId: userId, title: "lfa", bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { _ in
                // Hata sessiz: mühür bilinmiyorsa tören yok — uydurma tören de yok.
            } receiveValue: { response in
                guard let sonMuhur = response.data.sealed?.first(where: { $0.isSealed }),
                      let an = sonMuhur.sealedAt else { return }
                let d = UserDefaults.standard
                let gorulen = d.string(forKey: Self.muhurGorulduKey) ?? ""
                if gorulen.isEmpty {
                    d.set(an, forKey: Self.muhurGorulduKey) // taban: ilk görüş kutlanmaz
                    return
                }
                guard an > gorulen else { return } // ISO-8601 dizeleri sözlük sırasıyla kıyaslanır
                d.set(an, forKey: Self.muhurGorulduKey)
                let payload = AchievementUnlockPayload(
                    id: "lfa-seal-\(sonMuhur.id)",
                    title: String(format: AppLocale.t("lfa.seal.title"), sonMuhur.periodLabel, sonMuhur.rank),
                    description: AppLocale.t("lfa.seal.desc"),
                    // 🔴 HAM HEX KOPYASI SÖKÜLDÜ (2026-09-13, G-serisi).
                    // Kimlik doktrini renkleri (BUSHIDO/TEMPEST/TETSU) depoda SEKİZ dosyada
                    // elle kopyalanmıştı. `kanon_hex_guard` bunları göremiyordu ÇÜNKÜ kanonda
                    // yoktu: kopya tespiti kanona bağlı ve kanon eksikti. Üçü `Color.swift`e
                    // alınınca nöbet AYNI GÜN 15 kopya saydı.
                    // Renkler DEĞİŞMEDİ; yalnız kaynak tekilleşti.
                    categoryColor: KimlikRenkleri.tempest,
                    icon: "seal.fill",
                    headerLabel: AppLocale.t("lfa.seal.header"),
                    isMilestone: false
                )
                DispatchQueue.main.async {
                    NotificationCenter.default.post(name: .achievementUnlocked, object: payload)
                }
            }
            .store(in: &rewardCancellables)
    }
}
