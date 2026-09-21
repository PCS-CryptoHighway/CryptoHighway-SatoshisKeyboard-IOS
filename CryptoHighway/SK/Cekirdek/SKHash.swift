//
//  SKHash.swift
//  CryptoHighway · SK çekirdeği
//
//  UCUZ DETERMİNİST SAYILAR — saniyede binlerce kez çağrılabilen hash'ler
//  =====================================================================
//
//  Kaynak: `sk-prototype/src/sim/hash.ts`. Kriptografi DEĞİL: Merge Fall'ın
//  düşen tuşu, manipülasyon kalabalığının tepkisi gibi çok sık değerlendirilen
//  yerlerde "aynı girdi → aynı sayı" için var. Gerçek rastgelelik gerektiğinde
//  `SKZar` (commit-reveal) kullanılır.
//
//  ⚠ 32-BİT TAŞMA TAŞINDI. JavaScript `Math.imul` ve `>>> 0` ile 32 bitte
//    çalışır; Swift'te `UInt32` ve `&*` (taşmalı çarpma) aynı sonucu verir.
//    `Int` ile yazılsaydı sayılar bir yerden sonra ayrışır ve iki dünya aynı
//    tuşu farklı yere düşürürdü.
//
import Foundation

public enum SKHash {
    /// FNV-1a — metinden 32-bit tohum.
    public static func tohum(_ seed: String) -> UInt32 {
        var h: UInt32 = 2_166_136_261
        for u in Array(seed.utf16) {
            h ^= UInt32(u)
            h = h &* 16_777_619
        }
        return h
    }

    /// (tohum, indeks) → `[0, 1)`.
    public static func birim(_ seed: UInt32, _ index: Int) -> Double {
        var x = seed ^ (UInt32(bitPattern: Int32(truncatingIfNeeded: index)) &* 0x9e37_79b1)
        x = (x ^ (x >> 16)) &* 0x85eb_ca6b
        x = (x ^ (x >> 13)) &* 0xc2b2_ae35
        return Double(x ^ (x >> 16)) / 4_294_967_296
    }

    /// Tek eksende yumuşak gürültü, `[-1, 1]`.
    public static func degerGurultusu(_ seed: UInt32, _ x: Double) -> Double {
        let i = Int(x.rounded(.down))
        let f = x - Double(i)
        let a = birim(seed, i) * 2 - 1
        let b = birim(seed, i + 1) * 2 - 1
        let t = f * f * (3 - 2 * f)
        return a + (b - a) * t
    }
}
