//
//  SKTerminalServisi.swift
//  CryptoHighway · Satoshi's Keyboard · CryptoTerminal sunucu köprüsü (M1-D I-a)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  S1 terminal worker sözleşmesi (mimari notu §4.2 · §4.3), alan alan. Para
//  değiştiren HER sayı sunucudan gelir (§4.6); istemcide para matematiği
//  yok — `SKPerpsKotasyon` yalnız önizleme çizer, sunucunun kotasyonu ve
//  açılışı bağlayıcıdır.
//
//    GET   /sk/terminal/markets                → piyasalar + besleme hâli
//    GET   /sk/terminal/signing-key            → Ed25519 açık anahtar (Verify)
//    POST  /sk/terminal/quote                  → sunucu kotasyonu (409 PRICE_OFFLINE)
//    POST  /sk/terminal/positions              → aç (201; aynı clientKey → 200 aynı satır)
//    GET   /sk/terminal/positions              → TEK liste (SK_1 + CH_13, rulesVersion)
//    PATCH /sk/terminal/positions/:id/triggers → tp/sl/trail (null = kaldır)
//    POST  /sk/terminal/positions/:id/close    → kapanış karnesi
//    GET   /sk/terminal/trades?cursor&limit    → imzalı işlem kaydı + ay maliyeti
//    GET   /sk/terminal/flow · /board · /lanes → gerçek akış · tahta · kulvar
//    GET   /sk/terminal/token-card/:market     → 503 SOURCE_OFFLINE (§9 D2, dürüst kapalı)
//
//  ═══ SERVİS VAR MI ════════════════════════════════════════════════════════
//  Adres (`APIConfig.adres`) + Firebase oturumu + `GET /markets` 200
//  (bayrak `SK_TERMINAL_ENABLED` bu hesap için açık). Biri yoksa `acik ==
//  false` ve NEDENİ `neden`de: tuşlar sönük, tek satır dürüst durum.
//  ⚠ Uçlar Server `sk-terminal` dalında S1-b ile iner; o güne dek yerel
//    sunucu 404 döner ve bu servis "kapalı" der — SİM yok, uydurma yok.
//
//  ═══ HATA = DÜRÜST DURUM (§2.6) ═══════════════════════════════════════════
//  409 gelirse tek satır (`SKYuzeyDurumu`): "Feed offline · nothing opened".
//  Hiçbir hata sonuç uydurmaz; pozisyon açık kalır (kapanış 409'unda).
//

import Combine
import FirebaseAuth
import Foundation
import Observation

// MARK: - Sözleşme (§4.2 · §4.3)

/// `feed` — piyasanın sunucu tarafındaki besleme hâli.
struct SKPazarBeslemeDTO: Decodable, Equatable {
    /// `live` | `offline`
    let status: String
    let ageMs: Int?
    let price: Double?
}

struct SKPazarDTO: Decodable, Equatable, Identifiable {
    let id: String
    let symbol: String
    let name: String
    let openFeeBps: Double
    let closeFeeBps: Double
    let borrowPctPerHour: Double
    let slippageBps: Double
    let impactUsdPerBps: Double
    let feed: SKPazarBeslemeDTO

    /// Saf çekirdeğin piyasası — önizleme kotasyonu için (§4.6).
    var cekirdek: SKPiyasa {
        SKPiyasa(id: id, sembol: symbol, acilisUcretiBps: openFeeBps, kapanisUcretiBps: closeFeeBps,
                 etkiUsdPerBps: impactUsdPerBps, odunçYuzdeSaatlik: borrowPctPerHour, kaymaBps: slippageBps)
    }
}

struct SKImzaAnahtariDTO: Decodable, Equatable {
    let keyId: String
    /// base64
    let publicKey: String
    /// `ed25519`
    let alg: String
}

struct SKBataryaDTO: Decodable, Equatable {
    let gold: Int
    let h2o: Int
    let networkFeeH2o: Int
}

