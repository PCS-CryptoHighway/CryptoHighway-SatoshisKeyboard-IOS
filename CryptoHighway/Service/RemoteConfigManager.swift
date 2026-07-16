//
//  RemoteConfigManager.swift
//  CryptoHighway
//
//  FAZ-0 — sunucu feature-flag'lerinin istemci okuma katmanı.
//  Master plan kuralı: her yeni özellik `*_ENABLED` flag'iyle KAPALI doğar;
//  UI, flag'i buradan okur (dark-launch). Launch'ta bir kez fetch edilir,
//  UserDefaults'a cache'lenir → offline/ilk-frame'de son bilinen set geçerli.
//

import Combine
import Foundation

struct RemoteFlag: Decodable {
    let enabled: Bool
    // payload serbest JSON — Faz-1+ ihtiyaç oldukça tiplenir.
}

private struct FlagsResponse: Decodable {
    let data: [String: RemoteFlag]
}

@MainActor
final class RemoteConfigManager: ObservableObject {
    static let shared = RemoteConfigManager()

    @Published private(set) var flags: [String: Bool] = [:]

    private let client = APIClient()
    private var cancellables = Set<AnyCancellable>()
    private static let cacheKey = "remoteConfig.flags.v1"

    private init() {
        // İlk frame: son bilinen set (soğuk açılışta network beklenmez).
        if let cached = UserDefaults.standard.dictionary(forKey: Self.cacheKey) as? [String: Bool] {
            flags = cached
        }
    }

    /// Bilinmeyen/gelmemiş flag = KAPALI (dark-launch güvenli tarafı).
    func isEnabled(_ key: String) -> Bool {
        flags[key] ?? false
    }

    /// Login sonrası (ve foreground dönüşlerinde) çağrılır.
    func refresh() {
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token -> AnyPublisher<FlagsResponse, Error> in
                let endpoint = Endpoint(path: "/config/flags", method: .GET)
                return self.client.send(
                    endpoint,
                    body: Optional<EmptyRequestBody>.none,
                    additionalHeaders: ["Authorization": "Bearer \(token)"]
                )
                .mapError { $0 as Error }
                .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { completion in
                if case .failure = completion {
                    // Sessiz düş: cache'teki set geçerli kalır (flag'ler kritik yol değil).
                }
            } receiveValue: { [weak self] response in
                guard let self else { return }
                let mapped = response.data.mapValues { $0.enabled }
                self.flags = mapped
                UserDefaults.standard.set(mapped, forKey: Self.cacheKey)
            }
            .store(in: &cancellables)
    }
}
