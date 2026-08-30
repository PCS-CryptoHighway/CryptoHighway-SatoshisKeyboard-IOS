//
//  TrueMindViewModel.swift
//  CryptoHighway
//
//  TRUE MIND (TME) — throttled singleton (DailyChallenge/DailyReturn emsali).
//

// ─────────────────────────────────────────────────────────────────────────────
// ⚠ TEK KOPYA, TEK GERÇEK. Aynı veriye iki `@StateObject` = iki istek ve
// bağlanabilecek TEK gerçeğin olmaması (SİNYAL AĞI adım 1'in kayıtlı dersi).
//
// 🔴 VE `askLine` BURADA SEÇİLMEZ. Sunucu tek satır üretir ve önceliği
// **ACIYA** göredir (belge §8): `slipping > debt > plan > shape > extra > crest`.
// İstemci o sırayı yeniden kurarsa iki katmanda iki öncelik doğar ve bir gün
// sessizce ayrışırlar — bu deponun en pahalı kusur ailesi.
// İstemcinin işi satırı BASMAK, seçmek değil.
// ─────────────────────────────────────────────────────────────────────────────

import Foundation
import Combine

@MainActor
final class TrueMindViewModel: ObservableObject {
    static let shared = TrueMindViewModel()
    private init() {}

    @Published private(set) var home: TmeHome?
    @Published private(set) var isLoading = false

    private var lastFetchAt: Date?
    private var cancellables = Set<AnyCancellable>()

    /// Karanlık sistemin yüzeyi olmaz: `available:false` iken HİÇBİR ŞEY çizilmez.
    var available: Bool { home?.available == true }

    /// 🔴 DÜŞÜŞ ANI — bir kereye mahsus satır (§7).
    /// *"THIS IS NOT NOTHING. It is what wanting is worth."*
    /// Tetik: skor tabana (1) düşmüş VE bu cihazda daha önce gösterilmemiş.
    /// ⚠ Bir kez gösterilince bayrak yanar; teselli tekrar edilirse teselli olmaz.
    /// ⚠ `@AppStorage` DEĞİL `UserDefaults`: o property wrapper SwiftUI'dan gelir
    /// ve bir ViewModel'e SwiftUI import etmek, katman sınırını gereksiz yere
    /// deler. Burada tutulan şey bir görünüm durumu değil, tek-atış bir BAYRAK.
    private static let floorSeenKey = "tme.floorSeen"
    var showsFloorMoment: Bool {
        guard let h = home, h.available else { return false }
        let gorulmus = UserDefaults.standard.bool(forKey: Self.floorSeenKey)
        return h.state.mindScore <= 1 && h.state.streakDays <= 1 && !gorulmus
    }
    func markFloorSeen() { UserDefaults.standard.set(true, forKey: Self.floorSeenKey) }

    /// Defter tazelemesi — 60 sn pencere (fırtına üretmez).
    func fetchIfStale() {
        if let last = lastFetchAt, Date().timeIntervalSince(last) < 60 { return }
        fetch()
    }

    func fetch() {
        lastFetchAt = Date()
        isLoading = true

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                TrueMindService.shared.getHome(bearerToken: token).mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                // ⚠ HATA SESSİZ: TME karanlıkken uç 404/403 dönebilir ve bu bir
                // arıza değildir. Yüzey zaten `available` kapısının arkasında;
                // hata mesajı basmak, olmayan bir sistemi varmış gibi gösterir.
                if case .failure = completion { self?.home = nil }
            } receiveValue: { [weak self] response in
                // K32 · RITUAL — zincir UZADIYSA usta nadir onayını verir
                // (tek-atış .readerNod; ReaderPresence dinler). Kıyas eski
                // home ile: günde bir kez doğal olarak ateşler, spam yok.
                if let eski = self?.home?.state.streakDays,
                   response.data.state.streakDays > eski {
                    NotificationCenter.default.post(
                        name: .readerNod, object: nil)
                }
                // K36 · THE GATE — "bedel" sinyali: günün planı karşılanmadıysa
                // dünya SOLUK kalır; karşılandığı an RENKLENİR. MainTabView
                // VM observe EDEMEZ (build 214 mührü) → event köprüsü: durum
                // yalnız DEĞİŞTİĞİNDE post edilir (kök re-render'ı fetch
                // frekansına değil, gerçek geçişe bağlı).
                let yeniAcik = !(response.data.available)
                    || response.data.today.planMet
                let eskiAcik = self.map {
                    $0.home == nil || !($0.home!.available)
                        || $0.home!.today.planMet
                } ?? true
                if yeniAcik != eskiAcik {
                    NotificationCenter.default.post(
                        name: .gateChanged, object: yeniAcik)
                }
                self?.home = response.data
            }
            .store(in: &cancellables)
    }
}