/// `POST /quote` — `perps.rules.ts` `Quote` + `liqPrice` + batarya.
struct SKKotasyonDTO: Decodable, Equatable {
    let size: Double
    let qty: Double
    let entryPrice: Double
    let openFee: Double
    let impactFee: Double
    let slippageUsd: Double
    let closeFee: Double
    let borrowPerHour: Double
    let collateral: Double
    let liqPrice: Double
    let openCosts: Double
    /// Bu klavyenin kaldıracı (sunucu bilir); yoksa istemci `size / margin` okur.
    let leverage: Double?
    let battery: SKBataryaDTO?
}

struct SKUcretAnlikDTO: Decodable, Equatable {
    let openFeeBps: Double
    let closeFeeBps: Double
    let borrowPctPerHour: Double
    let slippageBps: Double
    let impactUsdPerBps: Double
}

struct SKAcilisMaliyetiDTO: Decodable, Equatable {
    let open: Double
    let impact: Double
    let slipEntry: Double
}

struct SKPozisyonDTO: Decodable, Equatable, Identifiable {
    let id: String
    let marketId: String
    /// `long` | `short`
    let side: String
    /// `fun` | `ranked`
    let mode: String
    /// `SK_1` (bu kural seti) · `CH_13` (1.3 döneminden; istemci eski formülle işaretler)
    let rulesVersion: String
    let leverage: Double
    let marginUsd: Double
    let collateralUsd: Double
    let sizeUsd: Double
    let qty: Double
    let entryPrice: Double
    let markAtOpen: Double
    let openedAt: String
    let tp: Double?
    let sl: Double?
    let trailPct: Double?
    let trailAnchor: Double?
    let feeSnapshot: SKUcretAnlikDTO
    let costsSoFar: SKAcilisMaliyetiDTO
    let liqPrice: Double
    /// `OPEN`
    let status: String
}

/// Maliyet dökümü (`perps.rules.ts` `CostBreakdown`).
struct SKMaliyetDokumuDTO: Decodable, Equatable {
    let open: Double
    let impact: Double
    let slippage: Double
    let borrow: Double
    let close: Double
    let total: Double
}

/// KARAR 10 karnesi: brüt → ücret → net + başa baş + hareket; imza oyuncunun elinde doğrulanır.
struct SKKapaliIslemDTO: Decodable, Equatable, Identifiable {
    let id: String
    let marketId: String
    let side: String
    let mode: String
    let leverage: Double
    let marginUsd: Double
    let sizeUsd: Double
    let entryPrice: Double
    let exitPrice: Double
    let openedAt: String
    let closedAt: String
    /// `manual` | `take-profit` | `stop-loss` | `trailing-stop` | `liquidation`
    let reason: String
    let payoutUsd: Double
    let pnlNetUsd: Double
    let pnlPct: Double
    let gross: Double
    let costs: SKMaliyetDokumuDTO
    let breakEvenMovePct: Double
    let movePct: Double
    let atr15m: Double?
    /// base64 Ed25519 imzası (canonical V2 metni üzerinde)
    /// S1-b.2 K4 (orkestra 2026-09-27): üçü birlikte null ya da birlikte dolu;
    /// alanlar her zaman gövdede. Null = kapanış anında sunucuda anahtar yoktu →
    /// I-c satır kartı tek satır "unsigned" yazar, kısa kod/✓ üretmez, Verify
    /// denemez; geriye dönük imza yok.
    let signature: String?
    let signatureKeyId: String?
    /// `v2-ed25519`
    let signatureVersion: String?
}

struct SKIslemSayfasiDTO: Decodable, Equatable {
    let items: [SKKapaliIslemDTO]
    let next: String?
    /// UTC ay — "This month you paid $X in costs."
    let monthCostsUsd: Double
}

struct SKAkisSatiriDTO: Decodable, Equatable, Identifiable {
    let id: String
    /// `open` | `liquidation`
    let kind: String
    let side: String
    let marketId: String
    let sizeUsd: Double
    let at: String
}

struct SKLikidasyon10dkDTO: Decodable, Equatable {
    let longs: Double
    let shorts: Double
}

