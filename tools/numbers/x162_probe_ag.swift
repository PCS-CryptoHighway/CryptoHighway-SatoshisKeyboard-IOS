// X162 probe ağı (ortak) — GERÇEK VM/servis dosyaları bu sahte ağla swiftc'de derlenir.
// Her istek BEKLETİLİR; senaryo hangi yanıtın ne zaman, hangi sırayla döneceğini seçer:
// «geciktirilmiş eski yanıt» belirlenimli üretilir. Yalnız `x162_yanit_sirasi_guard` derler.

import Combine
import Foundation

enum APIError: Error {
    case server(Int, Data?)
    var backendCode: String? { nil }
}

struct AppError: Error {
    let localizedMessage: String
}

enum ErrorMapper {
    static func toAppError(_ e: Error) -> AppError { AppError(localizedMessage: "\(e)") }
}

final class FirebaseAuthService {
    static let shared = FirebaseAuthService()
    struct Kullanici { let uid = "u-probe" }
    var currentUser: Kullanici? = Kullanici()
    func getTokenAsync() -> AnyPublisher<String, Error> {
        Just("t-probe").setFailureType(to: Error.self).eraseToAnyPublisher()
    }
}

final class SahteAg {
    static let o = SahteAg()
    struct Bekleyen {
        let ad: String
        let bitir: (Result<Any, Error>) -> Void
    }
    var bekleyen: [Bekleyen] = []
    var cikan: [String] = []

    /// Bekletilen istek: yanıtı senaryo `birak`/`dusur` ile verir.
    func iste<T, E: Error>(_ ad: String, _: T.Type = T.self, _: E.Type = E.self) -> AnyPublisher<T, E> {
        let s = PassthroughSubject<T, E>()
        cikan.append(ad)
        bekleyen.append(Bekleyen(ad: ad) { r in
            switch r {
            case .success(let v):
                s.send(v as! T)
                s.send(completion: .finished)
            case .failure(let e):
                s.send(completion: .failure(e as! E))
            }
        })
        return s.eraseToAnyPublisher()
    }

    /// `async throws` servisler için aynı bekletme (Royale · Arena · SK servisleri).
    @MainActor
    func bekle<T>(_ ad: String, _: T.Type = T.self) async throws -> T {
        cikan.append(ad)
        let v: Any = try await withCheckedThrowingContinuation { (c: CheckedContinuation<Any, Error>) in
            bekleyen.append(Bekleyen(ad: ad) { r in c.resume(with: r) })
        }
        return v as! T
    }

    func sayi(_ ad: String) -> Int { bekleyen.filter { $0.ad == ad }.count }

    /// `ad` adlı bekleyenlerin `kacinci`sini (çıkış sırasıyla, 0 = en eski) `deger` ile döndür.
    func birak(_ ad: String, _ kacinci: Int, _ deger: Any) {
        let i = bekleyen.indices.filter { bekleyen[$0].ad == ad }[kacinci]
        bekleyen.remove(at: i).bitir(.success(deger))
    }

    func dusur(_ ad: String, _ kacinci: Int, _ hata: Error) {
        let i = bekleyen.indices.filter { bekleyen[$0].ad == ad }[kacinci]
        bekleyen.remove(at: i).bitir(.failure(hata))
    }
}

enum ProbeSaat {
    /// Ana kuyruğa (`receive(on: .main)`) ve görevlere fırsat ver.
    @MainActor
    static func sakin() async {
        for _ in 0..<40 {
            await Task.yield()
            try? await Task.sleep(nanoseconds: 1_000_000)
        }
    }

    @MainActor
    static func bekle(_ ad: String, _ n: Int) async -> Bool {
        for _ in 0..<3000 {
            if SahteAg.o.sayi(ad) >= n { return true }
            await Task.yield()
            try? await Task.sleep(nanoseconds: 1_000_000)
        }
        return false
    }
}
