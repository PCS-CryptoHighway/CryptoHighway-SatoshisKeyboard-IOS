// X162 Royale probe — gerçek `SKArenaRoyaleViewModel.swift` + gerçek Arena DTO'ları (`SKArenaService.swift`in
// `SKArenaHatasi`ndan önceki metni, değiştirilmeden) bu sahte servis ve WS karesiyle derlenir.
import Combine
import Foundation
import SwiftUI

enum SKM3ServisHali: Equatable { case bilinmiyor, hazir, offline }
enum SKM3Istemci { static var oturumsuz: Bool { false } }

public struct SKYayinKaresi {
    public let tur: String
    public let alanlar: [String: Any]
    public func metin(_ anahtar: String) -> String? { alanlar[anahtar] as? String }
}

final class SahteRTServis { let skPositionClosedUpdates = PassthroughSubject<Data, Never>() }
final class RealTimeCenter {
    static let shared = RealTimeCenter()
    let service = SahteRTServis()
    let skUpdates = PassthroughSubject<SKYayinKaresi, Never>()
    func subscribeSk() {}
    func unsubscribeSk() {}
    func subscribeSkOda(_ id: String) {}
    func unsubscribeSkOda(_ id: String) {}
}

enum SKSesTonu { case hiss, whoosh, thock, clang, zap, stamp, heartbeat, chime }
final class SKSesCalar {
    static let ortak = SKSesCalar()
    func cal(_ t: SKSesTonu, kazanc: Double = 1, perde: Double = 1) {}
}
enum SKParcacikTuru { case keycap }
final class SKParcacikHavuzu {
    static let ortak = SKParcacikHavuzu()
    func yay(_ t: SKParcacikTuru, nokta: CGPoint, sayi: Int, guc: Double) {}
}
enum SKArenaMetin {
    static func t(_ k: String) -> String { k }
    static func f(_ k: String, _ a: CVarArg...) -> String { k }
    static func sira(_ n: Int) -> String { "\(n)" }
}
enum AppLocale { static var paraDili: String { "en" } }
enum SKSanalDolar { static func pnl(_ v: Double, dil: String) -> String { "\(v)" } }
func skParaYonRengi(_ v: Double) -> Color { .clear }
extension Color {
    static var rdlVurgu: Color { .clear }
    static var rdlZarar: Color { .clear }
}

struct SKArenaAfis: Equatable { let id: Int; let metin: String; let renk: Color }
enum SKArenaEylem: Equatable { case long, short, kapat }
struct SKPozisyonDTO: Decodable, Equatable { let id: String; let side: String }
struct SKKapaliIslemDTO: Decodable, Equatable { let id: String; let pnlNetUsd: Double }

enum SKArenaHatasi: Error, Equatable {
    case macBitti, durumDegisti, modulKapali, hesapGerekli, ulasilamadi
    var baglantiHatasi: Bool { self == .modulKapali || self == .hesapGerekli || self == .ulasilamadi }
    static func sinifla(_ e: Error) -> SKArenaHatasi { .ulasilamadi }
}

final class SKArenaService {
    static let ortak = SKArenaService()
    var istenebilir: Bool { true }
    @MainActor func ben() async throws -> SKArenaBenDTO { try await SahteAg.o.bekle("ben") }
    @MainActor func royaleDurumu() async throws -> SKArenaRoyaleDurumuDTO { try await SahteAg.o.bekle("durum") }
    @MainActor func royaleKatil() async throws -> SKArenaRoyaleDTO { try await SahteAg.o.bekle("katil") }
    @MainActor func royaleAyril() async throws -> SKArenaKalkisDTO { try await SahteAg.o.bekle("ayril") }
    @MainActor func royale(_ id: String) async throws -> SKArenaRoyaleDTO { try await SahteAg.o.bekle("royale") }
    @MainActor func ac(mac: String, pazar: String, taraf: String, teminat: Double) async throws -> SKPozisyonDTO { try await SahteAg.o.bekle("ac") }
    @MainActor func kapat(_ pozisyon: String) async throws -> SKKapaliIslemDTO { try await SahteAg.o.bekle("kapat") }
}
