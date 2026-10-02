//
//  SKPaketServisi.swift
//  CryptoHighway · Satoshi's Keyboard · M2 PACKS (I3-b)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Açık oranlı SK paketlerinin sunucu köprüsü. Sözleşme M2-MIMARI-NOTU §4.3
//  (Server `sk-paket`, bayrak `SK_PACKS_ENABLED`):
//
//    GET  /sk/packs                        → paketler + ORANLAR
//    POST /sk/packs/open                   → {openingId, packId, currency}
//    POST /sk/packs/:openingId/sell-back   → %85 geri alım (yalnız son açılış)
//    GET  /sk/packs/openings?cursor        → açılış defteri (keyset)
//
//  ═══ ORANLAR YALNIZ SUNUCUDAN ═════════════════════════════════════════════
//  Swift'te tek bir oran sayısı YOK (`sk_paket_oran_guard`). Ekranın gösterdiği
//  her yüzde `SKPaketOranDTO.weightBps`ten türetilir; sunucu oranı değiştirirse
//  ekran kendiliğinden değişir, iki yerde yaşayan ayna doğmaz (emsal kusur
//  `drop_merdiveni_aynasi_guard`: PurchaseScreen'in sabit oranları).
//
//  ═══ İDEMPOTENT AÇILIŞ ════════════════════════════════════════════════════
//  `openingId` istemcide üretilir ve bir açılış SONUÇLANANA dek aynı kalır:
//  ağ düşüp oyuncu yeniden denerse sunucu aynı cevabı verir, ikinci kez
//  ücret almaz (§4.1). Kesin cevapta (200 ya da 409) kimlik düşer.
//
//  ═══ HATA = DÜRÜST DURUM ══════════════════════════════════════════════════
//  Adres yok → OFFLINE · oturum yok → kapalı · 404/401 → modül kapalı ·
//  409 ACCOUNT_REQUIRED → hesap bağlanmalı · 409 INSUFFICIENT_GOLD|H2O →
//  bakiye yetmiyor · 409 BUYBACK_CLOSED → geri alım kapandı · ağ →
//  ulaşılamadı. Hiçbiri "açıldı" demez.
//
//  Alan adları ve birimler S2-c sözleşme tablosuyla eşlendi
//  (`Server-m2-paket/DURUM.md` › "Sözleşme tablosu" @ b5e1a5ed).
//
//  ⚠ Sunucuda HENÜZ YAZILMAMIŞ alanlar (S2-c) bilerek opsiyoneldir
//    (`ios_sozlesme_guard`: zorunlu alan sunucuda geçmiyorsa decode tümden
//    düşer). Alan gelmezse ekran o parçayı çizmez; uydurmaz.
//

import Combine
import FirebaseAuth
import Foundation
import Observation

// MARK: - Sözleşme

/// Paket parası. KEYS sütunu YOK (§9 D8: yapılmamış şey görünmez; M3).
enum SKPaketParasi: String, CaseIterable, Hashable {
    case gold
    case h2o

    /// Sunucu birimi → oyuncu metni. Gold tam sayı, H2O centi (§4.1).
    func metin(_ miktar: Int) -> String {
        switch self {
        case .gold:
            return TrueScale.exact(miktar) + " gold"   // Gold sayı biçimi tek: K3
        case .h2o:
            let tam = Double(miktar) / 100
            let bicim = miktar % 100 == 0 ? tam.formatted(.number.precision(.fractionLength(0)))
                                          : tam.formatted(.number.precision(.fractionLength(2)))
            return "\(bicim) H2O"
        }
    }
}

/// Nadirlik — renk ve sandık töreninin şiddeti buradan okunur.
enum SKPaketNadirligi: String, Hashable {
    case common, rare, epic, relic

    init?(sunucu: String?) {
        guard let s = sunucu?.lowercased(), let n = SKPaketNadirligi(rawValue: s) else { return nil }
        self = n
    }
}

struct SKPaketFiyatDTO: Decodable, Equatable, Hashable {
    let gold: Int?
    let h2o: Int?

    func deger(_ p: SKPaketParasi) -> Int? {
        switch p {
        case .gold: return gold
        case .h2o: return h2o
        }
    }
}

struct SKPaketOranDTO: Decodable, Equatable, Hashable, Identifiable {
    let id: String
    let label: String
    let weightBps: Int
    let rarity: String

    var nadirlik: SKPaketNadirligi? { SKPaketNadirligi(sunucu: rarity) }
}

struct SKPaketDTO: Decodable, Equatable, Hashable, Identifiable {
    let id: String
    let name: String
    let blurb: String
    let price: SKPaketFiyatDTO
    let chainFee: SKPaketFiyatDTO?
    /// Açılış anındaki geri alım tutarı, her para için (sunucu hesaplar).
    let buyback: SKPaketFiyatDTO?
    let odds: [SKPaketOranDTO]