/// Gerçek büyük pozisyonlar (anonim); kimse yoksa boş — dürüst boş hâl.
struct SKAkisDTO: Decodable, Equatable {
    let items: [SKAkisSatiriDTO]
    let liq10m: SKLikidasyon10dkDTO
}

struct SKTahtaSatiriDTO: Decodable, Equatable, Identifiable {
    let id: String
    let handle: String
    let pnlPct: Double
    let marketId: String?
    let rank: Int
}

struct SKTahtaDTO: Decodable, Equatable {
    let players: Int
    let rows: [SKTahtaSatiriDTO]
    let me: SKTahtaSatiriDTO?
}

struct SKKulvarDTO: Decodable, Equatable {
    let tradePnlAvg: Double?
    let accountPct: Double?
    let cutoffAt: String
}

// MARK: - İstek gövdeleri

struct SKKotasyonIstegi: Encodable {
    let marketId: String
    let side: String
    let margin: Double
    let mode: String
}

struct SKAcilisIstegi: Encodable {
    let marketId: String
    let side: String
    let margin: Double
    let mode: String
    let tp: Double?
    let sl: Double?
    let trailPct: Double?
    let clientKey: String
}

/// PATCH gövdesi — `null` = kaldır. `Optional<Double>` `nil` iken JSON'a
/// yazılmaz; kaldırma için açıkça `null` yazılır (`encodeNil`).
struct SKTetikIstegi: Encodable {
    let tp: SKTetikDegeri
    let sl: SKTetikDegeri
    let trailPct: SKTetikDegeri
}

enum SKTetikDegeri: Encodable, Equatable {
    case dokunma
    case kaldir
    case koy(Double)

    func encode(to encoder: Encoder) throws {
        var c = encoder.singleValueContainer()
        switch self {
        case .dokunma: break
        case .kaldir: try c.encodeNil()
        case .koy(let v): try c.encode(v)
        }
    }
}

extension SKTetikIstegi {
    /// `dokunma` alanları gövdeye hiç yazılmaz.
    private enum K: String, CodingKey { case tp, sl, trailPct }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: K.self)
        if tp != .dokunma { try c.encode(tp, forKey: .tp) }
        if sl != .dokunma { try c.encode(sl, forKey: .sl) }
        if trailPct != .dokunma { try c.encode(trailPct, forKey: .trailPct) }
    }
}

struct SKKapanisIstegi: Encodable {
    let clientKey: String
}

// MARK: - Hata (dürüst tek satır)

enum SKTerminalHatasi: Error, Equatable {
    case fiyatYok                 // 409 PRICE_OFFLINE
    case pozisyonAcik             // 409 POSITION_OPEN (klavye başına tek)
    case bakiyeYok                // 402 NO_FUNDS
    case bataryaYok               // 409 NO_BATTERY
    case tetikGecersiz(String?)   // 422 TRIGGER_INVALID {field}
    case denemeRanked             // 409 TRIAL_IN_RANKED (S1-b.2: bugün dönmez)
    case rankedKapali             // 409 RANKED_NOT_OPEN (S1-b.2 K2: Ranked yüzeyi "not yet", sayı yok)
    case durumDegisti             // 409 POSITION_STATE_CHANGED (gözcü önce kapattı)
    case hesapGerekli             // 409 ACCOUNT_REQUIRED · 401
    case modulKapali              // 404 (bayrak kapalı)
    case kaynakYok                // 503 SOURCE_OFFLINE (token karnesi) · 503 Redis
    case bulunamadi               // 404 pozisyon
    case ulasilamadi              // ağ, çözümleme, bilinmeyen

