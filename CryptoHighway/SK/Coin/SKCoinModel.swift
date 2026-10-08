//
//  SKCoinModel.swift
//  CryptoHighway · Satoshi's Keyboard · COINS rayının sözleşmesi ve parası (E-3/COINS)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Item Terminal › COINS (plan §0.4 h.31: coin = sıradan eşya) ve Kasa
//  (DERSLER KARAR 27 (a): oyuncuya ilk coin YALNIZ Kasa takasıyla gelir —
//  sistem canlı Binance tikiyle alır/satar, emir defterine girmez, %0,1 ücret).
//  Bu dosya ağ ve görünüm taşımaz: DTO'lar + saf para hesabı.
//
//  ═══ SÖZLEŞME (Server/DURUM.md G6 · iOS) ═════════════════════════════════
//  · Coin adedi JSON'da METİN ("0.5", ≤ 8 ondalık, sondaki sıfırsız). İstekte
//    de METİN gider; tamsayı `number` gönderilmez.
//  · P1X tutarları TAMSAYI METNİ (100 P1X = 1 $); `exactP1x` kesir taşır.
//  · Para `Decimal` ile okunur, `Double` ile DEĞİL (`sk_coins_guard` K2).
//    Canlı tikin kendisi WS'ten `Double` gelir — o yalnız TAHMİN girdisidir;
//    oyuncunun ödediği/aldığı sayı sunucunun cevabıdır (`netP1x`).
//
//  ═══ YUVARLAMA (KARAR 27 (a)(1), Server `kasaTutari` ile birebir) ═════════
//  BUY: brüt = ceil(kesin) · net = ceil(kesin × 1,001) · ücret = net − brüt
//  SELL: brüt = floor(kesin) · net = floor(kesin × 0,999) · ücret = brüt − net
//  Yön her iki tarafta oyuncunun aleyhine, işlem başına < 1 P1X. Tahmin aynı
//  formülle hesaplanır ki ekranda görünen sayı ile dolum aynı kuralı konuşsun.
//

import Foundation

// MARK: - İlan edilen coin kümesi

/// Server `ILAN_EDILEN_COINLER` sırası (`coin-kapsami.ts`). Liste sunucudan
/// gelir; bu sıra yalnız SIRALAMA içindir — sunucu göndermediği coin çizilmez.
enum SKCoinKumesi {
    static let sira = ["BTC", "ETH", "SOL", "JUP", "PAXG"]
    /// Özel ad, BÜYÜK harfle saklanır: etiket rolü uygulama yereliyle büyütür ve
    /// TR'de "Bitcoin" → "BİTCOİN" olurdu (DURUM "ACTİVİTY sınıfı", dil-2).
    static let adlar = ["BTC": "BITCOIN", "ETH": "ETHEREUM", "SOL": "SOLANA",
                        "JUP": "JUPITER", "PAXG": "PAX GOLD"]

    static func siraNo(_ sembol: String) -> Int {
        sira.firstIndex(of: sembol) ?? sira.count
    }
}

// MARK: - DTO

/// `GET /marketplace/pairs` satırının COINS'in okuduğu kısmı. Coin ağı =
/// `coinSymbol` dolu satır (genel ağda `null`).
struct SKCoinCifti: Decodable, Identifiable, Equatable {
    let id: String
    let baseItemName: String
    let coinSymbol: String?
    /// Adım = asgari adet, METİN (BTC "0.00001" · SOL "0.001" · JUP "0.1").
    let minQuantityCoin: String?
    let status: String
}

struct SKCoinCiftleriZarfi: Decodable { let data: [SKCoinCifti] }

/// Coin ağında adet METİN, genel ağda sayı gelir — ikisi de metne çevrilir.
struct SKCoinAdetMetni: Decodable, Equatable {
    let metin: String

    init(from decoder: Decoder) throws {
        let c = try decoder.singleValueContainer()
        if let s = try? c.decode(String.self) {
            metin = s
        } else if let d = try? c.decode(Decimal.self) {
            metin = SKCoinPara.coinMetni(d)
        } else {
            metin = "0"
        }
    }
}

