//
//  SKKulvarTahtasiServisi.swift
//  CryptoHighway · Satoshi's Keyboard · çekmece › BOARDS — kulvar tablosu (tur 18)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  `GET /sk/boards?lane=` (Server `sk-kesim/kesim.service.ts › board`): bir
//  kulvarın bugünkü ilk 100 satırı + `me`. Her satır kendi ödülünü taşır
//  (`reward` = {key, h2o, gold}; KARAR 76 b — `boards/me` önizlemesiyle aynı
//  kaynak). Web `Leaderboards.tsx` (Blok 98) ve RN (Blok 99) aynı ucu çizer.
//
//  ═══ ÖDÜL YALNIZ SUNUCUDAN ════════════════════════════════════════════════
//  iOS'ta harmonik ödül hesabı hazır duruyor; tahtaya BAĞLANMAZ. Satırın
//  ödülü `reward` alanıdır; alan yoksa ya da H2O ve gold ikisi de 0 ise hücre
//  çizilmez. KEYS keyUnits (1 KEYS = 1e8) — `SKKeysBicim`, sabit 4 hane
//  (KARAR 52 i). Nöbet: `tools/numbers/sk_serit_tahtasi_guard.py`.
//
//  ═══ HÂLLER ═══════════════════════════════════════════════════════════════
//  404 `LANE_NOT_INSTALLED` = kulvarın kaynağı bu sunucuda kurulu değil;
//  404 = modül bayrağı kapalı; çözülemeyen 200 = cevap okunamadı (offline
//  DEĞİL: sunucu cevap verdi); gerisi OFFLINE. Sunucunun tablo tutmadığı
//  kulvar/dönem (Volume · Win rate · ALL TIME) için istek atılmaz.
//

import SwiftUI

// MARK: - DTO (Server `BoardDto`)

/// `reward` — o sıranın kulvar ödülü. `key` keyUnits; `h2o` ve `gold` iki
/// haneye yuvarlı sayı (centi değil).
struct SKKulvarOdulDTO: Decodable, Equatable {
    let key: Int
    let h2o: Double
    let gold: Double
}

struct SKKulvarSatiriDTO: Decodable, Equatable, Identifiable {
    let rank: Int
    let userId: String
    let handle: String
    let score: Double
    let you: Bool
    /// Sunucu vermezse satır ödülsüz çizilir — yerel hesap yok.
    let reward: SKKulvarOdulDTO?
    var id: String { "\(rank)-\(userId)" }
}

struct SKKulvarTahtasiDTO: Decodable, Equatable {
    let lane: String
    let lanes: [String]
    let cutoffAt: String
    let frozen: Bool
    let players: Int
    let rows: [SKKulvarSatiriDTO]
    let me: SKKulvarSatiriDTO?
}

// MARK: - Kulvar · grup · dönem (web `Leaderboards.tsx` LANES · serverLaneOf)

enum SKTahtaGrubu: CaseIterable {
    case ranked, fun, odulsuz

    var etiket: String {
        switch self {
        case .ranked: return AppLocale.t("sk.boards.grup.ranked", value: "RANKED · KEYS")
        case .fun: return AppLocale.t("sk.boards.grup.fun", value: "FUN")
        case .odulsuz: return AppLocale.t("sk.boards.grup.odulsuz", value: "NO REWARD")
        }
    }

    /// ⓘ sayfası (M0 sırası); katalogda yoksa `SKBilgiDugmesi` çizmez.
    var bilgi: String {
        switch self {
        case .ranked: return "craft.lanes"
        case .fun: return "boards.play"
        case .odulsuz: return "boards.unrewarded"
        }
    }
}

enum SKTahtaDonemi: CaseIterable {
    case gunluk, haftalik, aylik, tumZamanlar

    var etiket: String {
        switch self {
        case .gunluk: return AppLocale.t("sk.boards.donem.gunluk", value: "DAILY")
        case .haftalik: return AppLocale.t("sk.boards.donem.haftalik", value: "WEEKLY")
        case .aylik: return AppLocale.t("sk.boards.donem.aylik", value: "MONTHLY")
        case .tumZamanlar: return AppLocale.t("sk.boards.donem.tumZamanlar", value: "ALL TIME")
        }
    }
}

enum SKTahtaKulvari: String, CaseIterable, Identifiable {
    case tradeAvg, account, team, play, arcade, manip, lfa, mergeFall, arena, volume, winRate

    var id: String { rawValue }

    var grup: SKTahtaGrubu {
        switch self {
        case .tradeAvg, .account, .team: return .ranked
        case .volume, .winRate: return .odulsuz
        default: return .fun
        }
    }

    /// Dönem çipleri yalnız iki Craft kulvarında (web `periodic`).
    var donemli: Bool { self == .tradeAvg || self == .account }

