//
//  SKEventServisi.swift
//  CryptoHighway · Satoshi's Keyboard · M3 EVENTS ekranının sunucu köprüsü (I4-A)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Fun rayındaki EVENTS: parimutuel YES/NO piyasaları (S4-B, §9 D3). Fiyat
//  yerine ORAN: kazanan taraf havuzu `settle()` ile bölüşür, "1 $ → ×" gösterilir.
//  Piyasa türü yalnız `crypto-line` (canlı Binance sembolü; çizgi kaynak
//  izli kural; tik yoksa VOID + iade). Spor/ekonomi olayları LİSTELENMEZ
//  (gerçek çözüm kaynağı yok) — prototipin `demoMarkets`i girmez.
//
//  ═══ SÖZLEŞME (Server-m3-events/DURUM.md, birebir) ═════════════════════════
//    GET  /sk/events                      → { markets, stakes:[10,50,100,250], defaultStake:50 }
//    GET  /sk/events/:id                  → piyasa + myPositions
//    POST /sk/events/:id/position {side,stake} → pozisyon + added · lockAt · resolvesAt · pools · odds
//    GET  /sk/events/positions?limit=     → { positions:[pozisyon + market{…}], nextBefore }
//    GET  /sk/events/results?limit=       → { results }
//    409: ROUND_LOCKED · MARKET_RESOLVED · NO_FUNDS · PRICE_OFFLINE · ACCOUNT_REQUIRED
//    WS   konu `sk` · kare `sk:update` · payload.tur `sk:event` ⇒ REST'ten yeniden okunur.
//  Para alanları sanal $ (100 P1X = 1 $).
//

import Combine
import Foundation
import Observation

// MARK: - Sözleşme

struct SKEventHavuzDTO: Decodable, Equatable {
    let yes: Double
    let no: Double
    var toplam: Double { yes + no }
}

struct SKEventOranDTO: Decodable, Equatable {
    let yes: Double?
    let no: Double?
}

struct SKEventPiyasaDTO: Decodable, Equatable, Identifiable {
    let id: String
    let kind: String
    let symbol: String
    let pair: String
    let line: Double
    let listPrice: Double?
    let listPriceAt: String?
    let openAt: String
    let lockAt: String
    let resolvesAt: String
    let status: String     // OPEN · LOCKED · RESOLVED · VOID
    let pools: SKEventHavuzDTO
    let entries: Int
    let odds: SKEventOranDTO
    let live: Bool
    let price: Double?
    let resolvePrice: Double?
    let outcome: String?   // yes · no · flat · nil
    let createdBy: String?
    let sourceCodes: [String]?

    var acik: Bool { status == "OPEN" }
    var kilitli: Bool { status == "LOCKED" }
    var bitti: Bool { status == "RESOLVED" || status == "VOID" }
}

struct SKEventPiyasaOzetiDTO: Decodable, Equatable {
    let symbol: String
    let line: Double
    let lockAt: String
    let resolvesAt: String
    let status: String
    let resolvePrice: Double?
    let outcome: String?
}

struct SKEventPozisyonDTO: Decodable, Equatable, Identifiable {
    let id: String
    let marketId: String
    let side: String
    let stake: Double
    let buys: Int
    let multiple: Double?
    let outcome: String?   // win · loss · refund · nil
    let payout: Double?
    let profit: Double?
    let settledAt: String?
    let market: SKEventPiyasaOzetiDTO?
}

struct SKEventListesiDTO: Decodable, Equatable {
    let markets: [SKEventPiyasaDTO]
    let stakes: [Double]
    let defaultStake: Double
}

struct SKEventPozisyonListesiDTO: Decodable, Equatable {
    let positions: [SKEventPozisyonDTO]
    let nextBefore: String?
}

struct SKEventSonucDTO: Decodable, Equatable, Identifiable {
    let id: String
    let symbol: String
    let pair: String
    let line: Double
    let resolvesAt: String
    let status: String
    let resolvePrice: Double?
    let resolvePriceAt: String?
    let outcome: String?
    let pools: SKEventHavuzDTO
    let sourceCodes: [String]?
}

