//
//  SKPiyasaServisi.swift
//  CryptoHighway · Satoshi's Keyboard · M3 · manipülasyon + token lansmanı köprüsü (I4-B)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  `sk-piyasa` modülünün (Server-m3-piyasa · S4-C) iOS yarısı. Manipulation
//  ve Token Launch ekranları TEK servisten okur: enstrüman = gerçek oyuncu
//  lansmanı, defter = gerçek limit emirleri, fiyat = eğri. İstemcide para
//  matematiği YOK: her sayı sunucudan gelir, ekran yalnız çizer.
//
//  ═══ SÖZLEŞME (Server-m3-piyasa/DURUM.md › S4-C sözleşme tablosu, birebir) ══
//    GET  /sk/launch/feed · POST /sk/launch · GET /sk/launch/:id
//    POST /sk/launch/:id/trade · POST /sk/launch/:id/claim-fees
//    GET  /sk/manip/instruments · GET /sk/manip/:inst/book
//    POST /sk/manip/:inst/order · DELETE /sk/manip/order/:id
//    POST /sk/manip/:inst/position · POST /sk/manip/position/:id/close
//    GET  /sk/manip/positions · GET /sk/manip/:inst/tape · GET /sk/manip/:inst/whales
//    GET  /sk/manip/board · GET /sk/manip/:inst/me
//  Bayraklar `SK_LAUNCH_ENABLED` · `SK_MANIP_ENABLED` KAPALI doğar → 404 =
//  modül bu sunucuda açık değil (dürüst satır, sahte kart yok).
//
//  ═══ ÜÇ DÜRÜST HÂL ════════════════════════════════════════════════════════
//  OFFLINE (adres yok · oturum yok · ağ yok) · KAPALI (404 / hesap gerek) ·
//  BOŞ (200, kimse lansman yapmamış). Üçü de ekranın kendi satırıdır; örnek
//  veri, kayıt oynatma, tohumdan kalabalık YOK (plan §0.3).
//
//  ═══ WS (M3-MIMARI-NOTU §4.3 · S4-A açar) ═════════════════════════════════
//  Konu `'sk'`, alt türler `sk:token {launchId, seq}` · `sk:manip
//  {instrument}`. Sunucu tarafı S4-A birleşince açılır; bu dosya o güne dek
//  konuya ABONE OLMAZ (`ws_sozlugu_guard` Y4). Kanal adı ve alt tür sözlüğü
//  TEK yerde (`SKPiyasaKanali`): S4-A bağlayınca `sinyal(_:)` çağrılır,
//  ekranlar REST'ten yeniden okur — mesajın kendisi veri taşımaz.
//
//  ═══ TAZELEME ≤ 4 Hz (§6) ═════════════════════════════════════════════════
//  Defter/şerit okumaları `SKPiyasaNabzi` ile 250 ms'ye kenetlenir: art arda
//  gelen sinyaller tek okumaya iner. Sinyal yokken ekran 5 sn'de bir okur
//  (WS gelince bu yedek kalır; uyanıştaki 500 ms yoklama TAŞINMADI).
//

import Combine
import FirebaseAuth
import Foundation
import Observation

// MARK: - Sözleşme · Token Launch

struct SKLansmanKartiDTO: Decodable, Identifiable, Equatable {
    let id: String
    let ticker: String
    let name: String
    let glyph: Int
    let mine: Bool
    /// `new · pumping · dumping · bonding · graduated · rugged · expired`
    let status: String
    let launchedAt: String
    let lastTradeAt: String
    let priceUsd: Double
    let marketCapUsd: Double
    /// 0…1, eğrinin dolma oranı.
    let graduation: Double
    let change5m: Double
    let holders: Int
    let volumeUsd: Double
    let antiSniper: Bool
    let vestPct: Int
    let trades: Int
}

struct SKEgriDTO: Decodable, Equatable {
    let priceUsd: Double
    let marketCapUsd: Double
    let raisedUsd: Double
    let graduationUsd: Double
    let graduation: Double
    let graduated: Bool
    let feeBpsNow: Double
    let supply: Double
}

