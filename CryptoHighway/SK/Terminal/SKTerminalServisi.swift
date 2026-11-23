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
import CryptoKit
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
    /// Kuşanılmış klavyenin özeti (Server `quote.keyboard`, `KlavyeOzeti`):
    /// EQUIPPED KEYBOARD kartının adı buradan (kaldıraçtan türetilmez).
    /// Eski sunucu yollamaz → nil. `var` + varsayılan: üye-üye kurucu alanı
    /// vermeden kurar, çözücü yine okur.
    var keyboard: SKKlavyeOzetiDTO? = nil
    /// X286 · KARAR 161 (a): bu kotasyonla açılan pozisyon şimdiki mark'ta kapansaydı yazılacak ÇIKIŞ kayması
    /// (Server X288, yalnız ekleme). «Her maliyet açmadan önce gösterilir» (`perps.rules.ts:16`). Eski sunucu
    /// yollamaz → `nil`: satır ve dipnot bugünkü hâliyle (yalnız giriş kayması) basar.
    var exitSlippageUsd: Double? = nil
}

/// X286 · KARAR 161 (a)(b): kotasyonun kayma satırı ve dipnotu — saf (nöbet probe'u derler). Prototip
/// `OrderPanel.tsx:262-264`, web `order.jupiterCompare`: «açıp kapatmak yaklaşık {openCosts + closeFee}».
enum SKKotasyonToplami {
    /// «Kayma (tahmini)»: giriş + çıkış kayması (KARAR 161 a). Çıkış alanı yoksa yalnız giriş (bugünkü hâl).
    static func kayma(_ k: SKKotasyonDTO) -> Double {
        k.slippageUsd + (k.exitSlippageUsd ?? 0)
    }

    /// Açıp kapama tahmini: açılış maliyetleri (ücret + fiyat etkisi + giriş kayması) + kapanış ücreti
    /// + çıkış kayması tahmini (KARAR 161 b, alan geldiyse).
    static func acipKapama(_ k: SKKotasyonDTO) -> Double {
        k.openCosts + k.closeFee + (k.exitSlippageUsd ?? 0)
    }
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
    /// Pozisyonun klavyesi (Server `PositionDTO.keyboard`; maç pozisyonunda
    /// maça götürülen klavye). Eski sunucu yollamaz → nil. `var` + varsayılan:
    /// üye-üye kurucu (kare probu) alanı vermeden kurar, çözücü yine okur.
    var keyboard: SKKlavyeOzetiDTO? = nil
}

/// Kotasyonun / pozisyonun klavye özeti (Server `terminal.rules.ts` `KlavyeOzeti`).
/// `id: nil` = varsayılan yuva (bir `SkKeyboard` değil).
struct SKKlavyeOzetiDTO: Decodable, Equatable {
    let id: String?
    let name: String
    /// `standard` · `paragon` · `ancient` · `legendary` · `ancient-legendary` · `primal` · `pal`
    let tier: String
    let plus: Int
    let leverage: Double
    let serial: Int?
    let legend: Bool
    let trialEndsAt: String?

    var kademe: SKKademe? { SKKademe(rawValue: tier) }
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
    /// X262 (TF 2017 eksiltme): sunucu `tahtaCanli` tarafı ve açık pozisyonu da yollar
    /// (`terminal.rules.ts:150-168`); iOS çözmüyordu → satır hep «↑», ayrıntı yalnız piyasa adı.
    /// Eski sunucu alanı yollamazsa `nil` (satır bugünkü hâline düşer).
    var side: String? = nil
    var position: SKTahtaPozisyonuDTO? = nil

    private enum CodingKeys: String, CodingKey { case id, handle, pnlPct, marketId, rank, side, position }
}

