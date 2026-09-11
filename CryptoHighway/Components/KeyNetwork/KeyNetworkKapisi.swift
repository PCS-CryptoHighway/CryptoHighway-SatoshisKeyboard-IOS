//
//  KeyNetworkKapisi.swift
//  CryptoHighway
//
//  THE WAY IN — kilidin SAF çekirdeği (2026-09-12 · 21.10).
//
//  ═══ İLKE ═════════════════════════════════════════════════════════════════
//  *"Bir sistemdeki ilerleme başka bir sistemin AÇIK YAZILI anahtarıdır.
//  Kilit gizlenemez: koşul da ilerleme de kapının üstünde yazılıdır."*
//
//  Okunamayan bir kapı zorluk değil GÜRÜLTÜDÜR. Zorluk, anahtarı üstünde
//  düz harflerle yazılı olduğu hâlde günlerini alan kapıdır.
//
//  ═══ NİYE SAF ════════════════════════════════════════════════════════════
//  Yalnız `Foundation`. Kapının hâli bir `View` gövdesindeki `if` değil,
//  MUTASYONLA SINANABİLİR bir fonksiyondur. Kural sınanamıyorsa kural değildir.
//
//  ═══ ÇUBUK NE GÖSTERİR, NE GÖSTERMEZ ══════════════════════════════════════
//  İçerik paketinin `ilerleme_yasasi` maddesi: çubuk YALNIZ takılı eşya,
//  sahiplik ve Gold gösterir. DÜŞÜŞ ŞANSI, OLASILIK, SÜRE ve TAHMİNİ SEANS
//  ASLA gösterilmez — belirli bir master'ın düşme şansı Omegatsu başına
//  ≈ %0,002'dir ve böyle bir sayıyı çubuk diye göstermek SAHTE İLERLEMEDİR.
//  Bu yüzden bu çekirdekte süre/olasılık alanı YOKTUR: olmayan alan
//  yanlışlıkla doldurulamaz.
//
//  ═══ GERİ SAYIM YOK ═══════════════════════════════════════════════════════
//  Hiçbir kilit ZAMANLA kısalmaz ve burada hiçbir şey geri saymaz. Tip
//  düzeyinde: bu dosyada `Date` YOKTUR.
//
import Foundation

/// Kapının kimliği. İki kapı var ve ikisinin de sayacı CANLI.
public enum KeyNetworkKapiKimligi: String, CaseIterable, Equatable, Sendable {
    /// Üçüncü yuva — set rozeti ve pasifi. Anahtar: 3 LFA eşyası takmak.
    case ucuncuYuva = "kapi.ucuncu_yuva"
    /// Terminal kapısı — pozisyon açmak. Anahtar: Crypto yuvasında Keyboard.
    case terminal = "kapi.terminal"

    /// Dize anahtarlarının kökü (`wayin.gate.<kok>.*`).
    public var kok: String {
        switch self {
        case .ucuncuYuva: return "wayin.gate.slot"
        case .terminal:   return "wayin.gate.terminal"
        }
    }

    /// Sunucunun eşiği. İKİSİ DE SUNUCU SEMBOLÜNÜN AYNASIDIR:
    ///   · üçüncü yuva → `badge.service.ts` REQUIRED_ITEMS = 3
    ///   · terminal    → `deployment.service.ts` KEYBOARD_ITEM_CODE (1 adet)
    /// Eşik burada UYDURULMAZ; değişecekse önce sunucuda değişir.
    public var esik: Int {
        switch self {
        case .ucuncuYuva: return 3
        case .terminal:   return 1
        }
    }

    /// Kural tipi — sayım mı, takılı mı. Görünüm buna göre çubuk çizer ya da
    /// çizmez; tek bir eşyanın "1/1"i bir ilerleme değildir.
    public var sayimMi: Bool { self == .ucuncuYuva }
}

/// Bir kapının okunmuş hâli. Metin TUTMAZ, ANAHTAR tutar.
public struct KeyNetworkKapi: Equatable, Sendable, Identifiable {
    public let kimlik: KeyNetworkKapiKimligi
    /// Oyuncunun şu anki sayısı — sunucudan gelen canlı sayaç.
    public let ilerleme: Int
    public var id: String { kimlik.rawValue }

    public init(kimlik: KeyNetworkKapiKimligi, ilerleme: Int) {
        self.kimlik = kimlik
        self.ilerleme = max(0, ilerleme)
    }

    /// Kapı AÇIK mı. Tek satır, tek yer: iki görünüm aynı hükmü okur.
    public var acik: Bool { ilerleme >= kimlik.esik }

    /// Ekrana basılacak sayı — YALNIZ sayım kapılarında. Takılı-mı kapısında
    /// `nil`: "1/1" bir ilerleme değil bir evet/hayırdır ve çubuk gibi
    /// göstermek sahte ilerleme üretir.
    public var sayac: (simdi: Int, tavan: Int)? {
        guard kimlik.sayimMi else { return nil }
        return (min(ilerleme, kimlik.esik), kimlik.esik)
    }

    /// Durum dizesinin anahtarı.
    public var durumAnahtari: String { acik ? "wayin.state.open" : "wayin.state.locked" }
}

public enum KeyNetworkAgi {
    /// Ağın çizim SIRASI — üçüncü yuva önce: LFA kapısı, Terminal'in anahtarı
    /// da oradan düşer. Sıra üslup değil kanal sırasıdır.
    public static let sira: [KeyNetworkKapiKimligi] = [.ucuncuYuva, .terminal]

    /// İki kapıyı canlı sayaçlardan kurar. Sayıları ÇAĞIRAN verir; bu
    /// çekirdek veri kaynağı bilmez.
    public static func kapilar(takiliLfaEsya: Int, klavyeTakili: Bool) -> [KeyNetworkKapi] {
        [
            KeyNetworkKapi(kimlik: .ucuncuYuva, ilerleme: takiliLfaEsya),
            KeyNetworkKapi(kimlik: .terminal, ilerleme: klavyeTakili ? 1 : 0),
        ]
    }

    /// Tek bir kapı — şerit bir yüzeyde yalnız KENDİ kapısını gösterir.
    public static func kapi(_ kimlik: KeyNetworkKapiKimligi,
                            takiliLfaEsya: Int,
                            klavyeTakili: Bool) -> KeyNetworkKapi {
        kapilar(takiliLfaEsya: takiliLfaEsya, klavyeTakili: klavyeTakili)
            .first { $0.kimlik == kimlik } ?? KeyNetworkKapi(kimlik: kimlik, ilerleme: 0)
    }

    /// Bu ağda satın alınabilir öge sayısı — SIFIR. Kapılar anahtarla açılır,
    /// parayla değil; ve anahtarın kendisi de oyunun içinden gelir.
    public static let satilikOgeSayisi: Int = 0

    /// Dokunma hedefinin alt sınırı (pt).
    public static let hedefAlaniPt: CGFloat = 44
}