/// `GET /marketplace/snapshot/:id` — emir defteri (yalnız oyuncu emirleri).
struct SKCoinDefteri: Decodable, Equatable {
    struct Seviye: Decodable, Equatable {
        /// P1X/coin, kesirli olabilir (JUP 32,83).
        let price: String
        let quantity: SKCoinAdetMetni
        let orderCount: Int
    }
    let techNetworkId: String
    let bestBid: String?
    let bestAsk: String?
    let bids: [Seviye]
    let asks: [Seviye]
    let coinSymbol: String?

    var bos: Bool { bids.isEmpty && asks.isEmpty }
    var emirSayisi: Int { (bids + asks).reduce(0) { $0 + $1.orderCount } }
}

struct SKCoinDefteriZarfi: Decodable { let data: SKCoinDefteri }

/// Oyuncunun bir coindeki elde tutması (`GET /users/:id/items` coin satırı;
/// Server sk-coin sözleşmesi). İkisi de E8 METNİ; `quantity` okunmaz.
struct SKCoinEldeki: Equatable {
    let adetE8: String
    let kullanilabilirE8: String

    /// Satır yoksa (oyuncu bu coini hiç tutmadı) sunucunun söylediği 0.
    static let sifir = SKCoinEldeki(adetE8: "0", kullanilabilirE8: "0")

    /// Coin satırı → elde; coin satırı değilse (E8 yok) `nil`.
    init?(_ satir: UserItem) {
        guard satir.coinSymbol != nil, let e8 = satir.quantityE8 else { return nil }
        self.init(adetE8: e8, kullanilabilirE8: satir.availableQuantityE8 ?? e8)
    }

    init(adetE8: String, kullanilabilirE8: String) {
        self.adetE8 = adetE8
        self.kullanilabilirE8 = kullanilabilirE8
    }
}

/// `POST /marketplace/coins/vault/trade` gövdesi.
struct SKKasaIstegi: Encodable, Equatable {
    let coinSymbol: String
    let side: String
    /// METİN — "0.5". Sayı gönderilmez (sunucu 400 `COIN_AMOUNT_INVALID`).
    let quantity: String
    /// Tekrar anahtarı (8–64). Aynı anahtar ikinci kez ödemez.
    let clientKey: String
}

/// Kasa satırı — takas cevabı ve tarihçe ortak biçim.
struct SKKasaIslemi: Decodable, Identifiable, Equatable {
    let id: String
    let side: String
    let coinSymbol: String
    let quantity: String
    let priceP1x: String
    let tickAt: String
    let exactP1x: String
    let grossP1x: String
    let feeP1x: String
    let netP1x: String
    let createdAt: String
    let replayed: Bool?

    var alis: Bool { side == "BUY" }
}

struct SKKasaIslemiZarfi: Decodable { let data: SKKasaIslemi }

struct SKKasaTarihcesi: Decodable, Equatable {
    let items: [SKKasaIslemi]
    let next: String?
}

struct SKKasaTarihcesiZarfi: Decodable { let data: SKKasaTarihcesi }

// MARK: - Yön

enum SKKasaYonu: String, CaseIterable, Identifiable {
    case alis = "BUY"
    case satis = "SELL"
    var id: String { rawValue }
}

// MARK: - Para (Decimal)

enum SKCoinPara {
    /// 100 P1X = 1 $ (plan §0.4 h.34; adı görünmez).
    static let p1xDolar = Decimal(100)
    /// KARAR 27 (b)(1) — asgari işlem kesin tutarı: 500 P1X = 5 $.
    static let asgariP1x = Decimal(500)
    /// KARAR 27 (a)(1) — %0,1 ücret (Server `KASA_UCRET_BPS` 10).
    static let ucretOrani = Decimal(string: "0.001")!
    static let azamiOndalik = 8

    private static let posix = Locale(identifier: "en_US_POSIX")

