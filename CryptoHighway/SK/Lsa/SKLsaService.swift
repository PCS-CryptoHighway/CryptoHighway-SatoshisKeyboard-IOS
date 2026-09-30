//
//  SKLsaService.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · LSA odak seansının sunucu köprüsü (I5-b)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Ranked rayının LSA çipi: tek coin, tek saat, 1.000 $ bankrol. Seans
//  `sk-lfk`de doğar; pozisyonlar AYRI bir emir motorunda değil, M1-D
//  terminalinin AYNI uçlarında açılır (`matchId` ile; M4 notu §4.1
//  "emirler", §3.1). Para değiştiren her sayı sunucudan gelir (§4.6).
//
//    GET  /sk/lfk/me                         → açık seans (varsa) + takılı eşyalar
//    POST /sk/lfk/focus/start                → {durationS, market, clientKey} → seans
//    GET  /sk/lfk/focus/:id                  → seansın hâli; vade geldiyse sunucu bitirir
//    POST /sk/lfk/focus/:id/power            → Lock-on · Lucky Strike (eşya başına bir kez)
//    POST /sk/lfk/focus/:id/end              → erken bitiş (idempotent; fiyat yoksa 409 MARKET_OFFLINE, seans açık kalır)
//    GET  /sk/terminal/markets               → coin listesi + besleme hâli (OKUNUR)
//    POST /sk/terminal/positions  + matchId  → maç bankrolundan açılış
//    POST /sk/terminal/positions/:id/close   → kapanış karnesi (ödeme maç nakdine)
//    WS   `sk:update` · `tur: sk:lfk` {matchId, kind: ended} → seans REST'ten okunur
//    WS   `positionClosedDetail` (SK_1 karnesi) → gözcü kapattıysa pozisyon düşer
//
//  ═══ BİRLEŞİM (M4 notu §9 D9) ════════════════════════════════════════════
//  Bu servis I5-b'nin kendi dosyasıdır; birleşimde (I5-f) `SKLfkService`e
//  iner — tek dokunuş. Terminalin servisine (`SKTerminalServisi`) YAZILMAZ:
//  onun açılış gövdesinde `matchId` yok ve pozisyon listesi maç satırlarını
//  bilerek göstermez (Server §3.1). DTO tipleri oradan OKUNUR.
//
//  ═══ DÜRÜSTLÜK ════════════════════════════════════════════════════════════
//  Adres/oturum yoksa ağa çıkılmaz → OFFLINE. 404 = bayrak kapalı → "bu
//  sunucuda açık değil". Hiçbir hata sonuç uydurmaz; seans sonucu yalnız
//  sunucunun `result`ıdır.
//

import Foundation

// MARK: - Sözleşme (Server `sk-lfk/lfk.service.ts` OdakSeansi · LfkEsya · LfkBen)

/// Eşyanın ekranın okuduğu kısmı. Ad ve güç adı `baseId`den yerelleştirilir.
struct SKLsaEsyaDTO: Decodable, Equatable, Identifiable {
    struct Aktif: Decodable, Equatable {
        let id: String
        let durationMs: Double
    }
    let id: String
    let baseId: String
    let rarity: String
    let plus: Int
    let roll: Double
    let affix: String
    let affixRoll: Double
    let active: Aktif

    /// Saf çekirdeğin eşyası (önizleme etkileri için); tanınmayan kimlik = nil.
    var cekirdek: SKLfkEsya? {
        guard let t = SKLfkTaban(rawValue: baseId), let n = SKLfkNadirlik(rawValue: rarity),
              let e = SKLfkEk(rawValue: affix) else { return nil }
        return SKLfkEsya(taban: t, nadirlik: n, arti: plus, zar: roll, ek: e, ekZar: affixRoll)
    }

    /// Odakta çalışan iki güçten biri mi (Server `FOCUS_ACTIVES`).
    var odakGucu: Bool { active.id == "lock-on" || active.id == "lucky-strike" }
}

struct SKLsaGucDTO: Decodable, Equatable {
    let itemId: String
    /// Sunucu saati, ms.
    let at: Double
}

struct SKLsaSonucDTO: Decodable, Equatable {
    struct Dusus: Decodable, Equatable {
        let kind: String
        let gold: Double?
    }
    let points: Int
    let grade: String
    let gold: Double
    let equityEndP1x: Double
    let pnlPct: Double
    let trades: Int
    let wins: Int
    let maxCombo: Int
    let drops: [Dusus]
    let items: [SKLsaEsyaDTO]
    let voidReason: String?
}