    /// Oyuncuya tek satır (Localizable anahtarı; EN+TR).
    var metinAnahtari: String {
        switch self {
        case .fiyatYok: return "sk.terminal.hata.fiyat"
        case .pozisyonAcik: return "sk.terminal.hata.acik"
        case .bakiyeYok: return "sk.terminal.hata.bakiye"
        case .bataryaYok: return "sk.terminal.hata.batarya"
        case .tetikGecersiz: return "sk.terminal.hata.tetik"
        case .denemeRanked: return "sk.terminal.hata.deneme"
        case .rankedKapali: return "sk.terminal.hata.rankedKapali"
        case .durumDegisti: return "sk.terminal.hata.degisti"
        case .hesapGerekli: return "sk.terminal.hata.hesap"
        case .modulKapali: return "sk.terminal.kapali"
        case .kaynakYok: return "sk.terminal.hata.kaynak"
        case .bulunamadi: return "sk.terminal.hata.yok"
        case .ulasilamadi: return "sk.terminal.hata.ag"
        }
    }

    static func sinifla(_ e: Error) -> SKTerminalHatasi {
        if let t = e as? SKTerminalHatasi { return t }
        guard let api = e as? APIError, case .server(let status, let mesaj) = api else { return .ulasilamadi }
        switch (status, api.backendCode) {
        case (409, "PRICE_OFFLINE"): return .fiyatYok
        case (409, "POSITION_OPEN"): return .pozisyonAcik
        case (402, _), (409, "NO_FUNDS"): return .bakiyeYok
        case (409, "NO_BATTERY"): return .bataryaYok
        case (422, _): return .tetikGecersiz(Self.alan(mesaj))
        case (409, "TRIAL_IN_RANKED"): return .denemeRanked
        case (409, "RANKED_NOT_OPEN"): return .rankedKapali
        case (409, "POSITION_STATE_CHANGED"): return .durumDegisti
        case (409, "ACCOUNT_REQUIRED"), (401, _): return .hesapGerekli
        case (503, _): return .kaynakYok
        case (404, _): return .modulKapali
        default: return .ulasilamadi
        }
    }

    /// 422 gövdesindeki `field` (tp · sl · trailPct).
    private static func alan(_ mesaj: String?) -> String? {
        guard let mesaj, let veri = mesaj.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: veri) as? [String: Any] else { return nil }
        return json["field"] as? String
    }
}

// MARK: - Servis

@MainActor
@Observable
final class SKTerminalServisi {
    static let ortak = SKTerminalServisi()

    /// `nil` = henüz sorulmadı · `false` = kapalı (`neden` söyler).
    private(set) var acik: Bool?
    private(set) var neden: SKTerminalHatasi?
    private(set) var pazarlar: [SKPazarDTO] = []
    private(set) var imzaAnahtari: SKImzaAnahtariDTO?
    private(set) var acikPozisyonlar: [SKPozisyonDTO] = []
    private(set) var islemler: [SKKapaliIslemDTO] = []
    private(set) var ayMaliyetiUsd: Double?
    private(set) var yukleniyor = false
    /// I-d panelleri: veri ya da tek satır neden. `nil` + `nil` = henüz sorulmadı.
    private(set) var akis: SKAkisDTO?
    private(set) var akisHatasi: SKTerminalHatasi?
    private(set) var tahta: SKTahtaDTO?
    private(set) var tahtaHatasi: SKTerminalHatasi?
    private(set) var kulvar: SKKulvarDTO?
    private(set) var kulvarHatasi: SKTerminalHatasi?

    @ObservationIgnored private let client = APIClient()

    private init() {}

    /// Terminal köküne girişte bir kez; adres ya da oturum yoksa ağa çıkmaz.
    func yukle() async {
        guard acik == nil, !yukleniyor else { return }
        await yenile()
    }