struct SKMumDTO: Decodable, Equatable {
    /// Saniye (UTC), dakika hizalı.
    let time: Int
    let open: Double
    let high: Double
    let low: Double
    let close: Double
}

/// `GET /market/klines` mumu (Server `klines.service.ts` › `Mum`; Binance spot,
/// hacimli). Zamanlar epoch **ms**. `SKMumDTO` (Launch/Manip, saniye) AYRI kalır.
/// R3-PLAN (b) · Blok 544: Train grafiği ders aralığında (`IV`) mum çizer.
struct SKKlineMumDTO: Decodable, Equatable {
    let openTime: Double
    let open: Double
    let high: Double
    let low: Double
    let close: Double
    let volume: Double
    let closeTime: Double
}

/// `{ data: { symbol, interval, source, candles } }` — uç zarfı (APIClient zarf açmaz).
struct SKKlinesYanitiDTO: Decodable, Equatable {
    struct Govde: Decodable, Equatable {
        let symbol: String
        let interval: String
        let candles: [SKKlineMumDTO]
    }
    let data: Govde
}

struct SKLansmanIslemiDTO: Decodable, Equatable, Identifiable {
    let seq: Int
    let at: String
    let side: String
    /// `dev · trade · rug · position-open · position-close · liquidation`
    let kind: String
    let quoteUsd: Double
    let tokens: Double
    let price: Double
    let mine: Bool
    var id: Int { seq }
}

struct SKRugDTO: Decodable, Equatable {
    let ruggedAt: String?
    let drop: Double
}

struct SKCantaDTO: Decodable, Equatable {
    let amount: Double
    let devAmount: Double
    let costUsd: Double
    let valueIfSoldNowUsd: Double
    let pnlUsd: Double
}

struct SKKurucuUcretiDTO: Decodable, Equatable {
    let unpaidUsd: Double
    let totalUsd: Double
    let claimedToday: Bool
}

struct SKReplayDTO: Decodable, Equatable {
    let dbTrades: Int
    let streamLength: Int?
}

struct SKLansmanDetayiDTO: Decodable, Equatable, Identifiable {
    let id: String
    let ticker: String
    let name: String
    let glyph: Int
    let mine: Bool
    let status: String
    let launchedAt: String
    let lastTradeAt: String
    let priceUsd: Double
    let marketCapUsd: Double
    let graduation: Double
    let change5m: Double
    let holders: Int
    let volumeUsd: Double
    let antiSniper: Bool
    let vestPct: Int
    let trades: Int
    let creatorIsYou: Bool
    let curve: SKEgriDTO
    let candles: [SKMumDTO]
    /// Son 60 gerçek işlem, en eski başta; ad YOK.
    let tape: [SKLansmanIslemiDTO]
    let rug: SKRugDTO
    let graduatedAt: String?
    let expiredAt: String?
    let bag: SKCantaDTO?
    let creatorFees: SKKurucuUcretiDTO?
    let replay: SKReplayDTO

    var kart: SKLansmanKartiDTO {
        SKLansmanKartiDTO(id: id, ticker: ticker, name: name, glyph: glyph, mine: mine, status: status,
                          launchedAt: launchedAt, lastTradeAt: lastTradeAt, priceUsd: priceUsd,
                          marketCapUsd: marketCapUsd, graduation: graduation, change5m: change5m,
                          holders: holders, volumeUsd: volumeUsd, antiSniper: antiSniper,
                          vestPct: vestPct, trades: trades)
    }
}

struct SKLansmanAkisiDTO: Decodable, Equatable {
    let windowMs: Int
    let launches: [SKLansmanKartiDTO]
}

struct SKIslemSonucuDTO: Decodable, Equatable {
    let tradeId: String
    let seq: Int
    let side: String
    let kind: String
    let tokens: Double
    let quoteUsd: Double
    let feeUsd: Double
    let priceBefore: Double
    let priceAfter: Double
    let rug: Bool
    let status: String
}

