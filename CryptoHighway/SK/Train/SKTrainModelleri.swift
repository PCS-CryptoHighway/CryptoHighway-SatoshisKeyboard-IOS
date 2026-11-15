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

/// I-P09c (EXPIRE taslağı Z2): ağdan çözülen her Train sayımı HOŞGÖRÜLÜDÜR — Server'ın bu build'in tanımadığı yeni ham
/// değeri (`SURESI_DOLDU` gibi, Server önce değil iOS önce iner) bütün DTO'yu (sefer, ilerleme, ders listesi) DÜŞÜRMEZ;
/// o alan `.bilinmeyen` olur ve soluk «—» çizilir. `.bilinmeyen` Server'ın değeri değildir: T7/T9 eşlemelerine girmez,
/// `allCases`ta yoktur, istemci onu asla göndermez. Nöbet: `sk_train_hosgoru_guard` (her Decodable Train sayımı).
protocol SKHosgoruluSayim: RawRepresentable, Decodable, Hashable where RawValue == String {
    static var bilinmeyen: Self { get }
}

extension SKHosgoruluSayim {
    init(from decoder: Decoder) throws {
        let ham = try decoder.singleValueContainer().decode(String.self)
        self = Self(rawValue: ham) ?? Self.bilinmeyen
    }
}

/// `TRAIN_KALIPLARI` (`kalip.arayuz.ts`) — sıra Server'ınki.
enum SKTrainKalip: String, Codable, CaseIterable, SKHosgoruluSayim {
    case tpSlTur = "tp-sl-tur"
    case sinyalSeferi = "sinyal-seferi"
    case cagri
    case bolge
    case zamanaYayma = "zamana-yayma"
    case likidite
    case tasfiye
    case rejim
    case ikili
    case sikisma
    case itki
    case kabulRet = "kabul-ret"
    case akis
    /// Bu build'in tanımadığı kalıp (I-P09c): ders kartı çizilir, kalıp yüzeyi iskelet.
    case bilinmeyen = "·bilinmeyen·"

    /// Server'ın kalıpları (T7 sırası); `.bilinmeyen` dışarıda.
    static var allCases: [SKTrainKalip] { [.tpSlTur, .sinyalSeferi, .cagri, .bolge, .zamanaYayma, .likidite, .tasfiye, .rejim, .ikili, .sikisma, .itki, .kabulRet, .akis] }

    /// I-P09c d1 (D1): bu build bu kalıbı oynayabilir mi. Tanınmayan kalıpta START rolündeki her tuş KAPALI —
    /// sunucuda bu build'in oynayamadığı sefer açılmaz (P09 EXPIRE ile 14 gün asılı kalırdı).
    var oynanirMi: Bool { self != .bilinmeyen }

    /// P09 kapanış AÇIK-1: kalıp oyuncuya para (dolum · ücret · net) gösterir mi. P09 `rejim` dolumsuz, ücretsiz (plan §0,
    /// §2 «`SKDefter` çizilmez») — defter kartı ve «$0.00» yok. `switch` kapsamlı: yeni kalıp bu kararı vermeden derlenmez.
    var paraliMi: Bool {
        switch self {
        case .tpSlTur, .sinyalSeferi, .cagri, .bolge, .zamanaYayma, .likidite, .tasfiye: return true
        case .rejim, .bilinmeyen: return false
        // P10 `ikili` (plan P10 §3 I-P10a-0): korelasyon tahmini — dolum, ücret, net yok.
        case .ikili: return false
        // P15 `sikisma` (plan P15 §2 kare 4): dolum · ücret iki bacak · BRÜT → NET (P03 `cagri`nin perp kardeşi).
        case .sikisma: return true
        // P16 `itki` (plan P16 §3 I-P16a-0): dört yol tanıma turu — dolum, ücret, net yok (`netP1x: 0`).
        case .itki: return false
        // P17 `kabul-ret` (plan P17 · I-P17a-0 ad çifti): Server iskeleti her bağda 400, sefer tanımı yok; dolum yok.
        case .kabulRet: return false
        // P18 `akis` (plan P18 · I-P18a-0 ad çifti): Server iskeleti her bağda 400, sefer tanımı yok; dolum yok.
        case .akis: return false
        }
    }
}

/// `DERS_TURLERI` — DERSLER tür kuralı (KARAR → mekanik · ALGI → tanıma · BİLGİ → ⓘ).
enum SKTrainDersTuru: String, Codable, SKHosgoruluSayim {
    case karar = "KARAR"
    case algi = "ALGI"
    case bilgi = "BILGI"
    case bilinmeyen = "·bilinmeyen·"
}

/// `OYUNCU_DERS_DURUMLARI`.
enum SKTrainOyuncuDurumu: String, Codable, SKHosgoruluSayim {
    case bitti, devam, acik, kilitli
    case bilinmeyen = "·bilinmeyen·"
}

enum SKTrainTurDurumu: String, Codable, SKHosgoruluSayim {
    case bekliyor = "BEKLIYOR"
    case acik = "ACIK"
    case kapandi = "KAPANDI"
    case kacirildiGecerli = "KACIRILDI_GECERLI"
    case kacirildiHata = "KACIRILDI_HATA"
    case void = "VOID"
    /// I-P09c · EXPIRE §2.2: uykudaki tur 14. günde sunucuca kapanır (S-P09-4 üretir; o güne dek gelmez).
    case suresiDoldu = "SURESI_DOLDU"
    case bilinmeyen = "·bilinmeyen·"
}

enum SKTrainSeferDurumu: String, Codable, SKHosgoruluSayim {
    case acik = "ACIK"
    case bitti = "BITTI"
    case iflas = "IFLAS"
    case void = "VOID"
    /// I-P09c · EXPIRE §2.3: süresi dolan turun seferi `BITTI` değil `SURESI_DOLDU` (ödül yok, karne yazılır).
    case suresiDoldu = "SURESI_DOLDU"
    /// `BIRAKILDI` (S-P09-5, söz kararsız) buraya düşer — DTO düşmez.
    case bilinmeyen = "·bilinmeyen·"
}

enum SKTrainKapatan: String, Codable, SKHosgoruluSayim {
    case oyuncu = "OYUNCU"
    case sunucu = "SUNUCU"
    case bilinmeyen = "·bilinmeyen·"
}

enum SKTrainDolumYonu: String, Codable, SKHosgoruluSayim {
    case alis = "BUY"
    case satis = "SELL"
    case bilinmeyen = "·bilinmeyen·"
}

enum SKTrainSinyalYonu: String, Codable, SKHosgoruluSayim {
    case long = "LONG"
    case short = "SHORT"
    case bilinmeyen = "·bilinmeyen·"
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

/// P07 kapanış K1: tur başına süren kalıbın (likidite) kart süresi — bir turun yaklaşık dakikası (pilot P07 kare 1
/// «ONE ROUND ~1 MIN», Server `DersKartiDtoSemasi.turSuresi` · `kartTurSuresi`). Doluysa `sure` nil; anahtar
/// `sk.train.kart.birTur` (`%@` = `yaklasikDk`).
struct SKTrainTurSuresiDTO: Decodable, Equatable {
    let yaklasikDk: Int
}

/// P06 kapanış Z1: parçalı alım kalıbının kart süresi — varsayılan plan `parca` × `aralik` (ders sabitleri `CFG_N` ·
/// `CFG_IV`, Server `DersKartiDtoSemasi.yayma`). Doluysa `sure` nil (ikisi birlikte gelmez). `aralik` ∈ 1m · 1h · 4h · 1d
/// = `sk.train.kart.yayma.<aralik>` anahtarı.
struct SKTrainYaymaDTO: Decodable, Equatable {
    let parca: Int
    let aralik: String
}

/// S-P14-2c (P14-PLAN d1 K7): `zamana-yayma` P14 kipinin kart süresi — varsayılan plan `sayi` adım × `aralik` (`CFG_N` ·
/// `CFG_IV`, Server `DersKartiDtoSemasi.adim`). P06'nın «SLICE» sözü P14'te yanlış olurdu (hızlı plan her adımda almaz) →
/// `sk.train.kart.adim.<aralik>` («30 DAYS · 1 STEP A DAY»). P14'te `yayma` nil; doluysa `sure` nil. `aralik` ∈ 1m · 1h · 1d.
struct SKTrainAdimDTO: Decodable, Equatable {
    let sayi: Int
    let aralik: String
}

/// S-P16-M (P16-PLAN d1 E1): P16 kart satırı — sefer = `sayi` itki çağrısı (`ROUND`), `sembol` coin sayısı, `aralik` mum
/// (Server `DersKartiDtoSemasi.itki`, pilot kare 1 «6 İTKİ · 3 COIN · 15DK»). Kalıp kancası yoksa ya da sabit bozuksa `nil`;
/// çizimi P16 diliminde.
struct SKTrainItkiDTO: Decodable, Equatable {
    let sayi: Int
    let sembol: Int
    let aralik: String
}

/// S-P09-1 · §4 S4: P09 kart satırı — `sayi` okuma (ders `MAXO`) · `pencereSaat` (`WIN`×`IVMS`, sunucunun kart kancası).
/// Canlı sayaçlar kartta değil, `SKTrainRejimGorunurDurumu.sayac`ta (kart her ders için statik).
struct SKTrainOkumaDTO: Decodable, Equatable {
    let sayi: Int
    let pencereSaat: Int
}

/// S-P04k (Onay 218 · KUYRUK P09 K8): bölge kalıbının kart satırı — `aralik` mum (ders `IV`) · `enCok` bölge (ders `MAXZ`,
/// sunucunun kart kancası). Doluysa `sure` nil; «1 ROUND» basılmaz (P04'te tur = sefer).
struct SKTrainBolgeKartDTO: Decodable, Equatable {
    let aralik: String
    let enCok: Int
}

/// S-P10-1 · §4 S5: P10 kart satırı — `sayi` ölçülen tahmin (ders `ROUND`, sunucunun kart kancası `kartTahmin`).
/// Canlı sayaçlar kartta değil, `SKTrainIkiliGorunurDurumu.sayac`ta.
struct SKTrainTahminDTO: Decodable, Equatable {
    let sayi: Int
}

/// S-P11-1 · P11-PLAN §4 S5: tp-sl-tur mum seçen dersin kart satırı (P11: sefer = `tur` kapanan tur, her tur oyuncunun
/// seçtiği mumla) → `sk.train.kart.mumSecimi` (çoğul `tur`da). Doluysa «10 × 15M» basılmaz (`sure` P11'de yanlış söz).
struct SKTrainMumSecimiDTO: Decodable, Equatable {
    let tur: Int
    let araliklar: [String]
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
    let yayma: SKTrainYaymaDTO?
    /// S-P14-2c: P14 adım satırı (`{sayi, aralik}`); P14 dışında ve eski Server'da `nil`.
    let adim: SKTrainAdimDTO?
    /// S-P16-M: P16 itki satırı (`{sayi, sembol, aralik}`); P16 dışında ve eski Server'da `nil`.
    let itki: SKTrainItkiDTO?
    let turSuresi: SKTrainTurSuresiDTO?
    /// S-P08 · §4 S2: sefer bir koşulla biter (P08 `pozisyon`: canlı açılmış ve açıkken kaldıracı değişmiş pozisyon
    /// kapanınca, KARAR 39) → `sk.train.kart.bitis.<bitis>`. Bu kalıplar dışında `nil`.
    let bitis: String?
    /// S-P09-1 · §4 S4: okuma kalıbının kart satırı (P09 `rejim`: sefer = `sayi` okuma, her biri kilitten ~`pencereSaat`
    /// sa sonra puanlanır) → `sk.train.kart.okuma` (çoğul `sayi`da). Doluysa `sure` nil; öteki kalıplarda `nil`.
    let okuma: SKTrainOkumaDTO?
    let bolge: SKTrainBolgeKartDTO?
    /// S-P10-1 · §4 S5: tahmin kalıbının kart satırı (P10 `ikili`: sefer = `sayi` ölçülen tahmin, günlük kapanışlar) →
    /// `sk.train.kart.tahmin` (çoğul `sayi`da). Doluysa `sure` nil; öteki kalıplarda `nil`.
    let tahmin: SKTrainTahminDTO?
    /// S-P11-1 · §4 S5: mum seçen tp-sl-tur dersinin kart satırı (P11 `{tur, araliklar}`); öteki derslerde `nil`.
    let mumSecimi: SKTrainMumSecimiDTO?
    /// S-P12-3: dersin sonucu kartın dışında da okunuyorsa o yer (Server `'ilerleme'` | null, opsiyonel) → kartın «MIRROR IN ·
    /// TRAIN › PROGRESS» satırı (`sk.train.kart.aynaYeri` + `.deger`). Ham dize: tanınmayan değer satır çizdirmez ama kartın
    /// çözümünü düşürmez (eski build toleransı, Server notu); öteki derslerde ve eski Server'da `nil`.
    let aynaYeri: String?
    /// X20 · S-P15-K: P15 kartının CANLI akış kapsam satırı (Server `KartAkisKapsamSemasi`, opsiyonel). Alan yok ya da null →
    /// satır YOK (P15 dışı ders, eski Server); `olcum` null → satır var, okunamadı «—»; `olcum` dolu → `tam` ise
    /// `sk.train.p15.kapsam.tam`, değilse `.kismi`. Satırın varlığına kalıp adından DEĞİL bu alandan karar verilir (KARAR 61).
    let akisKapsam: SKTrainKartAkisKapsami?
    /// S-P18-1 · I-P18a-1: P18 kart satırı (`{sayi, sembolSayisi, aralik}`, opsiyonel); P18 dışında ve eski Server'da `nil`.
    let akis: SKTrainAkisKartDTO?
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
    /// R3 (g) · KARAR 146 · Server 542: P05 bekleme ölçeri (yalnız açık P05 seferinde; öteki ders,
    /// biten sefer ya da taze fiyat yok → `nil` = OFFLINE). Sayılar algılayıcının; istemci hesaplamaz.
    let p05Olcer: [SKTrainP05OlcerSatiri]?
    /// R3 (g) · KARAR 146 · Server 542: P03 izleme ızgarası (sembol başına aralık · uzaklık · hal). Aynı `nil` kuralı.
    let p03Izleme: [SKTrainP03IzlemeSatiri]?
    /// S-P15-1 · I-P15a-1: P15 sıkışma nöbeti (aralıklar + son zorunlu emirler + bu mum + açık çağrının canlı rozeti).
    /// Aynı `nil` kuralı (yalnız açık P15 seferi; taze perp fiyatı ya da aralık yoksa OFFLINE).
    let p15Izleme: SKTrainP15Izleme?
    /// S-P16-1 · I-P16a-1: P16 itki nöbeti (sembol başına aralık birimi · fiyat · ort. hacim · bu mum · son itkiler ≤ 3).
    /// Aynı `nil` kuralı (yalnız açık P16 seferi; taze mum yoksa OFFLINE).
    let p16Izleme: [SKTrainP16IzlemeSatiri]?
    /// S-P18-1 · I-P18a-1: P18 fark nöbeti (sembol başına 1m mumlar · şerit · oluşan dakika · ATR · gizlilikli hükümler ≤ 5).
    /// Aynı `nil` kuralı (yalnız açık P18 seferi; taze veri yoksa OFFLINE).
    let p18Izleme: [SKTrainP18IzlemeSatiri]?
    let odul: SKTrainOdulDTO?
}

extension SKTrainSeferDTO {
    /// X281: aynı sefer, yalnız tur listesi farklı (basışın açtığı tur `GET /sefer`ten önce eklenir,
    /// `SKDersOynaticiDurumu.acilanTuruYaz`). Üye kurucusu: sefere alan eklenince derleyici burayı ister.
    func turlarla(_ yeniTurlar: [SKTrainTurDTO]) -> SKTrainSeferDTO {
        SKTrainSeferDTO(id: id, dersId: dersId, durum: durum, baslangicP1x: baslangicP1x, bakiyeP1x: bakiyeP1x,
                        hedefTur: hedefTur, bitenTur: bitenTur, acildi: acildi, bitti: bitti, turlar: yeniTurlar,
                        karne: karne, araKarne: araKarne, siradakiTur: siradakiTur, p05Olcer: p05Olcer,
                        p03Izleme: p03Izleme, p15Izleme: p15Izleme, p16Izleme: p16Izleme, p18Izleme: p18Izleme, odul: odul)
    }
}

/// `P05OlcerSatiriSemasi` (Server 542 `kalip/tp-sl-tur.ts`) — tip ve çözüm; çizim 546'da.
struct SKTrainP05OlcerSatiri: Decodable, Equatable {
    let sembol: String
    let hareketAtr: Double
    let oran: Double
    let yon: SKTrainSinyalYonu
    let esikteMi: Bool
    let ust: Bool
}

/// `P03_IZLEME_HALLERI` (pilot sekmesi: — · BREAK · SCORING · OUTSIDE).
enum SKTrainP03IzlemeHali: String, Decodable, SKHosgoruluSayim {
    case izliyor, kirilim, puanlaniyor, disarida
    case bilinmeyen = "·bilinmeyen·"
}

/// `P03IzlemeSatiriSemasi` (Server 542 `kalip/cagri.ts`) — tip ve çözüm; çizim 549'da.
struct SKTrainP03IzlemeSatiri: Decodable, Equatable {
    /// `p03Uzaklik` — fiyatın aralık kenarına uzaklığı (yüzde + fiyat birimi).
    struct Uzaklik: Decodable, Equatable {
        let yuzde: Double
        let fiyat: Double
    }

    let sembol: String
    let ust: Double
    let alt: Double
    let fiyat: Double
    let yukariUzaklik: Uzaklik
    let asagiUzaklik: Uzaklik
    let hal: SKTrainP03IzlemeHali
    /// 1 yukarı · -1 aşağı; dışarıda değilse `nil`.
    let disariYon: Int?
    let puanlanan: Int?
    let puanMumu: Int
    let olayMumuMs: Int?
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
/// PUANLANIYOR · held TUTTU · broken KIRILDI · flat TEPKİSİZ · expired SINANMADI · void VOID ·
/// VERİ YOK (Blok 536-i · Server KARAR 140: yalnız kaydı alınamayan dakikaya uzanan bölge; `resT`
/// o dakikanın sonu). Bilinmeyen kod bölgeyi düşürür — yeni kod Server'la birlikte buraya girer.
enum SKTrainBolgeDurumu: String, Equatable, CaseIterable {
    case wait, eval, held, broken, flat, expired, void

    /// Sunucu hâlâ izliyor mu (pilot `isAct`: wait · eval) — kodun okunuşu, sayım değil.
    var aktif: Bool { self == .wait || self == .eval }

    /// Durumun sözü — (anahtar, EN varsayılanı); kart rozeti ve karne satırı aynı tablodan. Rolü
    /// `SKBolgeSunum.swift`te (rol tablolarının yanında; bu dosya tek başına derlenir, T10).
    var metinAnahtari: (String, String) {
        switch self {
        case .wait: return ("sk.train.durum.bekliyor", "WAITING")
        case .eval: return ("sk.train.p04.durum.eval", "SCORING")
        case .held: return ("sk.train.p03.tuttu", "HELD")
        case .broken: return ("sk.train.p04.durum.broken", "BROKEN")
        case .flat: return ("sk.train.p04.durum.flat", "NO REACTION")
        case .expired: return ("sk.train.p04.durum.expired", "NOT TESTED")
        case .void: return ("sk.train.p04.durum.void", "VOID · NO DATA")
        }
    }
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
        /// Blok 533 «değme anı» (sunucunun kaydı): kilit/değme fiyatı, kilit ATR'si, boy ve
        /// uzaklık ATR katı, kenardan en iyi uzaklaşma ($ · ATR; değmediyse null).
        let lockP: Double
        let touchP: Double?
        let atr: Double
        let wAtr: Double
        let dAtr: Double
        let best: Double?
        let bestAtr: Double?
        /// TUTTU eşiği (kenar ± AWAY×ATR) · KIRILDI kapanışı — sunucunun fiyatı, istemci eklemez.
        let tutmaEsigi: Double
        let kirilmaKapanisi: Double
        let puanMumu: Int
        /// Bekleyen bölgede canlı fiyata uzaklık; taze fiyat yoksa ya da beklemiyorsa `nil` (OFFLINE «—»).
        let uzaklik: Uzaklik?
        /// Bölgenin olay cümlesi: sonuçlanan bölgede ders şablonu (tuttu · kirildi · tepkisiz · sinanmadi);
        /// KARAR 140 puanlanan bölgede `train:p04.olay.degdi`, VOID bölgede `train:p04.olay.void` (i18n
        /// kataloğu, `SKCumleSatiri.katalogAnahtari`); bekleyende `nil`.
        let olay: SKCumleSatiri?

        struct Uzaklik: Equatable {
            let fiyat: Double
            let atr: Double
        }

