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

struct SKResmiVitrinSatiri: Decodable, Identifiable, Equatable {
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
    /// Server `ResmiAlimSonucu` birebir (E-3: eski `goldSpent` adı sunucuda YOKTU,
    /// ölçüldü `caravan-official.service.ts`; makbuz bu alanı okur).
    struct Sonuc: Decodable {
        let itemCode: String?
        let quantity: Int?
        let spentGold: Int?
        let replayed: Bool?
    }
    let data: Sonuc?
}

/// Alımın oyuncuya söylenen sonucu (Server kodları birebir).
enum SKResmiAlimHatasi: Error, Equatable {
    case goldYok          // 400 INSUFFICIENT_GOLD
    case adetGecersiz     // 400 INVALID_QUANTITY
    case satilmiyor       // 404 NOT_IN_OFFICIAL_CATALOG · 409 ITEM_NOT_AVAILABLE
    case anahtarBaska     // 409 CLIENT_KEY_REUSED
    case hesapGerekli     // 401 · 409 ACCOUNT_REQUIRED · 403 ACCOUNT_LINK_REQUIRED (Blok 211)
    case ulasilamadi
    case sinirli          // 429 — sunucu sınırladı; ödeme alınmadı (`SKIstekReddiSatiri`)
    case istekReddi       // öteki 4xx — sunucuya ULAŞILDI, isteği kabul etmedi (KARAR 97); ödeme alınmadı

    var metinAnahtari: String {
        switch self {
        case .goldYok: return "caravan.resmi.hata.gold"
        case .adetGecersiz: return "caravan.resmi.hata.adet"
        case .satilmiyor: return "caravan.resmi.hata.yok"
        case .anahtarBaska: return "caravan.resmi.hata.anahtar"
        case .hesapGerekli: return "sk.paket.hata.hesap"
        case .ulasilamadi: return "caravan.resmi.hata.ag"
        case .sinirli: return SKIstekReddiSatiri.sinirliAnahtar
        case .istekReddi: return SKIstekReddiSatiri.anahtar
        }
    }

    /// Oyuncunun okuduğu satır. Hesap duvarı onaylı hesap cümlesidir
    /// (`sk.paket.hata.hesap`, Localizable — SKCoin tablosunda değil; Blok 211).
    var metin: String {
        switch self {
        case .hesapGerekli: return SKM3KokDurumu.hesap.metin
        case .sinirli: return SKIstekReddiSatiri.sinirliMetin      // Localizable (SKCoin tablosunda değil)
        case .istekReddi: return SKIstekReddiSatiri.metin
        default: return SKCoinMetin.t(metinAnahtari)
        }
    }

    static func sinifla(_ e: Error) -> SKResmiAlimHatasi {
        guard let api = e as? APIError, case .server(let status, _) = api else { return .ulasilamadi }
        switch (status, api.backendCode) {
        case (_, "INSUFFICIENT_GOLD"): return .goldYok
        case (_, "INVALID_QUANTITY"): return .adetGecersiz
        case (_, "NOT_IN_OFFICIAL_CATALOG"), (_, "ITEM_NOT_AVAILABLE"): return .satilmiyor
        case (_, "CLIENT_KEY_REUSED"): return .anahtarBaska
        case (401, _), (409, "ACCOUNT_REQUIRED"), (403, "ACCOUNT_LINK_REQUIRED"): return .hesapGerekli
        case (429, _): return .sinirli
        case (400...499, _): return .istekReddi
        default: return .ulasilamadi
        }
    }
}

/// Onay bekleyen alım: satır + adet + tekrar anahtarı (ağ hatasında aynı anahtar).
struct SKResmiAlimNiyeti: Equatable {
    let satir: SKResmiVitrinSatiri
    let adet: Int
    let anahtar: String
}