struct SKUcretTalebiDTO: Decodable, Equatable {
    let claimId: String
    let amountUsd: Double
    let day: String
    let claimedAt: String
}

// MARK: - Sözleşme · Manipulation

struct SKEnstrumanDTO: Decodable, Identifiable, Equatable {
    let id: String
    let ticker: String
    let name: String
    let glyph: Int
    let status: String
    let priceUsd: Double
    let marketCapUsd: Double
    let change1h: Double
    let volumeUsd: Double
    let openOrders: Int
    let bestBid: Double?
    let bestAsk: Double?
    let emptyBook: Bool
    let myOpenOrders: Int
    let myPosition: Bool

    /// Rozet ve bilet kapısının okuduğu durum — lansman kartının KÜÇÜK sözlüğü.
    var durum: String { SKEnstrumanDurumu.kucuk(status) }
}

/// 🔴 İKİ UÇ, İKİ HARF (A-25 ölçümü, 2026-10-01). `/sk/manip/instruments`
/// `status`u Prisma enum'unun kendisidir (`manip.service.ts` `status: r.status`
/// → `ACTIVE · GRADUATED · RUGGED · EXPIRED`); lansman kartı ise küçük
/// `TokenStatus` yollar. Bilet `== "expired"` diye bakıyordu → süresi dolan
/// enstrümanda kapı AÇIK kalıyor, rozet her enstrümanda "ON THE CURVE" diyordu.
/// Eşleme tek yerde; `ACTIVE` eğri üstündedir (`bonding`).
enum SKEnstrumanDurumu {
    static func kucuk(_ s: String) -> String {
        switch s {
        case "ACTIVE": return "bonding"
        case "GRADUATED": return "graduated"
        case "RUGGED": return "rugged"
        case "EXPIRED": return "expired"
        default: return s.lowercased()
        }
    }
}

struct SKDefterKademesiDTO: Decodable, Equatable {
    let price: Double
    let size: Double
    let orders: Int
}

struct SKDefterDTO: Decodable, Equatable {
    let instrument: String
    let ticker: String
    let bids: [SKDefterKademesiDTO]
    let asks: [SKDefterKademesiDTO]
    let curvePriceUsd: Double
    let bestBid: Double?
    let bestAsk: Double?
    let spread: Double?
    let empty: Bool
    let openOrders: Int
}

struct SKEmirDTO: Decodable, Identifiable, Equatable {
    let id: String
    let instrument: String
    let side: String
    let price: Double
    let size: Double
    let filled: Double
    let remaining: Double
    let status: String
    let reservedUsd: Double
    let createdAt: String
}

struct SKDolumDTO: Decodable, Equatable {
    let fillId: String
    let price: Double
    let qty: Double
    let quoteUsd: Double
    let makerOrderId: String
}

struct SKEmirSonucuDTO: Decodable, Equatable {
    let order: SKEmirDTO
    let fills: [SKDolumDTO]
}

struct SKManipPozisyonDTO: Decodable, Identifiable, Equatable {
    let id: String
    let instrument: String
    let side: String
    let marginUsd: Double
    let leverage: Double
    let qty: Double
    let entry: Double
    let liq: Double
    let gold: Double
    /// `OPEN · CLOSED · LIQUIDATED`
    let status: String
    let openedAt: String
    let closedAt: String?
    let closePrice: Double?
    let pnlUsd: Double?
    let markPrice: Double?
    let unrealizedUsd: Double?
    /// Pozisyonun klavyesi (Server Blok 73 `PozisyonDto.keyboard`, terminalin
    /// `KlavyeOzeti`). Eski satır / eski sunucu → nil: ad YAZILMAZ, uydurulmaz.
    var keyboard: SKKlavyeOzetiDTO? = nil
    /// `manual · liquidation · trial-ended · legend-lost` (Server
    /// `MANIP_KAPANIS_SEBEPLERI`, Blok 83); açıkta nil.
    var closeReason: String? = nil