        init?(_ h: SKHamJSON) {
            guard case .metin(let id) = h["id"], let n = h["n"].sayi, let round = h["round"].sayi,
                  let y0 = h["y0"].sayi, let y1 = h["y1"].sayi,
                  case .metin(let s) = h["side"], let side = SKTrainBolgeTarafi(rawValue: s),
                  case .metin(let d) = h["st"], let st = SKTrainBolgeDurumu(rawValue: d),
                  let turns = h["turns"].sayi, let lockT = h["lockT"].sayi,
                  let lockP = h["lockP"].sayi, let atr = h["atr"].sayi, let wAtr = h["wAtr"].sayi,
                  let dAtr = h["dAtr"].sayi, let tutma = h["tutmaEsigi"].sayi,
                  let kirilma = h["kirilmaKapanisi"].sayi, let puanMumu = h["puanMumu"].sayi else { return nil }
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
            self.lockP = lockP
            touchP = h["touchP"].sayi
            self.atr = atr
            self.wAtr = wAtr
            self.dAtr = dAtr
            best = h["best"].sayi
            bestAtr = h["bestAtr"].sayi
            tutmaEsigi = tutma
            kirilmaKapanisi = kirilma
            self.puanMumu = Int(puanMumu)
            if let f = h["uzaklik"]["fiyat"].sayi, let a = h["uzaklik"]["atr"].sayi {
                uzaklik = Uzaklik(fiyat: f, atr: a)
            } else {
                uzaklik = nil
            }
            olay = SKCumleSatiri(h["olay"])
        }
    }

    let bolgeler: [Bolge]
    let turYeri: SKTrainTurYeri?
    /// Son TAZE fiyat (Server `canli`); taze değilse `nil` = OFFLINE.
    let canli: SKTrainCanliFiyat?

    init?(_ h: [String: SKHamJSON]?) {
        guard let h, case .dizi(let dizi)? = h["bolgeler"] else { return nil }
        bolgeler = dizi.compactMap(Bolge.init)
        turYeri = SKTrainTurYeri(h["turYeri"])
        canli = SKTrainCanliFiyat(h["canli"])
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
    /// Blok 533 · P05 izi: hareketin başı (START) · işaret (FLAG) · karar (işarette null). P01 `nil`.
    let iz: Iz?
    /// Blok 533 · açık pozisyonun kilitli planı (yalnız `pozisyon`).
    let plan: Plan?
    /// Blok 533 · son taze fiyatla CANLI hâl; fiyat taze değilse `nil` = OFFLINE «—».
    let canli: Canli?
    /// S-P11-1: turun mumu (P11 `iv` ∈ `IVLER`; grafik ve bilet bundan) — P01/P05 `nil`.
    let iv: String?
    /// S-P11-1: biletin ÜCRET ÷ R'si (`fSl ÷ RISK`, 0…1; sunucunun sayısı, KARAR 61) — P01/P05 `nil`.
    let ucretOrani: Double?
    /// S-P12-1: ŞİMDİ KAPAT isteğinin anı (ms; Server kendi saatiyle yazar). Dolu ∧ tur açık → ara hâl
    /// «CLOSING / KAPANIYOR». İstek yok → `nil`; P01 · P05 · P11 her zaman `nil`.
    let kapatIstegiMs: Int?
    /// X56 (Server 02c05f58): kapanan ya da VOID turun olay cümlesi (`train:p01.olay.*` · `train:p11.olay.*`; P04
    /// `bolgeler[].olay` rolü). Sunucu turun `sonuc`undan kurar; açık turda ve P05 · P12'de `nil`. Tost `SKTpSlOlay`.
    let olay: SKCumleSatiri?

    struct Iz: Equatable {
        let originT: Double
        let origin: Double
        let flagT: Double
        let flagP: Double
        let decT: Double?
        let decP: Double?
        /// Denetim 546 D1 · Server 542-c: hareketin şimdiye dek en iyi (tepe) fiyatı — izin ölçeği; yoksa `nil`.
        let enIyiP: Double?

        init?(_ h: SKHamJSON) {
            guard let a = h["originT"].sayi, let b = h["origin"].sayi,
                  let c = h["flagT"].sayi, let d = h["flagP"].sayi else { return nil }
            originT = a; origin = b; flagT = c; flagP = d
            decT = h["decT"].sayi
            decP = h["decP"].sayi
            enIyiP = h["enIyiP"].sayi
        }
    }

    struct Plan: Equatable {
        let hedefNetP1x: Int
        let stopNetP1x: Int
        let rrBrut: Double
        let rrNet: Double?
        let basaBas: SKTrainBasaBas

        init?(_ h: SKHamJSON) {
            guard let hd = h["hedefNetP1x"].sayi, let st = h["stopNetP1x"].sayi, let rr = h["rrBrut"].sayi,
                  let bb = SKTrainBasaBas(h["basaBas"]) else { return nil }
            hedefNetP1x = Int(hd); stopNetP1x = Int(st); rrBrut = rr
            rrNet = h["rrNet"].sayi
            basaBas = bb
        }
    }

    struct Canli: Equatable {
        let fiyat: Double
        let zamanMs: Double
        let acik: SKTrainAcikSonuc?
        let simdiGirersen: SimdiGirersen?
        let birakSonrasiAtr: Double?

        /// P05 ENTRY DELAY: karar şimdi verilseydi (sunucunun `p05Kaydi` ölçüsü).
        struct SimdiGirersen: Equatable {
            let delayS: Double
            let delayC: Int
            let pastATR: Double
            let stopATR: Double
            let chase: Bool
            let pct: Double?
            let stopIsaretteAtr: Double
            let riskP1x: Int
            let ucretP1x: Int

            init?(_ h: SKHamJSON) {
                guard let s = h["delayS"].sayi, let c = h["delayC"].sayi, let p = h["pastATR"].sayi,
                      let st = h["stopATR"].sayi, case .mantik(let ch) = h["chase"],
                      let si = h["stopIsaretteAtr"].sayi, let r = h["riskP1x"].sayi, let u = h["ucretP1x"].sayi
                else { return nil }
                delayS = s; delayC = Int(c); pastATR = p; stopATR = st; chase = ch
                pct = h["pct"].sayi
                stopIsaretteAtr = si; riskP1x = Int(r); ucretP1x = Int(u)
            }
        }

        init?(_ h: SKHamJSON) {
            guard let f = h["fiyat"].sayi, let z = h["zamanMs"].sayi else { return nil }
            fiyat = f; zamanMs = z
            acik = SKTrainAcikSonuc(h["acik"])
            simdiGirersen = SimdiGirersen(h["simdiGirersen"])
            birakSonrasiAtr = h["birakSonrasiAtr"].sayi
        }
    }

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
        iz = h["iz"].flatMap(Iz.init)
        plan = h["plan"].flatMap(Plan.init)
        canli = h["canli"].flatMap(Canli.init)
        if case .metin(let v)? = h["iv"] { iv = v } else { iv = nil }
        ucretOrani = h["ucretOrani"]?.sayi
        kapatIstegiMs = h["kapatIstegiMs"]?.sayi.map { Int($0) }
        olay = h["olay"].flatMap(SKCumleSatiri.init)
    }
}

// MARK: - Öğretmen cümlesi · Blok 533

/// `CumleSatiriSemasi` — `anahtar` + `degerler {ad: {tur, deger, ondalik}}`. Biçim/şablon
/// doldurma görünümde (`SKKarne.swift` › `SKCumleSatiri.metin`); burada yalnız çözüm.
struct SKCumleSatiri: Equatable {
    struct Deger: Equatable {
        let tur: String
        let deger: SKHamJSON
        let ondalik: Int
        /// S-P07: değerin önüne aynen yazılan sınır işareti (`<` · `>` · `≥`; Server `CUMLE_SINIRLARI`); yoksa `nil`.
        var sinir: String? = nil
        /// X63: değerin önüne çizilen ad (`train:` i18n anahtarı; Server `CumleDegeri.onEtiket`); yoksa `nil`.
        var onEtiket: String? = nil
    }

    let anahtar: String
    let degerler: [String: Deger]

    init?(_ ham: SKHamJSON) {
        guard case .nesne(let o) = ham, case .metin(let a)? = o["anahtar"] else { return nil }
        var d: [String: Deger] = [:]
        if case .nesne(let dd)? = o["degerler"] {
            for (ad, v) in dd {
                guard case .nesne(let n) = v, case .metin(let tur)? = n["tur"] else { return nil }
                var sinir: String?
                if case .metin(let s)? = n["sinir"] { sinir = s }
                var onEtiket: String?
                if case .metin(let e)? = n["onEtiket"] { onEtiket = e }
                d[ad] = Deger(tur: tur, deger: n["deger"] ?? .yok, ondalik: Int(n["ondalik"]?.sayi ?? 0), sinir: sinir,
                              onEtiket: onEtiket)
            }
        }
        anahtar = a
        degerler = d
    }

    /// Katalog öneki (Server `CumleSatiriSemasi`, Blok 536 · KARAR 140): `train:` ile başlayan anahtar
    /// dersin `sonucCumleleri` şablonu DEĞİL, i18n kataloğudur (`train.json` → ayna `sk.train.*`).
    static let katalogOneki = "train:"

    /// `train:p04.olay.void` → `sk.train.p04.olay.void`; ders şablonu anahtarında `nil`.
    var katalogAnahtari: String? {
        guard anahtar.hasPrefix(Self.katalogOneki) else { return nil }
        return "sk.train." + anahtar.dropFirst(Self.katalogOneki.count)
    }

    /// Katalog cümlesinin değerleri belirteç sırasıyla (`{{p1}}` → `%1$@` …; ayna `{{pN}}` ↔ özgün
    /// belirteç). Adlar kesintisiz `p1…pN` değilse `nil` — değer yanlış yere basılmaz, satır çizilmez.
    var siraliDegerler: [Deger]? {
        let sirali = (0..<degerler.count).compactMap { degerler["p\($0 + 1)"] }
        return sirali.count == degerler.count ? sirali : nil
    }
}

// MARK: - Canlı ortak parçalar · Blok 533

/// `canli {fiyat, zamanMs}` — son taze fiyat; yoksa `nil` (OFFLINE).
struct SKTrainCanliFiyat: Equatable {
    let fiyat: Double
    let zamanMs: Double

    init?(_ h: SKHamJSON?) {
        guard let f = h?["fiyat"].sayi, let z = h?["zamanMs"].sayi else { return nil }
        fiyat = f
        zamanMs = z
    }
}

/// Açık pozisyonun canlı brüt · ücret · net (P1X, sunucunun kapanış formülü); P05'te `R`.
struct SKTrainAcikSonuc: Equatable {
    let brutP1x: Int
    let ucretP1x: Int
    let netP1x: Int
    let R: Double?

    init?(_ h: SKHamJSON) {
        guard let b = h["brutP1x"].sayi, let u = h["ucretP1x"].sayi, let n = h["netP1x"].sayi else { return nil }
        brutP1x = Int(b); ucretP1x = Int(u); netP1x = Int(n)
        R = h["R"].sayi
    }
}

/// Başa baş hareketi: `d` $ · `p` % · `x` ATR katı (ATR yoksa `nil`).
struct SKTrainBasaBas: Equatable {
    let d: Double
    let p: Double
    let x: Double?

    init?(_ h: SKHamJSON) {
        guard let d = h["d"].sayi, let p = h["p"].sayi else { return nil }
        self.d = d; self.p = p
        x = h["x"].sayi
    }
}

// MARK: - sinyal-seferi (P02) görünür durum · Blok 533

/// `P02GorunurDurumSemasi` — `TurDto.gorunurDurum`, kalıp `sinyal-seferi`. Teklifte `giris`
/// null ve `pencereBitisMs` dolu; girişte `giris` (stop · hedef · süre sonu · boyut · risk)
/// dolu. `canli` = son taze fiyatla açık brüt/ücret/net; taze değilse ya da girilmediyse `nil`.
struct SKTrainP02GorunurDurumu: Equatable {
    struct Giris: Equatable {
        let fiyat: Double
        let sl: Double
        let tp: Double
        let adet: Double
        let atr: Double
        let riskYuzde: Double
        let riskP1x: Int
        let girisMs: Double
        let bitisMs: Double

        init?(_ h: SKHamJSON) {
            guard let f = h["fiyat"].sayi, let sl = h["sl"].sayi, let tp = h["tp"].sayi, let a = h["adet"].sayi,
                  let atr = h["atr"].sayi, let ry = h["riskYuzde"].sayi, let rp = h["riskP1x"].sayi,
                  let g = h["girisMs"].sayi, let b = h["bitisMs"].sayi else { return nil }
            fiyat = f; self.sl = sl; self.tp = tp; adet = a; self.atr = atr
            riskYuzde = ry; riskP1x = Int(rp); girisMs = g; bitisMs = b
        }
    }

    struct Canli: Equatable {
        let fiyat: Double
        let zamanMs: Double
        let acik: SKTrainAcikSonuc

        init?(_ h: SKHamJSON) {
            guard let f = h["fiyat"].sayi, let z = h["zamanMs"].sayi, let a = SKTrainAcikSonuc(h["acik"]) else { return nil }
            fiyat = f; zamanMs = z; acik = a
        }
    }

    let yon: SKTrainSinyalYonu
    let pencereBitisMs: Double?
    let giris: Giris?
    let canli: Canli?

    init?(_ h: [String: SKHamJSON]?) {
        guard let h, case .metin(let y)? = h["yon"], let yon = SKTrainSinyalYonu(rawValue: y) else { return nil }
        self.yon = yon
        pencereBitisMs = h["pencereBitisMs"]?.sayi
        giris = h["giris"].flatMap(Giris.init)
        canli = h["canli"].flatMap(Canli.init)
    }
}

/// `P01OnizlemeDtoSemasi` (`GET /sefer/:id/onizleme`) — tur açılmadan P01 kararının
/// sunucu sayıları. `canli` ya da `atr` null → `plan` ve `secenekler` null (dürüst
/// OFFLINE satırı; istemci fiyat uydurmaz). `secenekler` kaydırıcının her adımının
/// çizgi fiyatı: −/+ basışında istek atılmaz, çizgi buradan seçilir.
/// `ZamanaYaymaGorunurDurumSemasi` (S-P06) — `TurDto.gorunurDurum`, kalıp zamana-yayma (pilot kare 3). Sayılar sunucunun
/// (`zamanaYaymaAnlik`, canlı fiyatıyla); istemci hesaplamaz (KARAR 61). Canlı fiyat yoksa ya da tur bittiyse `canli`,
/// `deger`/`net` ve `fark` `nil` (iskelet aynı). `siradakiParcaMs` hepsi alınınca `nil`. Çözülemezse `nil` (uydurma yok).
struct SKTrainZamanaYaymaGorunurDurumu: Equatable {
    struct Plan: Equatable {
        let sembol: String
        let tutar: Int
        let parca: Int
        let aralik: String
        let secim: String
    }
    struct Satir: Equatable {
        let ort: Double
        let adet: Double
        let nakit: Double
        let ucret: Double
        let deger: Double?
        let net: Double?
        let enKotu: Double
    }
    struct ParcaAni: Equatable {
        let zamanMs: Double
        let fiyat: Double
        let usd: Double
        let adet: Double
    }
    struct Grafik: Equatable {
        let aralik: String
        let baslangicMs: Double
    }
    struct Canli: Equatable {
        let fiyat: Double
        let zamanMs: Double
    }

    let plan: Plan
    let parca: Int
    let toplamParca: Int
    let baslangicMs: Double
    let planBitisMs: Double
    /// S-P06 d2: turun gerçek kapanış anı — açıkken `nil`, sunucu kapatınca dolar.
    let turBitisMs: Double?
    let siradakiParcaMs: Double?
    let dip: Double
    let tepe: Double
    let planlar: [String: Satir]
    let dolumlar: [String: [ParcaAni]]
    let fark: Double?
    let grafik: Grafik
    let canli: Canli?

