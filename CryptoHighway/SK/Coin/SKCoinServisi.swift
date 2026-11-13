//
//  SKCoinServisi.swift
//  CryptoHighway · Satoshi's Keyboard · COINS piyasası + Kasa istemcisi (E-3/COINS)
//
//  ═══ UÇLAR (Server `sk`, `Server/DURUM.md` G6) ════════════════════════════
//  · `GET /marketplace/pairs`               → coin ağları (`coinSymbol` dolu)
//  · `GET /marketplace/snapshot/:id`        → defter (yalnız oyuncu emirleri)
//  · `POST /marketplace/coins/vault/trade`  → Kasa BUY/SELL (canlı tik, %0,1)
//  · `GET /marketplace/coins/vault/history` → oyuncunun Kasa defteri
//  Kasa uçları `SK_COIN_KASA_ENABLED` arkasında: kapalıyken 404 ⇒ Kasa
//  "kapalı" yazılır (KARAR 24 (c): eksik parça kendi öğesinde, adıyla).
//
//  ═══ HER ŞEY GERÇEK ═══════════════════════════════════════════════════════
//  Adres/oturum yok ya da ağ düştü ⇒ OFFLINE (gerçek bağlantıdan). Sunucu
//  cevap verdi ama coin ağı yoksa ⇒ "henüz coin piyasası yok" (ikisi aynı
//  şekle girmez). Defter boşsa boş yazılır; Kasa deftere emir koymaz ve
//  derinlik göstermez (KARAR 27 (a)(4)).
//
//  ═══ ELDE TUTMA (Server sk-coin, 2026-10-02; dalga-9) ════════════════════
//  · `GET /users/:id/items?query=item.itemCode==COIN_<SEMBOL>` → coin satırı:
//    `coinSymbol` · `quantityE8` · `availableQuantityE8` (E8 METNİ). `quantity`
//    coin satırında DAİMA 0'dır ve adet oradan OKUNMAZ.
//  Önceki hâl (2026-10-01): uç `quantity > 0` süzüyor ve E8 taşımıyordu ⇒ adet
//  satırı çizilmiyordu. İstemci adedi tarihçeden yine TÜRETMEZ (defter dolumları
//  da adet değiştirir); okunamayan coin `eldeler`de yoktur ("—"), uydurulmaz.
//

import FirebaseAuth
import Foundation
import Observation

/// Kasa uçlarının oyuncuya söylenen hâli.
enum SKKasaErisimi: Equatable {
    case bilinmiyor
    /// Uç cevap verdi (tarihçe okundu).
    case acik
    /// 404 — `SK_COIN_KASA_ENABLED` bu hesap için kapalı.
    case kapali
    /// 401 · 409 `ACCOUNT_REQUIRED` · 403 `ACCOUNT_LINK_REQUIRED` — sunucu
    /// cevap verdi, önce hesap bağlanmalı (Blok 210; OFFLINE değil).
    case hesap
    /// Adres · ağ yok. Yerel oturum yoksa `.hesap` (KARAR 93, Blok 240).
    case offline
}

/// Kasa takasının oyuncuya söylenecek sonucu (Server kodları birebir).
enum SKKasaHatasi: Error, Equatable {
    case fiyatYok              // 409 PRICE_OFFLINE
    case rayKapali             // 409 COIN_RAIL_NOT_OPEN
    case bakiyeYok             // 409 INSUFFICIENT_USD
    case coinYok               // 409 INSUFFICIENT_QUANTITY
    case satirTavani           // 409 COIN_AMOUNT_EXCEEDS_ROW
    case anahtarBaska          // 409 CLIENT_KEY_REUSED
    case asgariAlti            // 400 COIN_NOTIONAL_BELOW_MINIMUM
    case adimAlti              // 400 COIN_AMOUNT_BELOW_MINIMUM
    case adimDisi              // 400 COIN_PRECISION
    case adetBicimsiz          // 400 COIN_AMOUNT_INVALID · INVALID_REQUEST
    case kapali                // 404 bayrak
    case hesapGerekli          // 401 · 409 ACCOUNT_REQUIRED · 403 ACCOUNT_LINK_REQUIRED (Blok 210)
    case ulasilamadi           // ağ / bilinmeyen
    case sinirli               // 429 — sunucu sınırladı; takas alınmadı (`SKIstekReddiSatiri`)
    case istekReddi            // öteki 4xx — sunucuya ULAŞILDI, isteği kabul etmedi (KARAR 97); takas alınmadı

