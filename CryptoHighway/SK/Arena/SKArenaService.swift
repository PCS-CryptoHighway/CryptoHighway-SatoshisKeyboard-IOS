//
//  SKArenaService.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · ARENA sunucu köprüsü (I5-d)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Ranked rayının PVP çipi (düello) ve çekmecenin PVP ROYALE satırı. Maç
//  `sk-arena`da doğar (Server `DURUM.md` › S5-c); pozisyonlar AYRI bir emir
//  motorunda değil, M1-D terminalinin AYNI uçlarında açılır (`matchId` ile;
//  M4 notu §4.1 "emirler", §3.1). Para değiştiren her sayı sunucudan gelir
//  (§4.6). Gövdeler çıplaktır (`{ data }` zarfı yok — terminal gibi).
//
//    GET    /sk/arena/me                → derece/lig · kuyruk · canlı maç · geçmiş
//    GET    /sk/arena/queue             → gerçek bekleme, gerçek pencere, aynı süreyi bekleyen GERÇEK sayı
//    POST   /sk/arena/queue             → {durationS} (60/180/300) — bankrol + batarya eşleşme ANINDA düşer
//    DELETE /sk/arena/queue             → kuyruktan çık (para alınmadı, iade yok)
//    GET    /sk/arena/duel/:id          → iki equity, yüzde PnL, kendi pozisyonun, sonuç
//    POST   /sk/arena/duel/:id/forfeit  → pes et (kayıp; nakit yine döner)
//    POST   /sk/arena/duel/:id/rematch  → REMATCH: biten düellonun piyasası + süresiyle kuyruk (rakip yine gerçek kuyruktan)
//    GET    /sk/arena/league            → LEAGUE · AROUND YOU: ELO'na en yakın GERÇEK dereceli oyuncular (yoksa boş)
//    GET    /sk/arena/royale            → sonraki slot: gerçek koltuk sayısı, gerçek geri sayım
//    POST   /sk/arena/royale/join       → koltuk (bankrol + batarya, tek transaction)
//    POST   /sk/arena/royale/leave      → başlamadan kalk (iade)
//    GET    /sk/arena/royale/:id        → sıralı koltuklar, nextOutAt, kendi pozisyonun
//    GET    /sk/arena/board             → bugünün arena puanları (gerçek, bitmiş maçlar)
//    POST   /sk/terminal/positions + matchId · /positions/:id/close
//    WS     `sk:update` · `tur: sk:arena` {matchId, kind} → ekran REST'ten okur
//
//  ═══ DÜRÜSTLÜK ════════════════════════════════════════════════════════════
//  Bot yok: rakip ve koltuklar yalnız sunucunun satırlarıdır. Adres/oturum
//  yoksa ağa çıkılmaz → OFFLINE. 404 = bayrak kapalı → "bu sunucuda açık
//  değil". Hiçbir hata sonuç uydurmaz.
//

import Foundation

// MARK: - Sözleşme (Server `sk-arena/arena.route.ts` @openapi)

struct SKArenaLigDTO: Decodable, Equatable {
    let id: String
    let name: String
    let from: Int
}

struct SKArenaDereceDTO: Decodable, Equatable {
    let elo: Int
    let league: SKArenaLigDTO
    let wins: Int
    let losses: Int
    let draws: Int
}

/// `GET /queue` (ve `me.queue`): sırada değilsen yalnız `inQueue: false` + piyasa.
struct SKArenaKuyrukDTO: Decodable, Equatable {
    let inQueue: Bool
    let market: String
    let durationS: Int?
    let elo: Int?
    let waitedSeconds: Int?
    let windowElo: Int?
    let expiresAt: String?
    /// Aynı süreyi bekleyen GERÇEK oyuncu sayısı (sen dahil).
    let queued: Int?
}

struct SKArenaSonucDTO: Decodable, Equatable {
    /// `win` · `draw` · `loss`
    let outcome: String
    let forfeit: Bool
    let forfeitedByYou: Bool
    let eloDelta: Int
    let gold: Double
    let points: Int
}

struct SKArenaDuelloGecmisiDTO: Decodable, Equatable, Identifiable {
    let id: String
    /// `DONE` · `VOID`
    let status: String
    let market: String
    let durationS: Int
    let endsAt: String
    let youPct: Double?
    let themPct: Double?
    let opponentId: String
    let result: SKArenaSonucDTO?
    let voidReason: String?
}