    init?(_ g: [String: SKHamJSON]?) {
        guard let g, case .nesne(let p) = g["plan"] ?? .yok,
              case .metin(let sembol) = p["sembol"] ?? .yok, let tutar = p["tutar"]?.sayi, let pn = p["parca"]?.sayi,
              case .metin(let aralik) = p["aralik"] ?? .yok, case .metin(let secim) = p["secim"] ?? .yok,
              let parca = g["parca"]?.sayi, let toplam = g["toplamParca"]?.sayi,
              let bas = g["baslangicMs"]?.sayi, let bitis = g["planBitisMs"]?.sayi,
              let dip = g["dip"]?.sayi, let tepe = g["tepe"]?.sayi,
              case .nesne(let pl) = g["planlar"] ?? .yok, case .nesne(let dl) = g["dolumlar"] ?? .yok,
              case .nesne(let gr) = g["grafik"] ?? .yok, case .metin(let gAralik) = gr["aralik"] ?? .yok,
              let gBas = gr["baslangicMs"]?.sayi else { return nil }
        var satirlar: [String: Satir] = [:]
        var anlar: [String: [ParcaAni]] = [:]
        for ad in ["now", "spread"] {
            guard case .nesne(let o) = pl[ad] ?? .yok, let ort = o["ort"]?.sayi, let adet = o["adet"]?.sayi,
                  let nakit = o["nakit"]?.sayi, let ucret = o["ucret"]?.sayi, let enKotu = o["enKotu"]?.sayi,
                  case .dizi(let d) = dl[ad] ?? .yok else { return nil }
            satirlar[ad] = Satir(ort: ort, adet: adet, nakit: nakit, ucret: ucret, deger: o["deger"]?.sayi,
                                 net: o["net"]?.sayi, enKotu: enKotu)
            var a: [ParcaAni] = []
            for x in d {
                guard case .nesne(let n) = x, let z = n["zamanMs"]?.sayi, let f = n["fiyat"]?.sayi,
                      let u = n["usd"]?.sayi, let q = n["adet"]?.sayi else { return nil }
                a.append(ParcaAni(zamanMs: z, fiyat: f, usd: u, adet: q))
            }
            anlar[ad] = a
        }
        self.plan = Plan(sembol: sembol, tutar: Int(tutar), parca: Int(pn), aralik: aralik, secim: secim)
        self.parca = Int(parca)
        self.toplamParca = Int(toplam)
        baslangicMs = bas
        planBitisMs = bitis
        turBitisMs = g["turBitisMs"]?.sayi
        siradakiParcaMs = g["siradakiParcaMs"]?.sayi
        self.dip = dip
        self.tepe = tepe
        planlar = satirlar
        dolumlar = anlar
        fark = g["fark"]?.sayi
        grafik = Grafik(aralik: gAralik, baslangicMs: gBas)
        if case .nesne(let c) = g["canli"] ?? .yok, let f = c["fiyat"]?.sayi, let z = c["zamanMs"]?.sayi {
            canli = Canli(fiyat: f, zamanMs: z)
        } else {
            canli = nil
        }
    }
}

/// `ZamanaYaymaOnizlemeDtoSemasi` (S-P06) — zamana-yayma kurulum özeti; tutar/ücret kalıbın dolum kuralıyla
/// sunucuda. `canli[sembol] == nil` = bayat/yok → OFFLINE, START kilitli.
struct SKTrainZamanaYaymaOnizlemeDTO: Decodable, Equatable {
    struct Plan: Decodable, Equatable {
        let sembol: String
        let tutar: Int
        let parca: Int
        let aralik: String
    }
    struct Secenekler: Decodable, Equatable {
        let semboller: [String]
        let tutarlar: [Int]
        let parcalar: [Int]
        let araliklar: [String]
    }
    struct Ucret: Decodable, Equatable {
        let now: Double
        let spread: Double
    }
    struct Canli: Decodable, Equatable {
        let fiyat: Double
        let zamanMs: Int
    }
    let kalip: String
    let plan: Plan
    let varsayilan: Plan
    let secenekler: Secenekler
    let hepsiSimdiUsd: Double
    let parcaUsd: Double
    let ucret: Ucret
    let ucretOrani: Double
    let aralikMs: Int
    let bitisMs: Int
    let canli: [String: Canli?]
}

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
        /// Blok 533: iki olası çıkışın ücret toplamı (giriş + çıkış dolumu) ve başa baş hareketi.
        let ucretTpP1x: Int
        let ucretSlP1x: Int
        let basaBas: BasaBas
    }
    struct BasaBas: Decodable, Equatable {
        let d: Double
        let p: Double
        let x: Double?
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

/// `P11OnizlemeDtoSemasi` (S-P11-1 · `GET /sefer/:id/onizleme?iv=&slAtr=`) — P11 «Fees inside R»: tur açılmadan seçili
/// mumun ATR'si · plan (P01 alanları + `ucretOrani`) · NET TP İÇİN STOP ≥ eşiği (`p11Esik`, pilot `minStop`) ·
/// «Aynı ücret, başka stop'lar» satırları (iki aralığın ATR'siyle). Canlı ya da ATR yoksa ilgili alan `nil` (dürüst «—»,
/// 409 değil). TP oyuncudan gelmez (`TP_KAT × slAtr`); `secenekler` yalnız stop adımlarının çizgi fiyatı. İstemci
/// bölme/çarpma yapmaz (KARAR 61); ÜCRET ÷ R çubuğunun genişliği `ucretOrani`nın kendisidir.
struct SKTrainP11OnizlemeDTO: Decodable, Equatable {
    struct Plan: Decodable, Equatable {
        let giris: Double
        let tp: Double
        let sl: Double
        let adet: Double
        let hedefNetP1x: Int
        let stopNetP1x: Int
        let rrBrut: Double
        let rrNet: Double
        let ucretTpP1x: Int
        let ucretSlP1x: Int
        /// P01 alanı aynen taşınır; P11 bileti BREAK-EVEN MOVE satırını ÇİZMEZ (P11-PLAN §6 Y1, eşik `esik`).
        let basaBas: SKTrainP01OnizlemeDTO.BasaBas
        /// ÜCRET ÷ R (`fSl ÷ RISK`, 0…1).
        let ucretOrani: Double
    }
    /// NET TP İÇİN STOP ≥ — `d` $ · `p` % · `x` × ATR (ATR yoksa `nil`).
    struct Esik: Decodable, Equatable {
        let d: Double
        let p: Double
        let x: Double?
    }
    /// «Aynı ücret, başka stop'lar» satırı (ders sabiti `AYNI_UCRET` sırasıyla).
    struct AyniUcret: Decodable, Equatable {
        let iv: String
        let slAtr: Double
        let stopYuzde: Double
        let ucretOrani: Double
        let hedefNetP1x: Int
    }
    struct Secenekler: Decodable, Equatable {
        let sl: [SKTrainP01OnizlemeDTO.FiyatKati]
    }

    let ders: String
    let sembol: String
    let iv: String
    let slAtr: Double
    let kaydirici: SKTrainP01OnizlemeDTO.Kaydirici
    let canli: SKTrainP01OnizlemeDTO.Canli?
    let atr: SKTrainP01OnizlemeDTO.Atr?
    let plan: Plan?
    let esik: Esik?
    let ayniUcret: [AyniUcret]?
    let secenekler: Secenekler?
}

/// P11 isteklerinin TEK kurucusu (P10 `SKTrainIkiliIstek` emsali; sözleşme probu bunu Server Zod'una karşı sınar):
/// önizleme sorgusu `iv` + `slAtr`, tur kararı `{iv, slAtr}` — `tpAtr` YOK (Server `.strict()`: TP = `TP_KAT × slAtr`).
enum SKTrainP11Istek {
    /// `GET /sefer/:id/onizleme?iv=&slAtr=` sorgusu (sıra: iv, slAtr; sayı P01 sorgusuyla aynı yazım).
    static func onizlemeSorgusu(iv: String, slAtr: Double) -> [(ad: String, deger: String)] {
        [("iv", iv), ("slAtr", String(slAtr))]
    }

    /// `POST /sefer/:id/tur` `karar` gövdesi (`kalip: tp-sl-tur`, ders P11).
    static func turKarari(iv: String, slAtr: Double) -> [String: SKHamJSON] {
        ["iv": .metin(iv), "slAtr": .sayi(slAtr)]
    }
}

/// `P12OnizlemeDtoSemasi` (S-P12-2 · `GET /sefer/:id/onizleme`, boş sorgu) — P12 «Loss mirror» tur açılmadan: canlı fiyat ·
/// `IV` ATR'si · plan (P01 alanları: stop 1 ATR, TP 2R ders sabitinden; kaydırıcı yok). Canlı ya da ATR yoksa ilgili alan
/// `nil`, ikisinden biri yoksa `plan` `nil` (dürüst «—», 409 değil). İstemci hesap yapmaz (KARAR 61, T1).
struct SKTrainP12OnizlemeDTO: Decodable, Equatable {
    struct Plan: Decodable, Equatable {
        let giris: Double
        let tp: Double
        let sl: Double
        let adet: Double
        let hedefNetP1x: Int
        let stopNetP1x: Int
        let ucretTpP1x: Int
        let ucretSlP1x: Int
    }

    let ders: String
    let sembol: String
    let canli: SKTrainP01OnizlemeDTO.Canli?
    let atr: SKTrainP01OnizlemeDTO.Atr?
    let plan: Plan?
}

/// P12 isteklerinin TEK kurucusu (P11 emsali; sözleşme probu bunları Server Zod'una karşı sınar): önizleme sorgusu BOŞ,
/// tur kararı BOŞ (`p12GovdeDogrula` strict `{}`; ATR ve fiyat Server'da), ŞİMDİ KAPAT kararı `{islem: 'kapat'}` (motor sarmalı
/// `SKTrainKararGovdesi` dış katmanı ekler → `{karar:{islem:'kapat'}}`). TUT istek göndermez (P12-PLAN §2.1, D5-b).
enum SKTrainP12Istek {
    /// `GET /sefer/:id/onizleme` sorgusu — P12'de oyuncu seçimi yok.
    static let onizlemeSorgusu: [(ad: String, deger: String)] = []
    /// `POST /sefer/:id/tur` `karar` gövdesi (`kalip: tp-sl-tur`, ders P12).
    static let turKarari: [String: SKHamJSON] = [:]
    /// `POST /tur/:id/karar` iç kararı (ŞİMDİ KAPAT).
    static let kapatKarari: [String: SKHamJSON] = ["islem": .metin("kapat")]
}

// MARK: - zamana-yayma P14 kipi · I-P14a ← Server S-P14-1 (şema) + S-P14-2a (önizleme · tur açma)

/// `P14GostergeSemasi` — değerleme göstergesi (Server ölçer; istemci puan/pay hesaplamaz, T1). `puan` 0–100, `bolge`
/// ham `cheap|mid|exp`, `gun` puana giren kapanmış gün, `pay` hızlı planın bu adımda kalan nakitten harcayacağı yüzde.
struct SKTrainP14GostergeDTO: Decodable, Equatable {
    let puan: Double
    let bolge: String
    let gun: Int
    let pay: Pay

    struct Pay: Decodable, Equatable {
        let gentle: Double
        let `catch`: Double
    }
}

/// `P14OnizlemeDtoSemasi` (`GET /sefer/:id/onizleme`, P14 kipi, tur açılmadan; `kip: 'p14'` ayırıcı). `duzUsd` = düz
/// planın adım tutarı; hızlı planın tutarı göstergeye bağlı (yalnız `gosterge.pay`). `gosterge` yoksa `nil` (ara hâl 2,
/// BAŞLAT kilitli); `canli[sembol]` taze değilse `nil` (OFFLINE). SEÇİM önizlemede yok (varsayılansız, tur gövdesinde).
struct SKTrainP14OnizlemeDTO: Decodable, Equatable {
    struct Plan: Decodable, Equatable, Hashable {
        let sembol: String
        let tutar: Int
        let adim: Int
        let aralik: String
        let baslangic: String
    }
    struct Secenekler: Decodable, Equatable {
        let semboller: [String]
        let tutarlar: [Int]
        let adimlar: [Int]
        let araliklar: [String]
        let baslangiclar: [String]
    }
    /// S-P14-2b: düz planın toplam ücreti (dolum başına cent'e yuvarlı, sunucudan; P06 `ucret.now/spread` emsali). Hızlı
    /// planın ücreti göstergeye bağlı, önizlemede yok.
    struct Ucret: Decodable, Equatable {
        let duz: Double
    }
    typealias Canli = SKTrainZamanaYaymaOnizlemeDTO.Canli
    let kalip: String
    let kip: String
    let plan: Plan
    let varsayilan: Plan
    let secenekler: Secenekler
    let duzUsd: Double
    let ucret: Ucret
    let ucretOrani: Double
    let aralikMs: Int
    let bitisMs: Int
    let gosterge: SKTrainP14GostergeDTO?
    let canli: [String: Canli?]
}

/// P14 isteklerinin TEK kurucusu (sözleşme probu `sk_p14_gosterge_guard` G9: Server `P14OnizlemeSorgusuSemasi` ve
/// `P14KarariSemasi`, ikisi `.strict()`).
enum SKTrainP14Istek {
    /// `GET /sefer/:id/onizleme?sembol=&tutar=&adim=&aralik=&baslangic=` sorgusu.
    static func onizlemeSorgusu(_ p: SKTrainP14OnizlemeDTO.Plan) -> [(ad: String, deger: String)] {
        [("sembol", p.sembol), ("tutar", String(p.tutar)), ("adim", String(p.adim)), ("aralik", p.aralik),
         ("baslangic", p.baslangic)]
    }

    /// `POST /sefer/:id/tur` `karar` gövdesi (`kalip: zamana-yayma`, P14 kipi): kurulum + SEÇİM (`flat|paced`, zorunlu).
    static func turKarari(_ p: SKTrainP14OnizlemeDTO.Plan, secim: String) -> [String: SKHamJSON] {
        ["sembol": .metin(p.sembol), "tutar": .sayi(Double(p.tutar)), "adim": .sayi(Double(p.adim)),
         "aralik": .metin(p.aralik), "baslangic": .metin(p.baslangic), "secim": .metin(secim)]
    }
}

// MARK: - zamana-yayma P14 kipi · görünür durum · tur sonucu · karne · I-P14b-0 ← Server S-P14-2b

/// P14 turunun kararı (`P14KararSemasi`: kurulum + SEÇİM).
struct SKTrainP14Karari: Decodable, Equatable {
    let sembol: String
    let tutar: Int
    let adim: Int
    let aralik: String
    let baslangic: String
    let secim: String
}

/// `P14GorunurDurumSemasi` (`TurDto.gorunurDurum`, P14 kipi; pilot kare 3). Sayılar SUNUCUNUN (T1). Canlı fiyat yoksa ya da
/// tur bittiyse `canli`, `planlar.*.deger`/`net`, `fark`, `gosterge` nil (P06 kuralı). `siradakiAdimMs` bütün adımlar
/// işlenince nil. Defter `adimlar[].pay` YÜZDE (0–100), `aP1x`/`bP1x` iki planın bu adımda harcadığı cent (ücret hariç).
struct SKTrainP14GorunurDurumu: Decodable, Equatable {
    struct PlanSatiri: Decodable, Equatable {
        let ort: Double?
        let adet: Double
        let kalanP1x: Int
        let ucretP1x: Int
        let deger: Double?
        let net: Double?
        let enKotu: Double
        let enIyi: Double
        let dolumSayisi: Int
    }
    struct Planlar: Decodable, Equatable {
        let flat: PlanSatiri
        let paced: PlanSatiri
    }
    struct AdimSatiri: Decodable, Equatable {
        let k: Int
        let planMs: Int
        let zamanMs: Int?
        let fiyat: Double?
        let kaynak: String
        let puan: Double?
        let gun: Int?
        let pay: Double
        let aP1x: Int
        let bP1x: Int
        /// Ham değer (`nogauge` · `nobuy` · `dry` · `void`) → `SKP14Not`; tanınmayan `nil` (satır notsuz).
        let not: String?
        /// X35 (Server 754022df, KARAR 61): defterin «kayıt» etiketi — dolum borsa kaydından (`p14KayittanMi`); istemci
        /// `kaynak`ı yorumlamaz.
        let kayit: Bool
    }
    /// X35: pilot :603 `run-defter-say` — defter satır sayısı · VOID satır sayısı (sunucu sayar).
    struct DefterSayaci: Decodable, Equatable {
        let adim: Int
        let void: Int
    }
    struct Grafik: Decodable, Equatable {
        let aralik: String
        let baslangicMs: Int
    }
    typealias Canli = SKTrainZamanaYaymaOnizlemeDTO.Canli
    let kip: String
    let plan: SKTrainP14Karari
    let adim: Int
    let toplamAdim: Int
    let baslangicMs: Int
    let planBitisMs: Int
    let turBitisMs: Int?
    let siradakiAdimMs: Int?
    let dip: Double
    let tepe: Double
    let planlar: Planlar
    let adimlar: [AdimSatiri]
    let nakitTukendiAdim: Int?
    /// X35: defter sayacı (sunucunun).
    let defterSayaci: DefterSayaci
    /// X35: OFFLINE adım satırının gösterilebileceği ilk an (bekleyen olay + 60 sn, pilot :591); tur bittiyse `nil`.
    let cevrimdisiSatirMs: Int?
    let fark: Double?
    let gosterge: SKTrainP14GostergeDTO?
    let grafik: Grafik
    let canli: Canli?

    /// Ham `gorunurDurum` (`TurDto`, kalıp başına farklı) → P14 görünür durumu; P14 değilse ya da çözülemezse `nil`.
    init?(_ ham: SKHamJSON?) {
        guard let ham, let veri = try? JSONEncoder().encode(ham),
              let d = try? JSONDecoder().decode(SKTrainP14GorunurDurumu.self, from: veri), d.kip == "p14" else { return nil }
        self = d
    }
}

/// `P14SonucSemasi` (tur sonucu, `zamana-yayma-p14.ts › p14Sonucla`): iki planın sütunu + pilot `ozetle` sayaçları.
/// `fark` = hızlı net − düz net (dolar, pilot kaydı); karne başlığı DEFTERDEN (`SKTrainP14KarnesiDTO.defterFarki`, cent).
struct SKTrainP14SonucDTO: Decodable, Equatable {
    struct Dolum: Decodable, Equatable {
        let zamanMs: Int
        let fiyat: Double
        let usd: Double
        let adet: Double
        let ucretP1x: Int
        let kaynak: String
    }
    struct PlanSonucu: Decodable, Equatable {
        let ort: Double?
        let adet: Double
        let kalanNakit: Double
        let sonDeger: Double
        let brut: Double
        let ucret: Double
        let net: Double
        let enKotu: Double
        let enIyi: Double
        let dolumSayisi: Int
        let brutP1x: Int
        let ucretP1x: Int
        let netP1x: Int
        let dolumlar: [Dolum]
    }
    struct Planlar: Decodable, Equatable {
        let flat: PlanSonucu
        let paced: PlanSonucu
    }
    struct Adim: Decodable, Equatable {
        let k: Int
        let planMs: Int
        let t: Int?
        let p: Double?
        let kaynak: String
        let puan: Double?
        let gun: Int?
        let pay: Double
        let aUsd: Double
        let bUsd: Double
        let not: String?
    }
    let kalip: String
    let kip: String
    let plan: SKTrainP14Karari
    let baslangicMs: Int
    let planBitisMs: Int
    let bitisMs: Int
    let bitisFiyati: Double
    let bitisKaynagi: String
    let dip: Double
    let tepe: Double
    let planlar: Planlar
    let fark: Double
    let berabereEsigi: Double
    let onde: String?
    let secimOnde: Bool?
    let adimSayisi: Int
    let ucuzAdim: Int
    let voidAdim: Int
    let kayittanAdim: Int
    let nakitTukendiAdim: Int?
    let adimlar: [Adim]
    let netP1x: Int
    let ucretP1x: Int
}

/// `P14KarnesiSemasi` (`SeferDto.karne`, P14 kipi; pilot kare 4–5). `defterFarki` = hızlı NET − düz NET (cent; `onde` nil =
/// NEREDEYSE BERABERE). `ucuzAdim`/`voidAdim` UCUZ ADIM n/N · VOID ADIM (n = `plan.adimSayisi`). `cumle`/`not` sunucunun
/// cümle satırları (ders `sonucCumleleri` şablonları; `plan` değeri `flat`/`paced`). `puan` yok (Server `null`).
struct SKTrainP14KarnesiDTO: Decodable, Equatable {
    struct DefterFarki: Decodable, Equatable {
        let farkP1x: Int
        let onde: String?
    }
    let plan: SKTrainP14SonucDTO
    let netP1x: Int
    let defterFarki: DefterFarki
    let ucuzAdim: Int
    let voidAdim: Int
    let cumle: [SKHamJSON]
    let not: [SKHamJSON]

    var cumleSatirlari: [SKCumleSatiri] { cumle.compactMap(SKCumleSatiri.init) }
    var notSatirlari: [SKCumleSatiri] { not.compactMap(SKCumleSatiri.init) }

    /// Ham `karne` (`SeferDto`) → P14 karnesi; P14 değilse ya da çözülemezse `nil`.
    init?(_ ham: SKHamJSON?) {
        guard let ham, let veri = try? JSONEncoder().encode(ham),
              let d = try? JSONDecoder().decode(SKTrainP14KarnesiDTO.self, from: veri), d.plan.kip == "p14" else { return nil }
        self = d
    }
}

// MARK: - likidite (P07) · I-P07a ← Server S-P07

/// Turun aşaması (Server `LikiditeDurumu.asama`): tahmin → kilit sonrası dolum bekliyor → bitti.
enum SKTrainLikiditeAsamasi: String, Equatable {
    case tahmin
    case dolumBekliyor = "dolum-bekliyor"
    case bitti
}

/// `LikiditeGorunurDurumSemasi` (S-P07 (a)) — `TurDto.gorunurDurum`, kalıp likidite (pilot kare 2). Sütun sırası
/// YALNIZ `sira` (karışık gösterim sırası); grup sırası (`TurDto.sembol` birleşik dizesi) istemciye cevap sızdırır,
/// hiçbir yerde okunmaz. `tahminler` + `kilitMs` + `dolumEnErkenMs` kilitten sonra dolar. `merdiven` = tahmin
/// basamakları (%). Çözülemezse `nil` (uydurma yok). I-P07a: alan adları S-P07 şeması inince birebir bağlanır (T9).
struct SKTrainLikiditeGorunurDurumu: Equatable {
    let asama: SKTrainLikiditeAsamasi
    let sira: [String]
    let tahminler: [String: Double]?
    let kilitMs: Double?
    let dolumEnErkenMs: Double?
    let merdiven: [Double]

    init?(_ g: [String: SKHamJSON]?) {
        guard let g, case .metin(let a) = g["asama"] ?? .yok, let asama = SKTrainLikiditeAsamasi(rawValue: a),
              case .dizi(let s) = g["sira"] ?? .yok, case .dizi(let m) = g["merdiven"] ?? .yok else { return nil }
        var sira: [String] = []
        for x in s {
            guard case .metin(let y) = x else { return nil }
            sira.append(y)
        }
        let basamaklar = m.compactMap(\.sayi)
        guard !sira.isEmpty, Set(sira).count == sira.count, !basamaklar.isEmpty, basamaklar.count == m.count else { return nil }
        if case .nesne(let t) = g["tahminler"] ?? .yok {
            var tahminler: [String: Double] = [:]
            for (k, v) in t {
                guard let n = v.sayi else { return nil }
                tahminler[k] = n
            }
            self.tahminler = tahminler
        } else {
            tahminler = nil
        }
        self.asama = asama
        self.sira = sira
        kilitMs = g["kilitMs"]?.sayi
        dolumEnErkenMs = g["dolumEnErkenMs"]?.sayi
        merdiven = basamaklar
    }
}

/// `LikiditeOnizlemeDtoSemasi` (S-P07 (b), `GET /sefer/:id/onizleme`, sorgusuz) — tahmin bekleyen açık turda parite
/// başına GÖSTERİM sırasıyla depth-100 defteri + 24 saat özeti. Ölçek ve merdiven çizgisi SUNUCUNUN: `olcek` (log x
/// eksen etiketleri, `TUTAR` kesik çizgisi `tutarY`, tahmin basamaklarının x'i) ve `cizgi` noktaları [0, 1]'e
/// yerleşmiş gelir — istemci log hesabı, toplama ya da ölçek yapmaz, yalnız çizer (D2 · T1). Defter alınamazsa
/// `defter` null + `defterYok` (eski defter dönmez) → OFFLINE, LOCK bekler; hacim alınamazsa `hacim` null.
/// `tutar` · `yenilemeMs` aynası tutulur (T9), ekran ikisini ders sabitinden okur (tek kaynak).
struct SKTrainLikiditeOnizlemeDTO: Decodable, Equatable {
    struct Isaret: Decodable, Equatable {
        let yuzde: Double
        let x: Double
    }
    struct Olcek: Decodable, Equatable {
        let xMinYuzde: Double
        let xMaxYuzde: Double
        let yMaxUsd: Double
        let tutarY: Double
        let etiketler: [Isaret]
        let basamaklar: [Isaret]
    }
    struct Nokta: Decodable, Equatable {
        let x: Double
        let y: Double
    }
    struct Kademe: Decodable, Equatable {
        let mesafeYuzde: Double
        let kumulatifUsd: Double
    }
    struct Defter: Decodable, Equatable {
        let orta: Double
        let enIyiAlis: Double
        let enIyiSatis: Double
        let makasYuzde: Double
        let alisKademe: Int
        let satisKademe: Int
        let kademeler: [Kademe]
        let cizgi: [Nokta]
        let alindiMs: Double
    }
    struct Hacim: Decodable, Equatable {
        let hacimUsd: Double
        let degisimYuzde: Double
        let alindiMs: Double
    }
    struct Parite: Decodable, Equatable {
        let sembol: String
        let defter: Defter?
        let defterYok: String?
        let hacim: Hacim?
    }
    let kalip: String
    let tutar: Double
    let yenilemeMs: Int
    let olcek: Olcek
    let pariteler: [Parite]
}

// MARK: - tasfiye (P08) · I-P08a ← Server S-P08 (84ca2897)

/// Pozisyon yönü (Server `P08_YONLERI`).
enum SKTrainTasfiyeYonu: String, Equatable, CaseIterable {
    case long
    case short
}

/// Gösterge bandı (`TasfiyeGorunurDurumSemasi.bant`): sunucu `esikAtr` eşikleriyle seçer — ≥ veri → veri, ≥ uyarı →
/// amber, altı → zarar; ATR yoksa null. İstemci eşik karşılaştırmaz, yalnız rol rengini çizer (yeni renk rolü yok).
enum SKTrainTasfiyeBandi: String, Equatable {
    case veri
    case amber
    case zarar
}

/// `mesafeDto {yuzde, atr}` — çizgiye uzaklık (mark'tan); ATR yoksa `atr` nil.
struct SKTrainTasfiyeMesafesi: Equatable {
    let yuzde: Double
    let atr: Double?

    init?(_ h: SKHamJSON) {
        guard let y = h["yuzde"].sayi, y.isFinite else { return nil }
        yuzde = y
        atr = h["atr"].sayi
    }
}

/// `FundingSatiriSemasi` (dolum değil, ücret yok — KARAR 41).
struct SKTrainTasfiyeFundingSatiri: Equatable {
    let anMs: Double
    let kayitMs: Double
    let oran: Double
    let markPrice: Double
    let tutarP1x: Int
    let teminattanP1x: Int
    let kaynak: String

    init?(_ h: SKHamJSON) {
        guard let a = h["anMs"].sayi, let km = h["kayitMs"].sayi, let o = h["oran"].sayi, let m = h["markPrice"].sayi,
              let t = h["tutarP1x"].sayi.flatMap({ Int(exactly: $0) }),
              let tm = h["teminattanP1x"].sayi.flatMap({ Int(exactly: $0) }), case .metin(let k) = h["kaynak"] else { return nil }
        anMs = a; kayitMs = km; oran = o; markPrice = m; tutarP1x = t; teminattanP1x = tm; kaynak = k
    }
}

/// `TasfiyeGorunurDurumSemasi` (S-P08 (a)) — `TurDto.gorunurDurum`, kalıp tasfiye (pilot kare 1–3, açık pozisyon).
/// İSKELET (çizgi, kaldıraç, teminat, giriş, funding, ATR, ölçek, eşikler) her zaman dolu; CANLI alanlar (`markFiyat` ·
/// `sonIslem` · `mesafe` · `bant` · `uyari` · `kzNetP1x` · `ucretP1x` · `tasfiyeBekliyor`) perp son işlem + mark taze
/// değilse `nil` → OFFLINE «Fiyat akışı yok» (KARAR 97). Her sayı sunucunun (KARAR 61 · T1). Alanlar Zod ile birebir (T9);
/// `gorunurDurum` ham JSON geldiği için çözüm `init?` ile (P07 emsali), çözülemezse `nil` (uydurma yok).
struct SKTrainTasfiyeGorunurDurumu: Equatable {
    struct Atr: Equatable {
        let deger: Double
        let kesik: Bool
    }
    struct EsikAtr: Equatable {
        let uyari: Double
        let veri: Double
    }
    struct Funding: Equatable {
        let netP1x: Int
        let teminattanP1x: Int
        let satirlar: [SKTrainTasfiyeFundingSatiri]
        let sonrakiMs: Double
    }
    let yon: SKTrainTasfiyeYonu
    let giris: Double
    let adet: Double
    let buyuklukP1x: Int
    let tasfiyeFiyati: Double
    let kaldirac: Int
    let teminatP1x: Int
    let markAcilis: Double
    let uyarildi: Bool
    let enYakinAtr: Double?
    let ogrenildi: Bool
    let funding: Funding
    let atr: Atr
    let olcekAtr: Double
    let esikAtr: EsikAtr
    let markFiyat: Double?
    let sonIslem: Double?
    let mesafe: SKTrainTasfiyeMesafesi?
    let bant: SKTrainTasfiyeBandi?
    let uyari: Bool?
    let kzNetP1x: Int?
    let ucretP1x: Int?
    /// Mark çizgiyi geçti, kapanış sunucunun işleyicisinde (§3 ders 4 · «LIQUIDATING…»); canlı yoksa `nil`.
    let tasfiyeBekliyor: Bool?

    /// Canlı alanlar geldi mi (biri eksikse satır OFFLINE; yarım canlı yok). `bant` ATR'ye bağlı, burada aranmaz.
    var canliVar: Bool {
        markFiyat != nil && sonIslem != nil && mesafe != nil && uyari != nil && kzNetP1x != nil && ucretP1x != nil
    }

    init?(_ g: [String: SKHamJSON]?) {
        guard let g else { return nil }
        let h = SKHamJSON.nesne(g)
        func tam(_ x: SKHamJSON) -> Int? { x.sayi.flatMap { Int(exactly: $0) } }
        func mantik(_ x: SKHamJSON) -> Bool? {
            if case .mantik(let b) = x { return b }
            return nil
        }
        let f = h["funding"], a = h["atr"], e = h["esikAtr"]
        var satirlar: [SKTrainTasfiyeFundingSatiri] = []
        for x in f["satirlar"].dizi {
            guard let s = SKTrainTasfiyeFundingSatiri(x) else { return nil }
            satirlar.append(s)
        }
        guard case .metin(let y) = h["yon"], let yon = SKTrainTasfiyeYonu(rawValue: y),
              let giris = h["giris"].sayi, giris > 0, let adet = h["adet"].sayi, adet > 0,
              let buyukluk = tam(h["buyuklukP1x"]), let tasfiye = h["tasfiyeFiyati"].sayi, tasfiye >= 0,
              let kaldirac = tam(h["kaldirac"]), let teminat = tam(h["teminatP1x"]), let markAcilis = h["markAcilis"].sayi,
              let uyarildi = mantik(h["uyarildi"]), let ogrenildi = mantik(h["ogrenildi"]),
              let fNet = tam(f["netP1x"]), let fTem = tam(f["teminattanP1x"]), let fSon = f["sonrakiMs"].sayi,
              let aDeger = a["deger"].sayi, aDeger > 0, let aKesik = mantik(a["kesik"]),
              let olcek = h["olcekAtr"].sayi, olcek > 0, let eU = e["uyari"].sayi, let eV = e["veri"].sayi else { return nil }
        self.yon = yon; self.giris = giris; self.adet = adet; buyuklukP1x = buyukluk; tasfiyeFiyati = tasfiye
        self.kaldirac = kaldirac; teminatP1x = teminat; self.markAcilis = markAcilis; self.uyarildi = uyarildi
        enYakinAtr = h["enYakinAtr"].sayi; self.ogrenildi = ogrenildi
        funding = Funding(netP1x: fNet, teminattanP1x: fTem, satirlar: satirlar, sonrakiMs: fSon)
        atr = Atr(deger: aDeger, kesik: aKesik); olcekAtr = olcek; esikAtr = EsikAtr(uyari: eU, veri: eV)
        markFiyat = h["markFiyat"].sayi; sonIslem = h["sonIslem"].sayi; mesafe = SKTrainTasfiyeMesafesi(h["mesafe"])
        if case .metin(let b) = h["bant"] { bant = SKTrainTasfiyeBandi(rawValue: b) } else { bant = nil }
        uyari = mantik(h["uyari"]); kzNetP1x = tam(h["kzNetP1x"]); ucretP1x = tam(h["ucretP1x"])
        tasfiyeBekliyor = mantik(h["tasfiyeBekliyor"])
    }
}

/// `TasfiyeOnizlemeDtoSemasi` (S-P08 (b), `GET /sefer/:id/onizleme`) — `dal` ayrımlı iki dal; sayılar kalıbın kendi
/// fonksiyonlarından (T1). Alan adları Zod dallarıyla birebir (`sk_p08_pozisyon_guard` T3). Çözülemezse `nil`.
enum SKTrainTasfiyeOnizlemesi: Equatable {
    /// `P08CanliOzeti {sonIslem, mark}` — perp canlı; yoksa dalın canlı alanları null.
    struct Canli: Equatable {
        let sonIslem: Double
        let mark: Double
    }
    struct Secim: Equatable {
        let yon: SKTrainTasfiyeYonu
        let kaldirac: Int
        let teminat: Double
    }
    struct Secenekler: Equatable {
        let kaldiracMin: Int
        let kaldiracMax: Int
        let kaldiracAdim: Int
        let teminatlar: [Double]
    }
    /// Açılış dalı `?yon&kaldirac&teminat` (pozisyon yokken; pilot LIQ önizleme satırı + SIZE + FEE).
    struct Acilis: Equatable {
        let secim: Secim
        let varsayilan: Secim
        let secenekler: Secenekler
        let bakiyeP1x: Int
        let buyuklukP1x: Int
        let canli: Canli?
        let atr: Double?
        let giris: Double?
        let adet: Double?
        /// 1x LONG'da 0 (tasfiye olmaz → «NONE»); canlı yoksa `nil`.
        let tasfiyeFiyati: Double?
        let acilisUcretiP1x: Int?
        let mesafe: SKTrainTasfiyeMesafesi?
        let bakiyeYeter: Bool?
        /// Mark şimdiden çizginin ötesinde → açılmaz.
        let red: Bool?
    }
    /// Kaldıraç dalı `?kaldirac` (açık pozisyonda; pilot `changeLev`): N sabit, teminat taşınır.
    struct Kaldirac: Equatable {
        struct Mevcut: Equatable {
            let kaldirac: Int
            let teminatP1x: Int
            let tasfiyeFiyati: Double
        }
        let mevcut: Mevcut
        let istenen: Int
        /// Gerçek L' — bakiye yetmezse sunucu kısar (`kisildi`).
        let kaldirac: Int
        let kisildi: Bool
        let teminatP1x: Int
        /// + bakiyeden çekilen / − bakiyeye dönen teminat.
        let ekTeminatP1x: Int
        let tasfiyeFiyati: Double
        let canli: Canli?
        let mesafe: SKTrainTasfiyeMesafesi?
        /// Yeni çizgi şimdiki mark'ı geçiyor: pozisyon değişmez; mark yoksa `nil`.
        let red: Bool?
    }
    case acilis(Acilis)
    case kaldirac(Kaldirac)

    init?(_ h: SKHamJSON) {
        func tam(_ x: SKHamJSON) -> Int? { x.sayi.flatMap { Int(exactly: $0) } }
        func mantik(_ x: SKHamJSON) -> Bool? {
            if case .mantik(let b) = x { return b }
            return nil
        }
        func canli(_ x: SKHamJSON) -> Canli? {
            guard let s = x["sonIslem"].sayi, let m = x["mark"].sayi else { return nil }
            return Canli(sonIslem: s, mark: m)
        }
        func secim(_ x: SKHamJSON) -> Secim? {
            guard case .metin(let y) = x["yon"], let yon = SKTrainTasfiyeYonu(rawValue: y), let l = tam(x["kaldirac"]),
                  let m = x["teminat"].sayi else { return nil }
            return Secim(yon: yon, kaldirac: l, teminat: m)
        }
        guard case .metin("tasfiye") = h["kalip"], case .metin(let dal) = h["dal"] else { return nil }
        switch dal {
        case "acilis":
            let sc = h["secenekler"], tl = h["secenekler"]["teminatlar"].dizi.compactMap(\.sayi)
            guard let s = secim(h["secim"]), let v = secim(h["varsayilan"]), let lmin = tam(sc["kaldiracMin"]),
                  let lmax = tam(sc["kaldiracMax"]), let adim = tam(sc["kaldiracAdim"]), !tl.isEmpty,
                  tl.count == sc["teminatlar"].adet, let b = tam(h["bakiyeP1x"]), let n = tam(h["buyuklukP1x"]) else { return nil }
            self = .acilis(Acilis(secim: s, varsayilan: v,
                                  secenekler: Secenekler(kaldiracMin: lmin, kaldiracMax: lmax, kaldiracAdim: adim, teminatlar: tl),
                                  bakiyeP1x: b, buyuklukP1x: n, canli: canli(h["canli"]), atr: h["atr"].sayi, giris: h["giris"].sayi,
                                  adet: h["adet"].sayi, tasfiyeFiyati: h["tasfiyeFiyati"].sayi, acilisUcretiP1x: tam(h["acilisUcretiP1x"]),
                                  mesafe: SKTrainTasfiyeMesafesi(h["mesafe"]), bakiyeYeter: mantik(h["bakiyeYeter"]), red: mantik(h["red"])))
        case "kaldirac":
            let mv = h["mevcut"]
            guard let ml = tam(mv["kaldirac"]), let mt = tam(mv["teminatP1x"]), let mf = mv["tasfiyeFiyati"].sayi,
                  let i = tam(h["istenen"]), let l = tam(h["kaldirac"]), let k = mantik(h["kisildi"]),
                  let t = tam(h["teminatP1x"]), let ek = tam(h["ekTeminatP1x"]), let f = h["tasfiyeFiyati"].sayi else { return nil }
            self = .kaldirac(Kaldirac(mevcut: .init(kaldirac: ml, teminatP1x: mt, tasfiyeFiyati: mf), istenen: i, kaldirac: l,
                                      kisildi: k, teminatP1x: t, ekTeminatP1x: ek, tasfiyeFiyati: f, canli: canli(h["canli"]),
                                      mesafe: SKTrainTasfiyeMesafesi(h["mesafe"]), red: mantik(h["red"])))
        default:
            return nil
        }
    }
}

// MARK: - rejim (P09) · I-P09a-1 ← Server S-P09-1 (3158a396)

/// P09 okuma kararı (Server `REJIM_KARARLARI`, pilot `call`): TREND · YATAY.
enum SKTrainRejimKarari: String, Equatable, CaseIterable {
    case TREND, YATAY
}

/// P09 okuma durumu (Server `REJIM_DURUMLARI`, pilot kodları): run PENCEREDE · range YATAY · trend TREND · mixed
/// KARARSIZ · void VOID · VERİ YOK. Bilinmeyen kod okumayı çözülemez kılar — yeni kod Server'la birlikte girer.
enum SKTrainRejimDurumu: String, Equatable, CaseIterable {
    case run, range, trend, mixed, void

    /// Sözü `train:p09.durum.<kod>` (KARARSIZ tek anahtar `p09.durum.mixed`, KARAR 57).
    var metinAnahtari: String { "sk.train.p09.durum.\(rawValue)" }
}

/// Kilit kapalı sebebi (Server `REJIM_KILIT_NEDENLERI`, ara hâl 2) — önizlemenin `neden`i. OFFLINE yalnız önizlemede.
enum SKTrainRejimKilitNedeni: String, Decodable, CaseIterable, SKHosgoruluSayim {
    case MAXO, SPACE, HAZIR_DEGIL, TUR_DOLU, OFFLINE
    case bilinmeyen = "·bilinmeyen·"

    /// Server'ın nedenleri; `.bilinmeyen` dışarıda.
    static var allCases: [SKTrainRejimKilitNedeni] { [.MAXO, .SPACE, .HAZIR_DEGIL, .TUR_DOLU, .OFFLINE] }
}

/// P09 kilit reddi (400 `INVALID_DECISION` · `details.neden`; P04 `SKTrainBolgeReddi` emsali). Kilit nedeninin
/// OFFLINE dışındaki dördü (S-P09-1 d1 TUR_DOLU: turun 3 okuması kilitli, hepsi açık değil); kod adı iki listede aynı.
/// P04'ün `TUR_DOLU`suyla aynı ad: `sinifla` P09 listesini önce dener — iki kalıbın cevabı ayrı ekranda, satır P09'unki.
enum SKTrainRejimReddi: String, Equatable, CaseIterable {
    case MAXO, SPACE, HAZIR_DEGIL, TUR_DOLU
}

/// 409 `BOX_CHANGED` `details.neden` (Server `KUTU_DEGISTI_NEDENLERI`): KAPANIS (yeni kapanış kutuyu değiştirdi) ·
/// OTURUYOR (15m kapanışı henüz yayımlanmadı). Kilit kabul edilmedi; önizleme tazelenir.
enum SKTrainKutuDegistiNedeni: String, Equatable, CaseIterable {
    case KAPANIS, OTURUYOR
}

/// Kutunun ilk mumunu taşıyan barın açılışı, her grafik aralığı için (Server `RejimBaslangicSemasi` `{'15m','1h'}`,
/// O6): bant bu bar zamanına konumlanır; istemci 16→4 bölmez (KARAR 61).
struct SKTrainRejimBaslangici: Decodable, Equatable {
    let dk15: Double
    let sa1: Double

    private enum CodingKeys: String, CodingKey {
        case dk15 = "15m"
        case sa1 = "1h"
    }

    init(dk15: Double, sa1: Double) {
        self.dk15 = dk15
        self.sa1 = sa1
    }

    init?(_ h: SKHamJSON) {
        guard let a = h["15m"].sayi, let b = h["1h"].sayi else { return nil }
        self.init(dk15: a, sa1: b)
    }

    /// Grafik aralığının bar zamanı (`15m` · `1h`); başka aralık `nil`.
    func bar(_ aralik: String) -> Double? {
        switch aralik {
        case "15m": return dk15
        case "1h": return sa1
        default: return nil
        }
    }
}

/// `RejimGorunurDurumSemasi` (S-P09-1) — `TurDto.gorunurDurum`, kalıp rejim (pilot kare 1–3). Her okuma kilitlidir:
/// kutu, ATR, eşikler ve ölçüler kilit anında SUNUCUDA dondurulur; `k`/`pencereMum` ilerleme, `konum` yalnız `run`da
/// canlı fiyat varken, `sonKonum` yalnız sonuçlanmışta. Her sayı sunucunun (KARAR 61 · T1). Alanlar Zod ile birebir
/// (T9; iç `okumalar[]` nesnesi `sk_train_guard` T9 iç satırı). Ham JSON'dan `init?`; bir okuma çözülemezse bütün
/// durum `nil` (yarım liste yok, uydurma yok — P08 emsali).
struct SKTrainRejimGorunurDurumu: Equatable {
    /// `RejimKonumSemasi` — fiyatın kutuya göre yeri; `atr` kenardan uzaklık (ATR birimi, İÇERİDE'de 0).
    struct Konum: Equatable {
        enum Yer: String, Equatable, CaseIterable {
            case ICERIDE, UST, ALT
        }
        let yer: Yer
        let atr: Double

        init?(_ h: SKHamJSON) {
            guard case .metin(let y) = h["yer"], let yer = Yer(rawValue: y), let a = h["atr"].sayi, a >= 0 else { return nil }
            self.yer = yer
            atr = a
        }
    }
    /// `sayac` — seferin okumalarından (pilot kare 1 OPEN READS · SCORED · READ RIGHT).
    struct Sayac: Equatable {
        let acik: Int
        let puanlanan: Int
        let dogru: Int
        /// İniş d1 D1 · pilot «x OF 3 FREE»: turdaki boş yuva SUNUCUDAN (`sayac.serbest`, TUR_DOLU modeli: MAXO − turdaki
        /// okuma, TUR_DOLU'da 0). İleri ayna: alan yoksa `nil` → satır çizilmez (istemci MAXO − açık hesaplamaz, KARAR 61).
        var serbest: Int? = nil
    }
    /// Pencere bitti ama sunucu henüz puanlamadı (ara hâl 5) · kaçan aralık kayıttan dolduruluyor (ara hâl 6).
    enum Bekliyor: String, Equatable {
        case PUANLANIYOR, KAYIT_BEKLENIYOR
    }
    struct Okuma: Equatable, Identifiable {
        let id: String
        let n: Int
        let rejim: SKTrainRejimKarari
        let st: SKTrainRejimDurumu
        let lockT: Double
        let lockP: Double
        let ust: Double
        let alt: Double
        let baslangic: SKTrainRejimBaslangici
        let atr: Double
        let trendUst: Double
        let trendAlt: Double
        let winStart: Double
        let winEnd: Double
        let k: Int
        let pencereMum: Int
        let konum: Konum?
        let sonKonum: Konum?
        let sonKapanis: Double?
        let yukseklikAtr: Double
        let yonPayi: Double
        let sahte: Int
        let resT: Double?
        let endClose: Double?
        /// Sonuçlanan okumanın olay cümlesi (`train:p09.olay.*`); sürende `nil`.
        let olay: SKCumleSatiri?

        init?(_ h: SKHamJSON) {
            func tam(_ x: SKHamJSON) -> Int? { x.sayi.flatMap { Int(exactly: $0) } }
            guard case .metin(let id) = h["id"], let n = tam(h["n"]), n >= 1,
                  case .metin(let r) = h["rejim"], let rejim = SKTrainRejimKarari(rawValue: r),
                  case .metin(let s) = h["st"], let st = SKTrainRejimDurumu(rawValue: s),
                  let lockT = h["lockT"].sayi, let lockP = h["lockP"].sayi, let ust = h["ust"].sayi, let alt = h["alt"].sayi,
                  let baslangic = SKTrainRejimBaslangici(h["baslangic"]), let atr = h["atr"].sayi,
                  let trendUst = h["trendUst"].sayi, let trendAlt = h["trendAlt"].sayi,
                  let winStart = h["winStart"].sayi, let winEnd = h["winEnd"].sayi,
                  let k = tam(h["k"]), let pencereMum = tam(h["pencereMum"]), pencereMum >= 1,
                  let yukseklikAtr = h["yukseklikAtr"].sayi, let yonPayi = h["yonPayi"].sayi,
                  let sahte = tam(h["sahte"]) else { return nil }
            self.id = id; self.n = n; self.rejim = rejim; self.st = st
            self.lockT = lockT; self.lockP = lockP; self.ust = ust; self.alt = alt
            self.baslangic = baslangic; self.atr = atr; self.trendUst = trendUst; self.trendAlt = trendAlt
            self.winStart = winStart; self.winEnd = winEnd; self.k = k; self.pencereMum = pencereMum
            konum = Konum(h["konum"]); sonKonum = Konum(h["sonKonum"]); sonKapanis = h["sonKapanis"].sayi
            self.yukseklikAtr = yukseklikAtr; self.yonPayi = yonPayi; self.sahte = sahte
            resT = h["resT"].sayi; endClose = h["endClose"].sayi; olay = SKCumleSatiri(h["olay"])
        }
    }

    let okumalar: [Okuma]
    let sayac: Sayac
    let turYeri: SKTrainTurYeri?
    let bekliyor: Bekliyor?
    /// Son TAZE fiyat (Server `canli`); taze değilse `nil` = OFFLINE.
    let canli: SKTrainCanliFiyat?

    init?(_ g: [String: SKHamJSON]?) {
        guard let g else { return nil }
        let h = SKHamJSON.nesne(g)
        func tam(_ x: SKHamJSON) -> Int? { x.sayi.flatMap { Int(exactly: $0) } }
        guard case .dizi(let dizi) = h["okumalar"], let acik = tam(h["sayac"]["acik"]),
              let puanlanan = tam(h["sayac"]["puanlanan"]), let dogru = tam(h["sayac"]["dogru"]) else { return nil }
        var okumalar: [Okuma] = []
        for x in dizi {
            guard let o = Okuma(x) else { return nil }
            okumalar.append(o)
        }
        self.okumalar = okumalar
        sayac = Sayac(acik: acik, puanlanan: puanlanan, dogru: dogru, serbest: tam(h["sayac"]["serbest"]))
        turYeri = SKTrainTurYeri(h["turYeri"])
        if case .metin(let b) = h["bekliyor"] { bekliyor = Bekliyor(rawValue: b) } else { bekliyor = nil }
        canli = SKTrainCanliFiyat(h["canli"])
    }
}

/// `RejimOnizlemeDtoSemasi` (S-P09-1, `GET /sefer/:id/onizleme`, sorgusuz) — kilitten önce YALNIZ kutunun kenarları,
/// ATR ve zaman (pilot KARAR a · §4 S9): yükseklik, yön payı, ilk açılış ve sahte kırılım bu cevapta yok. `kutu.sonMumMs`
/// kilit gövdesinin `kutuSonMumMs`i (ekranda görülen kutu = kilitlenen kutu, S7). 16 mum ya da ATR yoksa `kutu`/`atr`
/// `nil` + `neden` HAZIR_DEGIL. `sonrakiKapanisMs` = sıradaki 15m kapanışı: istemci önizlemeyi o an bir kez tazeler.
struct SKTrainRejimOnizlemeDTO: Decodable, Equatable {
    struct Kutu: Decodable, Equatable {
        let ust: Double
        let alt: Double
        let ilkMumMs: Double
        let sonMumMs: Double
        let baslangic: SKTrainRejimBaslangici
    }
    let kalip: String
    let kutu: Kutu?
    let atr: Double?
    let kilitAcik: Bool
    let neden: SKTrainRejimKilitNedeni?
    let kalanMum: Int?
    let sonrakiKilitMs: Double?
    let sonrakiKapanisMs: Double
    let canli: SKTrainRejimCanli?
}

/// Önizlemenin `canli {fiyat, zamanMs}` dalı (Decodable; görünür durumdaki `SKTrainCanliFiyat` ham JSON'dan çözer).
struct SKTrainRejimCanli: Decodable, Equatable {
    let fiyat: Double
    let zamanMs: Double
}

// MARK: - ikili (P10) · I-P10a-1 ← Server S-P10-1 (e386ddab)

/// P10 bölgesi (Server `IKILI_BOLGELERI`, pilot :406): ort > +BAND BİRLİKTE · ort < −BAND TERS · arası GEVŞEK.
/// Sözü `train:p10.bolge.<kod>`.
enum SKTrainIkiliBolgesi: String, Equatable, CaseIterable {
    case BIRLIKTE, GEVSEK, TERS

    var metinAnahtari: String { "sk.train.p10.bolge.\(rawValue)" }
}

/// Tahmin durumu (Server `IKILI_DURUMLARI`): bekliyor (seri gelmedi, sunucu deniyor) · olculdu · void (kaçan seri
/// tavanı; tur sürer). Bilinmeyen kod tahmini çözülemez kılar — yeni kod Server'la birlikte girer.
enum SKTrainIkiliDurumu: String, Equatable, CaseIterable {
    case bekliyor, olculdu, void
}

/// Gelmeyen seri (Server `IKILI_EKSIK_SERI`): birinci coin · ikinci coin · ikisi.
enum SKTrainIkiliEksikSeri: String, Equatable, CaseIterable {
    case a, b, ikisi
}

/// Kilit kapalı sebebi (Server `IKILI_KILIT_NEDENLERI`, ara hâl 3) — önizlemenin `neden`i. OFFLINE yalnız önizlemede;
/// «sürgüye dokunulmadı» istemcinindir (sunucu sormaz).
enum SKTrainIkiliKilitNedeni: String, Decodable, CaseIterable, SKHosgoruluSayim {
    case AYNI_COIN, BEKLEYEN_VAR, TUR_DOLU, OFFLINE
    case bilinmeyen = "·bilinmeyen·"

    /// Server'ın nedenleri; `.bilinmeyen` dışarıda.
    static var allCases: [SKTrainIkiliKilitNedeni] { [.AYNI_COIN, .BEKLEYEN_VAR, .TUR_DOLU, .OFFLINE] }
}

/// P10 kilit reddi (400 `INVALID_DECISION` · `details.neden`, Server `IKILI_RED_NEDENLERI`; plan §3 kapı sırası 2–5 ve
/// 7). LISTE_DISI ve ADIM istemcinin kurduğu gövdede doğmaz (sözleşme probu) — satırı genel 400. TUR_DOLU P04 ve P09 ile
/// aynı ad: `sinifla` P04'ü önce dener, `dersle` ikili dersinde P10 satırına çevirir.
enum SKTrainIkiliReddi: String, Equatable, CaseIterable {
    case LISTE_DISI, AYNI_COIN, ADIM, BEKLEYEN_VAR, TUR_DOLU
}

/// `IkiliOlcumSemasi` — `r_N` = son N kapanışta Pearson (N ∈ `PENCERELER` 15 · 30 · 90 · 120); `ort` dördünün
/// ortalaması. Hepsi sunucunun (KARAR 61); yalnız kilitten SONRA gelir.
struct SKTrainIkiliOlcum: Equatable {
    let r15: Double
    let r30: Double
    let r90: Double
    let r120: Double
    let ort: Double

    init?(_ h: SKHamJSON) {
        guard let a = h["r15"].sayi, let b = h["r30"].sayi, let c = h["r90"].sayi, let d = h["r120"].sayi,
              let o = h["ort"].sayi else { return nil }
        r15 = a; r30 = b; r90 = c; r120 = d; ort = o
    }
}

/// `IkiliCanliSemasi` — seçili çiftin canlı spot fiyatı, coin başına; okunamayan coin `nil` (OFFLINE). Ölçüme GİRMEZ.
struct SKTrainIkiliCanli: Decodable, Equatable {
    let a: SKTrainRejimCanli?
    let b: SKTrainRejimCanli?

    init(a: SKTrainRejimCanli?, b: SKTrainRejimCanli?) {
        self.a = a
        self.b = b
    }

    /// Görünür durumdaki dal ham JSON'dan (`canli` null → `nil`).
    init?(_ h: SKHamJSON) {
        guard case .nesne = h else { return nil }
        func nokta(_ x: SKHamJSON) -> SKTrainRejimCanli? {
            guard let f = x["fiyat"].sayi, let z = x["zamanMs"].sayi else { return nil }
            return SKTrainRejimCanli(fiyat: f, zamanMs: z)
        }
        self.init(a: nokta(h["a"]), b: nokta(h["b"]))
    }
}

/// `IkiliOnizlemeDtoSemasi` (S-P10-1, `GET /sefer/:id/onizleme?a=&b=`) — kilitten önce YALNIZ iki normalleştirilmiş
/// çizgi (seri başına ilk kapanış = 100, sunucu böler) ve canlı fiyat; **`r`, `ort`, `bolge` yok** (§4 S8). `pencereMs`
/// = UTC gün sınırı (kilit gövdesi bunu taşır); `okunduMs` sunucunun okuma anı. `seri` 120 nokta; eksikse `nil` + `eksik`.
struct SKTrainIkiliOnizlemeDTO: Decodable, Equatable {
    struct Seri: Decodable, Equatable {
        let t: [Double]
        let a: [Double]
        let b: [Double]
    }
    let kalip: String
    let a: String
    let b: String
    let pencereMs: Double
    let okunduMs: Double
    let seri: Seri?
    let eksik: SKTrainIkiliEksikSeri?
    let kilitAcik: Bool
    let neden: SKTrainIkiliKilitNedeni?
    let canli: SKTrainIkiliCanli

    private enum CodingKeys: String, CodingKey {
        case kalip, a, b, pencereMs, okunduMs, seri, eksik, kilitAcik, neden, canli
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        kalip = try c.decode(String.self, forKey: .kalip)
        a = try c.decode(String.self, forKey: .a)
        b = try c.decode(String.self, forKey: .b)
        pencereMs = try c.decode(Double.self, forKey: .pencereMs)
        okunduMs = try c.decode(Double.self, forKey: .okunduMs)
        seri = try c.decodeIfPresent(Seri.self, forKey: .seri)
        // Bilinmeyen eksik kodu seriyi «yok» saymaz; `nil` + seri null → ara hâl 2 (yükleniyor) dürüst kalır.
        eksik = try c.decodeIfPresent(String.self, forKey: .eksik).flatMap(SKTrainIkiliEksikSeri.init(rawValue:))
        kilitAcik = try c.decode(Bool.self, forKey: .kilitAcik)
        neden = try c.decodeIfPresent(SKTrainIkiliKilitNedeni.self, forKey: .neden)
        canli = try c.decode(SKTrainIkiliCanli.self, forKey: .canli)
    }
}

/// `IkiliGorunurDurumSemasi` (S-P10-1) — `TurDto.gorunurDurum`, kalıp ikili (pilot kare 2–4). Tahmin başına kilit
/// (`pencereMs`, `kilitMs`, `tahminAdim`, `tahmin` = adım × STEP) ve sonuç (`olcum`, `bolge`, `isabet`, `fark`);
/// ölçülmemiş tahminde sonuç alanları `nil`. `deneme` = sunucunun kaçan seri deneme sayısı (ara hâl 4). Her sayı
/// sunucunun (KARAR 61 · T1). Alanlar Zod ile birebir (T9; iç `tahminler[]` ve `sayac` nesneleri T9 iç satırı). Ham
/// JSON'dan `init?`; bir tahmin çözülemezse bütün durum `nil` (yarım liste yok — P09 emsali).
struct SKTrainIkiliGorunurDurumu: Equatable {
    struct Cift: Equatable {
        let a: String
        let b: String

        init?(_ h: SKHamJSON) {
            guard case .metin(let a) = h["a"], case .metin(let b) = h["b"] else { return nil }
            self.a = a
            self.b = b
        }
    }
    /// `sayac` — turdan (pilot kare 1: SON ÇİFT · SON ÖLÇÜM · TURUN `olculen`/`boyu`).
    struct Sayac: Equatable {
        let olculen: Int
        let boyu: Int
        let isabet: Int
        let sonCift: Cift?
        let sonOlcum: Double?
    }
    struct Tahmin: Equatable, Identifiable {
        let id: String
        let n: Int
        let a: String
        let b: String
        let pencereMs: Double
        let kilitMs: Double
        let tahminAdim: Int
        let tahmin: Double
        let deneme: Int
        let st: SKTrainIkiliDurumu
        let olcum: SKTrainIkiliOlcum?
        let bolge: SKTrainIkiliBolgesi?
        let tahminBolge: SKTrainIkiliBolgesi
        let isabet: Bool?
        let fark: Double?
        let eksikSeri: SKTrainIkiliEksikSeri?
        /// Gecikmeli olayın cümlesi (`train:p10.olay.*`; bekliyor → ölçüldü/void); anlık ölçümde `nil`.
        let olay: SKCumleSatiri?

        init?(_ h: SKHamJSON) {
            func tam(_ x: SKHamJSON) -> Int? { x.sayi.flatMap { Int(exactly: $0) } }
            func bolge(_ x: SKHamJSON) -> SKTrainIkiliBolgesi? {
                if case .metin(let s) = x { return SKTrainIkiliBolgesi(rawValue: s) }
                return nil
            }
            guard case .metin(let id) = h["id"], let n = tam(h["n"]), n >= 1,
                  case .metin(let a) = h["a"], case .metin(let b) = h["b"],
                  let pencereMs = h["pencereMs"].sayi, let kilitMs = h["kilitMs"].sayi,
                  let tahminAdim = tam(h["tahminAdim"]), let tahmin = h["tahmin"].sayi, let deneme = tam(h["deneme"]),
                  case .metin(let s) = h["st"], let st = SKTrainIkiliDurumu(rawValue: s),
                  let tahminBolge = bolge(h["tahminBolge"]) else { return nil }
            // Dolu ama çözülemeyen sonuç alanı yarım satır doğurmaz: bütün tahmin düşer.
            let olcum = SKTrainIkiliOlcum(h["olcum"])
            if !h["olcum"].bos, olcum == nil { return nil }
            let bolgeSonucu = bolge(h["bolge"])
            if !h["bolge"].bos, bolgeSonucu == nil { return nil }
            var eksik: SKTrainIkiliEksikSeri? = nil
            if case .metin(let e) = h["eksikSeri"] {
                guard let x = SKTrainIkiliEksikSeri(rawValue: e) else { return nil }
                eksik = x
            }
            self.id = id; self.n = n; self.a = a; self.b = b
            self.pencereMs = pencereMs; self.kilitMs = kilitMs; self.tahminAdim = tahminAdim; self.tahmin = tahmin
            self.deneme = deneme; self.st = st; self.olcum = olcum; self.bolge = bolgeSonucu; self.tahminBolge = tahminBolge
            if case .mantik(let i) = h["isabet"] { isabet = i } else { isabet = nil }
            fark = h["fark"].sayi; eksikSeri = eksik; olay = SKCumleSatiri(h["olay"])
        }
    }

    let tahminler: [Tahmin]
    let sayac: Sayac
    let turYeri: SKTrainTurYeri?
    /// Çiftin canlı spot fiyatı (Server `canli`); okunamazsa `nil` = OFFLINE.
    let canli: SKTrainIkiliCanli?

    init?(_ g: [String: SKHamJSON]?) {
        guard let g else { return nil }
        let h = SKHamJSON.nesne(g)
        func tam(_ x: SKHamJSON) -> Int? { x.sayi.flatMap { Int(exactly: $0) } }
        let s = h["sayac"]
        guard case .dizi(let dizi) = h["tahminler"], let olculen = tam(s["olculen"]), let boyu = tam(s["boyu"]), boyu >= 1,
              let isabet = tam(s["isabet"]) else { return nil }
        var tahminler: [Tahmin] = []
        for x in dizi {
            guard let t = Tahmin(x) else { return nil }
            tahminler.append(t)
        }
        self.tahminler = tahminler
        sayac = Sayac(olculen: olculen, boyu: boyu, isabet: isabet, sonCift: Cift(s["sonCift"]), sonOlcum: s["sonOlcum"].sayi)
        turYeri = SKTrainTurYeri(h["turYeri"])
        canli = SKTrainIkiliCanli(h["canli"])
    }
}

/// İstemcinin kurduğu P10 istekleri — TEK yer (sözleşme probu: her çıktı Server `IkiliOnizlemeSorgusuSemasi` /
/// `IkiliKararGovdesiSemasi`ndan geçer, `sk_train_guard` T10). Sembol YALNIZ coin kodu: `USDT` eki Server'ındır (P09
/// grafik 400 dersi, plan §3 ders 4); istemcinin elindeki parite adı buradan geçerek kesilir. `tahminAdim` tamsayı,
/// ondalık gönderilmez (tahmin = adım × STEP sunucuda).
enum SKTrainIkiliIstek {
    /// «BTCUSDT» → «BTC»; coin kodu değişmez. Kodlar sunucunun listesinden büyük harfle gelir (`A_SYMS` · `B_SYMS`);
    /// büyütme yapılmaz (biçim kapısı Server Zod'u: `^[A-Z0-9]{2,10}$`).
    static func coin(_ sembol: String) -> String {
        sembol.hasSuffix("USDT") && sembol.count > 4 ? String(sembol.dropLast(4)) : sembol
    }

    /// `GET /sefer/:id/onizleme?a=&b=` sorgusu (sıra: a, b).
    static func onizlemeSorgusu(a: String, b: String) -> [(ad: String, deger: String)] {
        [("a", coin(a)), ("b", coin(b))]
    }

    /// `POST /sefer/:id/tur` `karar` gövdesi (`kalip: ikili`). `pencereMs` önizlemenin penceresi (aynen geri gider).
    static func kilitKarari(a: String, b: String, pencereMs: Double, tahminAdim: Int) -> [String: SKHamJSON] {
        ["a": .metin(coin(a)), "b": .metin(coin(b)), "pencereMs": .sayi(pencereMs), "tahminAdim": .sayi(Double(tahminAdim))]
    }
}

// MARK: - sikisma (P15) · I-P15a-1 ← Server S-P15-1 · S-P15-1m (e7bd0c42, Onay 227)

/// P15 akış sınıfı (Server `AKIS_SINIFLARI`, pilot `flowClass`): on ZORUNLU AKIŞ · off AKIŞ YOK · part KISMEN ÖLÇÜLDÜ.
/// Sınıfı YALNIZ sunucu koyar (sayılarla tutarlılığı Server Zod'u sınar); istemci hesaplamaz. Sözü `train:p15.akis.<kod>`.
enum SKTrainAkisSinifi: String, Decodable, CaseIterable, SKHosgoruluSayim {
    case on, off, part
    case bilinmeyen = "·bilinmeyen·"

    static var allCases: [SKTrainAkisSinifi] { [.on, .off, .part] }
}

/// P15 seçimi (Server `SIKISMA_SON_SECIMLERI`): GİT · TERS · GEÇ; seçimsiz kapanan çağrı `YOK` (yalnız sunucu yazar).
enum SKTrainSikismaSecimi: String, Decodable, CaseIterable, SKHosgoruluSayim {
    case GIT, TERS, GEC, YOK
    case bilinmeyen = "·bilinmeyen·"

    static var allCases: [SKTrainSikismaSecimi] { [.GIT, .TERS, .GEC, .YOK] }
}

/// Zorla kapanan taraf (`P15SonEmirSemasi.taraf`, pilot «short çıktı / long çıktı»).
enum SKTrainZorlaTaraf: String, Decodable, CaseIterable, SKHosgoruluSayim {
    case short, long
    case bilinmeyen = "·bilinmeyen·"

    static var allCases: [SKTrainZorlaTaraf] { [.short, .long] }
}

/// `SikismaSonucSemasi.sonucTuru` — kırılım tuttu · geri döndü.
enum SKTrainSikismaSonucTuru: String, Decodable, CaseIterable, SKHosgoruluSayim {
    case tuttu, geriDondu
    case bilinmeyen = "·bilinmeyen·"

    static var allCases: [SKTrainSikismaSonucTuru] { [.tuttu, .geriDondu] }
}

/// Ham JSON dalını aynı ağaçla `Decodable` tipe çözer (gorunurDurum · sonuc · karne ham gelir); şekil tutmazsa `nil`.
private func skP15Coz<T: Decodable>(_ h: SKHamJSON?) -> T? {
    guard let h, case .nesne = h, let veri = try? JSONEncoder().encode(h) else { return nil }
    return try? JSONDecoder().decode(T.self, from: veri)
}

/// `AkisRozetiSemasi` (S-P15-1) — zorunlu akış rozeti; toplamlar ALT SINIR. Okuma yok/hata → `part`, dört sayı `nil`,
/// `kismi` true. `$` alanları (`sikisan$` · `karsi$`) Swift'te `…Usd` (T9 eşlemesi `$` → `Usd`); USD tutarı sunucunun.
struct SKTrainAkisRozeti: Decodable, Equatable {
    let sinif: SKTrainAkisSinifi
    let sikisanUsd: Double?
    let karsiUsd: Double?
    let nSikisan: Int?
    let nKarsi: Int?
    let kismi: Bool

    private enum CodingKeys: String, CodingKey {
        case sinif, nSikisan, nKarsi, kismi
        case sikisanUsd = "sikisan$"
        case karsiUsd = "karsi$"
    }
}

/// `AkisKapsamSemasi` — akış dinleyicisinin kapsamı (TAM · ALT SINIR / KISMİ · ALT SINIR); `kapsamBas` dinlemenin
/// başladığı an (ms). Okunamazsa üst alan `nil` («—»).
struct SKTrainAkisKapsami: Decodable, Equatable {
    let tam: Bool
    let kapsamBas: Int?
}

/// X20 · S-P15-K: ders kartının akış kapsamı (`KartAkisKapsamSemasi` = `{olcum: AkisKapsam | null}`).
struct SKTrainKartAkisKapsami: Decodable, Equatable {
    let olcum: SKTrainAkisKapsami?
}

/// X20 · S-P15-K: kartın akış kapsam satırının hâli — yalnız Server alanından (kalıp adı / ders kimliği OKUNMAZ, KARAR 61).
/// `nil` = satır yok (alan yok ya da null) · `.okunamadi` = «—» · `.tam` / `.kismi` = `sk.train.p15.kapsam.tam|kismi`.
enum SKTrainKartKapsamHali: Equatable {
    case okunamadi, tam, kismi

    static func hal(_ k: SKTrainKartAkisKapsami?) -> SKTrainKartKapsamHali? {
        guard let k else { return nil }
        guard let o = k.olcum else { return .okunamadi }
        return o.tam ? .tam : .kismi
    }
}

/// `P15SonEmirSemasi` — son zorunlu emir (zorla kapanan TARAF, emrin USD'si, borsa zamanı).
struct SKTrainP15SonEmir: Decodable, Equatable {
    let sembol: String
    let taraf: SKTrainZorlaTaraf
    let usd: Double
    let zamanMs: Int
}

/// `P15BuMumSemasi` — açık 15m mumun açılışından beri zorla çıkan short/long (alt sınır) + alıcı taker payı (0…1;
/// hacim 0 ya da okuma yok → `nil` «—»). `short$` · `long$` Swift'te `shortUsd` · `longUsd`.
struct SKTrainP15BuMum: Decodable, Equatable {
    let sembol: String
    let mumMs: Int
    let shortUsd: Double?
    let longUsd: Double?
    let nShort: Int?
    let nLong: Int?
    let kismi: Bool
    let takerPayi: Double?

    private enum CodingKeys: String, CodingKey {
        case sembol, mumMs, nShort, nLong, kismi, takerPayi
        case shortUsd = "short$"
        case longUsd = "long$"
    }
}

/// `P15IzlemeSemasi` (S-P15-1) — `SeferDto.p15Izleme`, sikisma nöbeti. Satırlar P03 ızgarasıyla AYNI şema
/// (`SKTrainP03IzlemeSatiri`, ortak parça); `sonEmirler` en yeni önce ≤ 4; `cagriRozeti` yalnız karar bekleyen çağrıda
/// (seçimden sonra rozet `gorunurDurum.akis`ta donar). Çağrı `turId` ile değil `sembol` + `kirilimMumMs` ile tanınır.
struct SKTrainP15Izleme: Decodable, Equatable {
    struct CagriRozeti: Decodable, Equatable {
        let sembol: String
        let kirilimMumMs: Int
        /// Kırılım yönü: 1 yukarı · -1 aşağı.
        let yon: Int
        let akis: SKTrainAkisRozeti
        let takerPayi: Double?
    }

    let satirlar: [SKTrainP03IzlemeSatiri]
    let akisKapsam: SKTrainAkisKapsami?
    let sonEmirler: [SKTrainP15SonEmir]
    let buMum: [SKTrainP15BuMum]
    let cagriRozeti: CagriRozeti?
}

/// `SikismaOnizlemeDtoSemasi` (`GET /sefer/:id/onizleme`, kalıp sikisma) — akış dinleyicisinin kapsamı.
struct SKTrainSikismaOnizlemeDTO: Decodable, Equatable {
    let kalip: String
    let akisKapsam: SKTrainAkisKapsami?
}

/// `SikismaGorunurDurumSemasi` (S-P15-1) — `TurDto.gorunurDurum`, kalıp sikisma. `akis`/`takerPayi` seçimde DONAR (açıkken
/// canlı rozet `SKTrainP15Izleme.cagriRozeti`nde); `turYeri` P03 kuralı (seçimsizde `nil`). Ham JSON'dan `init?`.
struct SKTrainSikismaGorunurDurumu: Decodable, Equatable {
    let secim: SKTrainSikismaSecimi?
    let sonKararMs: Int
    let puanlanan: Int
    let puanMumu: Int
    let akis: SKTrainAkisRozeti?
    let takerPayi: Double?
    let turYeri: SKTrainTurYeri?

    private enum CodingKeys: String, CodingKey {
        case secim, sonKararMs, puanlanan, puanMumu, akis, takerPayi, turYeri
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        secim = try c.decodeIfPresent(SKTrainSikismaSecimi.self, forKey: .secim)
        sonKararMs = try c.decode(Int.self, forKey: .sonKararMs)
        puanlanan = try c.decode(Int.self, forKey: .puanlanan)
        puanMumu = try c.decode(Int.self, forKey: .puanMumu)
        akis = try c.decodeIfPresent(SKTrainAkisRozeti.self, forKey: .akis)
        takerPayi = try c.decodeIfPresent(Double.self, forKey: .takerPayi)
        turYeri = SKTrainTurYeri(try c.decodeIfPresent(SKHamJSON.self, forKey: .turYeri))
    }

    init?(_ h: SKHamJSON?) {
        guard let d: SKTrainSikismaGorunurDurumu = skP15Coz(h) else { return nil }
        self = d
    }
}

/// `SikismaSonucSemasi` (S-P15-1) — `TurDto.sonuc`, kalıp sikisma (M. kapanış). `giris` `nil` = işlem yok (GEÇ / seçimsiz)
/// → `brutP1x`/`netP1x` `nil`, ücretler 0. `yon` kırılım yönü (TERS'te pozisyon tersi). Sayılar sunucunun (KARAR 61).
struct SKTrainSikismaSonucu: Decodable, Equatable {
    let sonucTuru: SKTrainSikismaSonucTuru
    let sayilir: Bool
    let secim: SKTrainSikismaSecimi
    let yon: Int
    let seviye: Double
    let ust: Double
    let alt: Double
    let kirilimFiyati: Double
    let acildiMs: Int
    let sonKararMs: Int
    let secimMs: Int?
    let giris: Double?
    let cikis: Double
    let cikisMumMs: Int
    let tuttu: Bool
    let islem: Bool
    let brutP1x: Int?
    let ucretGirisP1x: Int
    let ucretCikisP1x: Int
    let netP1x: Int?
    let basaBasYuzdesi: Double
    let akis: SKTrainAkisRozeti?
    let takerPayi: Double?
    let kaynakIzi: String

    init?(_ h: SKHamJSON?) {
        guard let s: SKTrainSikismaSonucu = skP15Coz(h) else { return nil }
        self = s
    }
}

/// `SikismaKarnesiSemasi` (S-P15-1) — `SeferDto.karne` / `araKarne`, kalıp sikisma (pilot kare 4 iki tablo + kare 5).
/// `akis` akış sınıfına göre (N · TUT · DÖN), `secim` seçime göre (N · NET; işlem yoksa `nil`); toplamlar sunucunun.
/// `cumle` sefer sürerken `nil`; `puan` her zaman null (KARAR 32 a/148) — alan taşınır, değer okunmaz.
struct SKTrainSikismaKarnesi: Decodable, Equatable {
    struct Sayim: Decodable, Equatable {
        let n: Int
        let tuttu: Int
        let geriDondu: Int
    }
    struct Akis: Decodable, Equatable {
        let on: Sayim
        let off: Sayim
        let part: Sayim
    }
    struct SecimSatiri: Decodable, Equatable {
        let n: Int
        let netP1x: Int?
    }
    struct Secim: Decodable, Equatable {
        let GIT: SecimSatiri
        let TERS: SecimSatiri
        let GEC: SecimSatiri
        let YOK: SecimSatiri
    }
    struct VoidSatiri: Decodable, Equatable {
        let n: Int
        let ucretP1x: Int
    }

    let akis: Akis
    let secim: Secim
    let kirilim: Int
    /// X27 (Server 40cf238a): puanı biten SEÇİMLİ çağrılar (GİT + TERS + GEÇ; YOK, süren, VOID sayılmaz) — istemci saymaz
    /// (KARAR 61). Alan X27'den önce saklanan karneJson'larda yok → `nil` (isteğe bağlı; orkestra kararı).
    let sayilan: Int?
    let tuttu: Int
    let geriDondu: Int
    let brutP1x: Int
    let ucretP1x: Int
    let netP1x: Int
    let void: VoidSatiri
    let cumle: [SKCumleSatiri]?
    /// Server `z.null()`: her zaman `nil`; P15 karnesi puan taşımaz.
    let puan: SKHamJSON?

    private enum CodingKeys: String, CodingKey {
        case akis, secim, kirilim, sayilan, tuttu, geriDondu, brutP1x, ucretP1x, netP1x, void, cumle, puan
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        akis = try c.decode(Akis.self, forKey: .akis)
        secim = try c.decode(Secim.self, forKey: .secim)
        kirilim = try c.decode(Int.self, forKey: .kirilim)
        sayilan = try c.decodeIfPresent(Int.self, forKey: .sayilan)
        tuttu = try c.decode(Int.self, forKey: .tuttu)
        geriDondu = try c.decode(Int.self, forKey: .geriDondu)
        brutP1x = try c.decode(Int.self, forKey: .brutP1x)
        ucretP1x = try c.decode(Int.self, forKey: .ucretP1x)
        netP1x = try c.decode(Int.self, forKey: .netP1x)
        void = try c.decode(VoidSatiri.self, forKey: .void)
        // Bir cümle satırı çözülemezse bütün cümle `nil` (yarım cümle yok — P09 emsali).
        if let ham = try c.decodeIfPresent([SKHamJSON].self, forKey: .cumle) {
            let satirlar = ham.compactMap(SKCumleSatiri.init)
            cumle = satirlar.count == ham.count ? satirlar : nil
        } else {
            cumle = nil
        }
        puan = nil
    }

    init?(_ h: SKHamJSON?) {
        guard let k: SKTrainSikismaKarnesi = skP15Coz(h) else { return nil }
        self = k
    }
}

/// P15 isteklerinin TEK kurucusu (`SikismaKarariSemasi`, `.strict()`): gövde YALNIZ `secim` taşır — `akis` / `takerPayi`
/// rozetini yalnız sunucu yazar (sözleşme probu bunu Server Zod'una karşı sınar). `YOK` gönderilemez (sunucunun).
enum SKTrainSikismaIstek {
    static func karar(_ secim: SKTrainSikismaSecimi) -> [String: SKHamJSON]? {
        switch secim {
        case .GIT, .TERS, .GEC: return ["secim": .metin(secim.rawValue)]
        case .YOK, .bilinmeyen: return nil
        }
    }
}

// MARK: - itki (P16) · I-P16a-1 ← Server S-P16-1 · S-P16-1m (14701c0c, Onay 235)

/// P16 yolu (Server `ITKI_SONUC_YOLLARI`, pilot STRAIGHT ON · RETEST, THEN GO · REST, THEN GO · IT FAILS): oyuncu dört yoldan
/// birini seçer; piyasanın yolu ayrıca `KARARSIZ` (M mumda karar yok) olabilir. Seçimsiz kart `YOK` (yalnız sunucu yazar).
/// Yolun adını YALNIZ sunucunun anahtarı verir: tam ad `train:p16.yol.<kod>`, kısa ad `train:p16.yolKisa.<kod>` —
/// `p16.durum.yol` («yol: %@») yer tutucusuna istemci KISA adı koyar (`kisaAnahtar`); ad istemcide doğmaz.
enum SKTrainItkiYolu: String, Decodable, CaseIterable, SKHosgoruluSayim {
    case DOGRUDAN, GERI_TEST, DINLENME, BASARISIZ, KARARSIZ, YOK
    case bilinmeyen = "·bilinmeyen·"

    static var allCases: [SKTrainItkiYolu] { [.DOGRUDAN, .GERI_TEST, .DINLENME, .BASARISIZ, .KARARSIZ, .YOK] }

    /// Oyuncunun seçebildiği dört yol (`ITKI_YOLLARI`, karar gövdesi ve karne tembel satırı).
    static var secilebilir: [SKTrainItkiYolu] { [.DOGRUDAN, .GERI_TEST, .DINLENME, .BASARISIZ] }

    /// `p16.yolKisa.<kod>` (Server'da doğmuş söz); KARARSIZ · YOK · bilinmeyen için kısa ad yok → `nil` (çağıran
    /// `p16.durum.kararsiz` / `p16.secimsiz` sözünü seçer).
    var kisaAnahtar: String? {
        switch self {
        case .DOGRUDAN: return "sk.train.p16.yolKisa.DOGRUDAN"
        case .GERI_TEST: return "sk.train.p16.yolKisa.GERI_TEST"
        case .DINLENME: return "sk.train.p16.yolKisa.DINLENME"
        case .BASARISIZ: return "sk.train.p16.yolKisa.BASARISIZ"
        case .KARARSIZ, .YOK, .bilinmeyen: return nil
        }
    }

    /// `p16.yol.<kod>` — seçim düğmesinin tam adı; yalnız dört seçilebilir yol.
    var tamAnahtar: String? {
        switch self {
        case .DOGRUDAN: return "sk.train.p16.yol.DOGRUDAN"
        case .GERI_TEST: return "sk.train.p16.yol.GERI_TEST"
        case .DINLENME: return "sk.train.p16.yol.DINLENME"
        case .BASARISIZ: return "sk.train.p16.yol.BASARISIZ"
        case .KARARSIZ, .YOK, .bilinmeyen: return nil
        }
    }
}

/// Ham JSON dalını aynı ağaçla `Decodable` tipe çözer (gorunurDurum · sonuc · karne ham gelir); şekil tutmazsa `nil`.
private func skP16Coz<T: Decodable>(_ h: SKHamJSON?) -> T? {
    guard let h, case .nesne = h, let veri = try? JSONEncoder().encode(h) else { return nil }
    return try? JSONDecoder().decode(T.self, from: veri)
}

/// `ItkiOlcuSemasi` (S-P16-1) — üç ölçü (pilot «bu mum» `x× · x× · %`): aralık ÷ ATR · hacim ÷ ort. hacim · gövde ÷ aralık × 100.
/// Sayılar sunucunun; istemci hesaplamaz.
struct SKTrainItkiOlcu: Decodable, Equatable {
    let aralikBirim: Double
    let hacimKati: Double
    let govdeYuzdesi: Double
}

/// `ItkiSatiriSemasi` — son itki satırı (nöbet ≤ 3, önizleme 1): itki mumu, yön (1 yukarı · -1 aşağı), piyasanın yolu
/// (henüz yoksa `nil`), bu sefere çağrı açıldı mı (`false` = defterde gri «çağrısız»).
struct SKTrainItkiSatiri: Decodable, Equatable {
    let sembol: String
    let mumMs: Int
    let yon: Int
    let yol: SKTrainItkiYolu?
    /// S-P16-3: yolun karar verdiği mum (kararlı yolda dolu; yol yok ya da KARARSIZ → `nil`). Eski sunucuda alan yok → `nil`.
    let j: Int?
    let cagri: Bool
}

/// `P16IzlemeSatiriSemasi` (S-P16-1) — `SeferDto.p16Izleme` satırı, itki nöbeti (pilot kare 2): aralık birimi (ATR, $) · son
/// fiyat · ort. hacim (önceki VOL_N) · oluşan mumun canlı ölçüsü (`buMum`; çağrı yalnız kapanışta) · son itkiler ≤ 3.
struct SKTrainP16IzlemeSatiri: Decodable, Equatable {
    let sembol: String
    let aralikBirim: Double
    let fiyat: Double
    let ortHacim: Double
    let buMum: SKTrainItkiOlcu?
    let sonItkiler: [SKTrainItkiSatiri]
}

/// `ItkiOnizlemeDtoSemasi` (`GET /sefer/:id/onizleme`, kalıp itki) — son itki · oluşan mumun ölçüsü · piyasanın yolları
/// (son PIYASA_PENCERESI mum; okunamazsa `nil` «—»).
struct SKTrainItkiOnizlemeDTO: Decodable, Equatable {
    struct PiyasaYollari: Decodable, Equatable {
        let DOGRUDAN: Int
        let GERI_TEST: Int
        let DINLENME: Int
        let BASARISIZ: Int
        let KARARSIZ: Int
        let bekleyen: Int
    }

    /// S-P16-3: kararlı dört yolun payı (0–1 oran; KARARSIZ ve bekleyen paydada değil, kararlı itki yoksa hepsi `nil`).
    struct PiyasaPayi: Decodable, Equatable {
        let DOGRUDAN: Double?
        let GERI_TEST: Double?
        let DINLENME: Double?
        let BASARISIZ: Double?
    }

    let kalip: String
    let sonItki: SKTrainItkiSatiri?
    let buMum: SKTrainItkiOlcu?
    let piyasaYollari: PiyasaYollari?
    /// S-P16-3 (opsiyonel çözüm: eski sunucuda alan yok → «—»).
    let piyasaPayi: PiyasaPayi?
    /// S-P16-3: penceredeki bütün itkiler (pilot `hist.length`, «N · 3 COINS»).
    let piyasaToplam: Int?
}

/// `ItkiGorunurDurumSemasi` (S-P16-1) — `TurDto.gorunurDurum`, kalıp itki. `yol` oyuncunun seçimi (seçimsizde `YOK`, karar
/// bekleyende `nil`); `mumSayisi` puanlanan kapanmış mum (0…M); `kayitBekleniyor` sıradaki mum borsa kaydını bekliyor
/// («Borsa kaydı bekleniyor», sayısız ara hâl). `turYeri` P03 kuralı. Ham JSON'dan `init?`.
struct SKTrainItkiGorunurDurumu: Decodable, Equatable {
    let sym: String
    let yon: Int
    let itkiMumMs: Int
    let ol: SKTrainItkiOlcu
    let sonKararMs: Int
    let yol: SKTrainItkiYolu?
    let mumSayisi: Int
    let kayitBekleniyor: Bool
    let turYeri: SKTrainTurYeri?

    private enum CodingKeys: String, CodingKey {
        case sym, yon, itkiMumMs, ol, sonKararMs, yol, mumSayisi, kayitBekleniyor, turYeri
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        sym = try c.decode(String.self, forKey: .sym)
        yon = try c.decode(Int.self, forKey: .yon)
        itkiMumMs = try c.decode(Int.self, forKey: .itkiMumMs)
        ol = try c.decode(SKTrainItkiOlcu.self, forKey: .ol)
        sonKararMs = try c.decode(Int.self, forKey: .sonKararMs)
        yol = try c.decodeIfPresent(SKTrainItkiYolu.self, forKey: .yol)
        mumSayisi = try c.decode(Int.self, forKey: .mumSayisi)
        kayitBekleniyor = try c.decode(Bool.self, forKey: .kayitBekleniyor)
        turYeri = SKTrainTurYeri(try c.decodeIfPresent(SKHamJSON.self, forKey: .turYeri))
    }

    init?(_ h: SKHamJSON?) {
        guard let d: SKTrainItkiGorunurDurumu = skP16Coz(h) else { return nil }
        self = d
    }
}

/// `ItkiSonucSemasi` (S-P16-1) — `TurDto.sonuc`, kalıp itki (puanlama bitince). `yol` piyasanın yolu (KARARSIZ = M mumda karar
/// yok); `isabet` = seçim = yol (KARARSIZ ve seçimsizde `nil`); `j` yolu belirleyen mum (KARARSIZ'da `nil`). Dolum yok → P1X
/// alanı yok (K5: `netP1x` 0). Sayılar sunucunun (KARAR 61).
struct SKTrainItkiSonucu: Decodable, Equatable {
    let sonucTuru: SKTrainItkiYolu
    let sayilir: Bool
    let yol: SKTrainItkiYolu
    let secim: SKTrainItkiYolu
    let isabet: Bool?
    let j: Int?
    let yon: Int
    let itkiMumMs: Int
    let ust: Double
    let alt: Double
    let kapanis: Double
    let ol: SKTrainItkiOlcu
    let kaynakIzi: String

    init?(_ h: SKHamJSON?) {
        guard let s: SKTrainItkiSonucu = skP16Coz(h) else { return nil }
        self = s
    }
}

/// `ItkiKarnesiSemasi` (S-P16-1) — `SeferDto.karne` / `araKarne`, kalıp itki (pilot kare 4–5). `tembel` = puanlanan kartlarda
/// en sık yol ve onun isabeti (hiç puanlanan yoksa `nil`); `kazandi` yalnız karnede (`nil` sürerken). `secim` seçime göre
/// (N · isabet · ıska), `YOK` satırı dahil. `cumle` sefer sürerken `nil`; `puan` her zaman null — alan taşınır, değer okunmaz.
struct SKTrainItkiKarnesi: Decodable, Equatable {
    struct Tembel: Decodable, Equatable {
        let yol: SKTrainItkiYolu
        let isabet: Int
    }
    struct SecimSatiri: Decodable, Equatable {
        let n: Int
        let isabet: Int
        let iska: Int
    }
    struct Secim: Decodable, Equatable {
        let DOGRUDAN: SecimSatiri
        let GERI_TEST: SecimSatiri
        let DINLENME: SecimSatiri
        let BASARISIZ: SecimSatiri
        let YOK: SecimSatiri
    }
    struct VoidSatiri: Decodable, Equatable {
        let n: Int
    }

    let puanlanan: Int
    /// S-P16-3: biten seçimli (sayılan) çağrı sayısı — bekleme satırının «n»i. Eski karnede alan yok → `nil` («—»).
    let sayilan: Int?
    let isabet: Int
    let tembel: Tembel?
    let kararsiz: Int
    let kazandi: Bool?
    let secim: Secim
    let void: VoidSatiri
    let cumle: [SKCumleSatiri]?
    /// Server `z.null()`: her zaman `nil`; P16 karnesi puan taşımaz.
    let puan: SKHamJSON?

    private enum CodingKeys: String, CodingKey {
        case puanlanan, sayilan, isabet, tembel, kararsiz, kazandi, secim, void, cumle, puan
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        puanlanan = try c.decode(Int.self, forKey: .puanlanan)
        sayilan = try c.decodeIfPresent(Int.self, forKey: .sayilan)
        isabet = try c.decode(Int.self, forKey: .isabet)
        tembel = try c.decodeIfPresent(Tembel.self, forKey: .tembel)
        kararsiz = try c.decode(Int.self, forKey: .kararsiz)
        kazandi = try c.decodeIfPresent(Bool.self, forKey: .kazandi)
        secim = try c.decode(Secim.self, forKey: .secim)
        void = try c.decode(VoidSatiri.self, forKey: .void)
        // Bir cümle satırı çözülemezse bütün cümle `nil` (yarım cümle yok — P09 emsali).
        if let ham = try c.decodeIfPresent([SKHamJSON].self, forKey: .cumle) {
            let satirlar = ham.compactMap(SKCumleSatiri.init)
            cumle = satirlar.count == ham.count ? satirlar : nil
        } else {
            cumle = nil
        }
        puan = nil
    }

    init?(_ h: SKHamJSON?) {
        guard let k: SKTrainItkiKarnesi = skP16Coz(h) else { return nil }
        self = k
    }
}

/// P16 isteklerinin TEK kurucusu (`ItkiKarariSemasi`, `.strict()`): gövde YALNIZ `yol` taşır — dört seçilebilir yoldan biri.
/// `KARARSIZ` (piyasanın) ve `YOK` (seçimsiz, motorun) gönderilemez.
enum SKTrainItkiIstek {
    static func karar(_ yol: SKTrainItkiYolu) -> [String: SKHamJSON]? {
        switch yol {
        case .DOGRUDAN, .GERI_TEST, .DINLENME, .BASARISIZ: return ["yol": .metin(yol.rawValue)]
        case .KARARSIZ, .YOK, .bilinmeyen: return nil
        }
    }
}

// MARK: - kabul-ret (P17) · I-P17a-1 ← Server S-P17-1 (48c3889e)

/// P17 okuması (Server `KABUL_RET_OKUMALARI`, pilot `call` acc · rej): KABUL · RET. Kilitle birlikte yazılır, sonra değişmez.
/// Sözü YALNIZ sunucunun anahtarı verir (`train:p17.okuma.<kod>`); bilinmeyen okumanın sözü yok (`nil` → soluk «—»).
enum SKTrainKabulRetOkumasi: String, Decodable, CaseIterable, SKHosgoruluSayim {
    case KABUL, RET
    case bilinmeyen = "·bilinmeyen·"

    static var allCases: [SKTrainKabulRetOkumasi] { [.KABUL, .RET] }

    var metinAnahtari: String? {
        switch self {
        case .KABUL: return "sk.train.p17.okuma.KABUL"
        case .RET: return "sk.train.p17.okuma.RET"
        case .bilinmeyen: return nil
        }
    }
}

/// P17 kilit reddi (Server `KABUL_RET_RET_NEDENLERI` = P04 `BOLGE_RET_NEDENLERI`in dördü + `ZIYARET_YOK`; 400
/// `INVALID_DECISION` · `details.neden` ve önizlemenin `taslak.ret`i). Sıra Server'ınki. P04 `SKTrainBolgeReddi` dört ham
/// değeri taşır, beşinciyi taşımaz → ayrı sayım (ham değerler aynı, söz `train:p17.ret.<kod>`).
enum SKTrainKabulRetReddi: String, Decodable, CaseIterable, SKHosgoruluSayim {
    case MAXZ, FIYATI_KAPSIYOR, FIYATA_YAKIN, TUR_DOLU, ZIYARET_YOK
    case bilinmeyen = "·bilinmeyen·"

    static var allCases: [SKTrainKabulRetReddi] { [.MAXZ, .FIYATI_KAPSIYOR, .FIYATA_YAKIN, .TUR_DOLU, .ZIYARET_YOK] }

    /// `p17.ret.<kod>` (Server'da doğmuş söz; `FIYATA_YAKIN` tutucusu ders sabiti `MINGAP`, çağıranın işi).
    var metinAnahtari: String? {
        switch self {
        case .MAXZ: return "sk.train.p17.ret.MAXZ"
        case .FIYATI_KAPSIYOR: return "sk.train.p17.ret.FIYATI_KAPSIYOR"
        case .FIYATA_YAKIN: return "sk.train.p17.ret.FIYATA_YAKIN"
        case .TUR_DOLU: return "sk.train.p17.ret.TUR_DOLU"
        case .ZIYARET_YOK: return "sk.train.p17.ret.ZIYARET_YOK"
        case .bilinmeyen: return nil
        }
    }
}

/// Önizlemede kilit kapalı sebebi (Server `KABUL_RET_KILIT_NEDENLERI`, ara hâl 2 · 3). MAXZ · TUR_DOLU kilidin 400 sebebiyle
/// AYNI anlam ve söz (`train:p17.ret.<kod>`); HAZIR_DEGIL · OFFLINE `train:p17.kilit.<kod>`.
enum SKTrainKabulRetKilitNedeni: String, Decodable, CaseIterable, SKHosgoruluSayim {
    case MAXZ, TUR_DOLU, HAZIR_DEGIL, OFFLINE
    case bilinmeyen = "·bilinmeyen·"

    static var allCases: [SKTrainKabulRetKilitNedeni] { [.MAXZ, .TUR_DOLU, .HAZIR_DEGIL, .OFFLINE] }

    var metinAnahtari: String? {
        switch self {
        case .MAXZ: return "sk.train.p17.ret.MAXZ"
        case .TUR_DOLU: return "sk.train.p17.ret.TUR_DOLU"
        case .HAZIR_DEGIL: return "sk.train.p17.kilit.HAZIR_DEGIL"
        case .OFFLINE: return "sk.train.p17.kilit.OFFLINE"
        case .bilinmeyen: return nil
        }
    }
}

/// Ham JSON dalını aynı ağaçla `Decodable` tipe çözer (gorunurDurum · karne ham gelir); şekil tutmazsa `nil`.
private func skP17Coz<T: Decodable>(_ h: SKHamJSON?) -> T? {
    guard let h, case .nesne = h, let veri = try? JSONEncoder().encode(h) else { return nil }
    return try? JSONDecoder().decode(T.self, from: veri)
}

/// P04 `uzaklik {fiyat, atr}` P17'de aynı ad ve anlam → aynı tip (yeni tür açılmaz).
extension SKTrainBolgeGorunurDurumu.Bolge.Uzaklik: Decodable {}

/// `KabulRetOlcuSemasi` (S-P17-1) — kilitteki üç ölçü (pilot `hist`; kilitte dondurulur, yalnız kilitten SONRA görünür):
/// fitil payı (0–1; bölge içi aralık 0 ise `nil` «—») · kapanışı bölge içinde olan 1h / 4h mum · ziyaret (≥ 1). Sayılar sunucunun.
struct SKTrainKabulRetOlcu: Decodable, Equatable {
    let fitil: Double?
    let govde1: Int
    let govde4: Int
    let ziyaret: Int
}

/// `KabulRetGorunurDurumSemasi` (S-P17-1) — `TurDto.gorunurDurum`, kalıp `kabul-ret`. Bölge alanları P04 bölgesinin AYNI ad ve
/// anlamı (taraf · durum · uzaklık P04 tipleri; durum sözü `train:p17.durum.*` held DÖNDÜ · broken GEÇTİ, geri kalanı P04'ün);
/// P04'ün `turns`u YOK, yerine `okuma` + `ol` + `dogru` (sonuç anında; bekleyende / VOID'de `nil`). `olay` `train:p17.olay.*`
/// (olay.degdi P04 anahtarı). `sayac` turun sayaçları (P09 emsali, `serbest` sunucudan) · `atr` canlı ATR(14) (okunamazsa
/// `nil`) · `kayitBekleniyor` ara hâl 9. Şekli tutmayan bölge (ör. bu build'in tanımadığı durum kodu) P04 gibi ATLANIR;
/// dış alanlar tutmazsa bütün durum `nil`. Ham JSON'dan `init?`.
struct SKTrainKabulRetGorunurDurumu: Decodable, Equatable {
    struct Bolge: Decodable, Equatable, Identifiable {
        let id: String
        let n: Int
        let round: Int
        let y0: Double
        let y1: Double
        let side: SKTrainBolgeTarafi
        let st: SKTrainBolgeDurumu
        let okuma: SKTrainKabulRetOkumasi
        let ol: SKTrainKabulRetOlcu
        let lockT: Double
        let bitisMs: Double?
        let touchT: Double?
        let resT: Double?
        let closes: Int?
        let lockP: Double
        let touchP: Double?
        let atr: Double
        let wAtr: Double
        let dAtr: Double
        let best: Double?
        let bestAtr: Double?
        /// DÖNME EŞİĞİ (yakın kenar ± AWAY × ATR) · GEÇME KAPANIŞI (uzak kenar) — sunucunun fiyatı, istemci eklemez.
        let tutmaEsigi: Double
        let kirilmaKapanisi: Double
        let puanMumu: Int
        /// Bekleyen bölgede canlı fiyata uzaklık; taze fiyat yoksa ya da beklemiyorsa `nil` (OFFLINE «—»).
        let uzaklik: SKTrainBolgeGorunurDurumu.Bolge.Uzaklik?
        let dogru: Bool?
        let olay: SKCumleSatiri?

        private enum CodingKeys: String, CodingKey {
            case id, n, round, y0, y1, side, st, okuma, ol, lockT, bitisMs, touchT, resT, closes, lockP, touchP, atr, wAtr, dAtr
            case best, bestAtr, tutmaEsigi, kirilmaKapanisi, puanMumu, uzaklik, dogru, olay
        }

        init(from decoder: Decoder) throws {
            let c = try decoder.container(keyedBy: CodingKeys.self)
            id = try c.decode(String.self, forKey: .id)
            n = try c.decode(Int.self, forKey: .n)
            round = try c.decode(Int.self, forKey: .round)
            y0 = try c.decode(Double.self, forKey: .y0)
            y1 = try c.decode(Double.self, forKey: .y1)
            // P04 tipleri ağdan çözülmez (hoşgörüsüz, P04 kuralı): tanınmayan taraf / durum bölgeyi düşürür.
            guard let taraf = SKTrainBolgeTarafi(rawValue: try c.decode(String.self, forKey: .side)) else {
                throw DecodingError.dataCorruptedError(forKey: .side, in: c, debugDescription: "P17 bölge tarafı")
            }
            guard let durum = SKTrainBolgeDurumu(rawValue: try c.decode(String.self, forKey: .st)) else {
                throw DecodingError.dataCorruptedError(forKey: .st, in: c, debugDescription: "P17 bölge durumu")
            }
            side = taraf
            st = durum
            okuma = try c.decode(SKTrainKabulRetOkumasi.self, forKey: .okuma)
            ol = try c.decode(SKTrainKabulRetOlcu.self, forKey: .ol)
            lockT = try c.decode(Double.self, forKey: .lockT)
            bitisMs = try c.decodeIfPresent(Double.self, forKey: .bitisMs)
            touchT = try c.decodeIfPresent(Double.self, forKey: .touchT)
            resT = try c.decodeIfPresent(Double.self, forKey: .resT)
            closes = try c.decodeIfPresent(Int.self, forKey: .closes)
            lockP = try c.decode(Double.self, forKey: .lockP)
            touchP = try c.decodeIfPresent(Double.self, forKey: .touchP)
            atr = try c.decode(Double.self, forKey: .atr)
            wAtr = try c.decode(Double.self, forKey: .wAtr)
            dAtr = try c.decode(Double.self, forKey: .dAtr)
            best = try c.decodeIfPresent(Double.self, forKey: .best)
            bestAtr = try c.decodeIfPresent(Double.self, forKey: .bestAtr)
            tutmaEsigi = try c.decode(Double.self, forKey: .tutmaEsigi)
            kirilmaKapanisi = try c.decode(Double.self, forKey: .kirilmaKapanisi)
            puanMumu = try c.decode(Int.self, forKey: .puanMumu)
            uzaklik = try c.decodeIfPresent(SKTrainBolgeGorunurDurumu.Bolge.Uzaklik.self, forKey: .uzaklik)
            dogru = try c.decodeIfPresent(Bool.self, forKey: .dogru)
            olay = (try c.decodeIfPresent(SKHamJSON.self, forKey: .olay)).flatMap(SKCumleSatiri.init)
        }
    }

    /// `sayac` — pilot kare 1–2 (AÇIK BÖLGE · PUANLANAN · DOĞRU OKUMA · «3 YUVADAN n BOŞ»); dördü de sunucunun (KARAR 61).
    struct Sayac: Decodable, Equatable {
        let acik: Int
        let puanlanan: Int
        let dogru: Int
        let serbest: Int
    }

    let bolgeler: [Bolge]
    let kayitBekleniyor: Bool
    let sayac: Sayac
    /// Canlı ATR(14) (son kapanmış 1h'ların Wilder ATR'si, sunucunun); okunamazsa `nil` «—».
    let atr: Double?
    let turYeri: SKTrainTurYeri?
    /// Son TAZE fiyat (Server `canli`); taze değilse `nil` = OFFLINE.
    let canli: SKTrainCanliFiyat?

    private enum CodingKeys: String, CodingKey {
        case bolgeler, kayitBekleniyor, sayac, atr, turYeri, canli
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        bolgeler = try c.decode([SKHamJSON].self, forKey: .bolgeler).compactMap { (h: SKHamJSON) -> Bolge? in skP17Coz(h) }
        kayitBekleniyor = try c.decode(Bool.self, forKey: .kayitBekleniyor)
        sayac = try c.decode(Sayac.self, forKey: .sayac)
        atr = try c.decodeIfPresent(Double.self, forKey: .atr)
        turYeri = SKTrainTurYeri(try c.decodeIfPresent(SKHamJSON.self, forKey: .turYeri))
        canli = SKTrainCanliFiyat(try c.decodeIfPresent(SKHamJSON.self, forKey: .canli))
    }

    init?(_ h: SKHamJSON?) {
        guard let d: SKTrainKabulRetGorunurDurumu = skP17Coz(h) else { return nil }
        self = d
    }
}

/// `KabulRetOnizlemeDtoSemasi` (`GET /sefer/:id/onizleme`, kalıp `kabul-ret`; tur açılmadan ve açık turda) — kilitten ÖNCE
/// taslak kartı: kıstırılmış aralık, taraf, boy/uzaklık (ATR) ve ret nedeni sunucunun (istemci kıstırmaz, ölçmez). `taslak`
/// sorgusuz ya da `atr`/`canli` yokken `nil`. Kilit ölçüleri (`ol`) burada YOK. KABUL/RET tuşu yalnız `kilitAcik` ∧ taslak var ∧
/// `taslak.ret == nil` iken açık (Server kuralı; tanınmayan ret `.bilinmeyen` ≠ nil → tuş kapalı). `serbest` turun boş yuvası.
struct SKTrainKabulRetOnizlemeDTO: Decodable, Equatable {
    struct Taslak: Decodable, Equatable {
        let y0: Double
        let y1: Double
        let side: SKTrainBolgeTarafi
        let wAtr: Double
        let dAtr: Double
        let ret: SKTrainKabulRetReddi?

        private enum CodingKeys: String, CodingKey {
            case y0, y1, side, wAtr, dAtr, ret
        }

        init(from decoder: Decoder) throws {
            let c = try decoder.container(keyedBy: CodingKeys.self)
            y0 = try c.decode(Double.self, forKey: .y0)
            y1 = try c.decode(Double.self, forKey: .y1)
            guard let taraf = SKTrainBolgeTarafi(rawValue: try c.decode(String.self, forKey: .side)) else {
                throw DecodingError.dataCorruptedError(forKey: .side, in: c, debugDescription: "P17 taslak tarafı")
            }
            side = taraf
            wAtr = try c.decode(Double.self, forKey: .wAtr)
            dAtr = try c.decode(Double.self, forKey: .dAtr)
            ret = try c.decodeIfPresent(SKTrainKabulRetReddi.self, forKey: .ret)
        }
    }

    let kalip: String
    let canli: SKTrainRejimCanli?
    let atr: Double?
    let kilitAcik: Bool
    let neden: SKTrainKabulRetKilitNedeni?
    let serbest: Int
    let taslak: Taslak?
    /// Yalnız `HAZIR_DEGIL`: gereken kapanmış mum (`p17.kilit.HAZIR_DEGIL` {{p1}}); sayı sunucunun kapısı (KARAR 61). Eski Server'da `nil`.
    let kilitMum: Int?
}

/// `KabulRetTurKarnesiSemasi` (S-P17-1) — `SeferDto.karne` / `araKarne` tur karnesi (pilot kare 4; sefer = 1 tur). Oranlar
/// `{a, b}` sunucunun iki ucu (istemci bölmez) · `kilitAtrOrt` bölge yoksa `nil` · `void.n` VOID bölge. `puan` her zaman null —
/// alan taşınır, değer okunmaz. Bir cümle satırı çözülemezse bütün cümle `nil` (P09 emsali).
struct SKTrainKabulRetTurKarnesi: Decodable, Equatable {
    /// `kabulRetOran` — `a` / `b` (ör. doğru okuma / sınanan).
    struct Oran: Decodable, Equatable {
        let a: Int
        let b: Int
    }
    struct VoidSatiri: Decodable, Equatable {
        let n: Int
    }

    let okunan: Int
    let ulasti: Int
    let dogru: Oran
    let retDondu: Oran
    let kabulDonmedi: Oran
    let kilitAtrOrt: Double?
    let void: VoidSatiri
    let cumle: [SKCumleSatiri]?
    /// Server `z.null()`: her zaman `nil`.
    let puan: SKHamJSON?
    /// X59 (P04 · P09 · P10 emsali): yalnız SURESI_DOLDU seferde `train:p17.sure.kapandi` (p1 bölge · p2 gün) — o zaman `cumle` nil.
    /// ACIK / BITTI turunda alan yok → `nil`. Bozuk satır yarım çözülmez → `nil`.
    let sureSatiri: SKCumleSatiri?

    private enum CodingKeys: String, CodingKey {
        case okunan, ulasti, dogru, retDondu, kabulDonmedi, kilitAtrOrt, void, cumle, puan, sureSatiri
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        okunan = try c.decode(Int.self, forKey: .okunan)
        ulasti = try c.decode(Int.self, forKey: .ulasti)
        dogru = try c.decode(Oran.self, forKey: .dogru)
        retDondu = try c.decode(Oran.self, forKey: .retDondu)
        kabulDonmedi = try c.decode(Oran.self, forKey: .kabulDonmedi)
        kilitAtrOrt = try c.decodeIfPresent(Double.self, forKey: .kilitAtrOrt)
        void = try c.decode(VoidSatiri.self, forKey: .void)
        cumle = skP17Cumle(try c.decodeIfPresent([SKHamJSON].self, forKey: .cumle))
        puan = nil
        sureSatiri = (try? c.decodeIfPresent(SKHamJSON.self, forKey: .sureSatiri)).flatMap { $0 }.flatMap(SKCumleSatiri.init)
    }

    init?(_ h: SKHamJSON?) {
        guard let k: SKTrainKabulRetTurKarnesi = skP17Coz(h) else { return nil }
        self = k
    }
}

/// `KabulRetKarnesiSemasi` (S-P17-1) — DERS karnesi (pilot kare 5; bütün seferlerden, KARAR 147). `puanlanan` < 3 iken `dogru` ·
/// `ortFitil` · `ortZiyaret` · `kilitAtrOrt` · `cumle` `nil` (sunucu öyle yazar); istemci bekleme cümlesini `puanlanan` ile çizer.
/// `hicUlasilmadi` SINANMADI bölge. `puan` her zaman null.
struct SKTrainKabulRetDersKarnesi: Decodable, Equatable {
    struct Dogru: Decodable, Equatable {
        let ok: Int
        let n: Int
    }

    let okunan: Int
    let puanlanan: Int
    let dogruSayisi: Int
    let dogru: Dogru?
    let ortFitil: Double?
    let ortZiyaret: Double?
    let hicUlasilmadi: Int
    let kilitAtrOrt: Double?
    let cumle: [SKCumleSatiri]?
    /// Server `z.null()`: her zaman `nil`.
    let puan: SKHamJSON?

    private enum CodingKeys: String, CodingKey {
        case okunan, puanlanan, dogruSayisi, dogru, ortFitil, ortZiyaret, hicUlasilmadi, kilitAtrOrt, cumle, puan
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        okunan = try c.decode(Int.self, forKey: .okunan)
        puanlanan = try c.decode(Int.self, forKey: .puanlanan)
        dogruSayisi = try c.decode(Int.self, forKey: .dogruSayisi)
        dogru = try c.decodeIfPresent(Dogru.self, forKey: .dogru)
        ortFitil = try c.decodeIfPresent(Double.self, forKey: .ortFitil)
        ortZiyaret = try c.decodeIfPresent(Double.self, forKey: .ortZiyaret)
        hicUlasilmadi = try c.decode(Int.self, forKey: .hicUlasilmadi)
        kilitAtrOrt = try c.decodeIfPresent(Double.self, forKey: .kilitAtrOrt)
        cumle = skP17Cumle(try c.decodeIfPresent([SKHamJSON].self, forKey: .cumle))
        puan = nil
    }

    init?(_ h: SKHamJSON?) {
        guard let k: SKTrainKabulRetDersKarnesi = skP17Coz(h) else { return nil }
        self = k
    }
}

/// Karne cümlesi: bir satır çözülemezse bütün cümle `nil` (yarım cümle yok — P09 emsali).
private func skP17Cumle(_ ham: [SKHamJSON]?) -> [SKCumleSatiri]? {
    guard let ham else { return nil }
    let satirlar = ham.compactMap(SKCumleSatiri.init)
    return satirlar.count == ham.count ? satirlar : nil
}

/// P17 isteklerinin TEK kurucusu. Karar gövdesi (`KabulRetKarariSemasi`, `.strict()`; tur açılışı `POST /sefer/:id/tur` ve
/// 2.–3. bölge, P04 ile aynı uç): YALNIZ `cizim {a, b, dokunus}` (P04 alanları) + `okuma` (KABUL · RET). Kilit ölçüleri
/// (`ol`) istemciden gidemez; `.bilinmeyen` okuma gönderilmez. Önizleme sorgusu (`KabulRetOnizlemeSorgusuSemasi`): taslağın ham
/// sürüklemesi `a` · `b` · `dokunus` (`1` = tek dokunuş) üçü birlikte, ya da hiçbiri (taslaksız: ATR + kilit durumu).
enum SKTrainKabulRetIstek {
    static func karar(a: Double, b: Double, dokunus: Bool, okuma: SKTrainKabulRetOkumasi) -> [String: SKHamJSON]? {
        switch okuma {
        case .KABUL, .RET:
            return ["cizim": .nesne(["a": .sayi(a), "b": .sayi(b), "dokunus": .mantik(dokunus)]), "okuma": .metin(okuma.rawValue)]
        case .bilinmeyen: return nil
        }
    }

    /// `GET /sefer/:id/onizleme?a=&b=&dokunus=` (sıra: a, b, dokunus; sayı P01 sorgusuyla aynı yazım).
    static func onizlemeSorgusu(a: Double, b: Double, dokunus: Bool) -> [(ad: String, deger: String)] {
        [("a", String(a)), ("b", String(b)), ("dokunus", dokunus ? "1" : "0")]
    }

    /// Taslaksız önizleme (ATR + kilit durumu): boş sorgu.
    static let taslaksizSorgu: [(ad: String, deger: String)] = []
}

// MARK: - akis (P18) · I-P18a-1 ← Server S-P18-1 · S-P18-1m (27ef9b23, Onay 243)

/// P18 okuması (Server `AKIS_OKUMALARI`, pilot `READS`): H UYUM · A EMİLİM · D AYRIŞMA · B DENGE. Oyuncu dördünden birini
/// seçer; piyasanın okumasını da yalnız sunucu yazar. Adı YALNIZ sunucunun anahtarı verir (`train:p18.okuma.<kod>`).
enum SKTrainAkisOkuma: String, Decodable, CaseIterable, SKHosgoruluSayim {
    case H, A, D, B
    case bilinmeyen = "·bilinmeyen·"

    static var allCases: [SKTrainAkisOkuma] { [.H, .A, .D, .B] }

    /// `p18.okuma.<kod>` (Server'da doğmuş söz); bilinmeyen kodda ad yok → `nil` (ad istemcide doğmaz).
    var anahtar: String? {
        switch self {
        case .H: return "sk.train.p18.okuma.H"
        case .A: return "sk.train.p18.okuma.A"
        case .D: return "sk.train.p18.okuma.D"
        case .B: return "sk.train.p18.okuma.B"
        case .bilinmeyen: return nil
        }
    }
}

/// P18 kart durumu (Server `AKIS_KART_DURUMLARI`; tur durumu DEĞİL — motor turu `ACIK` tutar). Etkin: PENCERE · KAYIT · CAGRI;
/// terminal: KILITLI · SECILMEDI · VOID.
enum SKTrainAkisKartDurumu: String, Decodable, CaseIterable, SKHosgoruluSayim {
    case PENCERE, KAYIT, CAGRI, KILITLI, SECILMEDI, VOID
    case bilinmeyen = "·bilinmeyen·"

    static var allCases: [SKTrainAkisKartDurumu] { [.PENCERE, .KAYIT, .CAGRI, .KILITLI, .SECILMEDI, .VOID] }
}

/// VOID nedeni (Server `AKIS_VOID_NEDENLERI`) → `train:p18.void.<kod>` sözü.
enum SKTrainAkisVoidNedeni: String, Decodable, CaseIterable, SKHosgoruluSayim {
    case nodata, offline
    case bilinmeyen = "·bilinmeyen·"

    static var allCases: [SKTrainAkisVoidNedeni] { [.nodata, .offline] }
}

/// Ham JSON dalını aynı ağaçla `Decodable` tipe çözer (gorunurDurum · karne ham gelir); şekil tutmazsa `nil`.
private func skP18Coz<T: Decodable>(_ h: SKHamJSON?) -> T? {
    guard let h, case .nesne = h, let veri = try? JSONEncoder().encode(h) else { return nil }
    return try? JSONDecoder().decode(T.self, from: veri)
}

/// S-P18-1 · P18 kart satırı (`DersKartiDtoSemasi.akis`, opsiyonel): sefer = `sayi` pencere (`ROUND`), `sembolSayisi` coin,
/// `aralik` pencere mumu → `train:p18.kart.sefer` (çoğul `sayi`da). P18 dışında, kanca yokken ve eski Server'da `nil`.
struct SKTrainAkisKartDTO: Decodable, Equatable {
    let sayi: Int
    let sembolSayisi: Int
    let aralik: String
}

/// `AkisSeritNoktasiSemasi` — şerit noktası: dakika açılışı + pencere başından birikimli fark; delikte `nil` (çizim kırık, KESİK).
struct SKTrainAkisSeritNoktasi: Decodable, Equatable {
    let dakikaMs: Int
    let birikimli: Double?
}

/// `AkisHukmuSemasi` — W'nin hükmü (okuma · `dX` · `pX`); yalnız gizlilik kuralı açtığında gelir (kilitten önce gönderilmez).
struct SKTrainAkisHukmu: Decodable, Equatable {
    let W: Int
    let sym: String
    let okuma: SKTrainAkisOkuma
    let dX: Double
    let pX: Double
}

/// `AkisKesikSemasi` — hükmü okunamayan pencere (pilot «KESİK»).
struct SKTrainAkisKesik: Decodable, Equatable {
    let W: Int
    let sym: String
    let kesik: Bool
}

/// `z.union([AkisHukmuSemasi, AkisKesikSemasi])` — hüküm satırı ya hükümdür ya kesik; ikisi de değilse çözüm düşer.
enum SKTrainAkisHukumSatiri: Decodable, Equatable {
    case hukum(SKTrainAkisHukmu)
    case kesik(SKTrainAkisKesik)

    init(from decoder: Decoder) throws {
        if let k = try? SKTrainAkisKesik(from: decoder), k.kesik {
            self = .kesik(k)
        } else {
            self = .hukum(try SKTrainAkisHukmu(from: decoder))
        }
    }
}

/// `P18IzlemeSatiriSemasi` (S-P18-1) — `SeferDto.p18Izleme` satırı, fark nöbeti (pilot kare 2): ATR (`nil` okunamadı) · son
/// 60 dk 1m mumlar · pencere şeritleri · oluşan dakikanın kısmi noktası · gizlilikli hükümler (≤ 5). Sayılar sunucunun.
struct SKTrainP18IzlemeSatiri: Decodable, Equatable {
    struct Mum: Decodable, Equatable {
        let dakikaMs: Int
        let o: Double
        let h: Double
        let l: Double
        let c: Double
    }

    let sembol: String
    let atr: Double?
    let mumlar: [Mum]
    let serit: [SKTrainAkisSeritNoktasi]
    let olusan: SKTrainAkisSeritNoktasi?
    let hukumler: [SKTrainAkisHukumSatiri]
    /// X223 · oluşan pencerenin canlı ölçüsü (`AkisOlusanPenceresiSemasi`). İsteğe bağlı çözülür: alanı taşımayan Server'da
    /// (X223 öncesi) `nil` — satır düşmez. X224 ayna adımı: alan henüz ekrana bağlı değil.
    let pencere: SKTrainAkisOlusanPenceresi?
}

/// X223 `AkisOlusanPenceresiSemasi` — oluşan pencere [W, şimdi] (oluşan dakika DAHİL; pilot `liveWin`): `dX` = (alınan − satılan)
/// ÷ hacim (hacim 0 → 0) · `pX` = (son kapanış − ilk açılış) ÷ ATR (ATR okunamazsa `nil`) · alınan / satılan / hacim taban birim
/// (`hacim` = alınan + satılan, KARAR 158). Sayılar sunucuda (KARAR 146); hüküm değildir.
struct SKTrainAkisOlusanPenceresi: Decodable, Equatable {
    let W: Int
    let dX: Double
    let pX: Double?
    let alinan: Double
    let satilan: Double
    let hacim: Double
}

/// `AkisOlcuSemasi` — kilit sonrası ölçü (sunucu hesaplar, KARAR 146): `dX` · `pX` · alınan / satılan (taban birim) · ATR · okuma.
struct SKTrainAkisOlcu: Decodable, Equatable {
    let dX: Double
    let pX: Double
    let alinan: Double
    let satilan: Double
    let atr: Double
    let okuma: SKTrainAkisOkuma
}

/// `AkisBantSemasi` — kilitten ÖNCE çizilen bantlar: fiyat yatay bandı ($) · fark «itiş yok» bandı.
struct SKTrainAkisBant: Decodable, Equatable {
    let fiyatAlt: Double
    let fiyatUst: Double
    let farkAlt: Double
    let farkUst: Double
}

/// `AkisEtkinKartSemasi` — etkin kart (ara hâl 5–7). `sonKararMs` yalnız CAGRI'da, `deneme` yalnız KAYIT'ta («deneme n / tavan»),
/// `bant` ölçü yazılınca. Hüküm (okuma · dX · pX) bu nesnede YOK — kilitten önce gönderilmez (K4).
struct SKTrainAkisEtkinKart: Decodable, Equatable {
    struct Deneme: Decodable, Equatable {
        let n: Int
        let tavan: Int
    }

    let sym: String
    let W: Int
    let durum: SKTrainAkisKartDurumu
    let sonKararMs: Int?
    let bant: SKTrainAkisBant?
    let seri: [SKTrainAkisSeritNoktasi]
    let deneme: Deneme?
}

/// `AkisDefterSatiriSemasi` — defter satırı (pilot kare 4): okuma / seçim / isabet YALNIZ terminal kartta; `voidNeden` yalnız VOID'de.
struct SKTrainAkisDefterSatiri: Decodable, Equatable {
    let W: Int
    let sym: String
    let durum: SKTrainAkisKartDurumu
    let okuma: SKTrainAkisOkuma?
    let secim: SKTrainAkisOkuma?
    let isabet: Bool?
    let voidNeden: SKTrainAkisVoidNedeni?
}

/// `AkisGorunurDurumSemasi` (S-P18-1) — `TurDto.gorunurDurum`, kalıp akis. `etkinKart` (yoksa `nil`) · `son` = son KİLİTLİ kartın
/// ölçüsü ve isabeti (yoksa `nil`) · `kartlar` defter · `turYeri` (P03 kuralı). Ham JSON'dan `init?`.
struct SKTrainAkisGorunurDurumu: Decodable, Equatable {
    struct Son: Decodable, Equatable {
        let W: Int
        let sym: String
        let secim: SKTrainAkisOkuma
        let ol: SKTrainAkisOlcu
        let isabet: Bool
    }

    let etkinKart: SKTrainAkisEtkinKart?
    let son: Son?
    let kartlar: [SKTrainAkisDefterSatiri]
    let turYeri: SKTrainTurYeri?

    private enum CodingKeys: String, CodingKey {
        case etkinKart, son, kartlar, turYeri
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        etkinKart = try c.decodeIfPresent(SKTrainAkisEtkinKart.self, forKey: .etkinKart)
        son = try c.decodeIfPresent(Son.self, forKey: .son)
        kartlar = try c.decode([SKTrainAkisDefterSatiri].self, forKey: .kartlar)
        turYeri = SKTrainTurYeri(try c.decodeIfPresent(SKHamJSON.self, forKey: .turYeri))
    }

    init?(_ h: SKHamJSON?) {
        guard let d: SKTrainAkisGorunurDurumu = skP18Coz(h) else { return nil }
        self = d
    }
}

/// `AkisOnizlemeDtoSemasi` (`GET /sefer/:id/onizleme`, kalıp akis) — piyasanın okumaları (gizlilik kuralıyla); okunamazsa `nil` «—».
struct SKTrainAkisOnizlemeDTO: Decodable, Equatable {
    /// X132 `piyasaPayi` — okuma başına pay (0–1 oran; KESİK paydada değil). Hükümlü pencere yoksa okuma `nil`; alan yoksa (eski
    /// Server) ya da `piyasa` okunamazsa `nil` → PAY «—».
    struct Pay: Decodable, Equatable {
        let H: Double?
        let A: Double?
        let D: Double?
        let B: Double?

        func oran(_ o: SKTrainAkisOkuma) -> Double? {
            switch o {
            case .H: return H
            case .A: return A
            case .D: return D
            case .B: return B
            case .bilinmeyen: return nil
            }
        }
    }

    let kalip: String
    let piyasa: [SKTrainAkisHukumSatiri]?
    let piyasaPayi: Pay?
}

/// `AkisKarnesiSemasi` (S-P18-2 · e55c7669, P17 emsali) — `SeferDto.karne` / `araKarne`, kalıp akis: `{tur, ders, puan}`.
/// Tur ve ders aynı çekirdeği taşır (pilot kare 5): `tembel` = sayılan kartlarda en sık ölçülen okuma ve onun isabeti (`nil`
/// hiç sayılan yoksa); `kazandi` yalnız karnede; `secim` okumaya göre (N · isabet); `piyasa` ölçülen okuma dağılımı; SEÇİLMEDİ ve
/// VOID sayılmaz. Tur ek olarak SURESI_DOLDU'da `rozet` + `sureSatiri` (`train:p18.sure.kapandi`) taşır; ders, sayılan kartı olan
/// sefer sayısını (`sefer`). `cumle` sürerken tur için `turBitmedi`, ders için sayılan ≥ ROUND olunca. `puan` her zaman null.
struct SKTrainAkisKarnesi: Decodable, Equatable {
    struct Tembel: Decodable, Equatable {
        let okuma: SKTrainAkisOkuma
        let isabet: Int
    }
    struct SecimSatiri: Decodable, Equatable {
        let n: Int
        let isabet: Int
    }
    struct Secim: Decodable, Equatable {
        let H: SecimSatiri
        let A: SecimSatiri
        let D: SecimSatiri
        let B: SecimSatiri
    }
    struct OkumaSayisi: Decodable, Equatable {
        let H: Int
        let A: Int
        let D: Int
        let B: Int
    }
    struct VoidSatiri: Decodable, Equatable {
        let n: Int
        let nodata: Int
        let offline: Int
    }

    /// `AkisTurKarnesiSemasi` — tur = sefer.
    struct Tur: Decodable, Equatable {
        let sayilan: Int
        let isabet: Int
        let tembel: Tembel?
        let kazandi: Bool?
        let secim: Secim
        let piyasa: OkumaSayisi
        let secilmedi: Int
        let void: VoidSatiri
        let cumle: [SKCumleSatiri]?
        /// Server `z.null()`: her zaman `nil`.
        let puan: SKHamJSON?
        /// Yalnız `SURESI_DOLDU` (DENETIM-INIS-SP18-2 İ1); bilinmeyen değer `nil`.
        let rozet: String?
        /// SURESI_DOLDU satırı (`train:p18.sure.kapandi` {p1 sayılan, p2 gün}); çözülemezse `nil`.
        let sureSatiri: SKCumleSatiri?

        private enum CodingKeys: String, CodingKey {
            case sayilan, isabet, tembel, kazandi, secim, piyasa, secilmedi, void, cumle, puan, rozet, sureSatiri
        }

        init(from decoder: Decoder) throws {
            let c = try decoder.container(keyedBy: CodingKeys.self)
            sayilan = try c.decode(Int.self, forKey: .sayilan)
            isabet = try c.decode(Int.self, forKey: .isabet)
            tembel = try c.decodeIfPresent(Tembel.self, forKey: .tembel)
            kazandi = try c.decodeIfPresent(Bool.self, forKey: .kazandi)
            secim = try c.decode(Secim.self, forKey: .secim)
            piyasa = try c.decode(OkumaSayisi.self, forKey: .piyasa)
            secilmedi = try c.decode(Int.self, forKey: .secilmedi)
            void = try c.decode(VoidSatiri.self, forKey: .void)
            cumle = SKTrainAkisKarnesi.cumleCoz(try c.decodeIfPresent([SKHamJSON].self, forKey: .cumle))
            puan = nil
            rozet = (try? c.decodeIfPresent(String.self, forKey: .rozet)).flatMap { $0 == "SURESI_DOLDU" ? $0 : nil }
            sureSatiri = (try c.decodeIfPresent(SKHamJSON.self, forKey: .sureSatiri)).flatMap(SKCumleSatiri.init)
        }
    }

    /// `AkisDersKarnesiSemasi` — oyuncunun bu dersteki bütün seferleri; `sefer` = sayılan kartı olan sefer sayısı.
    struct Ders: Decodable, Equatable {
        let sayilan: Int
        let isabet: Int
        let tembel: Tembel?
        let kazandi: Bool?
        let secim: Secim
        let piyasa: OkumaSayisi
        let secilmedi: Int
        let void: VoidSatiri
        let cumle: [SKCumleSatiri]?
        /// Server `z.null()`: her zaman `nil`.
        let puan: SKHamJSON?
        let sefer: Int

        private enum CodingKeys: String, CodingKey {
            case sayilan, isabet, tembel, kazandi, secim, piyasa, secilmedi, void, cumle, puan, sefer
        }

        init(from decoder: Decoder) throws {
            let c = try decoder.container(keyedBy: CodingKeys.self)
            sayilan = try c.decode(Int.self, forKey: .sayilan)
            isabet = try c.decode(Int.self, forKey: .isabet)
            tembel = try c.decodeIfPresent(Tembel.self, forKey: .tembel)
            kazandi = try c.decodeIfPresent(Bool.self, forKey: .kazandi)
            secim = try c.decode(Secim.self, forKey: .secim)
            piyasa = try c.decode(OkumaSayisi.self, forKey: .piyasa)
            secilmedi = try c.decode(Int.self, forKey: .secilmedi)
            void = try c.decode(VoidSatiri.self, forKey: .void)
            cumle = SKTrainAkisKarnesi.cumleCoz(try c.decodeIfPresent([SKHamJSON].self, forKey: .cumle))
            puan = nil
            sefer = try c.decode(Int.self, forKey: .sefer)
        }
    }

    let tur: Tur
    let ders: Ders
    /// Server `z.null()`: her zaman `nil`; P18 karnesi puan taşımaz.
    let puan: SKHamJSON?

    private enum CodingKeys: String, CodingKey {
        case tur, ders, puan
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        tur = try c.decode(Tur.self, forKey: .tur)
        ders = try c.decode(Ders.self, forKey: .ders)
        puan = nil
    }

    /// Bir cümle satırı çözülemezse bütün cümle `nil` (yarım cümle yok — P09 emsali).
    fileprivate static func cumleCoz(_ ham: [SKHamJSON]?) -> [SKCumleSatiri]? {
        guard let ham else { return nil }
        let satirlar = ham.compactMap(SKCumleSatiri.init)
        return satirlar.count == ham.count ? satirlar : nil
    }

    init?(_ h: SKHamJSON?) {
        guard let k: SKTrainAkisKarnesi = skP18Coz(h) else { return nil }
        self = k
    }
}

/// P18 isteklerinin TEK kurucusu (`AkisKarariSemasi`, iki eylem, `.strict()`): kart aç `{islem:'kart', sym}` — W'yi SUNUCU kendi
/// saatinden belirler, istemci W yollamaz; seç `{islem:'sec', okuma}` — dört okumadan biri. Biçimi tutmayan sembol / bilinmeyen
/// okuma gönderilmez (`nil`).
enum SKTrainAkisIstek {
    static func kart(_ sym: String) -> [String: SKHamJSON]? {
        guard (2...20).contains(sym.count), sym.allSatisfy({ ("A"..."Z").contains($0) || ("0"..."9").contains($0) }) else { return nil }
        return ["islem": .metin("kart"), "sym": .metin(sym)]
    }

    static func sec(_ okuma: SKTrainAkisOkuma) -> [String: SKHamJSON]? {
        switch okuma {
        case .H, .A, .D, .B: return ["islem": .metin("sec"), "okuma": .metin(okuma.rawValue)]
        case .bilinmeyen: return nil
        }
    }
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
    /// S-P12-1 · P12 «Kayıp aynası» (üst düzey, `kisiselSure` emsali; `dersler[]` içinde değil) —
    /// biten P12 seferi yoksa `nil`.
    let kayipAynasi: SKTrainKayipAynasiDTO?
}

/// `KayipAynasiDtoSemasi` (S-P12-1, P12-PLAN §3 · d1 K9) — SON BİTEN P12 seferinin karnesinin ayna alt kümesi.
/// Süreler ms; `hw`/`hl` o taraf yoksa `nil`; `oran` = hl ÷ hw sunucunun sayısı (istemci bölmez, KARAR 61),
/// yalnız `hw > 0 ∧ hl != nil`. `*Bitti` çözülen izleme, `*Izleniyor` süren, `*Void` ayrı ve paydaya girmez.
struct SKTrainKayipAynasiDTO: Decodable, Equatable {
    let n: Int
    let w: Int
    let l: Int
    let hw: Double?
    let hl: Double?
    let oran: Double?
    let h: Int
    let hwTp: Int
    let hwBitti: Int
    let hwIzleniyor: Int
    let hwVoid: Int
    let hlSl: Int
    let hlBitti: Int
    let hlIzleniyor: Int
    let hlVoid: Int
    let netP1x: Int
    let ucretP1x: Int
    let seferId: String
}

extension SKTrainKayipAynasiDTO {
    /// Saf katmanın (`SKP12KarneSunum.ayna`) girdisi — karnenin alan adlarıyla aynı sözlük (alan alan taşıma, hesap yok);
    /// PROGRESS kartı ile oynatıcı karnesi böylece AYNI fonksiyondan çizilir. `nil` alan sözlükte yok («—»).
    var karne: [String: SKHamJSON] {
        var k: [String: SKHamJSON] = [:]
        let tam: [(String, Int)] = [("n", n), ("w", w), ("l", l), ("h", h), ("hwTp", hwTp), ("hwBitti", hwBitti),
                                    ("hwIzleniyor", hwIzleniyor), ("hwVoid", hwVoid), ("hlSl", hlSl), ("hlBitti", hlBitti),
                                    ("hlIzleniyor", hlIzleniyor), ("hlVoid", hlVoid), ("netP1x", netP1x), ("ucretP1x", ucretP1x)]
        for (a, v) in tam { k[a] = .sayi(Double(v)) }
        for (a, v) in [("hw", hw), ("hl", hl), ("oran", oran)] { if let v { k[a] = .sayi(v) } }
        return k
    }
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