/// `unavailable` kodlarını oyuncu adına çevirir (K2). Katalog aynası
/// (`GET /items`, durum süzmez — `item.service.ts` `listItem`) kodu tanıyorsa
/// ADI; tanımıyorsa sayılır. Ham kod hiçbir dalda dönmez.
enum SKResmiEksikler {
    static func ayir(_ kodlar: [String], katalog: [Item]) -> (adlar: [String], adsiz: Int) {
        var adlar: [String] = []
        var adsiz = 0
        for kod in kodlar {
            if let ad = katalog.first(where: { $0.itemCode == kod })?.name, !ad.isEmpty {
                adlar.append(ad)
            } else {
                adsiz += 1
            }
        }
        return (adlar, adsiz)
    }
}

// MARK: - Servis

@MainActor
final class SKCaravanOfficialServisi: ObservableObject {
    static let ortak = SKCaravanOfficialServisi()

    enum Durum: Equatable { case bekliyor, yukleniyor, hazir, cevrimdisi }

    @Published private(set) var durum: Durum = .bekliyor
    @Published private(set) var vitrin: SKResmiVitrin?
    @Published private(set) var alimHatasi: SKResmiAlimHatasi?
    /// Hatanın AİT OLDUĞU satır (`itemCode`). Hata yalnız o satırın BUY
    /// tuşunun yanında çizilir — rafın dibinde değil (elle doğrulama K1,
    /// 2026-10-02: dipteki satır sekme çubuğunun arkasında kalıyordu).
    @Published private(set) var alimHatasiSatiri: String?
    @Published private(set) var alimSuruyor: String?

    private let client = APIClient()
    private init() {}

    func yukle() async {
        guard APIConfig.adres != nil else { durum = .cevrimdisi; return }
        if durum == .yukleniyor { return }
        let onceki = durum
        durum = .yukleniyor
        do {
            let z: SKResmiVitrinZarfi = try await istek(Endpoint(path: "/caravan/official", method: .GET),
                                                        govde: Optional<EmptyRequestBody>.none)
            vitrin = z.data
            durum = .hazir
        } catch {
            // 571 (X133 deseni): vitrin kapanınca `.task`/`.refreshable` iptal olur — iptal OFFLINE değil. Önceki hâl geri
            // yazılır (`.yukleniyor`da kalsaydı yukarıdaki kapı dönüşteki her yüklemeyi kapatırdı).
            if Task.isCancelled { durum = onceki; return }
            durum = .cevrimdisi
        }
    }

    /// Tek alım (1…`maxQuantity` adet), idempotent anahtarla. Yalnız ONAY
    /// gövdesinden çağrılır (`sk_coins_guard` K1). Başarıda harcanan Gold döner
    /// (makbuz sunucunun sayısıdır); sahiplik envanterden okunur.
    func satinAl(_ niyet: SKResmiAlimNiyeti) async -> Int? {
        guard alimSuruyor == nil else { return nil }
        alimSuruyor = niyet.satir.itemCode
        alimHatasi = nil
        alimHatasiSatiri = nil
        defer { alimSuruyor = nil }
        let istekGovdesi = SKResmiAlimIstegi(itemCode: niyet.satir.itemCode, quantity: niyet.adet,
                                             clientKey: niyet.anahtar)
        do {
            let z: SKResmiAlimZarfi = try await istek(Endpoint(path: "/caravan/official/purchase", method: .POST),
                                                      govde: istekGovdesi)
            return z.data?.spentGold ?? niyet.satir.priceGold * niyet.adet
        } catch {
            alimHatasi = SKResmiAlimHatasi.sinifla(error)
            alimHatasiSatiri = niyet.satir.itemCode
            return nil
        }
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
}

// MARK: - Görünüm

/// CARAVAN — SK'de `TerminalCaravanView` itilince çizilir (çekmece CARAVAN ·
/// Item Terminal "Official store ›"). Üstte sistemin teklif rayı (OFFERS
/// mini-rayı `/store-offers/rail` + ödüllü reklam rayı, `CaravanSection(skVitrin:)`;
/// reklam rayı `SK_ADS_ENABLED` kapalıyken hiç çizilmez), altta resmi raf.
/// Oyuncu ilanları burada DEĞİL: Item Terminal › OFFERS (h.50 ayrımı).
struct SKCaravanOfficialListesi: View {
    @ObservedObject private var servis = SKCaravanOfficialServisi.ortak
    @EnvironmentObject private var userVM: UserViewModel

