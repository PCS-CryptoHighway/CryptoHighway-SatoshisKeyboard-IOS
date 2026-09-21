//
//  SKForge.swift
//  CryptoHighway · SK çekirdeği
//
//  FORGE — bir sonraki basamağın ÖNİZLEMESİ
//  ========================================
//
//  Forge iki soruya cevap verir: *"bir sonraki basamak nedir"* ve *"kaça mal
//  olur"*. Bu dosya o iki cevabı saf hâlde üretir; hiçbir ekran, hiçbir
//  animasyon, hiçbir cümle.
//
//  ═══ KAYNAK ═══════════════════════════════════════════════════════════════
//  `sk-prototype/src/sim/forge.ts` + `tests/forge.test.ts` vektörleri.
//
//  ⚠ 2.496 BASAMAK = 10 Standard seviyesi + 2.486 KEYS basamağı. Standard'ın
//    on seviyesi KEYS istemez; Paragon dönüşümünden itibaren HER basamak bir
//    öncekinden sabit oranda daha çok KEYS ister.
//
//  ⚠ CÜMLELER BURADA YOK. Prototipin `capProblem`ı oyuncuya İngilizce bir
//    cümle döndürüyor ("Your Master is at level 12 …"). Çekirdek o cümleyi
//    TAŞIMAZ, KARARI taşır (`SKForgeEngeli`): hangi engel, hangi sayıyla.
//    Cümle dil katmanıyla M1-D'de doğar. Sebep ölçüldü (2026-09-21): dil
//    katmanından geçmemiş bir literal `strings_doctor` C12 mandalını
//    yükseltir ve çeviriye de erişime de kapalı bir metin bırakır.
//
//  ⚠ `keysFirst` UYDURULMAZ, KALİBRE EDİLİR: iki tam eğri (klavye + Master)
//    hedeflenen günde bitecek şekilde çözülür. Prototipin demo parametreleri
//    `SKForgeParametreleri.prototipDemo` altında ve ADIYLA "demo"dur —
//    2.0'ın gerçek değerleri sunucudan gelecek (M2).
//

import Foundation

public struct SKForgeNesne: Equatable, Sendable {
    public let kademe: SKKademe
    public let arti: Int

    public init(kademe: SKKademe, arti: Int) {
        self.kademe = kademe
        self.arti = arti
    }
}

public enum SKForgeAdimTuru: String, Sendable {
    case level, transform, max
}

public struct SKForgeAdimi: Sendable {
    public let tur: SKForgeAdimTuru
    public let nereden: SKForgeNesne?
    public let nereye: SKForgeNesne?
    /// Merdivendeki sıra numarası; `max`ta yok.
    public let indeks: Int?
}

public struct SKForgeBedeli: Equatable, Sendable {
    public let gold: Int
    public let usd: Int
    /// KEYS'in en küçük birimi (`KEY_PER_KEYS` ile çarpılmış).
    public let key: Int
}

/// Quantum Reforge Master kapısının KARARI — cümlesi değil.
public enum SKForgeEngeli: Equatable, Sendable {
    /// Master yok.
    case masterYok
    /// Eşya Master'ın seviyesini aşıyor.
    case masterSeviyesiDusuk(masterSeviyesi: Int)
    /// Hedef kademe Master'ın kademesinin üstünde.
    case masterKademesiDusuk(gerekenKademe: SKKademe)
}

public struct SKForgeParametreleri: Sendable {
    public let keysFirst: Double
    public let keysRatio: Double
    public let goldBase: Double
    public let usdBase: Double
    public let growth: Double
    public let chanceBps: [SKKademe: Int]
    public let transformChanceBps: Int

    public init(keysFirst: Double, keysRatio: Double, goldBase: Double, usdBase: Double,
                growth: Double, chanceBps: [SKKademe: Int], transformChanceBps: Int) {
        self.keysFirst = keysFirst
        self.keysRatio = keysRatio
        self.goldBase = goldBase
        self.usdBase = usdBase
        self.growth = growth
        self.chanceBps = chanceBps
        self.transformChanceBps = transformChanceBps
    }

    /// Prototipin demo parametreleri (`config/demo-params.ts` · `DEMO.forge`).
    /// **Ürün değeri değildir**: 2.0'ın eğrisi sunucudan gelir (M2).
    public static let prototipDemo: SKForgeParametreleri = {
        let ratio = 1.00137
        return SKForgeParametreleri(
            keysFirst: SKForge.keysIlkAdimiKalibre(hedefGun: 317, gunlukKeys: 90, oran: ratio),
            keysRatio: ratio,
            goldBase: 10,
            usdBase: 100,
            growth: 1.0025,
            chanceBps: [
                .standard: 9_000, .paragon: 7_500, .ancient: 6_000, .legendary: 5_000,
                .ancientLegendary: 4_000, .primal: 3_000, .pal: 0,
            ],
            transformChanceBps: 5_000)
    }()
}

public enum SKForge {

    /// KEYS'in en küçük birimi (`core/format.ts` · `KEY_PER_KEYS`).
    public static let keyPerKeys: Int = 100_000_000

    /// Standard'ın KEYS istemeyen seviyeleri.
    public static let standardBasamaklari: Int = SKKlavyeMerdiveni.bantIndeksi[.standard]!.seviye

    private static func kademeSirasi(_ k: SKKademe) -> Int {
        SKKlavyeMerdiveni.bantlar.firstIndex { $0.id == k }!
    }

