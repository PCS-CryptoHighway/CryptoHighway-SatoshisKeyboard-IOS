//
//  MarketingConsentViewModel.swift
//  CryptoHighway
//
//  §10 C·SOR — pazarlama rızası (KVKK + 6563/İYS).
//
//  🔴 BU EKRANIN SESSİZ KUSURU: `Marketing` toggle'ı `allowedTopics`e
//  yazıyordu ve oyuncu "açtım" sanıyordu — ama sunucu kampanyayı KANITLI
//  RIZA olmadan göndermiyor. Yani toggle açıktı, kanal KAPALIYDI ve kimse
//  bunu söylemiyordu.
//
//  Rıza artık tercihten AYRI ve AÇIK olarak sorulur; toggle yalnızca
//  onaydan SONRA açılır.
//

import Combine
import Foundation

final class MarketingConsentViewModel: ObservableObject {
    static let shared = MarketingConsentViewModel()

    @Published var state: MarketingConsentState? = nil
    @Published var isWorking = false
    @Published var errorMessage: String? = nil

    private var cancellables = Set<AnyCancellable>()
    private init() {}

    var granted: Bool { state?.granted == true }
    /// Eldeki rıza eski bir metne aitse yeniden sorulmalı.
    var needsRenewal: Bool { state?.needsRenewal == true }

    func fetch() {
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { t in ConsentService.shared.getMarketing(bearerToken: t).mapError { $0 as Error } }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] c in
                if case .failure(let e) = c {
                    self?.errorMessage = ErrorMapper.toAppError(e).localizedDescription
                }
            } receiveValue: { [weak self] r in self?.state = r.data }
            .store(in: &cancellables)
    }

    /// AÇIK rıza. `onDone(true)` yalnız sunucu KAYDI YAZDIKTAN sonra —
    /// istemci "başardı" varsaymaz.
    func grant(source: String = "SETTINGS", onDone: @escaping (Bool) -> Void = { _ in }) {
        guard !isWorking else { return }
        isWorking = true
        errorMessage = nil
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { t in ConsentService.shared.grantMarketing(source: source, bearerToken: t).mapError { $0 as Error } }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] c in
                self?.isWorking = false
                if case .failure(let e) = c {
                    self?.errorMessage = ErrorMapper.toAppError(e).localizedDescription
                    onDone(false)
                }
            } receiveValue: { [weak self] r in
                self?.state = r.data
                onDone(r.data.granted)
            }
            .store(in: &cancellables)
    }

    /// RET — her koşulda çalışır. Başarısız olsaydı kullanıcı "hâlâ
    /// gönderiliyorum" sanısına düşerdi.
    func revoke(onDone: @escaping (Bool) -> Void = { _ in }) {
        guard !isWorking else { return }
        isWorking = true
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { t in ConsentService.shared.revokeMarketing(bearerToken: t).mapError { $0 as Error } }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] c in
                self?.isWorking = false
                if case .failure(let e) = c {
                    self?.errorMessage = ErrorMapper.toAppError(e).localizedDescription
                    onDone(false)
                }
            } receiveValue: { [weak self] r in
                self?.state = r.data
                onDone(true)
            }
            .store(in: &cancellables)
    }
}