    /// Metin → `Decimal`, yalnız POSIX nokta. Boş ya da biçimsizse `nil`.
    static func ondalik(_ metin: String) -> Decimal? {
        let t = metin.trimmingCharacters(in: .whitespaces)
        guard !t.isEmpty, t.range(of: "^-?\\d+(\\.\\d+)?$", options: .regularExpression) != nil
        else { return nil }
        return Decimal(string: t, locale: posix)
    }

    /// Oyuncu girdisi: TR klavyenin virgülü noktaya çevrilir; en çok 8 ondalık,
    /// işaretsiz. Biçim tutmuyorsa `nil` (sunucu da 400 der).
    static func girdiAdedi(_ girdi: String) -> Decimal? {
        let t = girdi.replacingOccurrences(of: ",", with: ".").trimmingCharacters(in: .whitespaces)
        guard t.range(of: "^\\d+(\\.\\d{1,8})?$", options: .regularExpression) != nil,
              let d = Decimal(string: t, locale: posix), d > 0 else { return nil }
        return d
    }

    /// Coin metni: en çok 8 ondalık, sondaki sıfırsız ("0.5" · "83.59107247").
    static func coinMetni(_ adet: Decimal) -> String {
        var g = adet, s = Decimal()
        NSDecimalRound(&s, &g, azamiOndalik, .down)
        let f = NumberFormatter()
        f.locale = posix
        f.numberStyle = .decimal
        f.usesGroupingSeparator = false
        f.minimumFractionDigits = 0
        f.maximumFractionDigits = azamiOndalik
        return f.string(from: s as NSDecimalNumber) ?? "0"
    }

    /// Adet adımın tam katı mı (Binance LOT_SIZE.stepSize, KARAR 27 (b)).
    static func adimKati(_ adet: Decimal, adim: Decimal) -> Bool {
        guard adim > 0 else { return false }
        var bolum = adet / adim, tam = Decimal()
        NSDecimalRound(&tam, &bolum, 0, .plain)
        return tam == bolum
    }

    static func yuvarla(_ d: Decimal, _ kip: NSDecimalNumber.RoundingMode) -> Decimal {
        var g = d, s = Decimal()
        NSDecimalRound(&s, &g, 0, kip)
        return s
    }

    /// Server `kasaTutari` ile aynı formül (P1X). Girdi: adet × P1X/coin.
    struct Tutar: Equatable {
        let kesinP1x: Decimal
        let brutP1x: Decimal
        let ucretP1x: Decimal
        let netP1x: Decimal
    }

    static func kasaTutari(adet: Decimal, fiyatP1x: Decimal, yon: SKKasaYonu) -> Tutar {
        let kesin = adet * fiyatP1x
        switch yon {
        case .alis:
            let brut = yuvarla(kesin, .up)
            let net = yuvarla(kesin * (1 + ucretOrani), .up)
            return Tutar(kesinP1x: kesin, brutP1x: brut, ucretP1x: net - brut, netP1x: net)
        case .satis:
            let brut = yuvarla(kesin, .down)
            let net = yuvarla(kesin * (1 - ucretOrani), .down)
            return Tutar(kesinP1x: kesin, brutP1x: brut, ucretP1x: brut - net, netP1x: net)
        }
    }

    /// Canlı tik ($/coin, WS `Double`) → P1X/coin `Decimal` (≤ 6 ondalık, Server
    /// `tikFiyatiP1x` ölçeği). Yalnız TAHMİN için.
    static func tikP1x(_ dolar: Double) -> Decimal? {
        guard dolar.isFinite, dolar > 0, let d = Decimal(string: String(dolar), locale: posix) else { return nil }
        var g = d * p1xDolar, s = Decimal()
        NSDecimalRound(&s, &g, 6, .plain)
        return s
    }

