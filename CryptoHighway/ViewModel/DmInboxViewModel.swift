//
//  DmInboxViewModel.swift
//  CryptoHighway
//
//  DM GELEN KUTUSU — M2c (2026-08-27)
//

import Combine
import Foundation

@MainActor
final class DmInboxViewModel: ObservableObject {
    /// ⚠ TEK KOPYA: rozet ve liste AYNI gerçeği okumalı. İki `@StateObject`
    /// iki istek ve bağlanabilecek tek gerçeğin olmaması demekti (sinyal
    /// ağının kayıtlı dersi).
    static let shared = DmInboxViewModel()
    private init() {}

    @Published private(set) var threads: [DmThread] = []
    @Published private(set) var yukleniyor = false

    /// Toplam okunmamış — rozet bunu okur.
    var toplamOkunmamis: Int { threads.reduce(0) { $0 + $1.okunmamis } }

    private var sonCekim: Date?
    private var cancellables = Set<AnyCancellable>()

    /// 60 sn pencere — fırtına üretmez (DailyChallenge/TrueMind emsali).
    func fetchIfStale() {
        if let s = sonCekim, Date().timeIntervalSince(s) < 60 { return }
        fetch()
    }

    func fetch() {
        sonCekim = Date()
        yukleniyor = true
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { t in
                DmThreadsService.shared.list(bearerToken: t).mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] c in
                self?.yukleniyor = false
                // ⚠ HATA SESSİZ DEĞİL AMA GÜRÜLTÜLÜ DE DEĞİL: liste boş kalır,
                // ekran "henüz mesaj yok" der. Uydurma bir sayı basılmaz.
                if case .failure = c { self?.threads = [] }
            } receiveValue: { [weak self] r in
                self?.threads = r.data
            }
            .store(in: &cancellables)
    }

    /// Sohbet açılınca okundu imle — ve listeyi YEREL olarak da düzelt ki
    /// rozet bir sonraki çekime kadar yalan söylemesin.
    func markRead(peerId: String) {
        if let i = threads.firstIndex(where: { $0.peerId == peerId }), threads[i].okunmamis > 0 {
            var kopya = threads
            let t = kopya[i]
            kopya[i] = DmThread(
                channel: t.channel, peerId: t.peerId, peerUsername: t.peerUsername,
                sonMesaj: t.sonMesaj, sonMesajAt: t.sonMesajAt, okunmamis: 0
            )
            threads = kopya
        }
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { t in
                DmThreadsService.shared.markRead(peerId: peerId, bearerToken: t)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { _ in } receiveValue: { _ in }
            .store(in: &cancellables)
    }
}
