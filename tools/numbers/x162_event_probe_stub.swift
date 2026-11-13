// X162 probe ağı — GERÇEK `SKEventServisi.swift` bu sahte ağla derlenir.
// `/sk/events` yanıtları bekletilir; senaryo hangisinin ne zaman (ve hangi
// sırayla) döneceğini kendisi seçer: «geciktirilmiş eski yanıt» belirlenimli
// olarak üretilir. Ötekiler (pozisyonlar · sonuçlar · alım) hemen döner.
// Yalnız `x162_yanit_sirasi_guard` derler; uygulama hedefine girmez.

import Combine
import Foundation

enum APIError: Error {
    case server(Int, Data?)
    var backendCode: String? { nil }
}

final class APIClient { init() {} }

enum SKIstekReddiSatiri {
    static let sinirliAnahtar = "x", sinirliEnYedek = "x", anahtar = "x", enYedek = "x"
}

enum SKSesTonu { case thock, chime, hiss, click, clang }
final class SKSesCalar {
    static let ortak = SKSesCalar()
    func cal(_ t: SKSesTonu, kazanc: Double = 1) {}
}

struct SKArcadeHavuzu { let up: Double; let down: Double }
enum SKArcadeTaraf { case up, down }
enum SKArcade {
    static func katilimla(_ h: SKArcadeHavuzu, taraf: SKArcadeTaraf, miktar: Double) -> SKArcadeHavuzu { h }
    static func odemeKati(_ h: SKArcadeHavuzu, taraf: SKArcadeTaraf) -> Double { 1 }
}

enum SKM3ServisHali: Equatable { case bilinmiyor, hazir, offline }

struct SKYayinKaresi { let tur: String }

final class RealTimeCenter {
    static let shared = RealTimeCenter()
    let skUpdates = PassthroughSubject<SKYayinKaresi, Never>()
    let marketPriceUpdates = PassthroughSubject<[String: Double], Never>()
    func subscribeSk() {}
    func unsubscribeSk() {}
}

@MainActor
final class SahteAg {
    static let o = SahteAg()
    /// Bekleyen `/sk/events` istekleri, çıkış sırasıyla.
    var bekleyen: [CheckedContinuation<Data, Error>] = []
    var cikan = 0

    func iste(_ yol: String) async throws -> Data {
        if yol == "/sk/events" {
            cikan += 1
            return try await withCheckedThrowingContinuation { bekleyen.append($0) }
        }
        if yol.hasPrefix("/sk/events/positions") || yol == "/sk/events/positions" {
            return Data(#"{"positions":[],"nextBefore":null}"#.utf8)
        }
        if yol == "/sk/events/results" { return Data(#"{"results":[]}"#.utf8) }
        return Data(#"{"id":"alim-1"}"#.utf8)   // POST /sk/events/:id/position
    }

    static func liste(_ entries: Int) -> Data {
        Data(("""
        {"markets":[{"id":"m1","kind":"above","symbol":"BTCUSDT","pair":"BTC/USDT","line":70000,
        "listPrice":null,"listPriceAt":null,"openAt":"2026-11-13T00:00:00Z","lockAt":"2026-11-13T01:00:00Z",
        "resolvesAt":"2026-11-13T02:00:00Z","status":"OPEN","pools":{"yes":10,"no":10},"entries":\(entries),
        "odds":{"yes":null,"no":null},"live":true,"price":null,"resolvePrice":null,"outcome":null,
        "createdBy":null,"sourceCodes":null}],"stakes":[10],"defaultStake":10}
        """).utf8)
    }

    /// `i`. bekleyen isteği `entries` sürümüyle döndür.
    func birak(_ i: Int, entries: Int) { bekleyen.remove(at: i).resume(returning: Self.liste(entries)) }
    /// `i`. bekleyen isteği ağ düşüşüyle döndür (503).
    func dusur(_ i: Int) { bekleyen.remove(at: i).resume(throwing: APIError.server(503, nil)) }
}

enum SKM3Istemci {
    static var istenebilir: Bool { true }
    static var oturumsuz: Bool { false }
    static func al<C: Decodable>(_ yol: String, sorgu: [URLQueryItem] = [], client: APIClient) async throws -> C {
        try JSONDecoder().decode(C.self, from: try await SahteAg.o.iste(yol))
    }
    static func gonder<B: Encodable, C: Decodable>(_ yol: String, govde: B, client: APIClient) async throws -> C {
        try JSONDecoder().decode(C.self, from: try await SahteAg.o.iste(yol))
    }
    static func an(_ s: String?) -> Date? { nil }
}
