//
//  SKCaravanOfficial.swift
//  CryptoHighway · Satoshi's Keyboard · CARAVAN · OFFICIAL (h.50; M1-E · E-2)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Sistemin resmi vitrini: sabit Gold fiyatlı 24 ekipman + doktrinler, eşleşme
//  motoruna GİRMEZ (plan §0.4 h.50; Server E-S `GET /caravan/official` ·
//  `POST /caravan/official/purchase`, `features/caravan/official`). Eski
//  `caravan_trader` botu ve saatlik stok işi Server'da söküldü; burada satır
//  başına rozet `CARAVAN · OFFICIAL` (rozet rolü 18 px, `SKRozet` — #10'un
//  ilk gerçek çipi). Alınan eşya OFFERS'ta satılabilir (origin EARNED).
//
//  ═══ HER ŞEY GERÇEK ═══════════════════════════════════════════════════════
//  Adres yoksa ya da uç cevap vermezse vitrin OFFLINE der; katalogda olup
//  ACTIVE eşyaya çözülmeyen kodlar sunucunun `unavailable` listesinden
//  AYNEN yazılır (gizlenmez). Alım tek isteklidir ve `clientKey` ile
//  idempotent: aynı anahtar ikinci kez ödemez.
//
//  ═══ NEREDE ═══════════════════════════════════════════════════════════════
//  SK'de çekmece MARKET · TRADE › CARAVAN (`SKYol.terminalCaravan`) bu ekranı
//  iter; Item Terminal başlığındaki "Official store ›" satırı da. Classic'in
//  `TerminalCaravanView`i (IAP CTA + Merchant Zone) aynen kalır; SK'de o
//  gövdenin iki parçası kendi evlerinde: IAP → Keyboard › PACKS, oyuncu
//  ilanları → Item Terminal › OFFERS.
//

import Combine
import SwiftUI

// MARK: - DTO (Server `ResmiVitrin` ile birebir)

struct SKResmiVitrinSatiri: Decodable, Identifiable {
    let itemCode: String
    let name: String
    let imageUrl: String?
    let description: String?
    let priceGold: Int
    let line: String          // EQUIPMENT · DOCTRINE
    let badge: String?
    var id: String { itemCode }
}

struct SKResmiVitrin: Decodable {
    let badge: String?
    let currency: String?
    let maxQuantity: Int?
    let items: [SKResmiVitrinSatiri]
    let unavailable: [String]?
    let catalogSize: Int?
}

private struct SKResmiVitrinZarfi: Decodable { let data: SKResmiVitrin }

struct SKResmiAlimIstegi: Encodable {
    let itemCode: String
    let quantity: Int
    let clientKey: String
}

private struct SKResmiAlimZarfi: Decodable {
    struct Sonuc: Decodable {
        let itemCode: String?
        let quantity: Int?
        let goldSpent: Int?
    }
    let data: Sonuc?
}

// MARK: - Servis

@MainActor
final class SKCaravanOfficialServisi: ObservableObject {
    static let ortak = SKCaravanOfficialServisi()

    enum Durum: Equatable { case bekliyor, yukleniyor, hazir, cevrimdisi }

    @Published private(set) var durum: Durum = .bekliyor
    @Published private(set) var vitrin: SKResmiVitrin?
    @Published private(set) var alinanlar: Set<String> = []
    @Published private(set) var alimHatasi: String?
    @Published private(set) var alimSuruyor: String?

    private let client = APIClient()
    private init() {}

    func yukle() async {
        guard APIConfig.adres != nil else { durum = .cevrimdisi; return }
        if durum == .yukleniyor { return }
        durum = .yukleniyor
        do {
            let z: SKResmiVitrinZarfi = try await istek(Endpoint(path: "/caravan/official", method: .GET),
                                                        govde: Optional<EmptyRequestBody>.none)
            vitrin = z.data
            durum = .hazir
        } catch {
            durum = .cevrimdisi
        }
    }

