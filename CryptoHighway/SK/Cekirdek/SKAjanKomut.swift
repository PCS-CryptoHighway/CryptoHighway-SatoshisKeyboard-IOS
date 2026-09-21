//
//  SKAjanKomut.swift
//  CryptoHighway · SK çekirdeği
//
//  AJAN KOMUT AYRIŞTIRICI — "swap 2 sol to usdc"
//  =============================================
//
//  SK·AI'a yazılan cümleden GERÇEK bir takas isteği çıkarır. Yalnız
//  AYRIŞTIRIR: hiçbir şey imzalamaz, hiçbir şey göndermez, hiçbir ağ
//  çağrısı yapmaz. Ne yapılacağı (onay, imza, iletim) çok sonra ve
//  oyuncunun açık onayıyla.
//
//  Kaynak: `sk-prototype/src/sim/agent.ts` (`parseRealTx`, `REAL_TX`).
//
//  ⚠ AYRIŞTIRICI İSTEMCİDE KALIR (plan arşivi: "İstemcide kalan: agent.ts
//    ayrıştırıcı"). Sunucu tarafı koşulları ve izinleri ayrıca bilir.
//
//  ⚠ BELİRSİZ CÜMLE = `nil`. Aynı token'dan aynı token'a, sıfır ya da eksi
//    miktar, tanınmayan token → istek YOK. Bir takas isteğini "yaklaşık"
//    anlamak, yanlış parayı taşımak demektir.
//
import Foundation

public enum SKGercekToken: String, CaseIterable, Sendable {
    case SOL, USDC, H2O, KEYS, JUP

    /// Cümlede geçen sözcük → token. `key` de KEYS sayılır (prototip).
    static func ayikla(_ s: String) -> SKGercekToken? {
        switch s.lowercased() {
        case "sol": return .SOL
        case "usdc": return .USDC
        case "h2o": return .H2O
        case "keys", "key": return .KEYS
        case "jup": return .JUP
        default: return nil
        }
    }
}

/// Miktarın hangi tarafta ölçüldüğü.
public enum SKMiktarTarafi: String, Sendable { case from, to }

public struct SKTakasIstegi: Equatable, Sendable {
    public let from: SKGercekToken
    public let to: SKGercekToken
    public let miktar: Double
    public let miktarTarafi: SKMiktarTarafi
}

public enum SKAjanKomut {

    /// Takas maliyet parametreleri (demo derinlik).
    public enum Maliyet {
        public static let kaymaBps: Double = 50
        public static let agUcretiSol: Double = 0.000015
        /// Takas edilen dolar başına fiyat etkisi (yüzde).
        public static let etkiYuzdeUsdBasina: [SKGercekToken: Double] = [
            .SOL: 0.0000004, .USDC: 0, .H2O: 0.00002, .KEYS: 0.00003, .JUP: 0.000002,
        ]
    }

    private static func sayi(_ s: String) -> Double {
        Double(s.replacingOccurrences(of: "$", with: "").replacingOccurrences(of: ",", with: "")) ?? 0
    }

    private static func gecerli(_ from: SKGercekToken?, _ to: SKGercekToken?, _ miktar: Double) -> Bool {
        from != nil && to != nil && from != to && miktar > 0
    }

    private static func yakala(_ desen: String, _ metin: String) -> [String]? {
        guard let re = try? NSRegularExpression(pattern: desen),
              let m = re.firstMatch(in: metin, range: NSRange(metin.startIndex..., in: metin))
        else { return nil }
        return (0..<m.numberOfRanges).map { i in
            guard let r = Range(m.range(at: i), in: metin) else { return "" }
            return String(metin[r])
        }
    }

    /// Cümleden takas isteği. Anlaşılmazsa `nil`.
    public static func takasAyristir(_ metin: String) -> SKTakasIstegi? {
        let t = metin.lowercased()

        if let g = yakala(#"\bswap\s+\$?([\d.,]+)\s+([a-z0-9]+)\s+(?:to|for|into)\s+([a-z0-9]+)"#, t) {
            let from = SKGercekToken.ayikla(g[2]), to = SKGercekToken.ayikla(g[3])
            let miktar = sayi(g[1])
            return gecerli(from, to, miktar)
                ? SKTakasIstegi(from: from!, to: to!, miktar: miktar, miktarTarafi: .from) : nil
        }
        if let g = yakala(#"\bbuy\s+\$?([\d.,]+)\s+([a-z0-9]+)(?:\s+with\s+([a-z0-9]+))?"#, t) {
            let to = SKGercekToken.ayikla(g[2])
            // Ödeme token'ı yazılmadıysa: SOL alınıyorsa USDC ile, değilse SOL ile.
            let from = g[3].isEmpty ? (to == .SOL ? SKGercekToken.USDC : .SOL) : SKGercekToken.ayikla(g[3])
            let miktar = sayi(g[1])
            return gecerli(from, to, miktar)
                ? SKTakasIstegi(from: from!, to: to!, miktar: miktar, miktarTarafi: .to) : nil
        }
        if let g = yakala(#"\bsell\s+\$?([\d.,]+)\s+([a-z0-9]+)(?:\s+for\s+([a-z0-9]+))?"#, t) {
            let from = SKGercekToken.ayikla(g[2])
            let to = g[3].isEmpty ? (from == .SOL ? SKGercekToken.USDC : .SOL) : SKGercekToken.ayikla(g[3])
            let miktar = sayi(g[1])
            return gecerli(from, to, miktar)
                ? SKTakasIstegi(from: from!, to: to!, miktar: miktar, miktarTarafi: .from) : nil
        }
        return nil
    }
}