    /// Sunucunun fiyat verdiği paralar — KEYS yok, fiyatı olmayan para seçilmez.
    var paralar: [SKPaketParasi] { SKPaketParasi.allCases.filter { price.deger($0) != nil } }
}

/// `balances` = `/sk/wallet` §4.5 ile aynı biçim (S2-c sözleşme tablosu
/// @ b5e1a5ed): `{usdCents, gold, h2oCenti}`.
struct SKPaketBakiyeDTO: Decodable, Equatable {
    let gold: Int?
    let h2oCenti: Int?

    func deger(_ p: SKPaketParasi) -> Int? {
        switch p {
        case .gold: return gold
        case .h2o: return h2oCenti
        }
    }
}

struct SKPaketOdulDTO: Decodable, Equatable {
    let type: String
    let copy: Int?
    let boost: Int?
    let cosmeticId: String?
    let name: String?
    let kind: String?
    let serial: Int?
    let season: Int?
}

struct SKPaketZarDTO: Decodable, Equatable {
    let bps: Int?
    let nonce: Int?
    let seedHash: String?
}

struct SKPaketAcilisiDTO: Decodable, Equatable, Identifiable {
    let id: String
    let packId: String
    let currency: String
    let reward: SKPaketOdulDTO
    let rarity: String?
    let oddsId: String?
    let price: Int?
    let roll: SKPaketZarDTO?
    let buybackUntil: Date?
    let buybackAmount: Int?
    let soldBackAt: Date?
    let createdAt: Date?

    var para: SKPaketParasi? { SKPaketParasi(rawValue: currency.lowercased()) }
    var nadirlik: SKPaketNadirligi? { SKPaketNadirligi(sunucu: rarity) }

    /// Geri alım açık mı — süre SUNUCUNUN verdiği an; istemci süre uydurmaz.
    func geriAlimAcik(_ simdi: Date) -> Bool {
        guard soldBackAt == nil, let son = buybackUntil, buybackAmount != nil else { return false }
        return simdi < son
    }
}

struct SKPaketAcCevabiDTO: Decodable, Equatable {
    let opening: SKPaketAcilisiDTO
    let balances: SKPaketBakiyeDTO?
}

struct SKPaketGeriSatCevabiDTO: Decodable, Equatable {
    let refund: Int
    let currency: String
    let balances: SKPaketBakiyeDTO?
}

/// Liste ve defter iki biçimde de okunur: çıplak dizi (§4.3) ya da sarmal.
private struct SKPaketListesi<T: Decodable>: Decodable {
    let ogeler: [T]
    let sonraki: String?

    private enum Anahtar: String, CodingKey { case packs, items, openings, nextCursor }

    init(from decoder: Decoder) throws {
        if let dizi = try? decoder.singleValueContainer().decode([T].self) {
            ogeler = dizi
            sonraki = nil
            return
        }
        let c = try decoder.container(keyedBy: Anahtar.self)
        ogeler = try c.decodeIfPresent([T].self, forKey: .packs)
            ?? c.decodeIfPresent([T].self, forKey: .openings)
            ?? c.decode([T].self, forKey: .items)
        sonraki = try c.decodeIfPresent(String.self, forKey: .nextCursor)
    }
}

private struct SKPaketAcGovdesi: Encodable {
    let openingId: String
    let packId: String
    let currency: String
}

// MARK: - Hatalar

enum SKPaketHatasi: Error, Equatable {
    case yetersiz(SKPaketParasi)   // 409 INSUFFICIENT_GOLD · INSUFFICIENT_H2O
    case geriAlimKapali            // 409 BUYBACK_CLOSED
    case hesapGerekli              // 409 ACCOUNT_REQUIRED (bağlanmamış hesap)
    case modulKapali               // 404 · 401 (bayrak kapalı)
    case ulasilamadi               // ağ, çözümleme, bilinmeyen

    /// Oyuncuya tek satır — anahtar EN+TR tablosunda.
    var metin: String {
        switch self {
        case .yetersiz(.gold): return AppLocale.t("sk.paket.hata.gold", value: "Not enough gold for this pack.")
        case .yetersiz(.h2o): return AppLocale.t("sk.paket.hata.h2o", value: "Not enough H2O for this pack.")
        case .geriAlimKapali: return AppLocale.t("sk.paket.hata.geriAlim", value: "This item can no longer be sold back.")
        case .hesapGerekli: return AppLocale.t("sk.paket.hata.hesap", value: "Connect your account with Apple or Google first.")
        case .modulKapali: return AppLocale.t("sk.paket.hata.kapali", value: "Packs are not open on this server yet.")
        case .ulasilamadi: return AppLocale.t("sk.paket.hata.ag", value: "Server unreachable. Nothing was charged.")
        }
    }

    /// Kesin cevap mı — kesinse bekleyen `openingId` düşer.
    var kesin: Bool { self != .ulasilamadi }