    var etiket: String {
        switch self {
        case .tradeAvg: return AppLocale.t("sk.boards.kulvar.tradeAvg", value: "Trade PnL average")
        case .account: return AppLocale.t("sk.boards.kulvar.account", value: "Account %")
        case .team: return AppLocale.t("sk.boards.kulvar.team", value: "Team")
        case .play: return AppLocale.t("sk.boards.kulvar.play", value: "Cryptomarket")
        case .arcade: return AppLocale.t("sk.boards.kulvar.arcade", value: "Arcade")
        case .manip: return AppLocale.t("sk.boards.kulvar.manip", value: "Manipulation")
        case .lfa: return AppLocale.t("sk.boards.kulvar.lfa", value: "LFK")
        case .mergeFall: return AppLocale.t("sk.boards.kulvar.mergeFall", value: "Merge Fall")
        case .arena: return AppLocale.t("sk.boards.kulvar.arena", value: "PvP Arena")
        case .volume: return AppLocale.t("sk.boards.kulvar.volume", value: "Volume")
        case .winRate: return AppLocale.t("sk.boards.kulvar.winRate", value: "Win rate")
        }
    }

    /// Satırda yer almayan oyuncuya tek satır yol (web `JOIN_HINT`).
    var katilma: String? {
        switch self {
        case .tradeAvg, .account: return AppLocale.t("sk.boards.katil.ranked", value: "Close a Ranked trade to appear here.")
        case .play: return AppLocale.t("sk.boards.katil.play", value: "Trade in Fun to appear here.")
        case .arcade: return AppLocale.t("sk.boards.katil.arcade", value: "Play an Arcade round to appear here.")
        case .manip: return AppLocale.t("sk.boards.katil.manip", value: "Close a position or sell a token in manipulation mode to appear here.")
        case .lfa: return AppLocale.t("sk.boards.katil.lfa", value: "Finish an LFK run or focus session to appear here.")
        case .mergeFall: return AppLocale.t("sk.boards.katil.mergeFall", value: "Finish a Merge Fall game to appear here.")
        case .arena: return AppLocale.t("sk.boards.katil.arena", value: "Finish a duel or a battle royale to appear here.")
        case .team, .volume, .winRate: return nil
        }
    }

    /// Sunucunun kulvar kimliği; sunucu bu kulvar/dönem için tablo tutmuyorsa
    /// `nil` (istek atılmaz).
    func sunucu(_ d: SKTahtaDonemi) -> String? {
        switch self {
        case .tradeAvg, .account:
            switch d {
            case .gunluk: return rawValue
            case .haftalik: return self == .tradeAvg ? "weeklyTradeAvg" : "weeklyAccount"
            case .aylik: return self == .tradeAvg ? "monthlyTradeAvg" : "monthlyAccount"
            case .tumZamanlar: return nil
            }
        case .volume, .winRate: return nil
        default: return rawValue
        }
    }

    /// Sunucunun seçtiği kulvar → çip (ilk açılışta `lane` gönderilmez).
    static func cozum(sunucu: String) -> (SKTahtaKulvari, SKTahtaDonemi)? {
        for k in allCases {
            for d in SKTahtaDonemi.allCases where k.sunucu(d) == sunucu { return (k, d) }
        }
        return nil
    }

    /// Skor birimi (Server kaynakları; web `formatValue`).
    func deger(_ v: Double, dil: SKParaDili) -> String {
        switch self {
        case .arcade: return SKSanalDolar.pnl(v, dil: dil)
        case .volume: return SKSanalDolar.metin(v, dil: dil)
        case .lfa, .mergeFall, .arena: return AppLocale.plural("sk.boards.puan", SKSayi.sayi(v, hane: 0, dil: dil), Int(v.rounded()))
        default: return SKSanalDolar.yuzde(v, dil: dil)
        }
    }

    /// Yön rengi yuvarlanmış işaretten (`sk_pnl_renk_guard`): dolar kulvarı
    /// para, yüzde kulvarı yüzde kuralı; puan ve hacim yönsüz.
    func renk(_ v: Double) -> Color {
        switch self {
        case .arcade: return skParaYonRengi(v)
        case .lfa, .mergeFall, .arena, .volume: return .rdlMetin
        default: return skYuzdeYonRengi(v)
        }
    }
}

// MARK: - Ödül metni

enum SKTahtaOdulu {
    /// KEYS kulvarı → `120.4819 KEYS`; Fun kulvarı → `2.50 H2O · 1.25 gold`.
    static func metin(_ odul: SKKulvarOdulDTO?, dil: SKParaDili) -> String? {
        guard let r = odul else { return nil }
        if r.key > 0 { return SKKeysBicim.metin(r.key, dil: dil) }
        guard r.h2o > 0 || r.gold > 0 else { return nil }
        return AppLocale.t("sk.boards.odul.h2oGold",
                           SKSayi.sayi(r.h2o, hane: 2, dil: dil),
                           SKSayi.sayi(r.gold, hane: 2, dil: dil))
    }
}

