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

    /// Oyuncunun YAZDIĞI miktar (X404). Eskiden virgül hep SİLİNİYORDU (binlik
    /// sayılıyordu): TR oyuncunun «swap 1,5 sol to usdc»i 15 SOL'luk istek
    /// oluyordu. Kural `miktarOku`da; `$` öneki atılır.
    private static func sayi(_ s: String, dil: SKParaDili) -> Double {
        miktarOku(s.replacingOccurrences(of: "$", with: ""), dil: dil) ?? 0
    }

    /// Yazılan sayının değeri; yalnız rakam ve `.` `,` taşır (ön/son ekleri
    /// çağıran atar). Anlaşılmazsa `nil` (BELİRSİZ CÜMLE = istek yok).
    ///
    /// Kural (X404 · X386 emsali: tuş takımına bağlı girdiler «1,5» ve «1.5»i
    /// aynı değere çözer):
    ///   • İki ayraç birlikte: SONDAKİ ondalıktır, öteki binlik ve gruplar
    ///     üçlü olmalı — EN `1,250.5` · TR `1.250,5` → 1250.5.
    ///   • Aynı ayraç birden çok kez: binliktir, gruplar üçlü — `1,250,000`.
    ///   • Tek nokta: ondalık (bugünkü kural, iki dilde) — `1.5` · `1.500` → 1.5.
    ///   • Tek virgül, ardından 3 hane DEĞİL ya da önü 0 / 4+ hane: ondalık —
    ///     `1,5` · `0,05` · `12,50` · `0,500`.
    ///   • Tek virgül + tam 3 hane (`1,500`): iki okuma da mümkün; uygulama dili
    ///     çözer (KARAR 52 b, `SKParaDili`): EN binlik → 1500 (bugünkü kural,
    ///     prototip `parseRealTx`) · TR ondalık → 1.5.
    static func miktarOku(_ ham: String, dil: SKParaDili) -> Double? {
        let s = ham.trimmingCharacters(in: .whitespaces)
        guard !s.isEmpty, s.allSatisfy({ $0.isASCII && ($0.isNumber || $0 == "." || $0 == ",") }) else { return nil }
        let virgul = s.filter { $0 == "," }.count, nokta = s.filter { $0 == "." }.count
        var tam = s, kesir: String?
        if virgul > 0 && nokta > 0 {
            guard let son = s.lastIndex(where: { $0 == "," || $0 == "." }) else { return nil }
            let ondalik = s[son], binlik: Character = ondalik == "," ? "." : ","
            guard s.filter({ $0 == ondalik }).count == 1 else { return nil }
            tam = String(s[..<son]); kesir = String(s[s.index(after: son)...])
            guard let t = gruplu(tam, binlik) else { return nil }
            tam = t
        } else if virgul + nokta > 1 {
            guard let t = gruplu(s, virgul > 0 ? "," : ".") else { return nil }
            tam = t
        } else if let i = s.firstIndex(where: { $0 == "," || $0 == "." }) {
            let on = String(s[..<i]), arka = String(s[s.index(after: i)...])
            let binlikOlabilir = s[i] == "," && arka.count == 3 && (1...3).contains(on.count) && on.first != "0"
            if binlikOlabilir && dil.binlik == "," { tam = on + arka } else { tam = on; kesir = arka }
        }
        guard tam.allSatisfy(\.isNumber), kesir.map({ !$0.isEmpty && $0.allSatisfy(\.isNumber) }) ?? true,
              !(tam.isEmpty && kesir == nil) else { return nil }
        return Double((tam.isEmpty ? "0" : tam) + (kesir.map { "." + $0 } ?? ""))
    }

    /// `1,250,000` → `1250000`; ilk grup 1-3 hane, ötekiler tam 3 hane.
    private static func gruplu(_ s: String, _ ayrac: Character) -> String? {
        let g = s.split(separator: ayrac, omittingEmptySubsequences: false)
        guard g.count > 1, let ilk = g.first, (1...3).contains(ilk.count), ilk.first != "0",
              g.dropFirst().allSatisfy({ $0.count == 3 }) else { return nil }
        return g.joined()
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
    public static func takasAyristir(_ metin: String, dil: SKParaDili) -> SKTakasIstegi? {
        let t = metin.lowercased()

        if let g = yakala(#"\bswap\s+\$?([\d.,]+)\s+([a-z0-9]+)\s+(?:to|for|into)\s+([a-z0-9]+)"#, t) {
            let from = SKGercekToken.ayikla(g[2]), to = SKGercekToken.ayikla(g[3])
            let miktar = sayi(g[1], dil: dil)
            return gecerli(from, to, miktar)
                ? SKTakasIstegi(from: from!, to: to!, miktar: miktar, miktarTarafi: .from) : nil
        }
        if let g = yakala(#"\bbuy\s+\$?([\d.,]+)\s+([a-z0-9]+)(?:\s+with\s+([a-z0-9]+))?"#, t) {
            let to = SKGercekToken.ayikla(g[2])
            // Ödeme token'ı yazılmadıysa: SOL alınıyorsa USDC ile, değilse SOL ile.
            let from = g[3].isEmpty ? (to == .SOL ? SKGercekToken.USDC : .SOL) : SKGercekToken.ayikla(g[3])
            let miktar = sayi(g[1], dil: dil)
            return gecerli(from, to, miktar)
                ? SKTakasIstegi(from: from!, to: to!, miktar: miktar, miktarTarafi: .to) : nil
        }
        if let g = yakala(#"\bsell\s+\$?([\d.,]+)\s+([a-z0-9]+)(?:\s+for\s+([a-z0-9]+))?"#, t) {
            let from = SKGercekToken.ayikla(g[2])
            let to = g[3].isEmpty ? (from == .SOL ? SKGercekToken.USDC : .SOL) : SKGercekToken.ayikla(g[3])
            let miktar = sayi(g[1], dil: dil)
            return gecerli(from, to, miktar)
                ? SKTakasIstegi(from: from!, to: to!, miktar: miktar, miktarTarafi: .from) : nil
        }
        return nil
    }
}
