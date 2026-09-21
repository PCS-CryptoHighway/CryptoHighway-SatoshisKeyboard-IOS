//
//  SKOdul.swift
//  CryptoHighway · SK çekirdeği
//
//  HARMONİK ÖDÜL — bir şeridin 625 KEYS'i nasıl dağılır
//  ====================================================
//
//  Her Ranked KEYS şeridi günde sabit **625 KEYS** ödüyor ve bunu ilk 100'e
//  DİK bir eğriyle dağıtıyor:
//
//      ödül(sıra) = havuz / (H₁₀₀ × sıra)
//
//  `H₁₀₀` yüzüncü harmonik sayı (≈5,1874). Eğrinin güzelliği toplamının TAM
//  havuz etmesi: `Σ 1/n` payda olduğu için 100 sıranın toplamı havuzun
//  kendisidir. 1. sıra ≈120,5 · 100. sıra ≈1,2 KEYS alır.
//
//  ═══ KAYNAK ═══════════════════════════════════════════════════════════════
//  `sk-prototype/src/sim/rewards.ts`.
//
//  ⚠ HARMONİK SAYI DÖNGÜYLE HESAPLANIR, YAKLAŞIKLA DEĞİL. `ln(n) + γ`
//    yaklaşımı 100'de dördüncü basamakta sapar ve toplam artık havuza tam
//    oturmazdı; ödül dağıtımında "yaklaşık" diye bir şey yoktur.
//
//  ⚠ TAKIM PAYI NEGATİFİ SIFIRLAR: bir takım şeridinde katkısı eksi olan
//    üyeye pay düşmez, ama öteki üyelerin payını da AZALTMAZ — payda yalnız
//    pozitif katkıların toplamıdır. Hepsi sıfır/negatifse pay YOKTUR
//    (sıfır dizisi döner), rastgele bir bölüştürme yapılmaz.
//

import Foundation

public enum SKOdul {

    /// Bir şeridin günlük havuzu.
    public static let seritHavuzuKeys: Double = 625
    /// Ödül alan sıra sayısı.
    public static let odenenSira: Int = 100

    /// `Hₙ = Σ 1/i`. Döngüyle — gerekçe dosya başlığında.
    public static func harmonik(_ n: Int) -> Double {
        guard n > 0 else { return 0 }
        var h: Double = 0
        for i in 1...n { h += 1 / Double(i) }
        return h
    }

    /// Şerit ödülü. Sıra 1'den küçükse ya da ödenen sıranın dışındaysa 0.
    public static func seritOdulu(sira: Int,
                                  havuz: Double = seritHavuzuKeys,
                                  odenen: Int = odenenSira) -> Double {
        guard sira >= 1, sira <= odenen else { return 0 }
        return havuz / (harmonik(odenen) * Double(sira))
    }

    /// Takım payı: ödül en iyi beşe katkı oranında bölünür.
    public static func takimPayi(_ degerler: [Double]) -> [Double] {
        let pozitif = degerler.map { max(0, $0) }
        let toplam = pozitif.reduce(0, +)
        return toplam > 0 ? pozitif.map { $0 / toplam } : degerler.map { _ in 0 }
    }

    /// Oyuncunun ilk KEYS ödülüyle açılan token hesabının kira bedeli (SOL).
    /// Kira o ödülden kesilir — oyuncuya "ödül geldi" deyip sessizce eksiltmek
    /// yerine, bedel hesaplanabilir ve gösterilebilir olsun diye burada.
    public static let tokenHesabiKirasiSol: Double = 0.00203928

    /// Kiranın KEYS karşılığı.
    public static func kiraKeys(solUsd: Double, keysUsd: Double) -> Double {
        (tokenHesabiKirasiSol * solUsd) / keysUsd
    }
}