    @State private var adetler: [String: Int] = [:]
    @State private var niyet: SKResmiAlimNiyeti?
    @State private var onayAcik = false

    static let rozet = "CARAVAN · OFFICIAL"

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: normalize(12)) {
                baslik
                    .padding(.horizontal, normalizeWidth(16))
                CaravanSection(skVitrin: true)
                VStack(spacing: normalize(12)) {
                    raf
                }
                .padding(.horizontal, normalizeWidth(16))
            }
            .padding(.vertical, normalize(12))
            // ALT ŞERİT AÇIKLIĞI — rafın son kartı (NOT AVAILABLE) yüzen sekme
            // şeridinin arkasında kalıyordu (kare 2026-10-02); ölçü tek yerden.
            .padding(.bottom, AltSeritAcikligi.pay)
        }
        .background(Color.rdlZemin)
        .task {
            await servis.yukle()
            userVM.getItemCatalogIfStale()
            userVM.fetchGoldItem(forceRefresh: true)
            userVM.getUserItems(forceRefresh: true)
        }
        .refreshable { await servis.yukle() }
        // ONAY — CARAVAN · OFFICIAL harcamasının TEK çağrı yeri bu gövdedir
        // (`gold_harcama_onayi_guard` Y1'in resmi raf ikizi; `sk_coins_guard` K1).
        .alert(onayBasligi, isPresented: $onayAcik, presenting: niyet) { n in
            Button(SKCoinMetin.t("caravan.resmi.onay.al")) { onayliAlim(n) }
            Button(SKCoinMetin.t("caravan.resmi.onay.vazgec"), role: .cancel) {}
        } message: { n in
            Text(SKCoinMetin.t("caravan.resmi.onay.mesaj",
                               TrueScale.exact(n.satir.priceGold * n.adet, dil: AppLocale.paraDili),
                               goldMetni))
        }
    }

    @ViewBuilder
    private var raf: some View {
        switch servis.durum {
        case .bekliyor, .yukleniyor:
            SKYuzeyDurumu(metin: "Reading the official catalog…",
                          dilAnahtari: "sk.caravan.official.yukleniyor")
                .padding(.top, normalize(24))
        case .cevrimdisi:
            SKYuzeyKarti(baslik: Self.rozet, rozet: SKRozet(metin: AppLocale.t("sk.rozet.cevrimdisi", value: "OFFLINE"), renk: .rdlAmber)) {
                SKYuzeyDurumu(metin: "The official store needs the game server.",
                              dilAnahtari: "sk.caravan.official.cevrimdisi")
            }
        case .hazir:
            if let v = servis.vitrin {
                ForEach(v.items) { satir in satirKarti(satir, azami: max(1, v.maxQuantity ?? 1)) }
                if let eksik = v.unavailable, !eksik.isEmpty {
                    let ad = SKResmiEksikler.ayir(eksik, katalog: userVM.itemCatalog)
                    SKYuzeyKarti(baslik: "NOT AVAILABLE", dilAnahtari: "sk.caravan.official.eksik") {
                        VStack(alignment: .leading, spacing: normalize(4)) {
                            // K2 (elle doğrulama 2026-10-02): ham eşya KODU
                            // basılmaz; oyuncu ADI katalog aynasından.
                            if !ad.adlar.isEmpty {
                                Text(verbatim: ad.adlar.joined(separator: " · "))
                                    .rdlYazi(.satirMetni)
                                    .foregroundStyle(Color.rdlSoluk)
                            }
                            // Kataloğun hiç tanımadığı kod: adı yok — gizlenmez,
                            // SAYISIYLA söylenir.
                            if ad.adsiz > 0 {
                                Text(verbatim: SKCoinMetin.t("caravan.resmi.eksik.adsiz", ad.adsiz))
                                    .rdlYazi(.satirMetni)
                                    .foregroundStyle(Color.rdlSoluk)
                            }
                        }
                    }
                }
                if v.items.isEmpty {
                    SKYuzeyDurumu(metin: "No items on the official shelf yet.",
                                  dilAnahtari: "sk.caravan.official.bos")
                }
            }
        }
    }

    private var baslik: some View {
        HStack(spacing: normalize(8)) {
            Text(AppLocale.t("sk.caravan.official.baslik", value: "CARAVAN"))
                .rdlYazi(.ekranDegeri)
                .skTekSatir()
                .foregroundStyle(Color.rdlMetin)
            SKRozet(metin: Self.rozet, renk: .rdlVurgu)
            Spacer(minLength: 0)
            // ⓘ `ch.terminal.caravan` — Server E-S (`sk-e`), aynayla geldi.
            SKBilgiDugmesi(kimlik: "ch.terminal.caravan")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Oyuncunun Gold'u — onay mesajı bakiyeyi TEK BİÇİMLE söyler (K3:
    /// `UserViewModel.goldMetni`; Gold 0 "0", bilinmiyor "—").
    private var goldMetni: String { userVM.goldMetni }

    /// Elde tutulan adet — envanterden; yüklü sayfada yoksa söylenmez
    /// ("yok" uydurulmaz: envanter sayfalıdır).
    private func eldeki(_ itemCode: String) -> Int? {
        userVM.userItems.first { $0.itemCode == itemCode && $0.quantity > 0 }?.quantity
    }

    private var onayBasligi: String {
        guard let n = niyet else { return "" }
        return SKCoinMetin.t("caravan.resmi.onay.baslik", n.satir.name, n.adet)
    }

    /// Onay 290 (2) · X339: sunucunun raf kodu (`ResmiHat` = `EQUIPMENT` | `DOCTRINE`, sözleşme; değişmez)
    /// rozette oyuncunun dilinde (TR «TEÇHİZAT» · «DOKTRİN»); bilinmeyen kodda ham değer (uydurulmaz).
    static func hatRozeti(_ line: String) -> String {
        switch line {
        case "EQUIPMENT": return SKCoinMetin.t("caravan.resmi.hat.ekipman")
        case "DOCTRINE": return SKCoinMetin.t("caravan.resmi.hat.doktrin")
        default: return line
        }
    }

    private func satirKarti(_ satir: SKResmiVitrinSatiri, azami: Int) -> some View {
        let adet = min(max(1, adetler[satir.itemCode] ?? 1), azami)
        return SKYuzeyKarti(baslik: satir.name, rozet: SKRozet(metin: Self.hatRozeti(satir.line), renk: .rdlSoluk), yogun: true) {
            VStack(alignment: .leading, spacing: normalize(8)) {
                HStack(spacing: normalize(8)) {
                    SKParaCipi(deger: TrueScale.exact(satir.priceGold, dil: AppLocale.paraDili), birim: .gold, renk: .rdlMetin)
                    SKRozet(metin: Self.rozet, renk: .rdlVurgu)
                    Spacer(minLength: 0)
                    if let n = eldeki(satir.itemCode) {
                        // Sahiplik envanterden: "OWNED Nx" (`sk.caravan.official.alindi`;
                        // KARAR 62 c adet sonda küçük x, kasa x'i büyütmez).
                        RDLCarpanliMetin(AppLocale.t("sk.caravan.official.alindi", value: "OWNED") + " " + SKSayi.carpan(Double(n), dil: AppLocale.paraDili, hane: 0...0))
                            .rdlYazi(.etiket)
                            .monospacedDigit()
                            .foregroundStyle(Color.rdlSoluk)
                            .skTekSatir()
                    }
                }
                HStack(spacing: normalize(8)) {
                    SKYuzeyEtiketi(metin: SKCoinMetin.t("caravan.resmi.adet"))
                    adetSecici(satir.itemCode, adet: adet, azami: azami)
                    Spacer(minLength: 0)
                    SKYuzeyEtiketi(metin: SKCoinMetin.t("caravan.resmi.toplam"))
                    SKParaCipi(deger: TrueScale.exact(satir.priceGold * adet, dil: AppLocale.paraDili), birim: .gold, renk: .rdlMetin)
                }
                if adet >= azami {
                    SKYuzeyDurumu(metin: SKCoinMetin.t("caravan.resmi.azami", azami))
                }
                // HATA YERİNDE (Kasa `durumSatiri` emsali): ret, basılan BUY'ın
                // hemen üstünde söylenir; başka satırın tuşu onu taşımaz.
                if servis.alimHatasiSatiri == satir.itemCode, let hata = servis.alimHatasi {
                    SKYuzeyDurumu(metin: hata.metin, renk: .rdlZarar)
                }
                SKAksiyonTusu(
                    etiket: AppLocale.t("sk.caravan.official.al", value: "BUY"),
                    bicim: .birincil,
                    acik: servis.alimSuruyor == nil,
                    basildi: {
                        niyet = SKResmiAlimNiyeti(satir: satir, adet: adet, anahtar: anahtar(satir, adet))
                        onayAcik = true
                    }
                )
            }
        }
    }

    /// Ağ hatasından ya da 429'dan (istek işlenmedi) sonra AYNI satır + adet yeniden onaylanırsa aynı anahtar
    /// gider (sunucu ikinci kez Gold düşmez; Paket/LFK/Örs kuralı); başka seçim yeni anahtar.
    private func anahtar(_ satir: SKResmiVitrinSatiri, _ adet: Int) -> String {
        if let n = niyet, n.satir.itemCode == satir.itemCode, n.adet == adet,
           servis.alimHatasi == .ulasilamadi || servis.alimHatasi == .sinirli {
            return n.anahtar
        }
        return UUID().uuidString
    }

    private func adetSecici(_ itemCode: String, adet: Int, azami: Int) -> some View {
        // Kapılar konuşur (`olu_tap_guard`): alt sınır ekrandaki "\(adet)x" ile,
        // üst sınır satırın altındaki `caravan.resmi.azami` cümlesiyle söylenir.
        HStack(spacing: 0) {
            adetTusu("minus", sinirda: adet <= 1) { adetler[itemCode] = adet - 1 }
                .disabled(adet <= 1)
            Text(verbatim: "\(adet)x")
                .rdlYazi(.satirMetni)
                .monospacedDigit()
                .foregroundStyle(Color.rdlMetin)
                .frame(minWidth: normalize(32))
            adetTusu("plus", sinirda: adet >= azami) { adetler[itemCode] = adet + 1 }
                .disabled(adet >= azami)
        }
        .overlay(RoundedRectangle(cornerRadius: RDLOlcu.dugmeKosesi).stroke(Color.rdlCizgi, lineWidth: 1))
    }

    private func adetTusu(_ ikon: String, sinirda: Bool, _ eylem: @escaping () -> Void) -> some View {
        Button {
            hapticFeedback(style: .light)
            eylem()
        } label: {
            Image(systemName: ikon)
                .font(.footnote.weight(.bold))
                .foregroundStyle(sinirda ? Color.rdlSolukIkincil : Color.rdlMetin)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// Onaydan sonra tek alım; makbuz sunucunun `spentGold`u ile RealizePop
    /// (1.3 `market.joinedCaravan` alımının grameri) + Gold ve envanter tazelenir.
    private func onayliAlim(_ n: SKResmiAlimNiyeti) {
        Task {
            guard let harcanan = await servis.satinAl(n) else {
                SFXManager.shared.playEnhanced(ActionSound.error)
                HapticManager.fire(.error)
                return
            }
            userVM.fetchGoldItem(forceRefresh: true)
            userVM.getUserItems(forceRefresh: true)
            adetler[n.satir.itemCode] = 1
            HapticManager.fire(.success)
            NotificationCenter.default.post(
                name: .realizePop,
                object: RealizePayload(
                    heroText: n.satir.name.buyukHarf(.kod) + " \(n.adet)x",
                    subtitle: SKCoinMetin.t("caravan.resmi.makbuz", TrueScale.exact(harcanan, dil: AppLocale.paraDili), Self.rozet),
                    magnitude: .medium,
                    tone: .gain,
                    sound: .reward
                )
            )
        }
    }
}
