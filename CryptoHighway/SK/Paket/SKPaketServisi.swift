//
//  SKPaketServisi.swift
//  CryptoHighway · Satoshi's Keyboard · M2 PACKS (I3-b)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Açık oranlı SK paketlerinin sunucu köprüsü. Sözleşme M2-MIMARI-NOTU §4.3
//  (Server `sk-paket`, bayrak `SK_PACKS_ENABLED`):
//
//    GET  /sk/packs                        → paketler + ORANLAR (+ `gift`)
//    POST /sk/packs/open                   → {openingId, packId, currency, gift?}
//    POST /sk/packs/:openingId/sell-back   → %85 geri alım (yalnız son açılış)
//    GET  /sk/packs/openings?cursor        → açılış defteri (keyset)
//    GET  /sk/wallet                       → bakiyeler (`keyUnits` dahil) +
//                                            `keysEarnable` (KARAR 55 c)
//
//  ═══ KEYS SÜTUNU = SUNUCU KATALOĞU (DERSLER KARAR 55) ═════════════════════
//  Para listesi istemcide sabit DEĞİL: `price/chainFee/buyback` kayıtlarında
//  `keys` anahtarı yalnız sunucu yüklemi `keysKazanilir()` doğruyken vardır
//  (Server `sk-paket/paket.rules.ts:46` `katalogParalari`, `:90` `PaketFiyatlari`).
//  Katalog `keys` vermezse `paralar` süzgeci onu çizmez; verirse üçüncü sütun
//  kendiliğinden doğar. KEYS birimi keyUnits (1 KEYS = 1e8).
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
//  Adres yok → OFFLINE · oturum yok → kapalı · 404 → modül kapalı ·
//  401 · 409 ACCOUNT_REQUIRED · 403 ACCOUNT_LINK_REQUIRED → hesap bağlanmalı · 409 INSUFFICIENT_GOLD|H2O|KEYS →
//  bakiye yetmiyor · 409 PACK_CURRENCY_CLOSED → KEYS bu sunucuda henüz
//  paket açmıyor (sunucunun kendi cümlesi) · 409 GIFT_PACK_USED → hediye
//  paketi açılmış · 400 GIFT_PACK_COSMETIC_ONLY · 409 BUYBACK_CLOSED →
//  geri alım kapandı · ağ → ulaşılamadı. Hiçbiri "açıldı" demez; kesin bir
//  sunucu cevabı "ulaşılamadı" diye yazılmaz (o cümle "hiçbir şey düşülmedi"
//  der — yalnız ağ düşüşünde doğrudur).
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

/// Paket parası — Server `PAKET_PARALARI` (`paket.rules.ts:42`). `keys`
/// enum'da VAR ama yalnız katalog fiyat verdiğinde çizilir (KARAR 55 c;
/// §9 D8'in "M2'de çizilmez" koşulu KARAR 55 ile sunucu yüklemine bağlandı).
enum SKPaketParasi: String, CaseIterable, Hashable {
    case gold
    case h2o
    case keys

    /// Sunucu birimi → oyuncu metni. Gold tam sayı, H2O centi (§4.1), KEYS keyUnits.
    /// Dil uygulamanın SEÇİLİ dili (KARAR 52 b · K6 I-K6-8); H2O eskiden cihaz
    /// bölgesini okuyordu. EN `12,500 gold` · `1,200.50 H2O` · TR `12.500 gold` ·
    /// `1.200,50 H2O` (centi tam 100 katıysa kesir yok).
    func metin(_ miktar: Int, dil: SKParaDili) -> String {
        switch self {
        case .gold:
            return TrueScale.exact(miktar, dil: dil) + " gold"   // Gold sayı biçimi tek: K3
        case .h2o:
            return SKPaketParasi.h2oSayi(miktar, dil: dil) + " H2O"
        case .keys:
            return SKKeysBicim.metin(miktar, dil: dil)
        }
    }

    /// H2O centi → yalnız sayı (birimsiz): üst çubuk çipi birimi ayrı `Text`le
    /// basar (`SKParaCipi`). Paket metniyle TEK formül (`ustbar_h2o_guard` H2).
    static func h2oSayi(_ miktar: Int, dil: SKParaDili) -> String {
        SKSayi.sayi(Double(miktar) / 100, hane: miktar % 100 == 0 ? 0 : 2, dil: dil)
    }
}