    /// Tek alım, idempotent anahtarla; başarıda `alinanlar`a girer, cüzdan
    /// yenilemesi çağıranın (gold tek satırlık uçtan okunur).
    func satinAl(_ satir: SKResmiVitrinSatiri) async -> Bool {
        guard alimSuruyor == nil else { return false }
        alimSuruyor = satir.itemCode
        alimHatasi = nil
        defer { alimSuruyor = nil }
        let istekGovdesi = SKResmiAlimIstegi(itemCode: satir.itemCode, quantity: 1,
                                             clientKey: UUID().uuidString)
        do {
            let _: SKResmiAlimZarfi = try await istek(Endpoint(path: "/caravan/official/purchase", method: .POST),
                                                      govde: istekGovdesi)
            alinanlar.insert(satir.itemCode)
            return true
        } catch {
            alimHatasi = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
            return false
        }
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

// MARK: - Görünüm

/// CARAVAN · OFFICIAL listesi — SK'de `TerminalCaravanView` itilince çizilir.
struct SKCaravanOfficialListesi: View {
    @ObservedObject private var servis = SKCaravanOfficialServisi.ortak
    @EnvironmentObject private var userVM: UserViewModel

    static let rozet = "CARAVAN · OFFICIAL"

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: normalize(12)) {
                baslik
                switch servis.durum {
                case .bekliyor, .yukleniyor:
                    SKYuzeyDurumu(metin: "Reading the official catalog…",
                                  dilAnahtari: "sk.caravan.official.yukleniyor")
                        .padding(.top, normalize(24))
                case .cevrimdisi:
                    SKYuzeyKarti(baslik: Self.rozet, rozet: SKRozet(metin: "OFFLINE", renk: .rdlAmber)) {
                        SKYuzeyDurumu(metin: "The official store needs the game server.",
                                      dilAnahtari: "sk.caravan.official.cevrimdisi")
                    }
                case .hazir:
                    if let v = servis.vitrin {
                        ForEach(v.items) { satir in satirKarti(satir) }
                        if let eksik = v.unavailable, !eksik.isEmpty {
                            SKYuzeyKarti(baslik: "NOT AVAILABLE", dilAnahtari: "sk.caravan.official.eksik") {
                                Text(verbatim: eksik.joined(separator: " · "))
                                    .rdlYazi(.satirMetni)
                                    .foregroundStyle(Color.rdlSoluk)
                            }
                        }
                        if v.items.isEmpty {
                            SKYuzeyDurumu(metin: "No items on the official shelf yet.",
                                          dilAnahtari: "sk.caravan.official.bos")
                        }
                    }
                }
                if let hata = servis.alimHatasi {
                    SKYuzeyDurumu(metin: hata, renk: .rdlZarar)
                }
            }
            .padding(.horizontal, normalizeWidth(16))
            .padding(.vertical, normalize(12))
        }
        .background(Color.rdlZemin)
        .task { await servis.yukle() }
        .refreshable { await servis.yukle() }
    }

    private var baslik: some View {
        HStack(spacing: normalize(8)) {
            Text(AppLocale.t("sk.caravan.official.baslik", value: "CARAVAN"))
                .rdlYazi(.ekranDegeri)
                .skTekSatir()
                .foregroundStyle(Color.rdlMetin)
            SKRozet(metin: Self.rozet, renk: .rdlVurgu)
            Spacer(minLength: 0)
            // ⓘ `ch.terminal.caravan` Server E-S'de doğdu (`sk-e`); ayna `sk`ye
            // birleşince `SKBilgiDugmesi(kimlik: "ch.terminal.caravan")` buraya
            // (katalogda yokken sarkan kimlik çizilmez — `sk_bilgi_kapsami`).
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func satirKarti(_ satir: SKResmiVitrinSatiri) -> some View {
        let alindi = servis.alinanlar.contains(satir.itemCode)
        return SKYuzeyKarti(baslik: satir.name, rozet: SKRozet(metin: satir.line, renk: .rdlSoluk), yogun: true) {
            HStack(spacing: normalize(8)) {
                VStack(alignment: .leading, spacing: normalize(4)) {
                    SKParaCipi(deger: TrueScale.exact(satir.priceGold), birim: .gold, renk: .rdlMetin)
                    SKRozet(metin: Self.rozet, renk: .rdlVurgu)
                }
                Spacer(minLength: 0)
                SKAksiyonTusu(
                    etiket: alindi ? AppLocale.t("sk.caravan.official.alindi", value: "OWNED")
                                   : AppLocale.t("sk.caravan.official.al", value: "BUY"),
                    bicim: .birincil,
                    acik: !alindi && servis.alimSuruyor == nil,
                    basildi: {
                        Task {
                            if await servis.satinAl(satir) {
                                userVM.fetchGoldItem(forceRefresh: true)
                                userVM.getUserItems()
                            }
                        }
                    }
                )
            }
        }
    }
}