struct SKArenaRoyaleGecmisiDTO: Decodable, Equatable, Identifiable {
    let id: String
    /// `DONE` · `CANCELLED`
    let status: String
    let market: String
    let slotAt: String
    let seatCount: Int
    let place: Int?
    let gold: Double?
    let points: Int?
    let cosmeticRarity: String?
    let pnlPct: Double?
}

struct SKArenaBenDTO: Decodable, Equatable {
    struct Gecmis: Decodable, Equatable {
        let duels: [SKArenaDuelloGecmisiDTO]
        let royales: [SKArenaRoyaleGecmisiDTO]
    }
    let rating: SKArenaDereceDTO
    let queue: SKArenaKuyrukDTO
    let duelId: String?
    let royaleId: String?
    let durations: [Int]
    let history: Gecmis
    let serverTime: String
}

/// Maça götürülen klavyenin anlık görüntüsü (Server `sk-arena/mac.klavye.ts`
/// `MacKlavyesi`). `tier`/`plus` nil = klavyesiz (Fun varsayılanı, 1,0×).
struct SKArenaMacKlavyesiDTO: Decodable, Equatable {
    let tier: String?
    let plus: Int?
    let leverage: Double
    let batteryGold: Double
}

struct SKArenaDuelloDTO: Decodable, Equatable {
    struct Sen: Decodable, Equatable {
        let userId: String
        let handle: String
        let elo: Int
        let equityUsd: Double?
        let pnlPct: Double?
        let cashUsd: Double
        let position: SKPozisyonDTO?
        /// Maça götürülen klavye (Server `MacKlavyesi`); eski sunucu → nil.
        let keyboard: SKArenaMacKlavyesiDTO?
    }
    struct Rakip: Decodable, Equatable {
        let userId: String
        let handle: String
        let elo: Int
        let equityUsd: Double?
        let pnlPct: Double?
        let hasPosition: Bool
        /// Rakibin maça götürdüğü klavye (Server `MacKlavyesi`); eski sunucu → nil.
        let keyboard: SKArenaMacKlavyesiDTO?
    }
    let id: String
    /// `LIVE` · `DONE` · `VOID`
    let status: String
    let market: String
    let durationS: Int
    let bankrollUsd: Double
    let startedAt: String
    let endsAt: String
    let remainingMs: Double
    /// Canlı fiyat var mı (yoksa tik durur, süre uzamaz — §4.5).
    let live: Bool
    let you: Sen
    let them: Rakip
    let result: SKArenaSonucDTO?
    let voidReason: String?

    var canli: Bool { status == "LIVE" }
}

struct SKArenaSonrakiRoyaleDTO: Decodable, Equatable {
    let id: String?
    let slotAt: String
    let lobbyOpenAt: String
    let startsInMs: Double
    let market: String
    let live: Bool
    /// GERÇEK koltuk sayısı (bot yok).
    let seatCount: Int
    let seatsMax: Int
    let seated: Bool
}

struct SKArenaRoyaleDurumuDTO: Decodable, Equatable {
    let next: SKArenaSonrakiRoyaleDTO
    /// Oturduğun (LOBBY/LIVE) royale.
    let current: String?
    let bankrollUsd: Double
    let eliminationMs: Double
}

struct SKArenaKoltukDTO: Decodable, Equatable, Identifiable {
    var id: String { userId }
    let userId: String
    let handle: String
    let you: Bool
    let joinedAt: String
    let equityUsd: Double?
    let pnlPct: Double?
    let out: Bool
    let outAt: String?
    let place: Int?
    let gold: Double?
    let points: Int?
    let cosmeticRarity: String?
    let hasPosition: Bool
    /// Koltuğun donmuş klavyesi (Server `SkRoyaleSeat` anlık görüntüsü); eski sunucu → nil.
    let keyboard: SKArenaMacKlavyesiDTO?
}

struct SKArenaRoyaleDTO: Decodable, Equatable {
    struct Sen: Decodable, Equatable {
        let userId: String
        let place: Int?
        let out: Bool
        let gold: Double?
        let points: Int?
        let cosmeticRarity: String?
        let cashUsd: Double
        let position: SKPozisyonDTO?
        /// Koltuğun donmuş klavyesi (Server `MacKlavyesi`); eski sunucu → nil.
        let keyboard: SKArenaMacKlavyesiDTO?
    }
    let id: String
    /// `LOBBY` · `LIVE` · `DONE` · `CANCELLED`
    let status: String
    let market: String
    let slotAt: String
    let lobbyOpenAt: String
    let startsInMs: Double
    let nextOutAt: String?
    let nextOutInMs: Double?
    let eliminationMs: Double
    let bankrollUsd: Double
    let live: Bool
    let seatCount: Int
    let seatsMax: Int
    let standing: Int
    /// Ayaktakiler equity'ye göre, sonra çıkanlar sıraya göre (sunucu sıralar).
    let seats: [SKArenaKoltukDTO]
    let you: Sen?
}