    static func sinifla(_ e: Error) -> SKPaketHatasi {
        if let h = e as? SKPaketHatasi { return h }
        if let api = e as? APIError, case .server(let status, _) = api {
            switch (status, api.backendCode) {
            case (409, "INSUFFICIENT_GOLD"): return .yetersiz(.gold)
            case (409, "INSUFFICIENT_H2O"): return .yetersiz(.h2o)
            case (409, "BUYBACK_CLOSED"): return .geriAlimKapali
            case (409, "ACCOUNT_REQUIRED"), (403, "ACCOUNT_LINK_REQUIRED"): return .hesapGerekli
            case (404, "OPENING_NOT_FOUND"): return .geriAlimKapali
            case (404, _), (401, _): return .modulKapali
            default: return .ulasilamadi
            }
        }
        return .ulasilamadi
    }
}

// MARK: - Servis

/// Ekranın okuduğu tek durum.
enum SKPaketDurumu: Equatable {
    case bilinmiyor
    case yukleniyor
    case offline              // derlemede API adresi yok
    case oturumYok            // Firebase oturumu yok
    case kapali(SKPaketHatasi)
    case hazir
}

@MainActor
@Observable
final class SKPaketServisi {
    static let ortak = SKPaketServisi()

    private(set) var durum: SKPaketDurumu = .bilinmiyor
    private(set) var paketler: [SKPaketDTO] = []
    private(set) var acilislar: [SKPaketAcilisiDTO] = []
    /// Son bilinen sunucu bakiyesi (açılış/geri alım cevabından).
    private(set) var bakiye: SKPaketBakiyeDTO?

    @ObservationIgnored private let client = APIClient()
    /// Sonuçlanmamış açılışın kimliği — paket+para başına bir tane.
    @ObservationIgnored private var bekleyenKimlik: [String: String] = [:]

    private init() {}

    func yukle() async {
        guard durum != .yukleniyor else { return }
        guard APIConfig.adres != nil else { durum = .offline; return }
        guard Auth.auth().currentUser != nil else { durum = .oturumYok; return }
        durum = .yukleniyor
        do {
            let liste: SKPaketListesi<SKPaketDTO> = try await istek(Endpoint(path: "/sk/packs", method: .GET),
                                                                   govde: Optional<EmptyRequestBody>.none)
            paketler = liste.ogeler
            durum = .hazir
        } catch {
            durum = .kapali(SKPaketHatasi.sinifla(error))
            #if DEBUG
            print("[skPaket] GET /sk/packs düştü: \(SKPaketHatasi.sinifla(error)) — \(error)")
            #endif
            return
        }
        await defteriYukle()
    }

    func defteriYukle() async {
        guard durum == .hazir else { return }
        let defter: SKPaketListesi<SKPaketAcilisiDTO>? = try? await istek(
            Endpoint(path: "/sk/packs/openings", method: .GET), govde: Optional<EmptyRequestBody>.none)
        if let defter { acilislar = defter.ogeler }
    }

    /// HARCAMA UCU — yalnız onay diyaloğunun gövdesinden çağrılır
    /// (`gold_harcama_onayi_guard` Y6).
    func paketAc(_ paket: SKPaketDTO, para: SKPaketParasi) async -> Result<SKPaketAcilisiDTO, SKPaketHatasi> {
        let anahtar = "\(paket.id)|\(para.rawValue)"
        let kimlik = bekleyenKimlik[anahtar] ?? UUID().uuidString.lowercased()
        bekleyenKimlik[anahtar] = kimlik
        do {
            let c: SKPaketAcCevabiDTO = try await istek(
                Endpoint(path: "/sk/packs/open", method: .POST),
                govde: SKPaketAcGovdesi(openingId: kimlik, packId: paket.id, currency: para.rawValue))
            bekleyenKimlik[anahtar] = nil
            if let b = c.balances { bakiye = b }
            acilislar.removeAll { $0.id == c.opening.id }
            acilislar.insert(c.opening, at: 0)
            UserViewModel.shared?.getUserItems(forceRefresh: true)
            return .success(c.opening)
        } catch {
            let h = SKPaketHatasi.sinifla(error)
            if h.kesin { bekleyenKimlik[anahtar] = nil }
            #if DEBUG
            print("[skPaket] open düştü: \(h) — \(error)")
            #endif
            return .failure(h)
        }
    }

    func geriSat(_ acilis: SKPaketAcilisiDTO) async -> Result<SKPaketGeriSatCevabiDTO, SKPaketHatasi> {
        do {
            let c: SKPaketGeriSatCevabiDTO = try await istek(
                Endpoint(path: "/sk/packs/\(acilis.id)/sell-back", method: .POST), govde: EmptyRequestBody())
            if let b = c.balances { bakiye = b }
            UserViewModel.shared?.getUserItems(forceRefresh: true)
            await defteriYukle()
            return .success(c)
        } catch {
            return .failure(SKPaketHatasi.sinifla(error))
        }
    }

    // MARK: - HTTP (SKCuzdanServisi deseni)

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