    var metinAnahtari: String {
        switch self {
        case .fiyatYok: return "coin.kasa.hata.fiyat"
        case .rayKapali: return "coin.kasa.hata.ray"
        case .bakiyeYok: return "coin.kasa.hata.bakiye"
        case .coinYok: return "coin.kasa.hata.coin"
        case .satirTavani: return "coin.kasa.hata.tavan"
        case .anahtarBaska: return "coin.kasa.hata.anahtar"
        case .asgariAlti: return "coin.kasa.hata.asgari"
        case .adimAlti: return "coin.kasa.hata.adimAlti"
        case .adimDisi: return "coin.kasa.hata.adimDisi"
        case .adetBicimsiz: return "coin.kasa.hata.bicim"
        case .kapali: return "coin.kasa.kapali"
        case .hesapGerekli: return "sk.paket.hata.hesap"
        case .ulasilamadi: return "coin.kasa.hata.ag"
        case .sinirli: return SKIstekReddiSatiri.sinirliAnahtar
        case .istekReddi: return SKIstekReddiSatiri.anahtar
        }
    }

    /// Oyuncunun okuduğu satır. Hesap duvarı onaylı hesap cümlesidir
    /// (`sk.paket.hata.hesap`, Localizable — SKCoin tablosunda değil; Blok 210).
    var metin: String {
        switch self {
        case .hesapGerekli: return SKM3KokDurumu.hesap.metin
        case .sinirli: return SKIstekReddiSatiri.sinirliMetin      // Localizable (SKCoin tablosunda değil)
        case .istekReddi: return SKIstekReddiSatiri.metin
        default: return SKCoinMetin.t(metinAnahtari)
        }
    }

    static func sinifla(_ e: Error) -> SKKasaHatasi {
        guard let api = e as? APIError, case .server(let status, _) = api else { return .ulasilamadi }
        switch (status, api.backendCode) {
        case (409, "PRICE_OFFLINE"): return .fiyatYok
        case (409, "COIN_RAIL_NOT_OPEN"): return .rayKapali
        case (409, "INSUFFICIENT_USD"): return .bakiyeYok
        case (409, "INSUFFICIENT_QUANTITY"): return .coinYok
        case (409, "COIN_AMOUNT_EXCEEDS_ROW"): return .satirTavani
        case (409, "CLIENT_KEY_REUSED"): return .anahtarBaska
        case (400, "COIN_NOTIONAL_BELOW_MINIMUM"): return .asgariAlti
        case (400, "COIN_AMOUNT_BELOW_MINIMUM"): return .adimAlti
        case (400, "COIN_PRECISION"): return .adimDisi
        case (400, _): return .adetBicimsiz
        case (401, _), (409, "ACCOUNT_REQUIRED"), (403, "ACCOUNT_LINK_REQUIRED"): return .hesapGerekli
        case (404, _): return .kapali
        case (429, _): return .sinirli
        case (400...499, _): return .istekReddi
        default: return .ulasilamadi
        }
    }
}

@MainActor
@Observable
final class SKCoinServisi {
    static let ortak = SKCoinServisi()

    /// Piyasa listesinin hâli (`SKM3ServisHali` sözleşmesi).
    private(set) var hal: SKM3ServisHali = .bilinmiyor
    /// `hal == .offline` iken: sunucu ya da yerel oturum hesap istedi (yerel
    /// oturum yok · 401 · 409 `ACCOUNT_REQUIRED` · 403 `ACCOUNT_LINK_REQUIRED`)
    /// ⇒ onaylı hesap cümlesi, OFFLINE rozeti yok (KARAR 93, Blok 240).
    private(set) var hesap = false
    /// Coin ağları, ilan sırasıyla. Boş + `.hazir` = sunucuda coin ağı yok.
    private(set) var ciftler: [SKCoinCifti] = []
    /// Sembol → defter. Okunamayan defter anahtarda yoktur (uydurulmaz).
    private(set) var defterler: [String: SKCoinDefteri] = [:]
    private(set) var kasa: SKKasaErisimi = .bilinmiyor
    private(set) var tarihce: [SKKasaIslemi] = []
    private(set) var tarihceSonraki: String?
    private(set) var yukleniyor = false
    /// Sembol → oyuncunun elde tuttuğu (E8). Okunamayan sembol anahtarda yoktur.
    private(set) var eldeler: [String: SKCoinEldeki] = [:]

