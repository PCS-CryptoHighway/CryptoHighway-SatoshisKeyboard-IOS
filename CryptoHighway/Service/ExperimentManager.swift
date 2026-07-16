//
//  ExperimentManager.swift
//  CryptoHighway
//
//  FAZ-0 — A/B varyant atamalarının istemci katmanı. Atama SUNUCUDA
//  deterministik yapılır (hash(userId+salt)%100) ve persist edilir;
//  istemci yalnız okur + cache'ler. Bilinmeyen deney = "control" davranışı
//  (varyant yokmuş gibi) — deney altyapısı asla kritik yolu bloklamaz.
//

import Combine
import Foundation

private struct AssignmentsResponse: Decodable {
    let data: [String: String]
}

@MainActor
final class ExperimentManager: ObservableObject {
    static let shared = ExperimentManager()

    @Published private(set) var assignments: [String: String] = [:]

    private let client = APIClient()
    private var cancellables = Set<AnyCancellable>()
    private static let cacheKey = "experiments.assignments.v1"

    private init() {
        if let cached = UserDefaults.standard.dictionary(forKey: Self.cacheKey) as? [String: String] {
            assignments = cached
        }
    }

    /// nil = deney yok/atanmamış → çağıran default (control) davranışı kullanır.
    func variant(for experimentKey: String) -> String? {
        assignments[experimentKey]
    }

    func refresh() {
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token -> AnyPublisher<AssignmentsResponse, Error> in
                let endpoint = Endpoint(path: "/experiments/assignments", method: .GET)
                return self.client.send(
                    endpoint,
                    body: Optional<EmptyRequestBody>.none,
                    additionalHeaders: ["Authorization": "Bearer \(token)"]
                )
                .mapError { $0 as Error }
                .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { _ in
                // Sessiz düş — cache geçerli kalır.
            } receiveValue: { [weak self] response in
                guard let self else { return }
                self.assignments = response.data
                UserDefaults.standard.set(response.data, forKey: Self.cacheKey)
            }
            .store(in: &cancellables)
    }
}
