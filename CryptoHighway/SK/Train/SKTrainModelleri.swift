//
//  SKTrainModelleri.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · uç sözleşmesi (TI-0)
//
//  ═══ KAYNAK ═══════════════════════════════════════════════════════════════
//  Server `src/features/sk-train/train.schema.ts` (`origin/sk` 2676bc5e) §2
//  UÇLAR + `sinyal.service.ts` › `AcikSinyalDtoSemasi`. Alan adları ve
//  nullability BİREBİR; Zod `.strict()` olduğu için fazla alan gelmez, eksik
//  alan çözümü düşürür (sözleşme kırıldı = OFFLINE değil, `.decoding`).
//
//  ═══ KURALLAR (IOS-TRAIN-ISTEMCI-PLAN §1 · TRAIN notu §3.11) ═════════════
//  · İstemci HESAP YAPMAZ: ücret, net, ATR, kilit, karne, funding — hepsi
//    buradaki alanlardan okunur (`sk_train_guard` T1).
//  · P1X tamsayıdır (1 P1X = 1 cent; ekranda VIRTUAL $). Zaman alanları ISO
//    dizesidir; ana çevirme `SKM3Istemci.an` (kesirli/düz) — dekoderin tarih
//    stratejisine bağlanmaz.
//  · Kalıba özgü alanlar (`karar` · `sonuc` · `gorunurDurum` · `karne` ·
//    `kural`) Server'da `z.record(z.unknown())` → burada `SKHamJSON` ağacı;
//    şeklini kalıp görünümü okur (TI-3x), kabuk okumaz.
//  · `odul` YALNIZ KARAR 4 tablosu satır verirse gelir; yoksa `nil` ve satır
//    ÇİZİLMEZ (KARAR 35).
//  · Ad çakışması (KARAR 44): CH'de `Sefer*` = OUTBOUND. Train tiplerinin
//    hepsi `SKTrain*` ön ekini taşır.
//

import Foundation

// MARK: - Sayımlar (Server enum'ları)

/// `TRAIN_KALIPLARI` (`kalip.arayuz.ts`) — sıra Server'ınki.
enum SKTrainKalip: String, Codable, CaseIterable, Hashable {
    case tpSlTur = "tp-sl-tur"
    case sinyalSeferi = "sinyal-seferi"
    case cagri
    case bolge
    case zamanaYayma = "zamana-yayma"
    case likidite
    case tasfiye
}

/// `DERS_TURLERI` — DERSLER tür kuralı (KARAR → mekanik · ALGI → tanıma · BİLGİ → ⓘ).
enum SKTrainDersTuru: String, Codable, Hashable {
    case karar = "KARAR"
    case algi = "ALGI"
    case bilgi = "BILGI"
}

/// `OYUNCU_DERS_DURUMLARI`.
enum SKTrainOyuncuDurumu: String, Codable, Hashable {
    case bitti, devam, acik, kilitli
}

enum SKTrainTurDurumu: String, Codable, Hashable {
    case bekliyor = "BEKLIYOR"
    case acik = "ACIK"
    case kapandi = "KAPANDI"
    case kacirildiGecerli = "KACIRILDI_GECERLI"
    case kacirildiHata = "KACIRILDI_HATA"
    case void = "VOID"
}

enum SKTrainSeferDurumu: String, Codable, Hashable {
    case acik = "ACIK"
    case bitti = "BITTI"
    case iflas = "IFLAS"
    case void = "VOID"
}

enum SKTrainKapatan: String, Codable, Hashable {
    case oyuncu = "OYUNCU"
    case sunucu = "SUNUCU"
}

enum SKTrainDolumYonu: String, Codable, Hashable {
    case alis = "BUY"
    case satis = "SELL"
}

enum SKTrainSinyalYonu: String, Codable, Hashable {
    case long = "LONG"
    case short = "SHORT"
}

// MARK: - Zarf

/// `{ data }` zarfı (`train.schema.ts` › `zarf`).
struct SKTrainZarf<T: Decodable>: Decodable {
    let data: T
}

// MARK: - Ders

/// `OdulDtoSemasi` — `null` = sayı yok, `0` = kararlaşmış sıfır.
struct SKTrainOdulDTO: Decodable, Equatable {
    let gold: Int?
    let rozetId: String?
    let sezon: Int?
}

