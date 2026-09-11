//
//  EnvanterHaritasiService.swift
//  CryptoHighway
//
//  ENVANTER HARİTASI UCU — `GET /users/:id/items/harita` (2026-09-10)
//
//  Tek çağrı, sayfasız: harita katalogun tamamıdır (41 kalem sınıfı), ikinci
//  bir "hasMore" döngüsü gerekmez. Yetki kapısı SUNUCUDADIR (`user.route.ts`
//  `requireSelfOrAdmin`); burada ikinci bir kapı yazılmaz.
//
//  ⚠ Yol sunucunun `user.item.route.ts` dosyasındaki `router.get('/harita'`
//    ile aynıdır ve nöbet (`envanter_haritasi_guard.py` Y1) bunu diskte
//    doğrular: rota taşınırsa istemci sessizce 404 yemez, kırmızı yanar.
//
import Combine
import Foundation

final class EnvanterHaritasiService {
    static let shared = EnvanterHaritasiService()
    private let client = APIClient()
    private init() {}

    func getHarita(userId: String, bearerToken: String) -> AnyPublisher<
        EnvanterHaritasiYaniti, APIError
    > {
        let endpoint = Endpoint(path: "/users/\(userId)/items/harita", method: .GET)
        return client.send(
            endpoint,
            body: Optional<EmptyRequestBody>.none,
            additionalHeaders: ["Authorization": "Bearer \(bearerToken)"]
        )
    }
}