struct SKLsaSeansDTO: Decodable, Equatable {
    struct Batarya: Decodable, Equatable { let gold: Double }
    let sessionId: String
    /// `OPEN` · `DONE` · `VOID`
    let status: String
    let market: String
    let durationS: Int
    let startedAt: String
    let endsAt: String
    let remainingMs: Double
    /// Maç nakdi (açık pozisyonun teminatı hariç), P1X.
    let bankrollP1x: Double
    let stakeP1x: Double
    let battery: Batarya
    let loadout: [SKLsaEsyaDTO]
    let powers: [SKLsaGucDTO]
    let result: SKLsaSonucDTO?

    var acik: Bool { status == "OPEN" }
}

/// Bugünün LFK kurulu (Server `board.reader.ts` `lfkBoard`): LASER + odak
/// koşularının GERÇEK satırları, kullanıcı başına en iyisi; kimse yoksa boş.
struct SKLsaKurulDTO: Decodable, Equatable {
    struct Satir: Decodable, Equatable {
        let rank: Int
        let score: Int
        let runs: Int
        let you: Bool
    }
    let windowStart: String
    let rows: [Satir]
    let you: Satir?
    let total: Int
}

struct SKLsaBenDTO: Decodable, Equatable {
    let loadout: [SKLsaEsyaDTO]
    let openFocus: SKLsaSeansDTO?
    let board: SKLsaKurulDTO
}

/// `sk-lfk` gövdesi `{ data }` zarfındadır (M4 notu §4 başlığı); terminal uçları çıplaktır.
private struct SKLsaZarf<T: Decodable>: Decodable { let data: T }

private struct SKLsaBaslatGovdesi: Encodable {
    let durationS: Int
    let market: String
    let clientKey: String
}

private struct SKLsaGucGovdesi: Encodable {
    let itemId: String
}

/// Erken bitişin gövdesi boş nesnedir (`{}`).
private struct SKLsaBosGovde: Encodable {}

/// Terminalin açılış gövdesi + `matchId` (Server `terminal.schema.ts`).
private struct SKLsaAcilisGovdesi: Encodable {
    let marketId: String
    let side: String
    let margin: Double
    let mode: String
    let clientKey: String
    let matchId: String
}

// MARK: - Hata (dürüst tek satır)

enum SKLsaHatasi: Error, Equatable {
    case fiyatYok          // 409 MARKET_OFFLINE · PRICE_OFFLINE
    case seansAcik         // 409 FOCUS_OPEN
    case bataryaYok        // 409 NO_BATTERY
    case bakiyeYok         // 409/402 NO_FUNDS
    case seansBitti        // 409 SESSION_ENDED · MATCH_ENDED
    case gucKullanildi     // 409 POWER_USED
    case pozisyonAcik      // 409 POSITION_OPEN
    case durumDegisti      // 409 POSITION_STATE_CHANGED (gözcü önce kapattı)
    case hesapGerekli      // 409 ACCOUNT_REQUIRED · 401
    case modulKapali       // 404 (bayrak kapalı)
    case ulasilamadi       // ağ · bilinmeyen

    /// `SKLfk.strings` anahtarı (EN + TR).
    var metinAnahtari: String {
        switch self {
        case .fiyatYok: return "lsa.error.offline"
        case .seansAcik: return "lsa.error.busy"
        case .bataryaYok: return "lsa.error.battery"
        case .bakiyeYok: return "lsa.error.funds"
        case .seansBitti: return "lsa.error.ended"
        case .gucKullanildi: return "lsa.error.power"
        case .pozisyonAcik: return "lsa.error.open"
        case .durumDegisti: return "lsa.error.changed"
        case .hesapGerekli: return "lsa.error.account"
        case .modulKapali: return "lsa.error.closed"
        case .ulasilamadi: return "lsa.error.network"
        }
    }

    /// Bu hata ekranı OFFLINE'a mı düşürür (oyuncuya tek satır değil, kök hâli).
    var baglantiHatasi: Bool { self == .modulKapali || self == .ulasilamadi || self == .hesapGerekli }