/// Gerçek süre: mum aralığı × tur. Kartta `nil` = sefer kalıpla biter (KARAR 39).
struct SKTrainSureDTO: Decodable, Equatable {
    let aralik: String
    let tur: Int
}

/// `DersKartiDtoSemasi`.
struct SKTrainDersKartiDTO: Decodable, Equatable, Identifiable {
    let id: String
    let baslik: String
    let vaat: String
    let kalip: SKTrainKalip
    let tur: SKTrainDersTuru
    let yol: String?
    let sure: SKTrainSureDTO?
    let kaynakIzleri: [String]
    let oyuncuDurumu: SKTrainOyuncuDurumu
    /// Kilitliyse açılma koşulu (tek satır, KARAR 15/61).
    let kosul: String?
    /// Blok 532: bu dersin turunu oyuncu değil SUNUCU açar (P02 sinyal teklifi · P03 kırılım
    /// çağrısı · P05 işaret). Server kalıp kaydından türetir; istemci kalıp adından türetmez.
    let sunucuAcar: Bool
    /// Blok 533 · KARAR 139: biten seferden sonra yeni seferin açılış anı (ISO; P02 = ertesi 00:00 UTC).
    /// `nil` = şimdi açılabilir ya da sefer sürüyor. İstemci saati hesaplamaz, yalnız yazar.
    let yeniSeferAcilis: String?
}

/// Ders sabiti: değer (sayı · dize · mantık) + kaynak izi kodu.
struct SKTrainDersSabitiDTO: Decodable, Equatable {
    let deger: SKHamJSON
    let kaynakIzi: String
}

/// `DersDetayDtoSemasi` = kart + `nasilCalisir` + `sabitler` (Zod `extend`).
/// Kart alanları aynı nesneden çözülür; ikinci bir kopya yazılmaz.
struct SKTrainDersDetayDTO: Decodable, Equatable, Identifiable {
    let kart: SKTrainDersKartiDTO
    let nasilCalisir: [String]
    let sabitler: [String: SKTrainDersSabitiDTO]
    /// Blok 533 · KARAR 10: sonuç cümlesi ŞABLONLARI (isteğin dilinde; anahtar = karnenin
    /// `cumle[].anahtar`). İstemci `{{ad}}` yerine değeri biçimler — dal seçmez, hesap yapmaz.
    let sonucCumleleri: [String: String]

    var id: String { kart.id }

    private enum Anahtar: String, CodingKey { case nasilCalisir, sabitler, sonucCumleleri }

    init(from decoder: Decoder) throws {
        kart = try SKTrainDersKartiDTO(from: decoder)
        let c = try decoder.container(keyedBy: Anahtar.self)
        nasilCalisir = try c.decode([String].self, forKey: .nasilCalisir)
        sabitler = try c.decode([String: SKTrainDersSabitiDTO].self, forKey: .sabitler)
        sonucCumleleri = try c.decode([String: String].self, forKey: .sonucCumleleri)
    }
}

// MARK: - Sefer · tur · dolum

/// `DolumDtoSemasi` — fiyat ve adet Dec(36,6) DİZE (kayıpsız; istemci çevirmez).
struct SKTrainDolumDTO: Decodable, Equatable {
    let zaman: String
    let fiyat: String
    let adet: String
    let yon: SKTrainDolumYonu
    let ucretP1x: Int
    let kaynak: String
}

/// `TurDtoSemasi`.
struct SKTrainTurDTO: Decodable, Equatable, Identifiable {
    let id: String
    let sira: Int
    let kalip: SKTrainKalip
    let durum: SKTrainTurDurumu
    let sembol: String
    let aralik: String
    let acilisMumMs: Int?
    let kapanisMumMs: Int?
    let karar: [String: SKHamJSON]
    let sonuc: [String: SKHamJSON]?
    let netP1x: Int?
    let ucretP1x: Int
    let oyuncuKarari: Bool
    /// Oyuncunun kararını verdiği an (seri günü bu anın UTC günü).
    let kararAni: String?
    let kapatan: SKTrainKapatan?
    let sinyalId: String?
    let olusturuldu: String
    let kapandi: String?
    let dolumlar: [SKTrainDolumDTO]
    /// Kalıbın iç durumunun GÖRÜNÜR kısmı (P03 "puanlanıyor n/5", P02 kişisel bitiş).
    let gorunurDurum: [String: SKHamJSON]?
    let odul: SKTrainOdulDTO?
}

