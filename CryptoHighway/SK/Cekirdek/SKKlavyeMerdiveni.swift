//
//  SKKlavyeMerdiveni.swift
//  CryptoHighway · SK çekirdeği
//
//  KLAVYE MERDİVENİ — 1x'ten 250x'e, 2.490 basamak
//  ===============================================
//
//  Kaldıraç bir AYAR değil EKİPMANdır: kuşanılan klavye onu sabitler. Her `+`
//  0,1x ekler; bir bandın sonunda `+` basılmaz, klavye bir üst kademeye
//  DÖNÜŞÜR — dönüşüm kaldıraç eklemez ve sayaç sıfırlanır (Ancient +1 = 10,1x).
//
//  ═══ KAYNAK ═══════════════════════════════════════════════════════════════
//  `sk-prototype/src/sim/keyboard.ts` ve onun kendi testi
//  (`tests/keyboard.test.ts`). Prototipin test vektörleri `sk_cekirdek_guard`
//  ile birebir karşılaştırılıyor: aynı girdi, aynı çıktı.
//
//  ⚠ İKİ SAYI, İKİ AYRI ŞEY — karıştırılırsa ekonomi yanlış kurulur:
//    · **2.490** toplam SEVİYE: `(250 − 1) / 0,1`.
//    · **2.486** KEYS basamağı: Standard'ın 10 seviyesi KEYS istemez; Paragon
//      dönüşümünden PAL dönüşümüne kadar her seviye VE her dönüşüm ister
//      (2.480 seviye + 6 dönüşüm).
//
//  ⚠ FUN/RANKED — PLAY/CRAFT DEĞİL. Prototip modlara `play`/`craft` diyor;
//    ürün dili **Fun/Ranked** (plan §0.3 KARAR). Sayılar değişmedi, ad
//    değişti: `SKMod.fun` prototipin `play`i, `SKMod.ranked` `craft`ı.
//    Eşlik testi bu eşlemeyi açıkça kurar — "aynı girdi" derken hangi girdi
//    olduğu yazılı olsun.
//

import Foundation

/// Kademe (tier) kimlikleri — prototiple aynı `rawValue`lar.
public enum SKKademe: String, CaseIterable, Sendable {
    case standard
    case paragon
    case ancient
    case legendary
    case ancientLegendary = "ancient-legendary"
    case primal
    case pal
}

/// Bir kademenin bandı.
public struct SKKademeBandi: Sendable {
    public let id: SKKademe
    /// Ekranda görünen ad (kısaltma YOK — prototipin kuralı).
    public let ad: String
    public let baslangic: Double
    public let bitis: Double
    public let seviye: Int
}

/// Oyun modu. Prototipteki `play`/`craft`ın ürün dilindeki karşılığı.
public enum SKMod: String, CaseIterable, Sendable {
    /// Prototipte `play`.
    case fun
    /// Prototipte `craft` — KEYS şeritlerinde sayılan taraf.
    case ranked

    /// Prototip vektörleriyle karşılaştırma için: `fun` ↔ `play`.
    public var prototipAdi: String { self == .fun ? "play" : "craft" }
}

/// Bir batarya = bir pozisyon.
public struct SKBataryaBedeli: Equatable, Sendable {
    public let gold: Double
    public let h2o: Double
}

public enum SKKlavyeMerdiveni {

    public static let bantlar: [SKKademeBandi] = [
        SKKademeBandi(id: .standard, ad: "Standard", baslangic: 1, bitis: 2, seviye: 10),
        SKKademeBandi(id: .paragon, ad: "Paragon", baslangic: 2, bitis: 10, seviye: 80),
        SKKademeBandi(id: .ancient, ad: "Ancient", baslangic: 10, bitis: 25, seviye: 150),
        SKKademeBandi(id: .legendary, ad: "Legendary", baslangic: 25, bitis: 50, seviye: 250),
        SKKademeBandi(id: .ancientLegendary, ad: "Ancient Legendary", baslangic: 50, bitis: 125, seviye: 750),
        SKKademeBandi(id: .primal, ad: "Primal", baslangic: 125, bitis: 250, seviye: 1_250),
        SKKademeBandi(id: .pal, ad: "Primal Ancient Legendary", baslangic: 250, bitis: 250, seviye: 0),
    ]