struct SKArenaKurulDTO: Decodable, Equatable {
    struct Satir: Decodable, Equatable {
        let rank: Int
        let userId: String
        let handle: String?
        let you: Bool
        let points: Int
        let matches: Int
    }
    let windowStart: String
    let rows: [Satir]
    let you: Satir?
    let total: Int
}

/// `GET /league` (Server `rating.ts` `ligCevresi`): sen + ELO'na en yakın en
/// çok 6 GERÇEK dereceli oyuncu, ELO azalan. Komşu yoksa `rows` boş, sen yine
/// `you` alanında (bot yok — §9 D6).
struct SKArenaLigCevresiDTO: Decodable, Equatable {
    struct Lig: Decodable, Equatable {
        let id: String
        let name: String
    }
    struct Sen: Decodable, Equatable {
        let elo: Int
        let league: Lig
        /// En az bir düello bitirdin mi (yoksa 1200 varsayılanı).
        let rated: Bool
    }
    struct Satir: Decodable, Equatable, Identifiable {
        var id: String { userId }
        let userId: String
        let handle: String
        let elo: Int
        let league: Lig
        let you: Bool
    }
    let you: Sen
    let rows: [Satir]
}

struct SKArenaKalkisDTO: Decodable, Equatable {
    let removed: Bool
    let refunded: Bool?
}

private struct SKArenaKuyrukGovdesi: Encodable { let durationS: Int }
private struct SKArenaBosGovde: Encodable {}

/// Terminalin açılış gövdesi + `matchId` (Server `terminal.schema.ts`).
private struct SKArenaAcilisGovdesi: Encodable {
    let marketId: String
    let side: String
    let margin: Double
    let mode: String
    let clientKey: String
    let matchId: String
}

// MARK: - Hata (dürüst tek satır)

enum SKArenaHatasi: Error, Equatable {
    case fiyatYok          // 409 MARKET_OFFLINE · PRICE_OFFLINE
    case mesgul            // 409 ARENA_BUSY (süren maç / kuyruk)
    case bataryaYok        // 409 NO_BATTERY
    case bakiyeYok         // 402 / 409 NO_FUNDS
    case royaleDolu        // 409 ROYALE_FULL
    case royaleBasladi     // 409 ROYALE_STARTED
    case zatenOturdun      // 409 ALREADY_SEATED
    case macBitti          // 409 MATCH_OVER · DUEL_OVER (bitmiş maça emir/pes)
    case macMesgul         // 409 MATCH_BUSY — bitiş yarışı; "yeniden dene"
    case yanlisPiyasa      // 409 MATCH_MARKET
    case pozisyonAcik      // 409 POSITION_OPEN
    case rankedKapali      // 409 RANKED_NOT_OPEN (terminal: Ranked henüz açık değil)
    case durumDegisti      // 409 POSITION_STATE_CHANGED (gözcü önce kapattı)
    case hesapGerekli      // 409 ACCOUNT_REQUIRED · 401
    case duelloSuruyor     // 409 DUEL_LIVE (rövanş: düello hâlâ sürüyor)
    case denemeRanked      // 409 TRIAL_IN_RANKED (deneme klavyesi Fun'da kalır, Ranked'e giremez)
    case klavyeDegisti     // 409 KEYBOARD_CHANGED (kuşanılmış klavye arada değişti; hiçbir şey açılmadı)
    case kopyaKapali       // 409 COPY_BLOCKED (oyuncu gizli ya da kopyayı kapattı)
    case kopyaYok          // 409 NOTHING_TO_COPY (oyuncunun açık pozisyonu yok)
    case bulunamadi        // 404 DUEL_NOT_FOUND · ROYALE_NOT_FOUND · MATCH_NOT_FOUND
    case modulKapali       // 404 (bayrak kapalı)
    case ulasilamadi       // ağ · bilinmeyen
    case sinirli           // 429 — sunucu sınırladı; bir dakika sonra yeniden (`SKIstekReddiSatiri`)
    case istekReddi        // öteki 4xx — sunucuya ULAŞILDI, isteği kabul etmedi (KARAR 97); hiçbir şey açılmadı