    /// Tamsayı P1X → "$1,234.56" (kesin; P1X kuruştur, yuvarlama yok).
    static func dolarMetni(p1x: Decimal, dil: SKParaDili) -> String {
        // KARAR 52 · I1: tek biçimleyici `SKSanalDolar` (dil zorunlu, TR
        // `$10.000,00`). Kesin ÷100 `Decimal`de; cent'e yuvarlama orada.
        SKSanalDolar.metin(NSDecimalNumber(decimal: p1x / p1xDolar).doubleValue, dil: dil)
    }

    /// Sunucu P1X metni → "$…"; biçimsizse `nil` (uydurma yok).
    static func dolarMetni(p1xMetni: String, dil: SKParaDili) -> String? {
        ondalik(p1xMetni).map { dolarMetni(p1x: $0, dil: dil) }
    }

    /// 1 coin = 100000000 E8 (Server `UserItem.quantityE8`).
    static let e8Bolen = Decimal(100_000_000)

    /// E8 tamsayı METNİ ("50000000") → coin `Decimal` (0.5). Biçimsiz ya da
    /// negatifse `nil` (uydurma yok). Float'a hiç uğramaz.
    static func e8Adedi(_ e8: String) -> Decimal? {
        let t = e8.trimmingCharacters(in: .whitespaces)
        guard t.range(of: "^\\d+$", options: .regularExpression) != nil,
              let d = Decimal(string: t, locale: posix) else { return nil }
        return d / e8Bolen
    }

    /// Elde tutulan adet — KARAR 52 (i) dize sayı kuralı: değer kesin (≤ 8
    /// ondalık, kuyruk sıfırsız), yalnız ayraçlar dile göre: EN `1,234.56789012`
    /// · TR `1.234,56789012`.
    static func adetMetni(_ adet: Decimal, dil: SKParaDili) -> String {
        let f = NumberFormatter()
        f.locale = Locale(identifier: dil == .tr ? "tr_TR" : "en_US")
        f.numberStyle = .decimal
        f.usesGroupingSeparator = true
        f.minimumFractionDigits = 0
        f.maximumFractionDigits = azamiOndalik
        f.roundingMode = .down
        return f.string(from: adet as NSDecimalNumber) ?? "—"
    }

    /// P1X/coin fiyatı → EN "$119.63" · JUP "$0.32830" · TR "$119,63"
    /// (`fiyatBasamagi`; tek biçimleyici `SKSayi`, KARAR 52 i).
    static func fiyatMetni(p1xMetni: String, dil: SKParaDili) -> String? {
        guard let p = ondalik(p1xMetni) else { return nil }
        let usd = p / p1xDolar
        return SKSanalDolar.fiyat(NSDecimalNumber(decimal: usd).doubleValue, dil: dil)
    }
}

// MARK: - Kasa girdi denetimi (istemci ön kontrolü; karar sunucunun)

enum SKKasaGirdiDurumu: Equatable {
    case bos
    case bicimsiz
    case adimAlti(adim: String)
    case adimDisi(adim: String)
    case asgariAlti
    case fiyatYok
    case hazir(SKCoinPara.Tutar)
}

enum SKKasaGirdi {
    static func denetle(girdi: String, adim: String?, fiyatP1x: Decimal?, yon: SKKasaYonu) -> SKKasaGirdiDurumu {
        if girdi.trimmingCharacters(in: .whitespaces).isEmpty { return .bos }
        guard let adet = SKCoinPara.girdiAdedi(girdi) else { return .bicimsiz }
        if let adimMetni = adim, let a = SKCoinPara.ondalik(adimMetni) {
            if adet < a { return .adimAlti(adim: adimMetni) }
            if !SKCoinPara.adimKati(adet, adim: a) { return .adimDisi(adim: adimMetni) }
        }
        guard let fiyat = fiyatP1x, fiyat > 0 else { return .fiyatYok }
        let tutar = SKCoinPara.kasaTutari(adet: adet, fiyatP1x: fiyat, yon: yon)
        if tutar.kesinP1x < SKCoinPara.asgariP1x { return .asgariAlti }
        return .hazir(tutar)
    }
}