/// Tahtadaki oyuncunun açık pozisyonu (sunucu `TahtaCanli.position`): pilot ayrıntı satırı
/// `LONG BTC · entry $X · 3m · +0.40%` (`BoardPanel.tsx:128`). `pnlPct` taze fiyat yoksa `nil`.
struct SKTahtaPozisyonuDTO: Decodable, Equatable {
    let entryPrice: Double
    let ageMs: Double
    let pnlPct: Double?
    /// X286 · B89 (eksiltme): sunucu oyuncunun klavyesini de yollar (`TahtaPozisyonu.leverage` +
    /// `keyboard {tier, plus, name}`, `terminal.rules.ts:157-166`); pilot ayrıntının ilk satırı
    /// «{ad} · {kaldıraç}» (`BoardPanel.tsx:122-126`). Eski sunucu yollamazsa `nil` (satır yazılmaz).
    var leverage: Double? = nil
    var keyboard: Klavye? = nil

    /// Ad sunucunun `displayName`i (kart başlığındaki klavye adıyla aynı rol); istemci uydurmaz.
    struct Klavye: Decodable, Equatable {
        let name: String
    }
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
    case kendiKlavye              // 409 OWN_KEYBOARD_REQUIRED (Ranked kuşanılı kendi klavyeyi ister)
    case hesapBagla               // 403 ACCOUNT_LINK_REQUIRED (KARAR 53 ödül duvarı tek metni)
    case macModu                  // 409 MATCH_MODE (maç pozisyonu Ranked'de açılmaz)
    case durumDegisti             // 409 POSITION_STATE_CHANGED (gözcü önce kapattı)
    case klavyeDegisti            // 409 KEYBOARD_CHANGED (kuşanma/forge teklif ile açılış arasında değişti)
    case hesapGerekli             // 409 ACCOUNT_REQUIRED · 401
    case modulKapali              // 404 (bayrak kapalı)
    case kaynakYok                // 503 SOURCE_OFFLINE (token karnesi) · 503 Redis
    case bulunamadi               // 404 pozisyon
    case sinirli                  // 429 (sunucu cevap verdi: çok istek; «ulaşılamadı» değil)
    /// 4xx ve kodu yukarıda tanınmayan her cevap (400 bilinmeyen kod · 403 bilinmeyen kod · 405–428 · 431–499): sunucuya
    /// ULAŞILDI, isteği kabul etmedi (KARAR 97 dürüst satır; P09 penceresi: ham sembol 400'ü «Could not reach the server.»
    /// diyordu). 5xx · ağ · çözümleme `ulasilamadi`da kalır.
    case istekReddi
    case ulasilamadi              // ağ, çözümleme, 5xx, bilinmeyen
    /// X262 · KARAR 160 (e) · Onay 284: istemci reddi — teminat boş / 0 iken LONG/SHORT basıldı (sunucuya gidilmez).
    case teminatYok
    /// X404 · Onay 296 Ş2: formun bir sayı alanı yazılı ama okunamıyor (belirsiz `1,500` ya da `1,2,3`) —
    /// TP · SL · TRAIL · dolu teminat · pozisyon kartı TEK bant; istek gitmez.
    case sayiOkunamadi