/// `SeferDtoSemasi`. `baslangicP1x == 0` → bakiye satırı çizilmez, `bakiyeP1x` = NET (KARAR 39).
struct SKTrainSeferDTO: Decodable, Equatable, Identifiable {
    let id: String
    let dersId: String
    let durum: SKTrainSeferDurumu
    let baslangicP1x: Int
    let bakiyeP1x: Int
    /// `nil` = sefer kalıpla biter (KARAR 39).
    let hedefTur: Int?
    let bitenTur: Int
    let acildi: String
    let bitti: String?
    /// Defter = turların akan listesi (KARAR 2).
    let turlar: [SKTrainTurDTO]
    let karne: [String: SKHamJSON]?
    /// Blok 533: sefer SÜRERKEN aynı karne kurucusunun ara sonucu (`ACIK`ta dolu, bitince `nil`;
    /// bitmiş seferin karnesi `karne`dir). İstemci kendi karnesini toplamaz.
    let araKarne: [String: SKHamJSON]?
    /// Sıradaki tur ne zaman (sunucunun mum takvimi); bilinmiyorsa `nil`.
    let siradakiTur: String?
    let odul: SKTrainOdulDTO?
}

// MARK: - Tur yeri · Blok 532

/// `TurYeriSemasi` (Server `tur.atama.ts`) — SAYILAN kaydın seferdeki yeri: `turNo` ≥ 1,
/// `yer` 1…tur boyu; sunucu karar anında bir kez yazar (VOID olsa da kalır). Ham
/// `gorunurDurum["turYeri"]`den okunur; null ya da şekli tutmazsa `nil` — istemci
/// sırayı kendisi saymaz (`tur.sira` seçimsiz kaydı da sayar).
struct SKTrainTurYeri: Equatable {
    let turNo: Int
    let yer: Int

    init?(_ h: SKHamJSON?) {
        guard let t = h?["turNo"].sayi, let y = h?["yer"].sayi,
              t >= 1, y >= 1, t == t.rounded(), y == y.rounded() else { return nil }
        turNo = Int(t)
        yer = Int(y)
    }
}

// MARK: - bolge (P04) · Blok 531 ← Server 532

/// P04 bölge tarafı (Server `side`): S destek · R direnç.
enum SKTrainBolgeTarafi: String, Equatable {
    case S, R
}

/// P04 bölge durumu (Server `BOLGE_DURUMLARI`, pilot kodları): wait BEKLİYOR · eval
/// PUANLANIYOR · held TUTTU · broken KIRILDI · flat TEPKİSİZ · expired SINANMADI.
enum SKTrainBolgeDurumu: String, Equatable {
    case wait, eval, held, broken, flat, expired

    /// Sunucu hâlâ izliyor mu (pilot `isAct`: wait · eval) — kodun okunuşu, sayım değil.
    var aktif: Bool { self == .wait || self == .eval }
}

/// P04 çizim reddi (Server `BOLGE_RET_NEDENLERI`, 400 `INVALID_DECISION` · `details.neden`).
enum SKTrainBolgeReddi: String, Equatable {
    case MAXZ, FIYATI_KAPSIYOR, FIYATA_YAKIN, TUR_DOLU
}

/// `BolgeGorunurDurumSemasi` — `TurDto.gorunurDurum`, kalıp `bolge`. Turdaki bölgeler
/// `n` sırasıyla; bant `y0`–`y1`, durum, geri sayım (`bitisMs` yalnız `wait`te) hepsi
/// sunucunun iç kaydından (§3.11). Ham ağaçtan okunur; şekli tutmayan bölge atlanır,
/// dizi yoksa `nil` (uydurma yok).
struct SKTrainBolgeGorunurDurumu: Equatable {
    struct Bolge: Equatable, Identifiable {
        let id: String
        let n: Int
        let round: Int
        let y0: Double
        let y1: Double
        let side: SKTrainBolgeTarafi
        let st: SKTrainBolgeDurumu
        let turns: Int
        let lockT: Double
        let bitisMs: Double?
        let touchT: Double?
        let resT: Double?
        let closes: Int?