    var acik: Bool { status == "OPEN" }
    /// Pozisyonu oyuncu değil SUNUCU kapattıysa sebebi: deneme klavyesinin
    /// süresi doldu (`trial-ended`) ya da Satoshi's Keyboard tahtı el
    /// değiştirdi (`legend-lost`, KARAR 75 b — terminalle aynı klavye kuralı).
    /// `manual` ve `liquidation` kendi etiketini taşır; bilinmeyen değer nil.
    var sunucuSebebi: SKKapanisSebebi? {
        switch closeReason.flatMap(SKKapanisSebebi.init(rawValue:)) {
        case .trialEnded?: return .trialEnded
        case .legendLost?: return .legendLost
        default: return nil
        }
    }
}

struct SKSeritSatiriDTO: Decodable, Equatable {
    let at: String
    let side: String
    let kind: String
    let price: Double
    let tokens: Double
    let quoteUsd: Double
    /// `curve · book`
    let venue: String
    let mine: Bool
}

struct SKSeritDTO: Decodable, Equatable {
    let instrument: String
    let rows: [SKSeritSatiriDTO]
}

struct SKBalinaDTO: Decodable, Equatable {
    let at: String
    let kind: String
    let sizeUsd: Double
    let priceBefore: Double
    let priceAfter: Double
    let movePct: Double
}

struct SKBalinalarDTO: Decodable, Equatable {
    let instrument: String
    let windowMs: Int
    let whales: [SKBalinaDTO]
}

struct SKBoardSatiriDTO: Decodable, Equatable, Identifiable {
    let rank: Int
    let username: String
    let pnlUsd: Double
    let trades: Int
    var id: Int { rank }
}

struct SKBoardDTO: Decodable, Equatable {
    let day: String
    let rows: [SKBoardSatiriDTO]
    let me: SKBoardSatiriDTO?
}

struct SKBenimCantamDTO: Decodable, Equatable {
    let amount: Double
    let devAmount: Double
    let costUsd: Double
}

struct SKBenimDurumumDTO: Decodable, Equatable {
    let instrument: String
    let bag: SKBenimCantamDTO?
    let openOrders: [SKEmirDTO]
    let position: SKManipPozisyonDTO?
    let markPrice: Double
}

struct SKPozisyonlarDTO: Decodable, Equatable {
    let positions: [SKManipPozisyonDTO]
}

struct SKEnstrumanlarDTO: Decodable, Equatable {
    let instruments: [SKEnstrumanDTO]
}

// MARK: - İstek gövdeleri

private struct SKLansmanGovdesi: Encodable {
    let name: String
    let ticker: String
    let devBuy: Int
    let antiSniper: Bool
    let vestPct: Int
}

private struct SKIslemGovdesi: Encodable {
    let side: String
    let amount: Double
    let dev: Bool?
}

private struct SKEmirGovdesi: Encodable {
    let side: String
    let price: Double
    let size: Double
}

private struct SKPozisyonGovdesi: Encodable {
    let side: String
    let margin: Double
}

// MARK: - Hata

/// Sunucunun 409/404 sözlüğü (sözleşme tablosu). Her kod tek satır dürüst
/// metindir; sınıflandırma dize değil KOD üstünden (`APIError.backendCode`).
enum SKPiyasaHatasi: Error, Equatable {
    case tickerGecersiz     // 400 TICKER_INVALID
    case tickerAlinmis      // 409 TICKER_TAKEN
    case goldYok            // 409 NO_GOLD
    case bakiyeYok          // 409 NO_FUNDS
    case tokenYok           // 409 NO_TOKENS
    case lansmanBitti       // 409 LAUNCH_EXPIRED
    case kurucuDegil        // 403 NOT_CREATOR
    case talepYok           // 409 NOTHING_TO_CLAIM
    case bugunTalepEdildi   // 409 ALREADY_CLAIMED_TODAY
    case shortYok           // 409 SHORT_NOT_AVAILABLE
    case pozisyonAcik       // 409 POSITION_OPEN
    case pozisyonAcikDegil  // 409 POSITION_NOT_OPEN
    case emirAcikDegil      // 409 ORDER_NOT_OPEN
    case bulunamadi         // 404 LAUNCH/INSTRUMENT/ORDER/POSITION_NOT_FOUND
    case modulKapali        // 404 (kodsuz)
    case hesapGerekli       // 401 · 409 ACCOUNT_REQUIRED · 403 ACCOUNT_LINK_REQUIRED (Blok 210)
    case ulasilamadi
    case sinirli            // 429 — sunucu sınırladı (`SKIstekReddiSatiri`; paylaşılan cümle satırı, `.hesapGerekli` gibi)
    case istekReddi         // öteki 4xx — sunucuya ULAŞILDI, isteği kabul etmedi (KARAR 97)