struct SKEventSonucListesiDTO: Decodable, Equatable {
    let results: [SKEventSonucDTO]
}

private struct SKEventAlimGovdesi: Encodable {
    let side: String
    let stake: Double
}

/// Alım cevabı: pozisyon gövdesi + havuz/oran; yalnız yenileme tetikler.
private struct SKEventAlimCevabiDTO: Decodable {
    let id: String
}

enum SKEventTaraf: String { case yes, no }

enum SKEventHatasi: Error, Equatable {
    case kilitli        // 409 ROUND_LOCKED
    case cozuldu        // 409 MARKET_RESOLVED
    case bakiyeYok      // 409 NO_FUNDS
    case fiyatYok       // 409 PRICE_OFFLINE
    case modulKapali    // 404 (bayrak)
    case hesapGerekli   // 401 · 409 ACCOUNT_REQUIRED · 403 ACCOUNT_LINK_REQUIRED (Blok 210)
    case ulasilamadi
    case sinirli        // 429 — sunucu sınırladı (`SKIstekReddiSatiri`)
    case istekReddi     // öteki 4xx — sunucuya ULAŞILDI, isteği kabul etmedi (KARAR 97)

    var metinAnahtari: (String, String) {
        switch self {
        case .kilitli:     return ("sk.events.hata.kilit", "Market is locked")
        case .cozuldu:     return ("sk.events.hata.cozuldu", "Market already resolved")
        case .bakiyeYok:   return ("sk.events.hata.bakiye", "Not enough virtual dollars")
        case .fiyatYok:    return ("sk.events.hata.fiyat", "Waiting for live price")
        case .modulKapali: return ("sk.m3.durum.kapali", "NOT OPEN ON THIS SERVER")
        case .hesapGerekli: return ("sk.paket.hata.hesap", "Connect your account with Apple or Google first.")
        case .ulasilamadi: return ("sk.m3.durum.offline", "OFFLINE · NOT CONNECTED")
        case .sinirli:     return (SKIstekReddiSatiri.sinirliAnahtar, SKIstekReddiSatiri.sinirliEnYedek)
        case .istekReddi:  return (SKIstekReddiSatiri.anahtar, SKIstekReddiSatiri.enYedek)
        }
    }

    static func sinifla(_ e: Error) -> SKEventHatasi {
        guard let api = e as? APIError, case .server(let status, _) = api else { return .ulasilamadi }
        switch (status, api.backendCode) {
        case (409, "ROUND_LOCKED"): return .kilitli
        case (409, "MARKET_RESOLVED"): return .cozuldu
        case (409, "NO_FUNDS"): return .bakiyeYok
        case (409, "PRICE_OFFLINE"): return .fiyatYok
        case (401, _), (409, "ACCOUNT_REQUIRED"), (403, "ACCOUNT_LINK_REQUIRED"): return .hesapGerekli
        case (404, _): return .modulKapali
        case (429, _): return .sinirli
        case (400...499, _): return .istekReddi
        default: return .ulasilamadi
        }
    }
}

// MARK: - Servis

@MainActor
@Observable
final class SKEventServisi {
    static let ortak = SKEventServisi()

    static let pozisyonSayisi = 12
    static let sonucSayisi = 8

    private(set) var baglanti: SKM3ServisHali = .bilinmiyor
    /// `.offline` iken: sunucu 404 dedi (bayrak kapalı) ⇒ ekran "NOT OPEN ON
    /// THIS SERVER" yazar, OFFLINE değil (Blok 208 · LFK `kapali` emsali).
    private(set) var kapali = false
    /// `.offline` iken: sunucu hesap istedi (401 · 409 `ACCOUNT_REQUIRED` · 403
    /// `ACCOUNT_LINK_REQUIRED`) ⇒ ekran onaylı hesap cümlesini yazar (Blok 210).
    private(set) var hesap = false
    private(set) var piyasalar: [SKEventPiyasaDTO] = []
    private(set) var stakes: [Double] = []
    private(set) var defaultStake: Double = 0
    private(set) var pozisyonlar: [SKEventPozisyonDTO] = []
    private(set) var sonuclar: [SKEventSonucDTO] = []
    private(set) var fiyatlar: [String: Double] = [:]
    /// Seçili taraf (piyasa, taraf) — miktar çipleri ve AL düğmesi açılır.
    private(set) var secim: (id: String, taraf: SKEventTaraf)?
    private(set) var uyari: SKEventHatasi?
    var miktar: Double = 0