    /// X97 #10: Signal Board · Live Flow kendi sayfası da olur; orada «terminal açık değil» konuyu
    /// yanlış söyler (X76 kare). Modül kapalı satırı kök ailesinin onaylı cümlesi, öteki hâller aynen.
    var modulSatiri: String { self == .modulKapali ? "sk.m3.durum.kapali" : metinAnahtari }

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
        case .kendiKlavye: return "sk.terminal.hata.kendiKlavye"
        case .hesapBagla: return "sk.terminal.hata.hesapBagla"
        case .macModu: return "sk.terminal.hata.macModu"
        case .durumDegisti: return "sk.terminal.hata.degisti"
        case .klavyeDegisti: return "sk.terminal.hata.klavye"
        // Blok 211: «Sign in to trade.» onaylı hesap cümlesi değil — aynı rol
        // (401 · ACCOUNT_REQUIRED) her yüzeyde `sk.paket.hata.hesap` der.
        case .hesapGerekli: return "sk.paket.hata.hesap"
        case .modulKapali: return "sk.terminal.kapali"
        case .kaynakYok: return "sk.terminal.hata.kaynak"
        case .bulunamadi: return "sk.terminal.hata.yok"
        // Aynı rol katalogda var (yeni anahtar yok): 429 → P09'un da kullandığı `errors.backend.rateLimited`; 4xx → `errors.http.badRequest`.
        case .sinirli: return "errors.backend.rateLimited"
        case .istekReddi: return "errors.http.badRequest"
        case .ulasilamadi: return "sk.terminal.hata.ag"
        case .teminatYok: return "sk.terminal.hata.teminat"   // Onay 284: web `order.enterMargin` baytı
        case .sayiOkunamadi: return "sk.terminal.hata.sayi"   // Onay 296 Ş2 (Server terminal `hata.sayi`)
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
        case (409, "OWN_KEYBOARD_REQUIRED"): return .kendiKlavye
        case (403, "ACCOUNT_LINK_REQUIRED"): return .hesapBagla
        case (409, "MATCH_MODE"): return .macModu
        case (409, "POSITION_STATE_CHANGED"): return .durumDegisti
        case (409, "KEYBOARD_CHANGED"): return .klavyeDegisti
        case (409, "ACCOUNT_REQUIRED"), (401, _): return .hesapGerekli
        case (503, _): return .kaynakYok
        case (404, _): return .modulKapali
        case (429, _): return .sinirli
        case (400...499, _): return .istekReddi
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
    /// I-c: kapanan kaydın KARNE aşaması (KARAR 10 · §9 D6/D7) — pozisyon
    /// kartının yerinde durur, "Down to the record ›" ile satır kartına iner.
    private(set) var sonKarne: SKKapaliIslemDTO?
    /// X286 · KARAR 161 (d): gözcünün kapattığı (kâr al · zarar durdur · izleyen stop · tasfiye) son kaydın id'si.
    /// Karne bu kayıttaysa kendi tek satır haberini basar (`SKKapanisKarnesi`); ses bir kez çalar.
    private(set) var tetikHaberiId: String?
    /// I-c: Verify sonuçları (kayıt id → geçerli/geçersiz); denenmemiş = yok.
    private(set) var dogrulamalar: [String: SKIslemDogrulama.Sonuc] = [:]

    @ObservationIgnored private let client = APIClient()
    @ObservationIgnored private var abonelik = Set<AnyCancellable>()
    /// X160: canlı olay defteri. Liste isteği uçuştayken görülen açılış/tetik/kapanış (WS ya da kendi isteğimizin
    /// cevabı) sırayla yazılır; yanıt gelince isteğin çıkışından SONRAKİ olaylar yanıtın üstüne yeniden uygulanır
    /// (`SKCanliListe`). Server'da sıra/sürüm alanı yok, gerekmiyor: olay idempotent (aynı id iki kez = bir kez).
    @ObservationIgnored private var olaySirasi = 0
    @ObservationIgnored private var olaylar: [(sira: Int, olay: SKCanliListe.Olay<SKPozisyonDTO, SKKapaliIslemDTO>)] = []