    /// `SKArena.strings` anahtarı (EN + TR).
    var metinAnahtari: String {
        switch self {
        case .fiyatYok: return "arena.error.offline"
        case .mesgul: return "arena.error.busy"
        case .bataryaYok: return "arena.error.battery"
        case .bakiyeYok: return "arena.error.funds"
        case .royaleDolu: return "arena.error.full"
        case .royaleBasladi: return "arena.error.started"
        case .zatenOturdun: return "arena.error.seated"
        case .macBitti: return "arena.error.over"
        case .macMesgul: return "arena.error.matchBusy"
        case .yanlisPiyasa: return "arena.error.market"
        case .pozisyonAcik: return "arena.error.open"
        case .rankedKapali: return "arena.error.ranked"
        case .durumDegisti: return "arena.error.changed"
        case .hesapGerekli: return "arena.error.account"
        case .duelloSuruyor: return "arena.error.duelLive"
        case .denemeRanked: return "arena.error.trial"
        case .klavyeDegisti: return "arena.error.keyboard"
        case .kopyaKapali: return "arena.error.copyBlocked"
        case .kopyaYok: return "arena.error.nothingToCopy"
        case .bulunamadi: return "arena.error.notFound"
        case .modulKapali: return "arena.error.closed"
        case .ulasilamadi: return "arena.error.network"
        case .sinirli: return SKIstekReddiSatiri.sinirliAnahtar
        case .istekReddi: return SKIstekReddiSatiri.anahtar
        }
    }

    /// Oyuncunun okuduğu satır. Hesap duvarı onaylı hesap cümlesidir
    /// (`sk.paket.hata.hesap`; `arena.error.account` Server'ın iç hata metni,
    /// onaylı söz değil — Blok 211, aynı rol her yüzeyde tek cümle).
    var metin: String {
        switch self {
        case .hesapGerekli: return SKM3KokDurumu.hesap.metin
        case .sinirli: return SKIstekReddiSatiri.sinirliMetin      // Localizable (SKArena tablosunda değil)
        case .istekReddi: return SKIstekReddiSatiri.metin
        default: return SKArenaMetin.t(metinAnahtari)
        }
    }

    /// Bu hata ekranı OFFLINE'a mı düşürür (tek satır değil, kök hâli).
    var baglantiHatasi: Bool { self == .modulKapali || self == .ulasilamadi || self == .hesapGerekli }

    /// Aynı isteği tekrar göndermek anlamlı mı (`MATCH_BUSY`: sunucu "yeniden dene" der).
    var yenidenDenenir: Bool { self == .macMesgul || self == .ulasilamadi || self == .fiyatYok || self == .sinirli }

    static func sinifla(_ e: Error) -> SKArenaHatasi {
        if let h = e as? SKArenaHatasi { return h }
        guard let api = e as? APIError, case .server(let status, _) = api else { return .ulasilamadi }
        switch (status, api.backendCode) {
        case (409, "MARKET_OFFLINE"), (409, "PRICE_OFFLINE"): return .fiyatYok
        case (409, "ARENA_BUSY"): return .mesgul
        case (409, "NO_BATTERY"): return .bataryaYok
        case (402, _), (409, "NO_FUNDS"): return .bakiyeYok
        case (409, "ROYALE_FULL"): return .royaleDolu
        case (409, "ROYALE_STARTED"): return .royaleBasladi
        case (409, "ALREADY_SEATED"): return .zatenOturdun
        case (409, "MATCH_OVER"), (409, "DUEL_OVER"): return .macBitti
        case (409, "MATCH_BUSY"): return .macMesgul
        case (409, "MATCH_MARKET"): return .yanlisPiyasa
        case (409, "POSITION_OPEN"): return .pozisyonAcik
        case (409, "RANKED_NOT_OPEN"): return .rankedKapali
        case (409, "POSITION_STATE_CHANGED"): return .durumDegisti
        case (409, "ACCOUNT_REQUIRED"), (401, _): return .hesapGerekli
        case (409, "DUEL_LIVE"): return .duelloSuruyor
        case (409, "TRIAL_IN_RANKED"): return .denemeRanked
        case (409, "KEYBOARD_CHANGED"): return .klavyeDegisti
        case (409, "COPY_BLOCKED"): return .kopyaKapali
        case (409, "NOTHING_TO_COPY"): return .kopyaYok
        case (404, "DUEL_NOT_FOUND"), (404, "ROYALE_NOT_FOUND"), (404, "MATCH_NOT_FOUND"): return .bulunamadi
        case (404, _): return .modulKapali
        case (429, _): return .sinirli
        case (400...499, _): return .istekReddi
        default: return .ulasilamadi
        }
    }
}