    /// Tek satır dürüst metin (EN + TR); anahtar `sk.m3.piyasa.hata.*`.
    var metin: String {
        switch self {
        case .tickerGecersiz: return AppLocale.t("sk.m3.piyasa.hata.ticker", value: "Ticker: 2–8 letters or digits, not a live coin.")
        case .tickerAlinmis: return AppLocale.t("sk.m3.piyasa.hata.tickerAlinmis", value: "Ticker taken.")
        case .goldYok: return AppLocale.t("sk.m3.piyasa.hata.gold", value: "Not enough gold.")
        case .bakiyeYok: return AppLocale.t("sk.m3.piyasa.hata.bakiye", value: "Not enough virtual $.")
        case .tokenYok: return AppLocale.t("sk.m3.piyasa.hata.token", value: "Nothing to sell.")
        case .lansmanBitti: return AppLocale.t("sk.m3.piyasa.hata.bitti", value: "Expired. No trade for 6 h; selling stays open.")
        case .kurucuDegil: return AppLocale.t("sk.m3.piyasa.hata.kurucu", value: "Only the creator claims fees.")
        case .talepYok: return AppLocale.t("sk.m3.piyasa.hata.talepYok", value: "Nothing to claim.")
        case .bugunTalepEdildi: return AppLocale.t("sk.m3.piyasa.hata.talepBugun", value: "Claimed today. Once a day.")
        case .shortYok: return AppLocale.t("sk.m3.piyasa.hata.short", value: "Short not available. No one lends this token.")
        case .pozisyonAcik: return AppLocale.t("sk.m3.piyasa.hata.pozisyonAcik", value: "One open position per token.")
        case .pozisyonAcikDegil: return AppLocale.t("sk.m3.piyasa.hata.pozisyonKapali", value: "Position already closed.")
        case .emirAcikDegil: return AppLocale.t("sk.m3.piyasa.hata.emirKapali", value: "Order already filled or cancelled.")
        case .bulunamadi: return AppLocale.t("sk.m3.piyasa.hata.bulunamadi", value: "Not found. Gone from the feed.")
        case .modulKapali: return AppLocale.t("sk.m3.durum.kapali", value: "NOT OPEN ON THIS SERVER")
        case .hesapGerekli: return AppLocale.t("sk.paket.hata.hesap", value: "Connect your account with Apple or Google first.")
        case .ulasilamadi: return AppLocale.t("sk.m3.durum.offline", value: "OFFLINE · NOT CONNECTED")
        case .sinirli: return SKIstekReddiSatiri.sinirliMetin   // paylaşılan cümle sınıfı (`.hesapGerekli` gibi)
        case .istekReddi: return AppLocale.t("sk.m3.piyasa.hata.istekReddi", value: "Request not accepted.")   // cümle biçimi (M3-sebep, Onay 230; önce BÜYÜK HARF ailesi, Onay 212)
        }
    }