    /// Standard +0'dan beri kazanılan seviye. Dönüşüm seviyeyi KORUR:
    /// Standard +10 ile Paragon +0 aynı seviyedir (10).
    public static func genelSeviye(_ nesne: SKForgeNesne) -> Int {
        var n = 0
        for b in SKKlavyeMerdiveni.bantlar {
            if b.id == nesne.kademe { return n + nesne.arti }
            n += b.seviye
        }
        return n
    }

    /// Atılmış basamak: her seviye + her dönüşüm.
    public static func atilanBasamak(_ nesne: SKForgeNesne) -> Int {
        genelSeviye(nesne) + kademeSirasi(nesne.kademe)
    }

    public static let toplamBasamak: Int = atilanBasamak(SKForgeNesne(kademe: .pal, arti: 0))

    public static func sonrakiAdim(_ nesne: SKForgeNesne) -> SKForgeAdimi {
        if nesne.kademe == .pal {
            return SKForgeAdimi(tur: .max, nereden: nil, nereye: nil, indeks: nil)
        }
        let indeks = atilanBasamak(nesne)
        if nesne.arti < SKKlavyeMerdiveni.bantIndeksi[nesne.kademe]!.seviye {
            return SKForgeAdimi(tur: .level, nereden: nesne,
                                nereye: SKForgeNesne(kademe: nesne.kademe, arti: nesne.arti + 1),
                                indeks: indeks)
        }
        let sonraki = SKKlavyeMerdiveni.bantlar[kademeSirasi(nesne.kademe) + 1].id
        return SKForgeAdimi(tur: .transform, nereden: nesne,
                            nereye: SKForgeNesne(kademe: sonraki, arti: 0), indeks: indeks)
    }

    /// KEYS eğrisinin toplamı — ilk basamağın katı olarak.
    static func keysEgriKati(_ oran: Double) -> Double {
        let n = Double(toplamBasamak - standardBasamaklari)
        return (pow(oran, n) - 1) / (oran - 1)
    }

    /// Klavye + Master (iki tam eğri) hedeflenen günde bitecek ilk basamak KEYS'i.
    public static func keysIlkAdimiKalibre(hedefGun: Double, gunlukKeys: Double, oran: Double) -> Double {
        (hedefGun * gunlukKeys) / (2 * keysEgriKati(oran))
    }

    public static func adimBedeli(_ adim: SKForgeAdimi, _ p: SKForgeParametreleri) -> SKForgeBedeli {
        guard adim.tur != .max, let indeks = adim.indeks else {
            return SKForgeBedeli(gold: 0, usd: 0, key: 0)
        }
        let keys = indeks >= standardBasamaklari
            ? p.keysFirst * pow(p.keysRatio, Double(indeks - standardBasamaklari))
            : 0
        // ⚠ YÖN AÇIKÇA VERİLİYOR (`asagi_yuvarlama_guard`): para/eşik
        //   bağlamında yönsüz `.rounded()` yasak, çünkü varsayılan bir
        //   KARAR değil bir kazadır. Buradaki yön aşağı DEĞİL, çünkü bu bir
        //   fiyatlandırma tercihi değil bir PORT: prototipin `Math.round`u
        //   yarımı yukarı atar ve bütün bedeller pozitiftir, dolayısıyla
        //   `.toNearestOrAwayFromZero` onunla bire bir aynıdır. Aşağı
        //   yuvarlamak oyuncunun lehine olurdu ama iki taraf AYRIŞIRDI;
        //   ekonomiyi değiştirmek bir port turunun işi değildir.
        return SKForgeBedeli(
            gold: Int((p.goldBase * pow(p.growth, Double(indeks))).rounded(.toNearestOrAwayFromZero)),
            usd: Int((p.usdBase * pow(p.growth, Double(indeks))).rounded(.toNearestOrAwayFromZero)),
            key: Int((keys * Double(keyPerKeys)).rounded(.toNearestOrAwayFromZero)))
    }

    /// Başarı ihtimali (baz puan). Boost Scroll kesinleştirir.
    public static func ihtimalBps(_ adim: SKForgeAdimi, _ p: SKForgeParametreleri, boost: Bool) -> Int {
        if adim.tur == .max { return 0 }
        if boost { return 10_000 }
        if adim.tur == .transform { return p.transformChanceBps }
        return p.chanceBps[adim.nereden!.kademe] ?? 0
    }

    /// Master kapısı: hiçbir eşya Master'ın seviyesini ve kademesini aşamaz.
    public static func engel(kindMaster: Bool, adim: SKForgeAdimi, master: SKForgeNesne?) -> SKForgeEngeli? {
        if kindMaster || adim.tur == .max { return nil }
        guard let master else { return .masterYok }
        if adim.tur == .level, genelSeviye(adim.nereye!) > genelSeviye(master) {
            return .masterSeviyesiDusuk(masterSeviyesi: genelSeviye(master))
        }
        if adim.tur == .transform, kademeSirasi(master.kademe) < kademeSirasi(adim.nereye!.kademe) {
            return .masterKademesiDusuk(gerekenKademe: adim.nereye!.kademe)
        }
        return nil
    }

    /// Bir eşyayı Paragon dönüşümünden PAL'e taşıyan toplam KEYS.
    public static func tamEgriKeys(_ p: SKForgeParametreleri) -> Double {
        p.keysFirst * keysEgriKati(p.keysRatio)
    }
}