/// KEYS sayısı — KARAR 52 (i): sabit 4 hane, uygulamanın SEÇİLİ dili
/// (`SANAL-DOLAR-ISTEMCI-KURALI.md` › SAYI BİÇİMİ). EN `0.6720 KEYS` ·
/// TR `0,6720 KEYS`; Server `sk-forge/engel.rules.ts:116` `keysMetni`
/// (prototip `fmtKeys(key, 4)`) ile aynı. Tam sayıyla: keyUnits önce
/// 0,0001 KEYS'e (1e4 keyUnits) yarım sıfırdan uzağa iner — kayan nokta yok;
/// sıfıra yuvarlanan negatif işaretsizdir.
enum SKKeysBicim {
    /// 1 KEYS = 1e8 keyUnits (Server `KEY_PER_KEYS`).
    static let birim: Int64 = 100_000_000
    private static let hane: Int64 = 10_000   // 4 hane

    static func metin(_ keyUnits: Int, dil: SKParaDili) -> String {
        let adim = birim / hane
        let m = Int64(keyUnits).magnitude
        let onBinde = (m + UInt64(adim / 2)) / UInt64(adim)
        let tam = Int64(onBinde / UInt64(hane))
        let kesir = onBinde % UInt64(hane)
        let isaret = keyUnits < 0 && onBinde != 0 ? "-" : ""
        let k = String(kesir)
        return isaret + binlikGrupla(tam, dil.binlik) + dil.ondalik
            + String(repeating: "0", count: 4 - k.count) + k + " KEYS"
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

/// Server `PaketFiyatlari` (`paket.rules.ts:90`): gold tam · h2o centi ·
/// `keys` keyUnits ve İSTEĞE BAĞLI — yalnız KEYS kazanılabilirken var.
struct SKPaketFiyatDTO: Decodable, Equatable, Hashable {
    let gold: Int?
    let h2o: Int?
    let keys: Int?

    func deger(_ p: SKPaketParasi) -> Int? {
        switch p {
        case .gold: return gold
        case .h2o: return h2o
        case .keys: return keys
        }
    }
}

/// S2-k hediye paketi (`paket.rules.ts:108`): yalnız Cosmetic Pack'te dolu,
/// Scroll'da `null`. `available` bu oyuncu için (bağlı cüzdan + henüz
/// açılmamış); değer ve geri alım gold.
struct SKPaketHediyeDTO: Decodable, Equatable, Hashable {
    let available: Bool
    let valueGold: Int?
    let buyback: Int?
}

struct SKPaketOranDTO: Decodable, Equatable, Hashable, Identifiable {
    let id: String
    let label: String
    let weightBps: Int
    let rarity: String

    var nadirlik: SKPaketNadirligi? { SKPaketNadirligi(sunucu: rarity) }

    /// Satır etiketi seçili dilde: Server i18n `paket.json`
    /// `oran.<paket>.<oran>` (Blok 113, DERSLER KARAR 82 b; EN = `PACKS`
    /// `label`ı bayt bayt). DTO'nun `label`ı yalnız EN'dir — katalogda
    /// olmayan satırda yedek. Her `PACKS` oranının anahtarı EN+TR katalogda
    /// (`sk_paket_ad_oran_guard` D1; anahtar türetildiği için literal tarayan
    /// `sk_dil_kapsami` onu görmez — `etiketAnahtari` kalıbı).
    func etiketAnahtari(paket: String) -> String { "sk.paket.oran.\(paket).\(id)" }

    func etiket(paket: String) -> String {
        AppLocale.t(etiketAnahtari(paket: paket), value: label)
    }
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
    /// Hediye paketi — yalnız Cosmetic Pack'te; alan gelmezse düğme çizilmez.
    let gift: SKPaketHediyeDTO?

    /// Paketin adı seçili dilde: Server i18n `paket.json` `ad.<id>` (Blok 113,
    /// DERSLER KARAR 82 a — ad bir tanımdır, TR'de çevrilir; EN = `PACKS`
    /// `name`i bayt bayt). DTO'nun `name`i EN kod adıdır — yalnız kataloğun
    /// tanımadığı kimlikte yedek.
    var ad: String {
        switch id {
        case "scroll": return AppLocale.t("sk.paket.ad.scroll", value: name)
        case "cosmetic": return AppLocale.t("sk.paket.ad.cosmetic", value: name)
        default: return name
        }
    }

    /// Kartın açıklaması seçili dilde: Server i18n `paket.json` `blurb.<id>`
    /// (Blok 101; EN = `PACKS` blurb'ı bayt bayt). DTO'nun `blurb`ı yalnız
    /// EN'dir — yalnız kataloğun tanımadığı kimlikte yedek.
    var aciklama: String {
        switch id {
        case "scroll": return AppLocale.t("sk.paket.blurb.scroll", value: blurb)
        case "cosmetic": return AppLocale.t("sk.paket.blurb.cosmetic", value: blurb)
        default: return blurb
        }
    }

    /// Sunucunun fiyat verdiği paralar — fiyatı olmayan para seçilmez. KEYS
    /// yalnız katalog `keys` verdiğinde listede (KARAR 55 c; süzgeç aynen).
    var paralar: [SKPaketParasi] { SKPaketParasi.allCases.filter { price.deger($0) != nil } }

    /// Bu paradaki toplam bedel (fiyat + zincir ücreti) — sunucunun düştüğü
    /// tutar (`paket.service.ts` ücret = price + chainFee).
    func bedel(_ p: SKPaketParasi) -> Int? {
        guard let f = price.deger(p) else { return nil }
        return f + (chainFee?.deger(p) ?? 0)
    }

    /// Hediye düğmesi yalnız sunucu "açılabilir" dediğinde.
    var hediyeAcilabilir: Bool { gift?.available == true }
}

/// `balances` = `/sk/wallet` §4.5 ile aynı biçim (Server
/// `sk-cuzdan/cuzdan.service.ts:172`): `{usdCents, gold, h2oCenti, keyUnits}`.
/// Açılış ve geri alım cevapları da `keyUnits` taşır (S2-k).
struct SKPaketBakiyeDTO: Decodable, Equatable {
    let gold: Int?
    let h2oCenti: Int?
    let keyUnits: Int?

    func deger(_ p: SKPaketParasi) -> Int? {
        switch p {
        case .gold: return gold
        case .h2o: return h2oCenti
        case .keys: return keyUnits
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
    /// S2-k: hediye açılışı (`paket.service.ts:118`); para `gold` diye kaydedilir,
    /// fiyat 0, geri alım `giftPackValueGold`un %85'i gold.
    let gift: Bool?

    var para: SKPaketParasi? { SKPaketParasi(rawValue: currency.lowercased()) }
    var hediye: Bool { gift == true }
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

/// Server `paketAcSchema` (`paket.controller.ts:19`): hediyede `gift: true`;
/// para yok sayılır (gold diye kaydedilir). `gift` nil ise anahtar yazılmaz.
private struct SKPaketAcGovdesi: Encodable {
    let openingId: String
    let packId: String
    let currency: String
    let gift: Bool?
}

// MARK: - Hatalar

enum SKPaketHatasi: Error, Equatable {
    case yetersiz(SKPaketParasi)   // 409 INSUFFICIENT_GOLD · INSUFFICIENT_H2O · INSUFFICIENT_KEYS
    /// 409 PACK_CURRENCY_CLOSED (KARAR 55 d) — sunucunun kendi cümlesi, iki dilde
    /// (`details.en/tr`; yoksa `message` = EN). İkisi de yoksa tablodaki
    /// birebir kopya (Server `paket.service.ts:249`).
    case paraKapali(en: String?, tr: String?)
    case hediyeKullanildi          // 409 GIFT_PACK_USED
    case hediyeYalnizKozmetik      // 400 GIFT_PACK_COSMETIC_ONLY
    case geriAlimKapali            // 409 BUYBACK_CLOSED
    case hesapGerekli              // 409 ACCOUNT_REQUIRED · 403 ACCOUNT_LINK_REQUIRED · 401 (Blok 210)
    case modulKapali               // 404 (bayrak kapalı)
    case ulasilamadi               // ağ, çözümleme, bilinmeyen
    case sinirli                   // 429 — sunucu sınırladı; açılış kimliği KALIR (kesin değil, istek işlenmedi)
    case istekReddi                // öteki 4xx — sunucuya ULAŞILDI, isteği kabul etmedi (KARAR 97); kesin cevap

    /// Oyuncuya tek satır — anahtar EN+TR tablosunda.
    var metin: String {
        switch self {
        case .yetersiz(.gold): return AppLocale.t("sk.paket.hata.gold", value: "Not enough gold for this pack.")
        case .yetersiz(.h2o): return AppLocale.t("sk.paket.hata.h2o", value: "Not enough H2O for this pack.")
        case .yetersiz(.keys): return SKPaketMetin.t("paket.hata.keys")
        case .paraKapali(let en, let tr):
            let sunucu = AppLocale.paraDili == .tr ? tr : en
            return sunucu ?? SKPaketMetin.keysKapali
        case .hediyeKullanildi: return SKPaketMetin.t("paket.hata.hediyeKullanildi")
        case .hediyeYalnizKozmetik: return SKPaketMetin.t("paket.hata.hediyeKozmetik")
        case .geriAlimKapali: return AppLocale.t("sk.paket.hata.geriAlim", value: "This item can no longer be sold back.")
        case .hesapGerekli: return AppLocale.t("sk.paket.hata.hesap", value: "Connect your account with Apple or Google first.")
        case .modulKapali: return AppLocale.t("sk.paket.hata.kapali", value: "Packs are not open on this server yet.")
        case .ulasilamadi: return AppLocale.t("sk.paket.hata.ag", value: "Server unreachable. Nothing was charged.")
        case .sinirli: return SKIstekReddiSatiri.sinirliMetin
        case .istekReddi: return SKIstekReddiSatiri.metin
        }
    }

    /// Kesin cevap mı — kesinse bekleyen `openingId` düşer. 429'da istek İŞLENMEDİ: kimlik kalır, aynı kimlikle yeniden.
    var kesin: Bool { self != .ulasilamadi && self != .sinirli }

    /// Katalog bayatladı mı — sunucu "bu para/hediye artık yok" dediyse liste
    /// yeniden okunur (sütun ya da hediye düğmesi kendiliğinden kalkar).
    var katalogBayat: Bool {
        switch self {
        case .paraKapali, .hediyeKullanildi: return true
        default: return false
        }
    }

    static func sinifla(_ e: Error) -> SKPaketHatasi {
        if let h = e as? SKPaketHatasi { return h }
        if let api = e as? APIError, case .server(let status, let govde) = api {
            switch (status, api.backendCode) {
            case (409, "INSUFFICIENT_GOLD"): return .yetersiz(.gold)
            case (409, "INSUFFICIENT_H2O"): return .yetersiz(.h2o)
            case (409, "INSUFFICIENT_KEYS"): return .yetersiz(.keys)
            case (409, "PACK_CURRENCY_CLOSED"):
                let j = govde.flatMap { $0.data(using: .utf8) }
                    .flatMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] }
                let d = j?["details"] as? [String: Any]
                // Server `paket.service.ts:251` `oyuncuHatasi`: `message` = EN cümlesi;
                // `details` {currency, en, tr} istemciye açık (DERSLER KARAR 85,
                // Server Blok 125). Gövde `details` taşımazsa TR tablodan.
                return .paraKapali(en: (d?["en"] as? String) ?? (j?["message"] as? String),
                                   tr: d?["tr"] as? String)
            case (409, "GIFT_PACK_USED"): return .hediyeKullanildi
            case (400, "GIFT_PACK_COSMETIC_ONLY"): return .hediyeYalnizKozmetik
            case (409, "BUYBACK_CLOSED"): return .geriAlimKapali
            case (409, "ACCOUNT_REQUIRED"), (403, "ACCOUNT_LINK_REQUIRED"), (401, _): return .hesapGerekli
            case (404, "OPENING_NOT_FOUND"): return .geriAlimKapali
            case (404, _): return .modulKapali
            case (429, _): return .sinirli
            case (400...499, _): return .istekReddi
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
    /// Son bilinen sunucu bakiyesi (`/sk/wallet`, açılış ya da geri alım cevabından).
    private(set) var bakiye: SKPaketBakiyeDTO?
    /// `/sk/wallet` `keysEarnable` (KARAR 55 c) — KEYS kaynak satırının hâli.
    /// `nil` = cüzdan okunamadı.
    private(set) var keysEarnable: Bool?

    @ObservationIgnored private let client = APIClient()
    /// Sonuçlanmamış açılışın kimliği — paket+para başına bir tane.
    @ObservationIgnored private var bekleyenKimlik: [String: String] = [:]

    private init() {}

    func yukle() async {
        guard durum != .yukleniyor else { return }
        guard APIConfig.adres != nil else { durum = .offline; return }
        guard Auth.auth().currentUser != nil else { durum = .oturumYok; return }
        let onceki = durum
        durum = .yukleniyor
        do {
            let liste: SKPaketListesi<SKPaketDTO> = try await istek(Endpoint(path: "/sk/packs", method: .GET),
                                                                   govde: Optional<EmptyRequestBody>.none)
            paketler = liste.ogeler
            durum = .hazir
        } catch {
            // 571 (X133 deseni): sayfadan çıkınca `.task` iptal olur — iptal «sunucuya ulaşılamadı» değil. Önceki hâl
            // geri yazılır (`.yukleniyor`da kalsaydı yukarıdaki kapı dönüşteki her yüklemeyi kapatırdı).
            if Task.isCancelled { durum = onceki; return }
            durum = .kapali(SKPaketHatasi.sinifla(error))
            #if DEBUG
            print("[skPaket] GET /sk/packs düştü: \(SKPaketHatasi.sinifla(error)) — \(error)")
            #endif
            return
        }
        await cuzdaniYukle()
        await defteriYukle()
    }

    /// Bakiye OPEN'dan ÖNCE bilinsin (KARAR 55 e · KARAR 53 d: reddedilecek
    /// düğme basılmadan kapalı). `try?` BİLEREK: cüzdan okunamazsa bakiye
    /// bilinmez ("—"), düğme kapatılmaz — sunucu yine son sözü söyler (409).
    /// Gövde TEK aynadan okunur (`SKCuzdanDurumuDTO`, Blok 455 — eskiden ayrı
    /// dar DTO ikinci ayna idi); bakiye alanları add-only opsiyonel kalır.
    func cuzdaniYukle() async {
        let c: SKCuzdanDurumuDTO? = try? await istek(Endpoint(path: "/sk/wallet", method: .GET),
                                                     govde: Optional<EmptyRequestBody>.none)
        if let b = c?.balances { bakiye = SKPaketBakiyeDTO(gold: b.gold, h2oCenti: b.h2oCenti, keyUnits: b.keyUnits) }
        if let k = c?.keysEarnable { keysEarnable = k }
        #if DEBUG
        if c == nil { print("[skPaket] GET /sk/wallet okunamadı — bakiye bilinmiyor") }
        #endif
    }

    /// Kataloğu durumu bozmadan yeniden okur (409 PACK_CURRENCY_CLOSED ·
    /// GIFT_PACK_USED ve hediye açılışından sonra: sütun/düğme sunucuyu izler).
    func katalogYenile() async {
        guard durum == .hazir else { return }
        let liste: SKPaketListesi<SKPaketDTO>? = try? await istek(
            Endpoint(path: "/sk/packs", method: .GET), govde: Optional<EmptyRequestBody>.none)
        if let liste { paketler = liste.ogeler }
        await cuzdaniYukle()
    }

    func defteriYukle() async {
        guard durum == .hazir else { return }
        let defter: SKPaketListesi<SKPaketAcilisiDTO>? = try? await istek(
            Endpoint(path: "/sk/packs/openings", method: .GET), govde: Optional<EmptyRequestBody>.none)
        if let defter { acilislar = defter.ogeler }
    }

    /// HARCAMA UCU — yalnız onay diyaloğunun gövdesinden çağrılır
    /// (`gold_harcama_onayi_guard` Y6). Hediye paketi de AYNI uçtan ve aynı
    /// onaydan geçer (`gift: true`; ücretsiz ama tek seferlik — dokunuş
    /// kazara harcanmasın). Hediyede para yok sayılır (sunucu gold yazar).
    func paketAc(_ paket: SKPaketDTO, para: SKPaketParasi,
                 hediye: Bool = false) async -> Result<SKPaketAcilisiDTO, SKPaketHatasi> {
        let anahtar = hediye ? "\(paket.id)|gift" : "\(paket.id)|\(para.rawValue)"
        let kimlik = bekleyenKimlik[anahtar] ?? UUID().uuidString.lowercased()
        bekleyenKimlik[anahtar] = kimlik
        do {
            let c: SKPaketAcCevabiDTO = try await istek(
                Endpoint(path: "/sk/packs/open", method: .POST),
                govde: SKPaketAcGovdesi(openingId: kimlik, packId: paket.id,
                                        currency: (hediye ? SKPaketParasi.gold : para).rawValue,
                                        gift: hediye ? true : nil))
            bekleyenKimlik[anahtar] = nil
            if let b = c.balances { bakiye = b }
            acilislar.removeAll { $0.id == c.opening.id }
            acilislar.insert(c.opening, at: 0)
            UserViewModel.shared?.getUserItems(forceRefresh: true)
            // `gift.available` artık false — sandığın açılışını bekletmeden.
            if hediye { Task { await katalogYenile() } }
            return .success(c.opening)
        } catch {
            let h = SKPaketHatasi.sinifla(error)
            if h.kesin { bekleyenKimlik[anahtar] = nil }
            if h.katalogBayat { await katalogYenile() }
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
        // 571 (566 kökü): görev iptal edilince `values` değersiz biter — bu bir cevap değil; iptal olarak yükselir
        // (-1017 «çözülemeyen cevap» OFFLINE'a düşerdi).
        try Task.checkCancellation()
        throw URLError(.cannotParseResponse)
    }
}