        init?(_ h: SKHamJSON) {
            guard case .metin(let id) = h["id"], let n = h["n"].sayi, let round = h["round"].sayi,
                  let y0 = h["y0"].sayi, let y1 = h["y1"].sayi,
                  case .metin(let s) = h["side"], let side = SKTrainBolgeTarafi(rawValue: s),
                  case .metin(let d) = h["st"], let st = SKTrainBolgeDurumu(rawValue: d),
                  let turns = h["turns"].sayi, let lockT = h["lockT"].sayi else { return nil }
            self.id = id
            self.n = Int(n)
            self.round = Int(round)
            self.y0 = y0
            self.y1 = y1
            self.side = side
            self.st = st
            self.turns = Int(turns)
            self.lockT = lockT
            bitisMs = h["bitisMs"].sayi
            touchT = h["touchT"].sayi
            resT = h["resT"].sayi
            closes = h["closes"].sayi.map { Int($0) }
        }
    }

    let bolgeler: [Bolge]
    let turYeri: SKTrainTurYeri?

    init?(_ h: [String: SKHamJSON]?) {
        guard let h, case .dizi(let dizi)? = h["bolgeler"] else { return nil }
        bolgeler = dizi.compactMap(Bolge.init)
        turYeri = SKTrainTurYeri(h["turYeri"])
    }
}

// MARK: - tp-sl-tur (P01 · P05) · Blok 528

/// `TpSlGorunurDurumSemasi` — `TurDto.gorunurDurum`, kalıp `tp-sl-tur`. TP/SL/giriş
/// çizgileri ve saatler BURADAN çizilir; istemci a·ATR hesaplamaz (§3.11). Null
/// kuralı Server'ınki: `isaret` → giriş/tp/sl/bitiş null, pencere dolu ·
/// `pozisyon` → giriş/tp/sl dolu · `birak` → giriş = karar anı fiyatı, tp/sl null.
/// Ham ağaçtan okunur (`gorunurDurum` Server'da kalıba özgü kayıt); şekil
/// tutmazsa `nil` (çizgi yok, uydurma yok).
struct SKTrainTpSlGorunurDurumu: Equatable {
    let ders: String
    let faz: String
    let sembol: String
    let yon: SKTrainSinyalYonu
    let atr: Double
    let giris: Double?
    let girisMs: Double?
    let tp: Double?
    let sl: Double?
    let bitisMs: Double?
    let pencereBitisMs: Double?
    let baslangic: Double?

    init?(_ h: [String: SKHamJSON]?) {
        guard let h, case .metin(let ders)? = h["ders"], case .metin(let faz)? = h["faz"],
              case .metin(let sembol)? = h["sembol"], case .metin(let y)? = h["yon"],
              let yon = SKTrainSinyalYonu(rawValue: y), let atr = h["atr"]?.sayi else { return nil }
        self.ders = ders
        self.faz = faz
        self.sembol = sembol
        self.yon = yon
        self.atr = atr
        giris = h["giris"]?.sayi
        girisMs = h["girisMs"]?.sayi
        tp = h["tp"]?.sayi
        sl = h["sl"]?.sayi
        bitisMs = h["bitisMs"]?.sayi
        pencereBitisMs = h["pencereBitisMs"]?.sayi
        baslangic = h["baslangic"]?.sayi
    }
}

/// `P01OnizlemeDtoSemasi` (`GET /sefer/:id/onizleme`) — tur açılmadan P01 kararının
/// sunucu sayıları. `canli` ya da `atr` null → `plan` ve `secenekler` null (dürüst
/// OFFLINE satırı; istemci fiyat uydurmaz). `secenekler` kaydırıcının her adımının
/// çizgi fiyatı: −/+ basışında istek atılmaz, çizgi buradan seçilir.
struct SKTrainP01OnizlemeDTO: Decodable, Equatable {
    struct Kaydirici: Decodable, Equatable {
        let min: Double
        let max: Double
        let adim: Double
        let varsayilan: Double
    }
    struct Canli: Decodable, Equatable {
        let fiyat: Double
        let zaman: String
    }
    struct Atr: Decodable, Equatable {
        let deger: Double
        let aralik: String
        let mumSayisi: Int
        let sonMumMs: Int
    }
    struct Plan: Decodable, Equatable {
        let giris: Double
        let tp: Double
        let sl: Double
        let adet: Double
        let hedefNetP1x: Int
        let stopNetP1x: Int
        let rrBrut: Double
        let rrNet: Double
    }
    struct FiyatKati: Decodable, Equatable {
        let kat: Double
        let fiyat: Double
    }
    struct Secenekler: Decodable, Equatable {
        let tp: [FiyatKati]
        let sl: [FiyatKati]
    }

