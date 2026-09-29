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

    // ── M4 · I5-0: düello/royale ödülü ve royale takvimi (arena.ts 100-154) ──
    // Rakip üretmez: kimin elendiği/kazandığı gerçek koltuklardan gelir.

    public static func duelloGold(_ sonuc: SKDuelloSonucu) -> Int {
        sonuc == .kazanc ? 10 : sonuc == .beraberlik ? 5 : 0
    }

    public static func royaleGold(sira: Int) -> Int {
        sira == 1 ? 50 : sira == 2 ? 30 : sira == 3 ? 20 : sira <= 10 ? 5 : 1
    }

    /// Royale piyasaları, dönüş sırasıyla.
    public static let royalePiyasalari: [String] = ["BTC", "ETH", "SOL"]

    /// Royale saatin her onuncu dakikasında başlar; lobi beş dakika önce açılır.
    public static func royaleTakvimi(simdiMs: Double) -> (baslar: Double, lobiAcilir: Double, piyasa: String) {
        let her = Double(SKArenaSabitleri.royaleHerMs)
        let baslar = ((simdiMs + 1) / her).rounded(.up) * her
        return (baslar, baslar - Double(SKArenaSabitleri.royaleLobiMs), royalePiyasasi(baslarMs: baslar))
    }

    public static func royalePiyasasi(baslarMs: Double) -> String {
        let n = Int((baslarMs / Double(SKArenaSabitleri.royaleHerMs)).rounded(.down))
        return royalePiyasalari[((n % royalePiyasalari.count) + royalePiyasalari.count) % royalePiyasalari.count]
    }

    /// Sıradaki elenen: ayaktakiler içinde en düşük PnL (eşitlikte sonraki).
    /// Tek kişi kaldıysa `nil`.
    public static func siradakiElenen(_ koltuklar: [(id: String, pnlYuzde: Double, elendi: Bool)]) -> String? {
        let ayakta = koltuklar.filter { !$0.elendi }
        guard ayakta.count > 1, var en = ayakta.first else { return nil }
        for k in ayakta where k.pnlYuzde <= en.pnlYuzde { en = k }
        return en.id
    }

    /// İlk elenen sonuncu olur; ayakta kalan birinci.
    public static func elenenSirasi(simdiyeDekElenen: Int, oyuncu: Int = SKArenaSabitleri.royaleOyuncu) -> Int {
        oyuncu - simdiyeDekElenen
    }

    /// Sıra adı, sıralamanın gösterdiği gibi: 1st · 2nd · 3rd · 11th · 21st.
    public static func siraAdi(_ n: Int) -> String {
        let yuz = n % 100
        let ek = (11...13).contains(yuz) ? "th" : n % 10 == 1 ? "st" : n % 10 == 2 ? "nd" : n % 10 == 3 ? "rd" : "th"
        return binlik(abs(n)) + ek
    }

    /// `en-US` binlik ayırıcısı (prototipin `fmtInt`i; yerel ayara bağlı değil).
    private static func binlik(_ n: Int) -> String {
        let s = String(n)
        var out = ""
        for (i, c) in s.enumerated() {
            if i > 0 && (s.count - i) % 3 == 0 { out.append(",") }
            out.append(c)
        }
        return out
    }
}