    private let client = APIClient()
    /// X162: «defter» · «elde» · «tarihce» yalnız EN SON çıkan okumanın yanıtıyla
    /// yazılır. Yoklama döngüsünün çift çift sıralı (yavaş) okuması takas sonrası
    /// okumayla üst üste biner — takas ÖNCESİ anlık görüntü son hâl oluyordu; takas
    /// cevabının yerel tarihçe satırını eski tarihçe okuması siliyordu.
    @ObservationIgnored private var sira = SKYanitSirasi()
    private init() {}

    func cift(_ sembol: String) -> SKCoinCifti? { ciftler.first { $0.coinSymbol == sembol } }

    // MARK: Okuma

    func yukle() async {
        guard SKM3Istemci.istenebilir else {
            hal = .offline
            hesap = SKM3Istemci.oturumsuz   // KARAR 93: yerel oturum yok → hesap, OFFLINE değil
            kasa = SKM3Istemci.oturumsuz ? .hesap : .offline
            return
        }
        if yukleniyor { return }
        yukleniyor = true
        defer { yukleniyor = false }
        do {
            let z: SKCoinCiftleriZarfi = try await SKM3Istemci.al("/marketplace/pairs", client: client)
            ciftler = z.data
                .filter { $0.coinSymbol != nil && $0.status == "ACTIVE" }
                .sorted { SKCoinKumesi.siraNo($0.coinSymbol ?? "") < SKCoinKumesi.siraNo($1.coinSymbol ?? "") }
            hal = .hazir
            hesap = false
        } catch {
            // İptal düşüş değildir (Blok 529-d1): `.task(id: onde)` çevrilince
            // uçuştaki istek iptal olur ve `ilkDeger` boş akışta hata fırlatır.
            // Bunu OFFLINE yazmak ağ varken kartı çiviler; hâl yazılmaz, yeni
            // task yeniden yükler.
            if Task.isCancelled || error is CancellationError { return }
            hal = .offline
            hesap = SKM3KokSiniflama.hesapIster(error)
            kasa = hesap ? .hesap : .offline
            return
        }
        await defterleriTazele()
        await tarihceyiTazele()
        await eldeleriTazele()
    }
    // 571: aşağıdaki üç tazeleme `.task(id: onde)` altında koşar; görev iptal edilince uçuştaki okumalar `try?`/catch'te
    // boş döner — iptal bir cevap değildir: son defter/adet/kasa hâli silinmez, OFFLINE yazılmaz (yeni görev yeniden okur).

    /// Coin başına tek satırlık uç (GOLD çipinin `itemCode==` emsali). Satır
    /// yoksa oyuncu o coini hiç tutmamıştır ⇒ sunucunun cevabı 0. İstek düşerse
    /// eski değer silinir: bilinmeyen adet "—" yazılır, bayat sayı kalmaz.
    /// Yoklama döngüsüne girmez (açılışta + Kasa takasından sonra).
    func eldeleriTazele() async {
        let n = sira.basla("elde")
        guard SKM3Istemci.istenebilir, let uid = Auth.auth().currentUser?.uid else { eldeler = [:]; return }
        var yeni: [String: SKCoinEldeki] = [:]
        for c in ciftler {
            guard let sembol = c.coinSymbol else { continue }
            guard let z: GetUserItemResponse = try? await SKM3Istemci.al(
                "/users/\(uid)/items",
                sorgu: [URLQueryItem(name: "query", value: "item.itemCode==COIN_\(sembol)"),
                        URLQueryItem(name: "limit", value: "1")],
                client: client) else { continue }
            yeni[sembol] = z.data.lazy.compactMap(SKCoinEldeki.init).first ?? .sifir
        }
        if Task.isCancelled { return }
        guard sira.yazar("elde", n) else { return }
        eldeler = yeni
    }