    let ders: String
    let sembol: String
    let tpAtr: Double
    let slAtr: Double
    let kaydirici: Kaydirici
    let canli: Canli?
    let atr: Atr?
    let plan: Plan?
    let secenekler: Secenekler?
}

// MARK: - Sinyal (P02)

/// `SinyalDtoSemasi`.
struct SKTrainSinyalDTO: Decodable, Equatable, Identifiable {
    let id: String
    let dersId: String
    let sembol: String
    let aralik: String
    let mumMs: Int
    let yon: SKTrainSinyalYonu
    let pencereBitis: String
    /// Kural açık (KARAR 5): sinyali doğuran kuralın girdileri.
    let kural: [String: SKHamJSON]
    let olusturuldu: String
}

/// `P02OnizlemeDtoSemasi` — karar kartının sayıları SUNUCUDAN.
struct SKTrainP02OnizlemeDTO: Decodable, Equatable {
    let riskYuzde: Double
    let riskP1x: Int
    let sl: Double
    let tp: Double
    let adet: Double
    let stopNetP1x: Int
    let hedefNetP1x: Int
    let stopUcretP1x: Int
    let kaldiracKati: Double
}

/// `KisiselSureDtoSemasi` — P02 kişisel süre (tetikten girişe, KARAR 14).
/// `GET /sinyaller` ve `GET /ilerleme` AYNI şekli ve AYNI ölçümü taşır; 5
/// ölçümden önce alan `nil` (ekranda "—" ya da satır yok, sayı uydurulmaz).
struct SKTrainKisiselSureDTO: Decodable, Equatable {
    let olcum: Int
    let ortalamaMs: Double
    let medyanMs: Double
}

/// `AcikSinyalDtoSemasi` (`GET /sinyaller`).
struct SKTrainAcikSinyalDTO: Decodable, Equatable, Identifiable {
    struct Canli: Decodable, Equatable {
        let fiyat: Double
        let zaman: String
    }
    struct Risk: Decodable, Equatable {
        let min: Double
        let max: Double
        let adim: Double
        let cipler: [Double]
        let son: Double
    }
    struct KesmeSecenegi: Decodable, Equatable {
        let kesme: String
        let carpan: Double
        let dakika: Int
    }
    struct Olcum: Decodable, Equatable {
        /// Gerçek giriş sayısı.
        let n: Int
        /// Ders sabiti MIN_N; sabitler okunamazsa `nil` (sayaç çizilmez).
        let gereken: Int?
    }

    let tur: SKTrainTurDTO
    let sinyal: SKTrainSinyalDTO
    /// Bu oyuncunun penceresi (kişisel sınır ya da bir sonraki 15m kapanışı).
    let kisiselBitis: String
    let kalanMs: Int
    let kesme: String
    let bakiyeP1x: Int
    /// Taze değilse `nil` → istemci OFFLINE tek satır; giriş 409 MARKET_OFFLINE.
    let canli: Canli?
    /// Canlı fiyat yoksa `nil`.
    let onizleme: [SKTrainP02OnizlemeDTO]?
    /// Ders sabitleri okunamazsa `nil` (uydurma 0 yok) → çip yok, son risk yok.
    let risk: Risk?
    /// KARAR 14 b: ≥ MIN_N ölçümden sonra; öncesi boş + `olcum` sayacı.
    let kesmeSecenekleri: [KesmeSecenegi]
    let olcum: Olcum
    /// Bu dersteki kişisel süre (`n ≥ gereken` olunca); öncesi `nil`.
    let kisiselSure: SKTrainKisiselSureDTO?

    var id: String { tur.id }
}

// MARK: - Yollar · ustalık · home · ilerleme