    @ObservationIgnored private let client = APIClient()
    @ObservationIgnored private var abonelikler = Set<AnyCancellable>()
    /// X162: yalnız EN SON çıkan isteğin yanıtı yazar (anahtar = alan ailesi).
    @ObservationIgnored private var sira = SKYanitSirasi()
    /// X162: uçuşta gelen `sk:event` karesi atılmaz, uçuş bitince bir tur daha.
    @ObservationIgnored private var kapi = SKYenilemeKapisi()
    @ObservationIgnored private var acik = false

    private init() {}

    func ac() {
        guard !acik else { return }
        acik = true
        let merkez = RealTimeCenter.shared
        merkez.subscribeSk()
        merkez.skUpdates
            .filter { $0.tur == "sk:event" }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.kareGeldi() }
            .store(in: &abonelikler)
        merkez.marketPriceUpdates
            .receive(on: DispatchQueue.main)
            .sink { [weak self] f in self?.fiyatGeldi(f) }
            .store(in: &abonelikler)
        Task { await yenile() }
    }

    func kapat() {
        guard acik else { return }
        acik = false
        abonelikler.removeAll()
        kapi.sifirla()
        RealTimeCenter.shared.unsubscribeSk()
    }

    func yenile() async {
        let n = sira.basla("liste")
        guard SKM3Istemci.istenebilir else {
            kapali = false
            hesap = SKM3Istemci.oturumsuz   // KARAR 93: yerel oturum yok → hesap, OFFLINE değil
            baglanti = .offline
            return
        }
        do {
            let l: SKEventListesiDTO = try await SKM3Istemci.al("/sk/events", client: client)
            // X162: arada yeni okuma çıktıysa bu yanıt eskidir — yazmaz, alt okumaları da yenisi yapar.
            guard sira.yazar("liste", n) else { return }
            piyasalar = l.markets
            stakes = l.stakes
            defaultStake = l.defaultStake
            if miktar == 0 || !stakes.contains(miktar) { miktar = defaultStake }
            if let s = secim, !piyasalar.contains(where: { $0.id == s.id && $0.acik }) { secim = nil }
            kapali = false
            hesap = false
            baglanti = .hazir
        } catch {
            // Her düşüş oyuncuya söylenir (`yutan_dusus_guard`): liste
            // okunamadıysa sahte veri kalmaz. 404 (bayrak kapalı) OFFLINE
            // DEĞİLDİR — sunucu cevap verdi, modül bu sunucuda açık değil
            // (Blok 208); hesap isteyen cevap hesap cümlesini söyler (Blok
            // 210); ağ · 5xx OFFLINE kalır.
            guard sira.yazar("liste", n) else { return }   // X162: eski isteğin düşüşü yeni hâli ezmez
            kapali = SKEventHatasi.sinifla(error) == .modulKapali
            hesap = SKEventHatasi.sinifla(error) == .hesapGerekli
            baglanti = .offline
            return
        }
        async let p: Void = pozisyonlariOku()
        async let s: Void = sonuclariOku()
        _ = await (p, s)
    }

    private func pozisyonlariOku() async {
        let n = sira.basla("pozisyonlar")
        let l: SKEventPozisyonListesiDTO? = try? await SKM3Istemci.al(
            "/sk/events/positions", sorgu: [URLQueryItem(name: "limit", value: "\(Self.pozisyonSayisi)")], client: client)
        if let l, sira.yazar("pozisyonlar", n) { pozisyonlar = l.positions }
    }

    private func sonuclariOku() async {
        let n = sira.basla("sonuclar")
        let l: SKEventSonucListesiDTO? = try? await SKM3Istemci.al(
            "/sk/events/results", sorgu: [URLQueryItem(name: "limit", value: "\(Self.sonucSayisi)")], client: client)
        if let l, sira.yazar("sonuclar", n) { sonuclar = l.results }
    }

    // ── Seçim · alım ──────────────────────────────────────────────────────

    func sec(_ id: String, _ taraf: SKEventTaraf) {
        uyari = nil
        if let s = secim, s.id == id, s.taraf == taraf {
            secim = nil
        } else {
            secim = (id, taraf)
        }
    }

    func miktarSec(_ m: Double) {
        guard stakes.contains(m) else { return }
        miktar = m
        uyari = nil
    }

    func al() {
        guard let s = secim, let piyasa = piyasalar.first(where: { $0.id == s.id }), piyasa.acik, piyasa.live else { return }
        uyari = nil
        let govde = SKEventAlimGovdesi(side: s.taraf.rawValue, stake: miktar)
        Task {
            do {
                let _: SKEventAlimCevabiDTO = try await SKM3Istemci.gonder("/sk/events/\(piyasa.id)/position", govde: govde, client: client)
                SKSesCalar.ortak.cal(.thock, kazanc: 0.7)
                SKSesCalar.ortak.cal(.chime, kazanc: 0.4)
                secim = nil
                await yenile()
            } catch {
                SKSesCalar.ortak.cal(.hiss, kazanc: 0.4)
                let h = SKEventHatasi.sinifla(error)
                // Düşüş oyuncuya söylenir: bağlantı hâli ya da uyarı satırı (`yutan_dusus_guard`).
                let dustu = h == .modulKapali || h == .ulasilamadi
                if dustu { kapali = h == .modulKapali }
                baglanti = dustu ? .offline : baglanti
                uyari = dustu ? nil : h
            }
        }
    }

    // ── Yayın ─────────────────────────────────────────────────────────────

    /// `sk:event` karesi bildirimdir; REST'ten yeniden okunur. Uçuşta gelen
    /// kareler ATILMAZ (X162): uçuş bitince tek tur daha — yoksa değişiklikten
    /// önce çıkmış yanıt son hâl olurdu.
    private func kareGeldi() {
        guard acik, kapi.iste() else { return }
        Task {
            await yenile()
            while kapi.bitti() {
                guard acik else { kapi.sifirla(); return }
                await yenile()
            }
        }
    }

    private func fiyatGeldi(_ f: [String: Double]) {
        for (k, v) in f { fiyatlar[k] = v }
    }

    // ── Türetimler ────────────────────────────────────────────────────────

    var acikPiyasalar: [SKEventPiyasaDTO] {
        piyasalar.filter { !$0.bitti }.sorted { $0.lockAt < $1.lockAt }
    }

    /// Ekrandaki bütün bitişler (açık piyasanın kilidi, kilitlinin çözüm anı) — ekranın tek geri sayım takvimi
    /// (`.countdown(deadlines:)`, X347: adım en yakın GELECEK bitişten).
    var sayacAnlari: [Date] {
        acikPiyasalar.compactMap { SKM3Istemci.an($0.acik ? $0.lockAt : $0.resolvesAt) }
    }

    /// Piyasanın canlı fiyatı: kare akışı, yoksa sunucunun `price`i, yoksa nil.
    func fiyat(_ p: SKEventPiyasaDTO) -> Double? {
        fiyatlar[p.symbol] ?? p.price
    }

    /// Seçili miktarla o tarafa girilse ödeme katı (havuz + miktar; arcade
    /// kuralı: YES = up). Taraf boşsa sunucunun `odds`u nil'dir; miktarla
    /// birlikte hesaplanan kat her zaman ≥ 1.
    func kat(_ p: SKEventPiyasaDTO, taraf: SKEventTaraf, miktar: Double) -> Double {
        let h = SKArcadeHavuzu(up: p.pools.yes, down: p.pools.no)
        let t: SKArcadeTaraf = taraf == .yes ? .up : .down
        return SKArcade.odemeKati(SKArcade.katilimla(h, taraf: t, miktar: miktar), taraf: t)
    }
}
