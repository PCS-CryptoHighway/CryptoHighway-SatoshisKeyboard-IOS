//
//  WitnessService.swift
//  CryptoHighway
//
//  THE WITNESS — başkasının vitrinini OKUMA ucu (F21.6, 2026-09-10).
//  YALNIZ OKUR. Slot satın alma (`ShowcaseService.updateShowcase` / kozmetik
//  akışı) bu dosyaya girmez; görünürlük satılmaz, kazanılır.
//
//  ÇAPA `username`, ham `userId` DEĞİL. Sıralama satırı iç anahtarı bilerek
//  siler (`leaderboard.service.ts` → `delete r._userId`); arkadaş satırı ise
//  `friend.id` taşır. Uç `username` üzerinden konuşunca iki yüzey TEK uçtan
//  beslenir ve bir kimlik sızıntısı yolu hiç doğmaz.
//
import Combine
import Foundation

final class WitnessService {
    static let shared = WitnessService()
    private let client = APIClient()
    private init() {}

    /// GET /showcases/:username — kimlik ZORUNLU (sunucu `authenticator` arkasında).
    /// Kapalı vitrin 200 döner: `state: UNWITNESSED` + kuralın kendisi zarfta.
    func read(username: String, bearerToken: String) -> AnyPublisher<WitnessResponse, APIError> {
        let endpoint = Endpoint(path: "/showcases/\(username)", method: .GET)
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }
}