    private init() {
        // WS `positionsDirty` (mevcut kanal, debounce) → tek liste + kayıt yeniden (§4.7).
        RealTimeCenter.shared.service.positionsDirtyUpdates
            .receive(on: DispatchQueue.main)
            .sink { [weak self] in
                MainActor.assumeIsolated { self?.kirliYenile() }
            }
            .store(in: &abonelik)
        // WS `positionClosedDetail` (SK_1: `trade` = ClosedTradeDTO) → karne anında;
        // gözcü (TP/SL/trailing/likidasyon) kapattığında ek istek yok.
        RealTimeCenter.shared.service.skPositionClosedUpdates
            .receive(on: DispatchQueue.main)
            .sink { [weak self] veri in
                MainActor.assumeIsolated { self?.wsKapanis(veri) }
            }
            .store(in: &abonelik)
        // A1'in ikinci yarısı (onarım 09-28, canlı ölçüldü): sunucu döndüğünde soket
        // bağlanıyor ama terminal uçları ilk yüklemede düştüyse (`acik == false`,
        // "Henüz canlı kaynak yok") servis KAPALI kalıyordu — kotasyon "—", LONG sönük.
        // Soket her bağlandığında kapalı servis yeniden yüklenir (açıksa dokunulmaz).
        RealTimeCenter.shared.service.statePublisher
            .removeDuplicates()
            .filter { $0 == .connected }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                MainActor.assumeIsolated {
                    guard let self, self.acik != true else { return }
                    Task { await self.yenile() }
                }
            }
            .store(in: &abonelik)
        #if DEBUG
        kareProbunuKur()
        #endif
    }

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
        let bas = olaySirasi
        do {
            // Açılış: dördü paralel (not §6 ağ satırı).
            async let p: [SKPazarDTO] = istek(Endpoint(path: "/sk/terminal/markets", method: .GET),
                                             govde: Optional<EmptyRequestBody>.none)
            async let poz: SKPozisyonListesiDTO = istek(Endpoint(path: "/sk/terminal/positions", method: .GET),
                                                        govde: Optional<EmptyRequestBody>.none)
            async let tr: SKIslemSayfasiDTO = istek(Endpoint(path: "/sk/terminal/trades", method: .GET,
                                                             queryItems: [URLQueryItem(name: "limit", value: "12")]),
                                                    govde: Optional<EmptyRequestBody>.none)
            // İmza anahtarı İSTEĞE BAĞLI (K4: anahtarsız sunucuda kapanış olur, imza
            // null; onarım 09-28 06:07 ölçümü: `signing-key` 503 iken dört istek tek
            // pakette düşüyor, terminal "Henüz canlı kaynak yok" ile KAPALI kalıyordu).
            // Anahtar yoksa Verify çizilmez ("unsigned"); terminal açılır.
            async let k: SKImzaAnahtariDTO? = try? istek(Endpoint(path: "/sk/terminal/signing-key", method: .GET),
                                                         govde: Optional<EmptyRequestBody>.none)
            let (pz, pl, ts) = try await (p, poz, tr)
            let ka = await k
            pazarlar = pz
            // X160: istek uçuştayken görülen canlı olay yanıttan yenidir — yanıt onu ezmez.
            acikPozisyonlar = SKCanliListe.pozisyonlar(pl.open, olaylar: olaylarSonra(bas), id: \.id)
            islemler = SKCanliListe.islemler(ts.items, olaylar: olaylarSonra(bas), id: \.id)
            ayMaliyetiUsd = ts.monthCostsUsd
            imzaAnahtari = ka
            acik = true
            neden = nil
        } catch {
            // 571 (X133 deseni): sayfadan çıkınca `.task` iptal olur — iptal OFFLINE değil. `acik` nil kalır ki dönüşte
            // `yukle` yeniden sorsun (yoksa «sunucuya ulaşılamadı» bandı bir sonraki sekme basışına dek yapışırdı).
            if Task.isCancelled { return }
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
        olayYaz(.acildi(p))
        sonKarne = nil
        return p
    }

    func pozisyonlar() async throws -> [SKPozisyonDTO] {
        let bas = olaySirasi
        let l: SKPozisyonListesiDTO = try await sarili {
            try await self.istek(Endpoint(path: "/sk/terminal/positions", method: .GET),
                                 govde: Optional<EmptyRequestBody>.none)
        }
        // X160: kapanış/açılış bildiriminden ÖNCE çıkmış isteğin yanıtı kapanmış pozisyonu geri getirmez.
        acikPozisyonlar = SKCanliListe.pozisyonlar(l.open, olaylar: olaylarSonra(bas), id: \.id)
        return acikPozisyonlar
    }

    func tetikler(_ id: String, _ g: SKTetikIstegi) async throws -> SKPozisyonDTO {
        let p: SKPozisyonDTO = try await sarili {
            try await self.istek(Endpoint(path: "/sk/terminal/positions/\(id)/triggers", method: .PATCH), govde: g)
        }
        if let ix = acikPozisyonlar.firstIndex(where: { $0.id == id }) { acikPozisyonlar[ix] = p }
        olayYaz(.guncellendi(p))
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
        olayYaz(.kapandi(id: id, islem: t))
        return t
    }

    func islemler(cursor: String? = nil, limit: Int = 12) async throws -> SKIslemSayfasiDTO {
        var q = [URLQueryItem(name: "limit", value: String(min(limit, 50)))]
        if let cursor { q.append(URLQueryItem(name: "cursor", value: cursor)) }
        let bas = olaySirasi
        let s: SKIslemSayfasiDTO = try await sarili {
            try await self.istek(Endpoint(path: "/sk/terminal/trades", method: .GET, queryItems: q),
                                 govde: Optional<EmptyRequestBody>.none)
        }
        // X160: istek uçuştayken kapanan işlem yanıtta yoksa silinmez.
        if cursor == nil { islemler = SKCanliListe.islemler(s.items, olaylar: olaylarSonra(bas), id: \.id); ayMaliyetiUsd = s.monthCostsUsd }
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
        // 571 (X133 deseni): panel döngüsü (`.task` · 60 sn) iptal edilince uçuştaki okuma bir düşüş değil — satır yazılmaz.
        if Task.isCancelled { return }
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

    // MARK: - I-c: karne · doğrulama · WS

    func karneGoster(_ k: SKKapaliIslemDTO) {
        sonKarne = k
        acikPozisyonlar.removeAll { $0.id == k.id }
        if !islemler.contains(where: { $0.id == k.id }) { islemler.insert(k, at: 0) }
        olayYaz(.kapandi(id: k.id, islem: k))
    }

    /// "Down to the record ›": karne aşaması biter, kayıt satır kartında kalır (§9 D7).
    func karneDus() { sonKarne = nil }

    /// 409 `POSITION_STATE_CHANGED`: gözcü önce kapattı — aynı kayıt kayıttan (§4.2).
    func karneyiKayittanAl(_ id: String) async {
        guard let s = try? await islemler(), let k = s.items.first(where: { $0.id == id }) else {
            acikPozisyonlar.removeAll { $0.id == id }
            olayYaz(.kapandi(id: id, islem: nil))
            return
        }
        karneGoster(k)
        tetikKapanisiniDuyur(k)   // gözcü oyuncunun basışından önce kapattı: kapanış onun
    }

    /// X286 · KARAR 161 (d): gözcü kapanışı uygulama içinde duyulur (prototip `store/engine.ts:31-50`
    /// `closeWithFeedback`): ses + karnede tek satır. Yalnız tetik sebepleri (`SKTetikKapanisi.tetikMi`); manuel
    /// kapanış (`reason == manual`, kendi `kapat` cevabı) duyurulmaz — CLOSE tuşu kendi sesini çalar. Aynı kayıt
    /// iki yoldan gelirse (WS + 409 → kayıt) bir kez. Push YOK: SK'nin push politikası «üç an» (`ajan.bildirim.ts:8-13`).
    private func tetikKapanisiniDuyur(_ k: SKKapaliIslemDTO) {
        guard let s = SKTetikKapanisi.ses(sebep: k.reason, net: k.pnlNetUsd), tetikHaberiId != k.id else { return }
        tetikHaberiId = k.id
        SKSesCalar.ortak.cal(s.ses, kazanc: s.kazanc, perde: s.perde)   // ses ayarı kapalıysa `cal` çalmaz
    }

    /// Verify: yerel Ed25519 (`SKIslemDogrulama`); imzasız kayıtta denenmez.
    func dogrula(_ k: SKKapaliIslemDTO) {
        guard let sonuc = SKIslemDogrulama.dogrula(k, anahtar: imzaAnahtari) else { return }
        dogrulamalar[k.id] = sonuc
        SKSesCalar.ortak.cal(sonuc == .gecerli ? .tick : .hiss, kazanc: 0.4)
    }

    private func kirliYenile() {
        guard acik == true else { return }
        Task {
            _ = try? await pozisyonlar()
            _ = try? await islemler()
        }
    }

    private func wsKapanis(_ veri: Data) {
        guard acik == true, let k = try? JSONDecoder().decode(SKKapaliIslemDTO.self, from: veri) else { return }
        // Manuel kapanış cevabı zaten karneyi koyduysa ikinci kez koyulmaz.
        guard sonKarne?.id != k.id else { return }
        karneGoster(k)
        tetikKapanisiniDuyur(k)
    }

    // MARK: - X160: canlı olay defteri

    /// Olay sıraya girer; defter en çok `SKCanliListe.defterTavani` olay tutar (bir isteğin uçuşunda bu kadar olay olmaz).
    private func olayYaz(_ o: SKCanliListe.Olay<SKPozisyonDTO, SKKapaliIslemDTO>) {
        olaySirasi += 1
        olaylar.append((olaySirasi, o))
        if olaylar.count > SKCanliListe.defterTavani { olaylar.removeFirst(olaylar.count - SKCanliListe.defterTavani) }
    }

    /// İsteğin çıkışından (`bas`) SONRA görülen olaylar, sırasıyla.
    private func olaylarSonra(_ bas: Int) -> [SKCanliListe.Olay<SKPozisyonDTO, SKKapaliIslemDTO>] {
        olaylar.filter { $0.sira > bas }.map { $0.olay }
    }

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
        // 571 (566 kökü): görev iptal edilince `values` değersiz biter — bu bir cevap değil; iptal olarak yükselir
        // (-1017 «çözülemeyen cevap» OFFLINE'a düşerdi).
        try Task.checkCancellation()
        throw URLError(.cannotParseResponse)
    }

    // MARK: - 🔴 KARE ARGÜMANI (DEBUG-ONLY) — `-sk_terminal_probe <durum>`

    #if DEBUG
    /// Not §7.3: *"Probe yalnız durum kurar, çizim yolu ayrı değil."* Terminal
    /// uçları ana sunucuda henüz yok (`Server/` `sk` dalı) ve `xcrun simctl`
    /// dokunamaz; kart/karne/satır kareleri için durum burada kurulur — emsal
    /// `-sk_iz`, `-sk_ajan_komut`. Fiyat GERÇEK (canlı BTC tiki: giriş = ilk
    /// tik), imza GERÇEK (süreç içi Ed25519 çifti; Verify aynı kanonu doğrular).
    /// RELEASE'te derlenmez; üründe kapı yok.
    ///   long-acik · tp-sl · trailing · kapali-satir · verify-ok · karne
    private func kareProbunuKur() {
        let a = ProcessInfo.processInfo.arguments
        guard let ix = a.firstIndex(of: "-sk_terminal_probe"), ix + 1 < a.count else { return }
        let durum = a[ix + 1]
        acik = true
        neden = nil
        pazarlar = ["BTC", "ETH", "SOL", "JUP"].map {
            SKPazarDTO(id: $0, symbol: $0 + "USDT", name: $0, openFeeBps: 10, closeFeeBps: 10, borrowPctPerHour: 0.0012,
                       slippageBps: 1, impactUsdPerBps: 2_500_000, feed: SKPazarBeslemeDTO(status: "live", ageMs: 0, price: nil))
        }
        RealTimeCenter.shared.service.marketPriceUpdates
            .receive(on: DispatchQueue.main)
            .first { f in f.contains { SKTerminalBeslemeSaati.temizle($0.key) == "BTC" && $0.value > 0 } }
            .sink { [weak self] f in
                guard let fiyat = f.first(where: { SKTerminalBeslemeSaati.temizle($0.key) == "BTC" })?.value else { return }
                MainActor.assumeIsolated { self?.kareProbuDurumu(durum, fiyat: fiyat) }
            }
            .store(in: &abonelik)
    }

    private func kareProbuDurumu(_ durum: String, fiyat: Double) {
        let iso = ISO8601DateFormatter()
        iso.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        let acilis = Date().addingTimeInterval(-47 * 60)
        let marj = 250.0, kaldirac = 1.0
        let giris = fiyat * 0.998
        let boy = marj * kaldirac
        let ucret = boy * 0.001
        let ucretler = SKUcretAnlikDTO(openFeeBps: 10, closeFeeBps: 10, borrowPctPerHour: 0.0012, slippageBps: 1, impactUsdPerBps: 2_500_000)
        func pozisyon(tp: Double?, sl: Double?, trail: Double?) -> SKPozisyonDTO {
            SKPozisyonDTO(id: "probe-pos-1", marketId: "BTC", side: "long", mode: "fun", rulesVersion: "SK_1",
                          leverage: kaldirac, marginUsd: marj, collateralUsd: marj - ucret, sizeUsd: boy, qty: boy / giris,
                          entryPrice: giris, markAtOpen: giris, openedAt: iso.string(from: acilis),
                          tp: tp, sl: sl, trailPct: trail, trailAnchor: trail == nil ? nil : giris * 1.001,
                          feeSnapshot: ucretler, costsSoFar: SKAcilisMaliyetiDTO(open: ucret, impact: 0, slipEntry: 0.02),
                          liqPrice: giris * 0.0035, status: "OPEN")
        }
        switch durum {
        case "long-acik": acikPozisyonlar = [pozisyon(tp: nil, sl: nil, trail: nil)]
        case "tp-sl": acikPozisyonlar = [pozisyon(tp: (giris * 1.03 / 10).rounded() * 10, sl: (giris * 0.98 / 10).rounded() * 10, trail: nil)]
        case "trailing": acikPozisyonlar = [pozisyon(tp: nil, sl: nil, trail: 1)]
        case "kapali-satir", "verify-ok", "karne":
            let ozel = Curve25519.Signing.PrivateKey()
            let acikHam = ozel.publicKey.rawRepresentation
            let keyId = String(SKZar.sha256Hex(acikHam.map { String(format: "%02x", $0) }.joined()).prefix(16))
            imzaAnahtari = SKImzaAnahtariDTO(keyId: keyId, publicKey: acikHam.base64EncodedString(), alg: "ed25519")
            let kapanis = Date().addingTimeInterval(-3 * 60)
            let cikis = fiyat * (1 - 0.0001)
            let miktar = boy / giris
            let odunc = (boy * 0.0012 / 100) * (44.0 / 60)
            let kapanisUcreti = miktar * cikis * 0.001
            let kayma = 0.02 + miktar * fiyat * 0.0001
            let toplam = ((ucret + 0 + kayma + odunc + kapanisUcreti) * 1e8).rounded() / 1e8
            let odeme = ((marj - ucret + miktar * (cikis - giris) - odunc - kapanisUcreti) * 100).rounded() / 100
            let net = ((odeme - marj) * 100).rounded() / 100
            var t = SKKapaliIslemDTO(id: "probe-trade-1", marketId: "BTC", side: "long", mode: "fun", leverage: kaldirac,
                                     marginUsd: marj, sizeUsd: boy, entryPrice: giris, exitPrice: cikis,
                                     openedAt: iso.string(from: acilis), closedAt: iso.string(from: kapanis),
                                     reason: "manual", payoutUsd: odeme, pnlNetUsd: net, pnlPct: net / marj * 100,
                                     gross: net + toplam,
                                     costs: SKMaliyetDokumuDTO(open: ucret, impact: 0, slippage: kayma, borrow: odunc, close: kapanisUcreti, total: toplam),
                                     breakEvenMovePct: toplam / boy * 100, movePct: (fiyat - giris) / giris * 100, atr15m: nil,
                                     signature: nil, signatureKeyId: nil, signatureVersion: nil)
            if let kanon = SKIslemDogrulama.kanonikKayit(t),
               let imza = try? ozel.signature(for: Data(SKIslemKaydi.kanonik(kanon).utf8)) {
                t = SKKapaliIslemDTO(id: t.id, marketId: t.marketId, side: t.side, mode: t.mode, leverage: t.leverage,
                                     marginUsd: t.marginUsd, sizeUsd: t.sizeUsd, entryPrice: t.entryPrice, exitPrice: t.exitPrice,
                                     openedAt: t.openedAt, closedAt: t.closedAt, reason: t.reason, payoutUsd: t.payoutUsd,
                                     pnlNetUsd: t.pnlNetUsd, pnlPct: t.pnlPct, gross: t.gross, costs: t.costs,
                                     breakEvenMovePct: t.breakEvenMovePct, movePct: t.movePct, atr15m: t.atr15m,
                                     signature: imza.base64EncodedString(), signatureKeyId: keyId, signatureVersion: "v2-ed25519")
            }
            islemler = [t]
            ayMaliyetiUsd = toplam
            if durum == "verify-ok" { dogrula(t) }
            if durum == "karne" { sonKarne = t }   // KARAR 10 karnesi (kart → karne aşaması)
        default: break
        }
    }

    /// #483 ölçüm kökü (`SKX483KayitOlcumu`): kapalı satır durumunu (imzalı kayıt + ay maliyeti) sabit bir fiyatla kurar —
    /// probun aynı yolu, canlı tik beklenmez (ağ yok). Yalnız DEBUG ölçüm kökünden çağrılır.
    func x483OlcumuKur(fiyat: Double) {
        acik = true
        neden = nil
        kareProbuDurumu("kapali-satir", fiyat: fiyat)
    }
    #endif
}