    /// Sekme tekrar basışı (tepedeyken yenile, plan §0.3) ve `positionsDirty`.
    func yenile() async {
        guard !yukleniyor else { return }
        guard APIConfig.adres != nil else { acik = false; neden = .ulasilamadi; return }
        guard Auth.auth().currentUser != nil else { acik = false; neden = .hesapGerekli; return }
        yukleniyor = true
        defer { yukleniyor = false }
        do {
            // Açılış: dördü paralel (not §6 ağ satırı).
            async let p: [SKPazarDTO] = istek(Endpoint(path: "/sk/terminal/markets", method: .GET),
                                             govde: Optional<EmptyRequestBody>.none)
            async let poz: SKPozisyonListesiDTO = istek(Endpoint(path: "/sk/terminal/positions", method: .GET),
                                                        govde: Optional<EmptyRequestBody>.none)
            async let tr: SKIslemSayfasiDTO = istek(Endpoint(path: "/sk/terminal/trades", method: .GET,
                                                             queryItems: [URLQueryItem(name: "limit", value: "12")]),
                                                    govde: Optional<EmptyRequestBody>.none)
            async let k: SKImzaAnahtariDTO = istek(Endpoint(path: "/sk/terminal/signing-key", method: .GET),
                                                   govde: Optional<EmptyRequestBody>.none)
            let (pz, pl, ts, ka) = try await (p, poz, tr, k)
            pazarlar = pz
            acikPozisyonlar = pl.open
            islemler = ts.items
            ayMaliyetiUsd = ts.monthCostsUsd
            imzaAnahtari = ka
            acik = true
            neden = nil
        } catch {
            acik = false
            neden = SKTerminalHatasi.sinifla(error)
            #if DEBUG
            print("[skTerminal] servis kapalı: \(neden.map { "\($0)" } ?? "?")")
            #endif
        }
    }

    private struct SKPozisyonListesiDTO: Decodable { let open: [SKPozisyonDTO] }

    func kotasyon(_ g: SKKotasyonIstegi) async throws -> SKKotasyonDTO {
        try await sarili { try await self.istek(Endpoint(path: "/sk/terminal/quote", method: .POST), govde: g) }
    }

    func ac(_ g: SKAcilisIstegi) async throws -> SKPozisyonDTO {
        let p: SKPozisyonDTO = try await sarili {
            try await self.istek(Endpoint(path: "/sk/terminal/positions", method: .POST), govde: g)
        }
        if !acikPozisyonlar.contains(where: { $0.id == p.id }) { acikPozisyonlar.insert(p, at: 0) }
        return p
    }

    func pozisyonlar() async throws -> [SKPozisyonDTO] {
        let l: SKPozisyonListesiDTO = try await sarili {
            try await self.istek(Endpoint(path: "/sk/terminal/positions", method: .GET),
                                 govde: Optional<EmptyRequestBody>.none)
        }
        acikPozisyonlar = l.open
        return l.open
    }

    func tetikler(_ id: String, _ g: SKTetikIstegi) async throws -> SKPozisyonDTO {
        let p: SKPozisyonDTO = try await sarili {
            try await self.istek(Endpoint(path: "/sk/terminal/positions/\(id)/triggers", method: .PATCH), govde: g)
        }
        if let ix = acikPozisyonlar.firstIndex(where: { $0.id == id }) { acikPozisyonlar[ix] = p }
        return p
    }

    /// 409 `PRICE_OFFLINE` → pozisyon AÇIK kalır · 409 `POSITION_STATE_CHANGED`
    /// → gözcü önce kapattı, aynı kayıt `islemler()`den alınır.
    func kapat(_ id: String, clientKey: String) async throws -> SKKapaliIslemDTO {
        let t: SKKapaliIslemDTO = try await sarili {
            try await self.istek(Endpoint(path: "/sk/terminal/positions/\(id)/close", method: .POST),
                                 govde: SKKapanisIstegi(clientKey: clientKey))
        }
        acikPozisyonlar.removeAll { $0.id == id }
        if !islemler.contains(where: { $0.id == t.id }) { islemler.insert(t, at: 0) }
        return t
    }

    func islemler(cursor: String? = nil, limit: Int = 12) async throws -> SKIslemSayfasiDTO {
        var q = [URLQueryItem(name: "limit", value: String(min(limit, 50)))]
        if let cursor { q.append(URLQueryItem(name: "cursor", value: cursor)) }
        let s: SKIslemSayfasiDTO = try await sarili {
            try await self.istek(Endpoint(path: "/sk/terminal/trades", method: .GET, queryItems: q),
                                 govde: Optional<EmptyRequestBody>.none)
        }
        if cursor == nil { islemler = s.items; ayMaliyetiUsd = s.monthCostsUsd }
        return s
    }

