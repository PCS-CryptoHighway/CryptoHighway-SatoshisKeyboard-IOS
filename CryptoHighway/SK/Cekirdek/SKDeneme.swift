//
//  SKDeneme.swift
//  CryptoHighway · SK çekirdeği
//
//  DENEME (TRIAL) — ilk otuz dakikanın adımları
//  ============================================
//
//  Deneme klavyeleri 30 dakika elde kalır ve sırayla açılır: Paragon +30 hemen,
//  Ancient +150 onuncu dakikada, Legendary +250 yirminci dakikada. Son
//  saniyelerde `bitiyor` yanar; süre dolunca klavyeler forge'a döner.
//
//  Kaynak: `sk-prototype/src/sim/trial.ts` + `DEMO.trial`.
//
//  ⚠ ADIM METİNLERİ TAŞINMADI. Yolun on beş adımının her birinin başlığı ve
//    gövdesi oyuncunun OKUDUĞU metindir ("Your first forge", "Shake the
//    crate…"); dil katmanıyla M1-C/M1-E'de doğar. Burada adımın KİMLİĞİ,
//    dakika aralığı, rotası ve hangi modüle bağlı olduğu var — yani
//    çizelgenin iskeleti. Aynı ölçüm iki kez yapıldı: metin taşınınca
//    `strings_doctor` C12 mandalı yükseliyor.
//
import Foundation

public struct SKDenemeAcilimi: Equatable, Sendable {
    public let kademe: SKKademe
    public let arti: Int
    public let anMs: Int
}

public struct SKDenemeEvresi: Equatable, Sendable {
    public let gecenMs: Int
    public let kalanMs: Int
    public let acilanlar: [SKDenemeAcilimi]
    public let sonraki: SKDenemeAcilimi?
    /// Deneme klavyelerinin forge'a dönmesine son saniyeler.
    public let bitiyor: Bool
    public let bitti: Bool
}

public struct SKDenemeAdimi: Equatable, Sendable {
    public let id: String
    public let baslangicDk: Double
    public let bitisDk: Double
    /// Rota yolu; adımın ekranı yoksa `nil`.
    public let rota: String?
    public let modul: String
    /// Bu adımda deneme klavyesi beş dakikalığına geri gelir.
    public let tekrar: SKKademe?
}

public enum SKDeneme {

    public static let sureMs: Int = 30 * 60_000
    /// Kılavuzdan: her deneme klavyesi günde bir kez beş dakikalığına döner.
    public static let tekrarMs: Int = 5 * 60_000
    public static let bitisUyarisiMs: Int = 30_000

    public static let acilimlar: [SKDenemeAcilimi] = [
        SKDenemeAcilimi(kademe: .paragon, arti: 30, anMs: 0),
        SKDenemeAcilimi(kademe: .ancient, arti: 150, anMs: 10 * 60_000),
        SKDenemeAcilimi(kademe: .legendary, arti: 250, anMs: 20 * 60_000),
    ]

    public static func denemeId(_ kademe: SKKademe) -> String { "trial-\(kademe.rawValue)" }

    /// Başlangıç yoksa deneme de yok (`nil`).
    public static func evre(baslangicMs: Int?, simdiMs: Int) -> SKDenemeEvresi? {
        guard let baslangicMs else { return nil }
        let gecen = max(0, simdiMs - baslangicMs)
        let kalan = max(0, sureMs - gecen)
        let acilanlar = acilimlar.filter { $0.anMs <= gecen }
        let sonraki = kalan > 0 ? acilimlar.first { $0.anMs > gecen } : nil
        return SKDenemeEvresi(gecenMs: gecen, kalanMs: kalan, acilanlar: acilanlar,
                              sonraki: sonraki,
                              bitiyor: kalan > 0 && kalan <= bitisUyarisiMs,
                              bitti: kalan <= 0)
    }

    /// İlk otuz dakikanın adımları — metinsiz (dosya başlığı).
    public static let yol: [SKDenemeAdimi] = [
        SKDenemeAdimi(id: "arcade", baslangicDk: 1, bitisDk: 2, rota: "/arcade", modul: "arcade", tekrar: nil),
        SKDenemeAdimi(id: "forge", baslangicDk: 2, bitisDk: 4, rota: "/forge", modul: "forge", tekrar: nil),
        SKDenemeAdimi(id: "pack", baslangicDk: 4, bitisDk: 6, rota: "/packs", modul: "packs", tekrar: nil),
        SKDenemeAdimi(id: "terminal", baslangicDk: 6, bitisDk: 9, rota: "/terminal", modul: "terminal", tekrar: .paragon),
        SKDenemeAdimi(id: "merge-fall", baslangicDk: 9, bitisDk: 10, rota: "/merge-fall", modul: "mergeFall", tekrar: nil),
        SKDenemeAdimi(id: "ancient", baslangicDk: 10, bitisDk: 10, rota: nil, modul: "terminal", tekrar: .ancient),
        SKDenemeAdimi(id: "duel", baslangicDk: 10, bitisDk: 14, rota: "/arena/duel", modul: "duel", tekrar: nil),
        SKDenemeAdimi(id: "lfa", baslangicDk: 14, bitisDk: 17, rota: "/lfa", modul: "lfa", tekrar: nil),
        SKDenemeAdimi(id: "craft", baslangicDk: 17, bitisDk: 20, rota: "/terminal", modul: "craft", tekrar: nil),
        SKDenemeAdimi(id: "legendary", baslangicDk: 20, bitisDk: 20, rota: nil, modul: "terminal", tekrar: .legendary),
        SKDenemeAdimi(id: "manipulation", baslangicDk: 20, bitisDk: 24, rota: "/launch", modul: "manipulation", tekrar: nil),
        SKDenemeAdimi(id: "royale", baslangicDk: 24, bitisDk: 27, rota: "/arena/royale", modul: "royale", tekrar: nil),
        SKDenemeAdimi(id: "boards", baslangicDk: 24, bitisDk: 27, rota: "/leaderboards", modul: "boards", tekrar: nil),
        SKDenemeAdimi(id: "legend", baslangicDk: 27, bitisDk: 29.5, rota: "/legend", modul: "legend", tekrar: nil),
        SKDenemeAdimi(id: "end", baslangicDk: 29.5, bitisDk: 30, rota: nil, modul: "terminal", tekrar: nil),
    ]

    /// Bu yapıda olmayan modüllerin adımları GÖRÜNMEZ — ekranda hiçbir şey
    /// var olmayan bir yeri göstermesin diye (prototipin kuralı).
    public static func gorunenYol(kurulu: [String: Bool]) -> [SKDenemeAdimi] {
        yol.filter { kurulu[$0.modul] == true }
    }
}