    static func sinifla(_ e: Error) -> SKPiyasaHatasi {
        if let h = e as? SKPiyasaHatasi { return h }
        guard let api = e as? APIError, case .server(let status, _) = api else { return .ulasilamadi }
        switch (status, api.backendCode) {
        case (400, "TICKER_INVALID"): return .tickerGecersiz
        case (409, "TICKER_TAKEN"): return .tickerAlinmis
        case (409, "NO_GOLD"): return .goldYok
        case (409, "NO_FUNDS"): return .bakiyeYok
        case (409, "NO_TOKENS"): return .tokenYok
        case (409, "LAUNCH_EXPIRED"): return .lansmanBitti
        case (403, "NOT_CREATOR"): return .kurucuDegil
        case (409, "NOTHING_TO_CLAIM"): return .talepYok
        case (409, "ALREADY_CLAIMED_TODAY"): return .bugunTalepEdildi
        case (409, "SHORT_NOT_AVAILABLE"): return .shortYok
        case (409, "POSITION_OPEN"): return .pozisyonAcik
        case (409, "POSITION_NOT_OPEN"): return .pozisyonAcikDegil
        case (409, "ORDER_NOT_OPEN"): return .emirAcikDegil
        case (404, "LAUNCH_NOT_FOUND"), (404, "INSTRUMENT_NOT_FOUND"),
             (404, "ORDER_NOT_FOUND"), (404, "POSITION_NOT_FOUND"): return .bulunamadi
        case (401, _), (409, "ACCOUNT_REQUIRED"), (403, "ACCOUNT_LINK_REQUIRED"): return .hesapGerekli
        case (404, _): return .modulKapali
        case (429, _): return .sinirli
        case (400...499, _): return .istekReddi
        default: return .ulasilamadi
        }
    }
}

// MARK: - WS kanalı (tek sabit; S4-A bağlar)

enum SKPiyasaKanali {
    /// `RealTimeService.Topic.sk` — konu adı tek yerde.
    static let konu = "sk"
    enum AltTur: String, CaseIterable {
        case token = "sk:token"
        case manip = "sk:manip"
    }
}

/// Bir WS sinyali — veri taşımaz, "yeniden oku" der.
struct SKPiyasaSinyali: Equatable {
    let altTur: SKPiyasaKanali.AltTur
    /// `sk:token` → launchId · `sk:manip` → instrument
    let kimlik: String?
    let an: Date
}

// MARK: - ≤ 4 Hz kenetleme

/// Art arda gelen okuma isteklerini 250 ms'ye kenetler (§6 defter/bant ≤ 4 Hz).
@MainActor
final class SKPiyasaNabzi {
    static let enKisaAralik: TimeInterval = 0.25
    private var son: Date = .distantPast
    private var bekleyen: Task<Void, Never>?

    func iste(_ is_: @escaping @MainActor () async -> Void) {
        let simdi = Date()
        let gecen = simdi.timeIntervalSince(son)
        if gecen >= Self.enKisaAralik, bekleyen == nil {
            son = simdi
            Task { @MainActor in await is_() }
            return
        }
        guard bekleyen == nil else { return }
        let kalan = max(0, Self.enKisaAralik - gecen)
        bekleyen = Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: UInt64(kalan * 1_000_000_000))
            self?.son = Date()
            self?.bekleyen = nil
            await is_()
        }
    }
}

// MARK: - Servis

@MainActor
@Observable
final class SKPiyasaServisi {
    static let ortak = SKPiyasaServisi()

    /// Sinyal yokken ekranın yedek okuma aralığı (WS gelince yedek kalır).
    static let yedekOkumaSn: UInt64 = 5

    /// S4-A `'sk'` konusunu bağlayınca `sk:token` / `sk:manip` mesajı buraya
    /// düşer; ekranlar bunu gözler ve REST'ten yeniden okur.
    private(set) var sonSinyal: SKPiyasaSinyali?

    @ObservationIgnored private let client = APIClient()

    private init() {}

    func sinyal(_ altTur: SKPiyasaKanali.AltTur, kimlik: String?) {
        sonSinyal = SKPiyasaSinyali(altTur: altTur, kimlik: kimlik, an: Date())
    }