    /// Dönen sonuç `SKCoinsGovdesi`nin yoklama döngüsünü seyreltir (dalga-6,
    /// `istek_seli_guard` S5): en az bir defter geldiyse `.dolu`, hiçbiri gelmediyse
    /// `.hata` (429 dahil — eski `try?` yolu korundu; hata ardışıklığı tavana
    /// ~5 adımda varır). Defter yazımı eskisi gibi.
    @discardableResult
    func defterleriTazele() async -> IstekGeriCekilme.Sonuc {
        // Adres/oturum yoksa istek yok; döngü seyrelerek bekler (oturum sonra gelebilir).
        guard SKM3Istemci.istenebilir else { return .hata }
        let n = sira.basla("defter")
        var yeni: [String: SKCoinDefteri] = [:]
        for c in ciftler {
            guard let sembol = c.coinSymbol else { continue }
            if let z: SKCoinDefteriZarfi = try? await SKM3Istemci.al("/marketplace/snapshot/\(c.id)", client: client) {
                yeni[sembol] = z.data
            }
        }
        // Döngü zaten bitiyor; dönüş değeri yalnız seyreltme içindir.
        if Task.isCancelled { return .hata }
        // X162: arada yeni okuma çıktıysa bu anlık görüntü eskidir — yazmaz (seyreltme sonucu yine döner).
        if sira.yazar("defter", n) { defterler = yeni }
        return yeni.isEmpty ? .hata : .dolu
    }

    func tarihceyiTazele() async {
        guard SKM3Istemci.istenebilir else { kasa = SKM3Istemci.oturumsuz ? .hesap : .offline; return }
        let n = sira.basla("tarihce")
        do {
            let z: SKKasaTarihcesiZarfi = try await SKM3Istemci.al(
                "/marketplace/coins/vault/history",
                sorgu: [URLQueryItem(name: "limit", value: "20")], client: client)
            guard sira.yazar("tarihce", n) else { return }
            tarihce = z.data.items
            tarihceSonraki = z.data.next
            kasa = .acik
        } catch {
            if Task.isCancelled { return }
            guard sira.yazar("tarihce", n) else { return }
            let h = SKKasaHatasi.sinifla(error)
            kasa = h == .kapali ? .kapali : (h == .hesapGerekli ? .hesap : .offline)
        }
    }

    func tarihceDevami() async {
        guard let imlec = tarihceSonraki, SKM3Istemci.istenebilir else { return }
        let nesil = sira.sonNo("tarihce")   // X162: arada tarihçe yeniden okunduysa bu sayfa eklenmez
        if let z: SKKasaTarihcesiZarfi = try? await SKM3Istemci.al(
            "/marketplace/coins/vault/history",
            sorgu: [URLQueryItem(name: "cursor", value: imlec), URLQueryItem(name: "limit", value: "20")],
            client: client), sira.yazar("tarihce", nesil) {
            tarihce += z.data.items.filter { y in !tarihce.contains { $0.id == y.id } }
            tarihceSonraki = z.data.next
        }
    }

    // MARK: Yazma — Kasa takası (tek boğaz; yalnız onay gövdesinden çağrılır)

    /// Kasa BUY/SELL. `anahtar` çağıranın tuttuğu tekrar anahtarıdır: ağ
    /// hatasından sonra AYNI anahtarla yeniden denemek ikinci kez ödemez.
    func kasaTakasi(_ istek: SKKasaIstegi) async -> Result<SKKasaIslemi, SKKasaHatasi> {
        guard SKM3Istemci.istenebilir else { return .failure(SKM3Istemci.oturumsuz ? .hesapGerekli : .ulasilamadi) }
        do {
            let z: SKKasaIslemiZarfi = try await SKM3Istemci.gonder(
                "/marketplace/coins/vault/trade", govde: istek, client: client)
            sira.basla("tarihce")   // X162: takas cevabı, uçuştaki tarihçe okumasından yenidir
            if !tarihce.contains(where: { $0.id == z.data.id }) {
                tarihce.insert(z.data, at: 0)
            }
            kasa = .acik
            await eldeleriTazele()
            return .success(z.data)
        } catch {
            let h = SKKasaHatasi.sinifla(error)
            if h == .kapali { kasa = .kapali }
            if h == .hesapGerekli { kasa = .hesap }
            return .failure(h)
        }
    }
}