    func akisGetir() async throws -> SKAkisDTO {
        try await sarili {
            try await self.istek(Endpoint(path: "/sk/terminal/flow", method: .GET), govde: Optional<EmptyRequestBody>.none)
        }
    }

    func tahtaGetir() async throws -> SKTahtaDTO {
        try await sarili {
            try await self.istek(Endpoint(path: "/sk/terminal/board", method: .GET), govde: Optional<EmptyRequestBody>.none)
        }
    }

    func kulvarGetir() async throws -> SKKulvarDTO {
        try await sarili {
            try await self.istek(Endpoint(path: "/sk/terminal/lanes", method: .GET), govde: Optional<EmptyRequestBody>.none)
        }
    }

    // ── I-d panelleri: yükle ve gözlenebilir alana yaz ────────────────────
    // Servis kapalıysa (adres/oturum yok, bayrak kapalı) ağa çıkılmaz; panel
    // `neden`i okur. Hata tek huniden sınıflanır ve panelde tek satır olur
    // (`yutan_dusus_guard`: düşüş `SKYuzeyDurumu`nda okunur).

    enum Panel { case akis, tahta, kulvar }

    /// Düşüşün TEK sesi (I-d panelleri): sınıflanır, panelin tek satırında okunur.
    func hataGoster(_ e: Error, panel: Panel) {
        let h = SKTerminalHatasi.sinifla(e)
        switch panel {
        case .akis: akisHatasi = h
        case .tahta: tahtaHatasi = h
        case .kulvar: kulvarHatasi = h
        }
    }

    func akisYukle() async {
        guard acik == true else { return }
        do { akis = try await akisGetir(); akisHatasi = nil }
        catch { self.hataGoster(error, panel: .akis) }
    }

    func tahtaYukle() async {
        guard acik == true else { return }
        do { tahta = try await tahtaGetir(); tahtaHatasi = nil }
        catch { self.hataGoster(error, panel: .tahta) }
    }

    func kulvarYukle() async {
        guard acik == true else { return }
        do { kulvar = try await kulvarGetir(); kulvarHatasi = nil }
        catch { self.hataGoster(error, panel: .kulvar) }
    }

    /// Gerçek kaynak bağlanana dek sunucu 503 `SOURCE_OFFLINE` döner (§9 D2):
    /// kart yerinde durur, tek satır "not yet", sayı yok. Bugün HER yol atar
    /// (`SKTerminalHatasi`): 200 gelse bile gövde tanımsızdır — kaynak
    /// bağlanınca DTO doğar ve bu fonksiyon değer döndürmeye başlar.
    func tokenKarti(_ market: String) async throws {
        let _: SKBosYanitDTO = try await sarili {
            try await self.istek(Endpoint(path: "/sk/terminal/token-card/\(market)", method: .GET),
                                 govde: Optional<EmptyRequestBody>.none)
        }
        throw SKTerminalHatasi.kaynakYok
    }

    private struct SKBosYanitDTO: Decodable {}

    // MARK: - HTTP (SKUyanisStrikeServisi deseni)

    private func sarili<T>(_ is_: () async throws -> T) async throws -> T {
        do { return try await is_() } catch { throw SKTerminalHatasi.sinifla(error) }
    }

    private func istek<B: Encodable, C: Decodable>(_ e: Endpoint, govde: B?) async throws -> C {
        let token = try await Self.ilkDeger(FirebaseAuthService.shared.getTokenAsync())
        return try await Self.ilkDeger(client.send(e, body: govde,
                                                   additionalHeaders: ["Authorization": "Bearer \(token)"]))
    }

    nonisolated private static func ilkDeger<P: Publisher>(_ p: P) async throws -> P.Output {
        for try await v in p.values { return v }
        throw URLError(.cannotParseResponse)
    }
}