    /// Adres ya da oturum yoksa istek KURULMAZ. Adres yoksa gerçek çevrimdışı
    /// (`ulasilamadi`); yerel oturum yoksa hesap (`hesapGerekli`, KARAR 93).
    var baglanabilir: Bool { APIConfig.adres != nil && Auth.auth().currentUser != nil }

    // ── Token Launch ────────────────────────────────────────────────────

    func lansmanAkisi() async throws -> SKLansmanAkisiDTO {
        try await istek(Endpoint(path: "/sk/launch/feed", method: .GET), govde: Optional<EmptyRequestBody>.none)
    }

    func lansmanAc(ad: String, ticker: String, devBuy: Int, antiSniper: Bool, vestPct: Int) async throws -> SKLansmanDetayiDTO {
        try await istek(Endpoint(path: "/sk/launch", method: .POST),
                        govde: SKLansmanGovdesi(name: ad, ticker: ticker, devBuy: devBuy, antiSniper: antiSniper, vestPct: vestPct))
    }

    func lansmanDetayi(_ id: String) async throws -> SKLansmanDetayiDTO {
        try await istek(Endpoint(path: "/sk/launch/\(id)", method: .GET), govde: Optional<EmptyRequestBody>.none)
    }

    /// `side buy` → `amount` sanal $; `side sell` → `amount` token.
    func islem(_ id: String, al: Bool, miktar: Double, dev: Bool = false) async throws -> SKIslemSonucuDTO {
        try await istek(Endpoint(path: "/sk/launch/\(id)/trade", method: .POST),
                        govde: SKIslemGovdesi(side: al ? "buy" : "sell", amount: miktar, dev: dev ? true : nil))
    }

    func ucretTalepEt(_ id: String) async throws -> SKUcretTalebiDTO {
        try await istek(Endpoint(path: "/sk/launch/\(id)/claim-fees", method: .POST), govde: Optional<EmptyRequestBody>.none)
    }

    // ── Manipulation ────────────────────────────────────────────────────

    func enstrumanlar() async throws -> SKEnstrumanlarDTO {
        try await istek(Endpoint(path: "/sk/manip/instruments", method: .GET), govde: Optional<EmptyRequestBody>.none)
    }

    func defter(_ inst: String) async throws -> SKDefterDTO {
        try await istek(Endpoint(path: "/sk/manip/\(inst)/book", method: .GET), govde: Optional<EmptyRequestBody>.none)
    }

    func emirVer(_ inst: String, alis: Bool, fiyat: Double, adet: Double) async throws -> SKEmirSonucuDTO {
        try await istek(Endpoint(path: "/sk/manip/\(inst)/order", method: .POST),
                        govde: SKEmirGovdesi(side: alis ? "BUY" : "SELL", price: fiyat, size: adet))
    }

    func emirIptal(_ id: String) async throws -> SKEmirDTO {
        try await istek(Endpoint(path: "/sk/manip/order/\(id)", method: .DELETE), govde: Optional<EmptyRequestBody>.none)
    }

    func pozisyonAc(_ inst: String, long: Bool, teminat: Int) async throws -> SKManipPozisyonDTO {
        try await istek(Endpoint(path: "/sk/manip/\(inst)/position", method: .POST),
                        govde: SKPozisyonGovdesi(side: long ? "long" : "short", margin: Double(teminat)))
    }

    func pozisyonKapat(_ id: String) async throws -> SKManipPozisyonDTO {
        try await istek(Endpoint(path: "/sk/manip/position/\(id)/close", method: .POST), govde: Optional<EmptyRequestBody>.none)
    }

    func pozisyonlar() async throws -> SKPozisyonlarDTO {
        try await istek(Endpoint(path: "/sk/manip/positions", method: .GET), govde: Optional<EmptyRequestBody>.none)
    }

    func serit(_ inst: String, limit: Int = 12) async throws -> SKSeritDTO {
        try await istek(Endpoint(path: "/sk/manip/\(inst)/tape", method: .GET,
                                 queryItems: [URLQueryItem(name: "limit", value: String(limit))]),
                        govde: Optional<EmptyRequestBody>.none)
    }

