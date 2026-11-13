//
//  FightArenaViewModel.swift
//  CryptoHighway
//
//  Faz A (FightArena v2 "DŌJŌ") — durum yönetimi. Server tek karar
//  mercii (FIGHTARENA_ENABLED); available:false iken Activity/hub'da
//  SIFIR iz (self-gating, quest/daily-return deseni).
//
//  Bout yaşam döngüsü: startBout → activeBout (fullScreenCover) →
//  submitTape → finishResult (tören) → clearBout. Skor sunucu
//  re-sim'inden gelir — istemci yalnız tape yollar.
//

import Combine
import Foundation

@MainActor
final class FightArenaViewModel: ObservableObject {
    static let shared = FightArenaViewModel()

    @Published private(set) var home: FightArenaHomeData?
    /// Home okunamadı (ağ · adres · oturum) ve elde önceki cevap yok ⇒ OFFLINE.
    /// `available:false` (FIGHTARENA_ENABLED kapalı) bundan AYRIDIR: sunucu
    /// cevap verdi, özellik bu sunucuda açık değil (Blok 208).
    @Published private(set) var okunamadi = false
    /// `okunamadi` iken: sunucu cevap verdi ama hesap istedi (401 · hesap kodu)
    /// ⇒ merdiven OFFLINE değil onaylı hesap cümlesini yazar (Blok 210).
    @Published private(set) var hesapGerekli = false
    /// Non-nil → DojoGate fullScreenCover'ı bout'u açar.
    @Published var activeBout: FightArenaStartData?
    @Published private(set) var startingKataId: String?
    @Published private(set) var finishResult: FightArenaFinishData?
    @Published private(set) var isSubmitting = false
    @Published private(set) var submitError: Bool = false

    private var lastFetch: Date?
    private var cancellables = Set<AnyCancellable>()
    /// X162: talep/olay sonrası `fetch()` uçuştaki `fetchIfStale` okumasıyla üst üste biner;
    /// yalnız EN SON çıkan okumanın yanıtı yazar (eski yanıt talep öncesi hâli geri getirmez).
    private var sira = SKYanitSirasi()

    private init() {}

    /// Games Hub / Activity kartı görünürlüğü — tek kaynak.
    var isAvailable: Bool { home?.available == true }

    func fetchIfStale() {
        if let lastFetch, Date().timeIntervalSince(lastFetch) < 60 { return }
        fetch()
    }

    func fetch() {
        let n = sira.basla("home")
        lastFetch = Date()
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token -> AnyPublisher<FightArenaHomeResponse, Error> in
                FightArenaService.shared.getHome(bearerToken: token)
                    .mapError { $0 as Error }
                    .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] sonuc in
                guard self?.sira.yazar("home", n) == true else { return }
                // Düşüş oyuncuya söylenir: home yoksa merdiven OFFLINE yazar —
                // sunucu hesap istediyse hesap cümlesini (Blok 210).
                if case .failure(let e) = sonuc, self?.home == nil { self?.hesapGerekli = SKM3KokSiniflama.hesapIster(e) }
                if case .failure = sonuc, self?.home == nil { self?.okunamadi = true }
            } receiveValue: { [weak self] response in
                guard self?.sira.yazar("home", n) == true else { return }
                self?.okunamadi = false
                self?.hesapGerekli = false
                self?.home = response.data
            }
            .store(in: &cancellables)
    }

    func startBout(kataId: String) {
        guard startingKataId == nil else { return }
        startingKataId = kataId
        finishResult = nil
        submitError = false
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token -> AnyPublisher<FightArenaStartResponse, Error> in
                FightArenaService.shared.startRun(kataId: kataId, bearerToken: token)
                    .mapError { $0 as Error }
                    .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] result in
                if case .failure = result { self?.startingKataId = nil }
            } receiveValue: { [weak self] response in
                guard let self else { return }
                startingKataId = nil
                AnalyticsManager.shared.track(
                    "fightarena_bout_start",
                    props: ["kata": response.data.kata.id]
                )
                activeBout = response.data
            }
            .store(in: &cancellables)
    }

    func submitTape(runId: String, tape: [TapeInputDTO]) {
        guard !isSubmitting else { return }
        isSubmitting = true
        submitError = false
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token -> AnyPublisher<FightArenaFinishResponse, Error> in
                FightArenaService.shared.finishRun(runId: runId, tape: tape, bearerToken: token)
                    .mapError { $0 as Error }
                    .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] result in
                guard let self else { return }
                isSubmitting = false
                if case .failure = result { submitError = true }
            } receiveValue: { [weak self] response in
                guard let self else { return }
                let data = response.data
                finishResult = data
                AnalyticsManager.shared.track(
                    "fightarena_bout_finish",
                    props: [
                        "band": data.band,
                        "score": "\(data.score)",
                        "gold": "\(data.rewardGold)",
                    ]
                )
                if data.rewardGold > 0 {
                    // Cüzdan yansıması (Gold item olarak iner).
                    NotificationCenter.default.post(name: .gameActionPerformed, object: nil)
                }
                // Home tazele: slot sayacı + merdiven kilidi + best band.
                fetch()
            }
            .store(in: &cancellables)
    }

    /// Bout kapanışı — cover dismiss'inde çağrılır (tören de kapanır).
    func clearBout() {
        activeBout = nil
        finishResult = nil
        isSubmitting = false
        submitError = false
    }

    /// "ATTACK AGAIN" — bedava rematch: aynı kata için taze run açar.
    func rematch() {
        guard let kataId = activeBout?.kata.id else { return }
        activeBout = nil
        finishResult = nil
        startBout(kataId: kataId)
    }

    /// MERDİVEN YASASI — az önce AÇILAN düğüme doğrudan geçiş.
    /// Tören ekranının birincil tuşu buraya bağlanır: kazanılan kapı
    /// yalnız ANLATILMAZ, açılır. Bedeli yoktur (beceriyle kazanıldı).
    func advance(to kataId: String) {
        activeBout = nil
        finishResult = nil
        AnalyticsManager.shared.track("fightarena_ladder_advance", props: ["kata": kataId])
        startBout(kataId: kataId)
    }
}
