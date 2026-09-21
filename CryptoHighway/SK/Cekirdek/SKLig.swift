//
//  SKLig.swift
//  CryptoHighway · SK çekirdeği
//
//  ELO VE LİG — düellonun puanı, ligin basamakları
//  ==============================================
//
//  Düello: iki oyuncu aynı sanal bakiyeyle ve kendi klavyesinin kaldıracıyla
//  girer; yüzde PnL'i yüksek olan kazanır. ELO onları bir lige yerleştirir.
//
//  Kaynak: `sk-prototype/src/sim/arena.ts` (ELO ve lig bölümü).
//
//  ⚠ RAKİP ÜRETİCİLERİ BURADA YOK (`duelOpponent`, `royaleBots`): rakip
//    gerçek oyuncudur. Taşınan şey PUANLAMA — kimin kazandığı dışarıdan gelir.
//
import Foundation

/// 0 = kayıp · 0,5 = beraberlik · 1 = kazanç.
public enum SKDuelloSonucu: Double, Sendable {
    case kayip = 0
    case beraberlik = 0.5
    case kazanc = 1
}

public struct SKLigBasamagi: Equatable, Sendable {
    public let id: String
    public let ad: String
    public let esik: Int
}

public enum SKArenaSabitleri {
    public static let bakiye: Double = 1_000
    public static let duelloSureleriMs: [Int] = [60_000, 180_000, 300_000]
    public static let eloBaslangic: Int = 1_200
    public static let eloK: Double = 32
    /// Bu kadar yüzde puan içindeki fark BERABERLİKtir.
    public static let beraberlikBandiYuzde: Double = 0.01
    public static let royaleOyuncu: Int = 20
    public static let royaleHerMs: Int = 10 * 60_000
    public static let royaleLobiMs: Int = 5 * 60_000
    public static let elemeMs: Int = 60_000
    public static let hizliElemeMs: Int = 10_000
}

public enum SKLig {

    public static let basamaklar: [SKLigBasamagi] = [
        SKLigBasamagi(id: "copper", ad: "Copper", esik: 0),
        SKLigBasamagi(id: "iron", ad: "Iron", esik: 1_100),
        SKLigBasamagi(id: "steel", ad: "Steel", esik: 1_300),
        SKLigBasamagi(id: "titanium", ad: "Titanium", esik: 1_500),
        SKLigBasamagi(id: "obsidian", ad: "Obsidian", esik: 1_700),
        SKLigBasamagi(id: "genesis", ad: "Genesis", esik: 1_900),
    ]

    /// Beklenen skor — ELO'nun kendi formülü.
    public static func beklenenSkor(elo: Double, rakipElo: Double) -> Double {
        1 / (1 + pow(10, (rakipElo - elo) / 400))
    }

    public static func eloFarki(elo: Double, rakipElo: Double, sonuc: SKDuelloSonucu,
                                k: Double = SKArenaSabitleri.eloK) -> Int {
        Int((k * (sonuc.rawValue - beklenenSkor(elo: elo, rakipElo: rakipElo)))
            .rounded(.toNearestOrAwayFromZero))
    }

    public static func duelloSonucu(senYuzde: Double, onlarYuzde: Double) -> SKDuelloSonucu {
        if abs(senYuzde - onlarYuzde) < SKArenaSabitleri.beraberlikBandiYuzde { return .beraberlik }
        return senYuzde > onlarYuzde ? .kazanc : .kayip
    }

    public static func lig(elo: Int) -> SKLigBasamagi {
        var bulunan = basamaklar[0]
        for b in basamaklar where elo >= b.esik { bulunan = b }
        return bulunan
    }

    /// Günlük tablo puanı: güçlü rakibe karşı kazanmak daha çok eder.
    public static func duelloPuani(sonuc: SKDuelloSonucu, elo: Double, rakipElo: Double) -> Int {
        if sonuc == .kazanc {
            let oran = rakipElo / max(1, elo)
            return Int((100 * max(0.5, min(2, oran))).rounded(.toNearestOrAwayFromZero))
        }
        return sonuc == .beraberlik ? 40 : 10
    }

    public static func royalePuani(sira: Int) -> Int {
        sira == 1 ? 600 : sira == 2 ? 400 : sira == 3 ? 300 : sira <= 10 ? 120 : 30
    }

    /// Kazanan epic, podyumun kalanı rare kozmetik atar.
    public static func royaleKozmetigi(sira: Int) -> String? {
        sira == 1 ? "epic" : sira <= 3 ? "rare" : nil
    }
}