// MARK: - X160 · saf liste birleşimi (swiftc fikstürü: `sk_terminal_liste_x160_guard`)

// TERMINAL-CANLI-LISTE:BAS
// ⚠ Bu blok (BAS…SON) YALNIZ Swift standart kitaplığını kullanır: nöbet onu kesip `swiftc` ile derler. DTO türü girmez
// (genel `P`/`T` + kimlik okuyucu).
/// X160 (X157/X162 ailesi · 578 «yanıt yerel yeniyi ezer» rolü): liste yanıtı, istek UÇUŞTAYKEN görülen canlı olaydan
/// eskidir. Server kapanışta `positionClosedDetail`i hemen, `positionsDirty`yi 100 ms sonra yollar; kapanıştan önce
/// çıkmış yavaş bir liste yanıtı dirty tazelemesinden SONRA gelirse kapanmış pozisyonu geri getirip yeni işlemi siliyordu
/// — bir sonraki olaya dek yapışık. Kural: yanıt alınır, isteğin çıkışından sonraki olaylar sırasıyla üstüne uygulanır.
/// Olaylar idempotent: yanıt olayı zaten içeriyorsa uygulama bir şey değiştirmez (aynı id iki kez eklenmez).
enum SKCanliListe {
    enum Olay<P, T> {
        /// Açılış cevabı: yanıtta yoksa başa eklenir.
        case acildi(P)
        /// Tetik (TP/SL/izleyen) cevabı: yanıttaki eski hâlin yerine geçer.
        case guncellendi(P)
        /// Kapanış (WS karnesi · kapanış cevabı · gözcü 409'u): pozisyon düşer, işlem yanıtta yoksa başa eklenir.
        case kapandi(id: String, islem: T?)
    }

    /// Defterde tutulan en çok olay.
    static let defterTavani = 64

    static func pozisyonlar<P, T>(_ yanit: [P], olaylar: [Olay<P, T>], id: (P) -> String) -> [P] {
        var l = yanit
        for o in olaylar {
            switch o {
            case .acildi(let p):
                if !l.contains(where: { id($0) == id(p) }) { l.insert(p, at: 0) }
            case .guncellendi(let p):
                if let i = l.firstIndex(where: { id($0) == id(p) }) { l[i] = p }
            case .kapandi(let k, _):
                l.removeAll { id($0) == k }
            }
        }
        return l
    }

    static func islemler<P, T>(_ yanit: [T], olaylar: [Olay<P, T>], id: (T) -> String) -> [T] {
        var l = yanit
        for o in olaylar {
            if case .kapandi(_, let t?) = o, !l.contains(where: { id($0) == id(t) }) { l.insert(t, at: 0) }
        }
        return l
    }
}
// TERMINAL-CANLI-LISTE:SON