// MARK: - Hâl

enum SKTahtaHali: Equatable {
    case soruluyor
    case offline
    /// 404 — `SK_CUTOFF_ENABLED` kapalı.
    case kapali
    /// 401 · 409 `ACCOUNT_REQUIRED` · 403 `ACCOUNT_LINK_REQUIRED` — sunucu
    /// cevap verdi, önce hesap bağlanmalı (Blok 210; OFFLINE değil).
    case hesap
    /// Tanınmayan 4xx — sunucu cevap verdi, isteği kabul etmedi (KARAR 97; satır `SKM3KokDurumu.istekReddi`).
    case istekReddi
    /// 429 — sunucu sınırladı, istek işlenmedi (satır `SKM3KokDurumu.sinirli`, kapılı).
    case sinirli
    /// 404 `LANE_NOT_INSTALLED` — kulvarın kaynağı bu sunucuda kurulu değil.
    case kurulmamis
    /// Sunucu bu kulvar/dönem için tablo tutmuyor (istek atılmadı).
    case tahtaYok
    /// Sunucu cevap verdi ama şekil çözülemedi.
    case okunamadi
    case tahta(SKKulvarTahtasiDTO)

    /// Tablo dışındaki hâllerin tek satırı.
    var metin: String? {
        switch self {
        case .soruluyor: return AppLocale.t("sk.m3.durum.soruluyor", value: "CONNECTING…")
        case .offline: return AppLocale.t("sk.m3.durum.offline", value: "OFFLINE · NOT CONNECTED")
        case .kapali: return AppLocale.t("sk.m3.durum.kapali", value: "NOT OPEN ON THIS SERVER")
        case .hesap: return SKM3KokDurumu.hesap.metin
        case .istekReddi: return SKM3KokDurumu.istekReddi.metin
        case .sinirli: return SKM3KokDurumu.sinirli.metin
        case .kurulmamis: return AppLocale.t("sk.boards.kurulmamis", value: "THIS LANE ISN'T RUNNING ON THIS SERVER")
        case .tahtaYok: return AppLocale.t("sk.boards.tahtaYok", value: "THE SERVER KEEPS NO BOARD FOR THIS LANE")
        case .okunamadi: return AppLocale.t("sk.boards.okunamadi", value: "THE SERVER'S ANSWER COULDN'T BE READ")
        case .tahta: return nil
        }
    }
}

// MARK: - Servis

@MainActor
@Observable
final class SKKulvarTahtasiServisi {
    private(set) var hal: SKTahtaHali = .soruluyor
    @ObservationIgnored private let client = APIClient()
    /// Hızlı çip değişiminde eski cevap yeni seçimin üstüne yazmasın.
    @ObservationIgnored private var sira = 0

    /// `lane` nil → sunucu ilk kurulu kulvarı seçer (`lanes[0]`).
    func yukle(lane: String?) async {
        sira += 1
        let benim = sira
        guard SKM3Istemci.istenebilir else { hal = SKM3Istemci.oturumsuz ? .hesap : .offline; return }
        let sorgu = lane.map { [URLQueryItem(name: "lane", value: $0)] } ?? []
        let yeni: SKTahtaHali
        do {
            let d: SKKulvarTahtasiDTO = try await SKM3Istemci.al("/sk/boards", sorgu: sorgu, client: client)
            yeni = .tahta(d)
        } catch {
            yeni = Self.sinifla(error)
        }
        if benim == sira { hal = yeni }
    }

    /// Sunucunun tablo tutmadığı seçim: istek yok, tek satır.
    func tabloYok() {
        sira += 1
        hal = .tahtaYok
    }

    /// Saf, sınanabilir.
    static func sinifla(_ e: Error) -> SKTahtaHali {
        if case APIError.server(let status, _) = e, status == 404 {
            if (e as? APIError)?.backendCode == "LANE_NOT_INSTALLED" { return .kurulmamis }
            return .kapali
        }
        if SKM3KokSiniflama.hesapIster(e) { return .hesap }
        if case APIError.decoding = e { return .okunamadi }
        if case APIError.server(let status, _) = e, status == 429 { return .sinirli }
        // Tanınmayan 4xx (404 · hesap kodları · 429 yukarıda): OFFLINE yalan (KARAR 97; 4xx-satiri-3).
        if case APIError.server(let status, _) = e, (400...499).contains(status) { return .istekReddi }
        return .offline
    }
}