    func balinalar(_ inst: String) async throws -> SKBalinalarDTO {
        try await istek(Endpoint(path: "/sk/manip/\(inst)/whales", method: .GET), govde: Optional<EmptyRequestBody>.none)
    }

    func board() async throws -> SKBoardDTO {
        try await istek(Endpoint(path: "/sk/manip/board", method: .GET), govde: Optional<EmptyRequestBody>.none)
    }

    func benimDurumum(_ inst: String) async throws -> SKBenimDurumumDTO {
        try await istek(Endpoint(path: "/sk/manip/\(inst)/me", method: .GET), govde: Optional<EmptyRequestBody>.none)
    }

    // ── Piyasa geçmişi (Blok 544) ──────────────────────────────────────

    /// `GET /market/klines?symbol&interval&limit` — kapanmış mumlar + oluşan son
    /// mum, hacimli. Kaynak yoksa uç 503 `KLINES_OFFLINE` (veri uydurulmaz).
    /// Aralık çağıranın (dersin `IV` sabiti, sunucudan); burada yazılı değil.
    /// Brif 546: isteğe bağlı `baslangicMs` → `startTime` (Server 541; P05 tur tekrarı). `nil` → istek birebir eskisi.
    func klines(sembol: String, aralik: String, limit: Int, baslangicMs: Int? = nil) async throws -> [SKKlineMumDTO] {
        var sorgu = [URLQueryItem(name: "symbol", value: sembol),
                     URLQueryItem(name: "interval", value: aralik),
                     URLQueryItem(name: "limit", value: String(limit))]
        if let baslangicMs { sorgu.append(URLQueryItem(name: "startTime", value: String(baslangicMs))) }
        let y: SKKlinesYanitiDTO = try await istek(
            Endpoint(path: "/market/klines", method: .GET, queryItems: sorgu),
            govde: Optional<EmptyRequestBody>.none)
        return y.data.candles
    }

    /// S-P08g · `GET /market/mark-klines?symbol&interval&limit` — USDⓈ-M perp MARK mumları (P08: tasfiye tetiği
    /// mark, KARAR 40; LIQ çizgisi spot mumun üstüne çizilmez — P08-PLAN §4 S3). Zarf spot uçla aynı biçim
    /// (`candles`, hacim 0); kaynak yoksa 503 `MARK_KLINES_OFFLINE` (veri uydurulmaz).
    func markKlines(sembol: String, aralik: String, limit: Int) async throws -> [SKKlineMumDTO] {
        let y: SKKlinesYanitiDTO = try await istek(
            Endpoint(path: "/market/mark-klines", method: .GET, queryItems: [URLQueryItem(name: "symbol", value: sembol),
                                                                              URLQueryItem(name: "interval", value: aralik),
                                                                              URLQueryItem(name: "limit", value: String(limit))]),
            govde: Optional<EmptyRequestBody>.none)
        return y.data.candles
    }

    // ── Ortak ───────────────────────────────────────────────────────────

    private func istek<B: Encodable, C: Decodable>(_ e: Endpoint, govde: B?) async throws -> C {
        guard baglanabilir else { throw SKM3Istemci.oturumsuz ? SKPiyasaHatasi.hesapGerekli : SKPiyasaHatasi.ulasilamadi }
        let token = try await Self.ilkDeger(FirebaseAuthService.shared.getTokenAsync())
        return try await Self.ilkDeger(client.send(e, body: govde,
                                                   additionalHeaders: ["Authorization": "Bearer \(token)"]))
    }

    nonisolated private static func ilkDeger<P: Publisher>(_ p: P) async throws -> P.Output {
        for try await v in p.values { return v }
        // 571 (566 kökü): görev iptal edilince `values` değersiz biter — bu bir cevap değil; iptal olarak yükselir
        // (-1017 «çözülemeyen cevap» OFFLINE'a düşerdi).
        try Task.checkCancellation()
        throw URLError(.cannotParseResponse)
    }
}