    static func sinifla(_ e: Error) -> SKLsaHatasi {
        if let h = e as? SKLsaHatasi { return h }
        guard let api = e as? APIError, case .server(let status, _) = api else { return .ulasilamadi }
        switch (status, api.backendCode) {
        case (409, "MARKET_OFFLINE"), (409, "PRICE_OFFLINE"): return .fiyatYok
        case (409, "FOCUS_OPEN"): return .seansAcik
        case (409, "NO_BATTERY"): return .bataryaYok
        case (402, _), (409, "NO_FUNDS"): return .bakiyeYok
        case (409, "SESSION_ENDED"), (409, "MATCH_ENDED"): return .seansBitti
        case (409, "POWER_USED"): return .gucKullanildi
        case (409, "POSITION_OPEN"): return .pozisyonAcik
        case (409, "POSITION_STATE_CHANGED"): return .durumDegisti
        case (409, "ACCOUNT_REQUIRED"), (401, _): return .hesapGerekli
        case (404, _): return .modulKapali
        default: return .ulasilamadi
        }
    }
}

// MARK: - Servis (durumsuz; durum `SKLsaViewModel`de)

@MainActor
final class SKLsaService {
    static let ortak = SKLsaService()

    /// Sunucunun kabul ettiği süreler, saniye (Server `FOCUS_DURATIONS_S`; prototip 60/180/300 s).
    static let sureler: [Int] = SKLsaSabitleri.surelerMs.map { $0 / 1_000 }

    private let client = APIClient()

    private init() {}

    /// Adres + oturum var mı — yoksa ağa çıkılmaz (OFFLINE).
    var istenebilir: Bool { SKM3Istemci.istenebilir }

    func ben() async throws -> SKLsaBenDTO {
        try await sarili { let z: SKLsaZarf<SKLsaBenDTO> = try await SKM3Istemci.al("/sk/lfk/me", client: self.client); return z.data }
    }

    func pazarlar() async throws -> [SKPazarDTO] {
        try await sarili { try await SKM3Istemci.al("/sk/terminal/markets", client: self.client) }
    }

    func baslat(sureS: Int, pazar: String, anahtar: String) async throws -> SKLsaSeansDTO {
        try await sarili {
            let z: SKLsaZarf<SKLsaSeansDTO> = try await SKM3Istemci.gonder(
                "/sk/lfk/focus/start",
                govde: SKLsaBaslatGovdesi(durationS: sureS, market: pazar, clientKey: anahtar),
                client: self.client)
            return z.data
        }
    }

    func seans(_ id: String) async throws -> SKLsaSeansDTO {
        try await sarili { let z: SKLsaZarf<SKLsaSeansDTO> = try await SKM3Istemci.al("/sk/lfk/focus/\(id)", client: self.client); return z.data }
    }

    func guc(_ id: String, esya: String) async throws -> SKLsaSeansDTO {
        try await sarili {
            let z: SKLsaZarf<SKLsaSeansDTO> = try await SKM3Istemci.gonder(
                "/sk/lfk/focus/\(id)/power", govde: SKLsaGucGovdesi(itemId: esya), client: self.client)
            return z.data
        }
    }

    /// Erken bitiş: gövde yok (sunucu seansın kendi pozisyonlarını kapatır).
    /// DONE/VOID seans aynen döner; açık pozisyon varken canlı fiyat yoksa 409 `MARKET_OFFLINE`.
    func bitir(_ id: String) async throws -> SKLsaSeansDTO {
        try await sarili {
            let z: SKLsaZarf<SKLsaSeansDTO> = try await SKM3Istemci.gonder(
                "/sk/lfk/focus/\(id)/end", govde: SKLsaBosGovde(), client: self.client)
            return z.data
        }
    }

    /// Maç bankrolundan açılış: `mode` Fun (seansın bataryası Fun kaldıracıyla
    /// alındı — Server `odakBasla`), teminat nakdin tamamı (prototip `focusTrade`).
    func ac(seans: String, pazar: String, taraf: String, teminat: Double) async throws -> SKPozisyonDTO {
        try await sarili {
            try await SKM3Istemci.gonder("/sk/terminal/positions",
                                         govde: SKLsaAcilisGovdesi(marketId: pazar, side: taraf, margin: teminat,
                                                                   mode: "fun", clientKey: UUID().uuidString,
                                                                   matchId: seans),
                                         client: self.client)
        }
    }

    func kapat(_ pozisyon: String) async throws -> SKKapaliIslemDTO {
        try await sarili {
            try await SKM3Istemci.gonder("/sk/terminal/positions/\(pozisyon)/close",
                                         govde: SKKapanisIstegi(clientKey: UUID().uuidString),
                                         client: self.client)
        }
    }

    private func sarili<T>(_ is_: () async throws -> T) async throws -> T {
        do { return try await is_() } catch { throw SKLsaHatasi.sinifla(error) }
    }
}