// MARK: - Servis (durumsuz; durum `SKArenaViewModel` / `SKArenaRoyaleViewModel`de)

@MainActor
final class SKArenaService {
    static let ortak = SKArenaService()

    /// Sunucunun kabul ettiği düello süreleri, saniye (Server `DUELLO_SURELERI_S`; prototip 60/180/300 s).
    static let sureler: [Int] = SKArenaSabitleri.duelloSureleriMs.map { $0 / 1_000 }

    private let client = APIClient()

    private init() {}

    /// Adres + oturum var mı — yoksa ağa çıkılmaz (OFFLINE).
    var istenebilir: Bool { SKM3Istemci.istenebilir }

    func ben() async throws -> SKArenaBenDTO {
        try await sarili { try await SKM3Istemci.al("/sk/arena/me", client: self.client) }
    }

    func kuyruk() async throws -> SKArenaKuyrukDTO {
        try await sarili { try await SKM3Istemci.al("/sk/arena/queue", client: self.client) }
    }

    func kuyrugaGir(sureS: Int) async throws -> SKArenaKuyrukDTO {
        try await sarili {
            try await SKM3Istemci.gonder("/sk/arena/queue", govde: SKArenaKuyrukGovdesi(durationS: sureS),
                                         client: self.client)
        }
    }

    func kuyruktanCik() async throws {
        try await sarili {
            let _: SKArenaKalkisDTO = try await SKM3Istemci.istek(Endpoint(path: "/sk/arena/queue", method: .DELETE),
                                                                 govde: Optional<EmptyRequestBody>.none,
                                                                 client: self.client)
        }
    }

    func duello(_ id: String) async throws -> SKArenaDuelloDTO {
        try await sarili { try await SKM3Istemci.al("/sk/arena/duel/\(id)", client: self.client) }
    }

    func pesEt(_ id: String) async throws -> SKArenaDuelloDTO {
        try await sarili {
            try await SKM3Istemci.gonder("/sk/arena/duel/\(id)/forfeit", govde: SKArenaBosGovde(), client: self.client)
        }
    }

    /// REMATCH: Server biten (DONE/VOID) düellonun piyasası ve süresiyle kuyruğa
    /// sokar; seçili süre değil, o maçın süresi. 409 DUEL_LIVE · 404 DUEL_NOT_FOUND.
    func rovans(_ id: String) async throws -> SKArenaKuyrukDTO {
        try await sarili {
            try await SKM3Istemci.gonder("/sk/arena/duel/\(id)/rematch", govde: SKArenaBosGovde(), client: self.client)
        }
    }

    func lig() async throws -> SKArenaLigCevresiDTO {
        try await sarili { try await SKM3Istemci.al("/sk/arena/league", client: self.client) }
    }

    func royaleDurumu() async throws -> SKArenaRoyaleDurumuDTO {
        try await sarili { try await SKM3Istemci.al("/sk/arena/royale", client: self.client) }
    }

    func royaleKatil() async throws -> SKArenaRoyaleDTO {
        try await sarili {
            try await SKM3Istemci.gonder("/sk/arena/royale/join", govde: SKArenaBosGovde(), client: self.client)
        }
    }

    func royaleAyril() async throws -> SKArenaKalkisDTO {
        try await sarili {
            try await SKM3Istemci.gonder("/sk/arena/royale/leave", govde: SKArenaBosGovde(), client: self.client)
        }
    }

    func royale(_ id: String) async throws -> SKArenaRoyaleDTO {
        try await sarili { try await SKM3Istemci.al("/sk/arena/royale/\(id)", client: self.client) }
    }

    func kurul() async throws -> SKArenaKurulDTO {
        try await sarili { try await SKM3Istemci.al("/sk/arena/board", client: self.client) }
    }

    /// Maç bankrolundan açılış: `mode` Fun (batarya Fun kaldıracıyla alındı —
    /// Server `stakeAl`), teminat maç nakdinin tamamı (prototip `duelTrade`).
    func ac(mac: String, pazar: String, taraf: String, teminat: Double) async throws -> SKPozisyonDTO {
        try await sarili {
            try await SKM3Istemci.gonder("/sk/terminal/positions",
                                         govde: SKArenaAcilisGovdesi(marketId: pazar, side: taraf, margin: teminat,
                                                                     mode: "fun", clientKey: UUID().uuidString,
                                                                     matchId: mac),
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
        do { return try await is_() } catch { throw SKArenaHatasi.sinifla(error) }
    }
}
