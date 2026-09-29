//
//  SKMergeFallDusus.swift
//  CryptoHighway · SK çekirdeği (M4 · I5-0)
//
//  MERGE FALL KOZMETİK DÜŞÜŞÜ — birleşme başına nadirlik zarı
//  ==========================================================
//
//  Kaynak: `sk-prototype/src/sim/merge-fall.ts` 150-187 (`RARITY_WEIGHTS`,
//  `mfDropRoll`). `SKMergeFall.swift` DOKUNULMAZ (M4 §2.2) — düşüş zarı bu
//  uzantıda yaşar; düşme şansı oradaki `dusmeSansi(kademe:)`dan okunur.
//
//  ⚠ ÖNİZLEME: kozmetiği sunucu basar (M2 envanteri); bu dosya ekranın aynı
//    sonucu önceden gösterebilmesi ve vektör eşliği içindir.
//
import Foundation

extension SKMergeFall {

    public static let nadirliklar: [String] = ["common", "rare", "epic", "relic"]

    /// Yapılan kademe başına, 10.000 üzerinden: common · rare · epic · relic.
    public static let nadirlikAgirliklari: [[Int]] = [
        [10_000, 0, 0, 0],
        [10_000, 0, 0, 0],
        [9_000, 1_000, 0, 0],
        [8_000, 1_700, 300, 0],
        [6_000, 3_000, 900, 100],
        [4_000, 3_500, 2_000, 500],
        [1_000, 3_500, 4_000, 1_500],
    ]

    /// Bir birleşmenin kozmetik zarı. `garanti`: oyuncunun Merge Fall'daki ilk düşüşü.
    public static func kozmetikZari(tohum: String, oyunId: String, indeks: Int, kademe: Int,
                                    garanti: Bool) -> (nadirlik: String, secimBps: Int)? {
        let s = SKHash.tohum("\(tohum):mf-drop:\(oyunId):\(indeks)")
        if !garanti && SKHash.birim(s, 1) >= dusmeSansi(kademe: kademe) { return nil }
        let agirliklar = nadirlikAgirliklari[max(0, min(palKademesi, kademe))]
        var x = SKHash.birim(s, 2) * 10_000
        var nadirlik = "common"
        for (i, w) in agirliklar.enumerated() {
            x -= Double(w)
            if x < 0 { nadirlik = nadirliklar[i]; break }
        }
        return (nadirlik, Int((SKHash.birim(s, 3) * 10_000).rounded(.down)))
    }
}