/// `YolDtoSemasi`.
struct SKTrainYolDTO: Decodable, Equatable, Identifiable {
    struct Ders: Decodable, Equatable, Identifiable {
        let id: String
        let oyuncuDurumu: SKTrainOyuncuDurumu
    }
    struct Rozet: Decodable, Equatable {
        let id: String
        let kazanildi: Bool
    }

    let id: String
    let ad: String
    let sira: Int
    let dersler: [Ders]
    let kapanis: String
    let biten: Int
    let yayindaki: Int
    let kilitli: Bool
    let kosul: String?
    let rozet: Rozet?
}

/// `UstalikDtoSemasi` — `yayindakiDers == 0` iken bölüm çizilmez (D10).
struct SKTrainUstalikDTO: Decodable, Equatable {
    let acik: Bool
    let kosul: String?
    let yayindakiDers: Int
}

/// `HomeDtoSemasi`.
struct SKTrainHomeDTO: Decodable, Equatable {
    struct Sayaclar: Decodable, Equatable {
        let bitenDers: Int
        let karneOrtalamasi: Double?
        /// Tek seri: `UserMissionProgress.currentStreak` (ikinci sayaç yok, KARAR 60).
        let dailyStreak: Int
    }
    struct Nabiz: Decodable, Equatable {
        let bekleyenKarne: Int
        let acikSinyal: Int
    }

    let bugununDersi: SKTrainDersKartiDTO?
    let yollar: [SKTrainYolDTO]
    let sayaclar: Sayaclar
    let ustalik: SKTrainUstalikDTO
    let nabiz: Nabiz
}

/// `YollarDtoSemasi`.
struct SKTrainYollarDTO: Decodable, Equatable {
    let yollar: [SKTrainYolDTO]
    let ustalik: SKTrainUstalikDTO
}

/// `IlerlemeDtoSemasi`.
struct SKTrainIlerlemeDTO: Decodable, Equatable {
    struct Sefer: Decodable, Equatable, Identifiable {
        let id: String
        let dersId: String
        let durum: SKTrainSeferDurumu
        let bitti: String?
        let karne: [String: SKHamJSON]?
    }
    struct Ders: Decodable, Equatable, Identifiable {
        let dersId: String
        let bitenSefer: Int
        let enIyiKarne: [String: SKHamJSON]?
        let sonOynama: String?
        var id: String { dersId }
    }
    let seferler: [Sefer]
    let dersler: [Ders]
    /// P02 kişisel süre — ≥ 5 ölçümden sonra; öncesi `nil` (KARAR 14).
    let kisiselSure: SKTrainKisiselSureDTO?
}

// MARK: - Gövdeler

/// `POST /sefer/:id/tur` — `karar` kalıbın kendi Zod'uyla doğrulanır (sunucuda).
struct SKTrainTurAcGovdesi: Encodable {
    let kalip: SKTrainKalip
    let karar: [String: SKHamJSON]
}

/// `POST /tur/:id/karar`.
struct SKTrainKararGovdesi: Encodable {
    let karar: [String: SKHamJSON]
}

// MARK: - SKHamJSON · Train ekleri

// Kalıp gövdeleri (`karar`) iç içe nesne taşır (P04 `cizim{a,b,dokunus}`,
// P07 `tahminler{SYM:n}`); aynı ağaç gönderilebilsin diye kodlanır. Eşitlik
// DTO'ların `Equatable`ı için (SwiftUI fark ölçümü).
extension SKHamJSON: Encodable, Equatable {
    func encode(to encoder: Encoder) throws {
        var c = encoder.singleValueContainer()
        switch self {
        case .nesne(let o): try c.encode(o)
        case .dizi(let a): try c.encode(a)
        case .sayi(let n): try c.encode(n)
        case .metin(let s): try c.encode(s)
        case .mantik(let b): try c.encode(b)
        case .yok: try c.encodeNil()
        }
    }

    static func == (a: SKHamJSON, b: SKHamJSON) -> Bool {
        switch (a, b) {
        case (.nesne(let x), .nesne(let y)): return x == y
        case (.dizi(let x), .dizi(let y)): return x == y
        case (.sayi(let x), .sayi(let y)): return x == y
        case (.metin(let x), .metin(let y)): return x == y
        case (.mantik(let x), .mantik(let y)): return x == y
        case (.yok, .yok): return true
        default: return false
        }
    }
}