    public static let bantIndeksi: [SKKademe: SKKademeBandi] =
        Dictionary(uniqueKeysWithValues: bantlar.map { ($0.id, $0) })

    /// 1x → 250x, 0,1x adımlarla.
    public static let toplamSeviye: Int = bantlar.reduce(0) { $0 + $1.seviye }

    /// Paragon dönüşümünden PAL dönüşümüne kadar KEYS isteyen her basamak.
    public static let keysBasamaklari: Int =
        bantlar.filter { $0.id != .standard }.reduce(0) { $0 + $1.seviye } + (bantlar.count - 1)

    /// Kademe + artı → kaldıraç. Yuvarlama prototiple aynı: bir ondalık.
    /// Yön açıkça yazılı (`asagi_yuvarlama_guard`): `Math.round` yarımı
    /// yukarı atar ve kaldıraçlar pozitiftir — `toNearestOrAwayFromZero`
    /// onunla aynıdır. Aşağı yuvarlamak 0,1x'lik basamakları kaydırırdı.
    public static func kaldirac(_ kademe: SKKademe, _ arti: Int) -> Double {
        ((bantIndeksi[kademe]!.baslangic + 0.1 * Double(arti)) * 10)
            .rounded(.toNearestOrAwayFromZero) / 10
    }

    public static func kademeAdi(_ kademe: SKKademe) -> String { bantIndeksi[kademe]!.ad }

    /// Ekrandaki tam ad. PAL'in artısı yoktur.
    public static func klavyeAdi(_ kademe: SKKademe, _ arti: Int) -> String {
        kademe == .pal
            ? "Satoshi's Keyboard Primal Ancient Legendary"
            : "Satoshi's Keyboard \(kademeAdi(kademe)) +\(arti)"
    }

    /// Tek olan Satoshi's Keyboard hiçbir ek taşımaz.
    public static func gorunenAd(kademe: SKKademe, arti: Int, efsane: Bool = false) -> String {
        efsane ? "Satoshi's Keyboard" : klavyeAdi(kademe, arti)
    }

    public static func sonrakiKademe(_ kademe: SKKademe) -> SKKademe? {
        guard let i = bantlar.firstIndex(where: { $0.id == kademe }), i < bantlar.count - 1
        else { return nil }
        return bantlar[i + 1].id
    }

    /// Bir batarya bir pozisyondur. Fun: kaldıraç × 1 gold.
    /// Ranked: kaldıraç × 1 gold + kaldıraç × 1 H2O.
    public static func bataryaBedeli(_ mod: SKMod, kaldirac: Double) -> SKBataryaBedeli {
        SKBataryaBedeli(gold: kaldirac, h2o: mod == .ranked ? kaldirac : 0)
    }

    /// Kaldıraç (KARAR 62): EN `12.5x` · `1.0x` · TR `12,5x` · `1,0x` — tek
    /// ondalık, sonda ASCII `x`. Tek biçimleyici `SKSayi.kaldirac` (K6 · I-K6-1).
    public static func kaldiracYazisi(_ x: Double, dil: SKParaDili) -> String {
        SKSayi.kaldirac(x, dil: dil)
    }

    /// Dilsiz eski kaldıraç (`12.5x`, en-US) — geçiş sarmalayıcısı.
    @available(*, deprecated, message: "K6: dil al — `dil: AppLocale.paraDili` (çağrı yeri I-K6-2…9)")

    public static func kaldiracYazisi(_ x: Double) -> String {
        String(format: "%.1fx", x)
    }
}
