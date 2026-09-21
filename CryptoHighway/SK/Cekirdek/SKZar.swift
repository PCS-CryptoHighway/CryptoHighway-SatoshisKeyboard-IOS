//
//  SKZar.swift
//  CryptoHighway · SK çekirdeği
//
//  DOĞRULANABİLİR ZAR — commit-reveal
//  ==================================
//
//  Forge ve paketler için: sunucu bir tohuma, HERHANGİ bir atıştan ÖNCE
//  hash'ini yayımlayarak bağlanır. Her atış o tohumu oyuncunun tohumu ve bir
//  nonce ile karıştırır — yani ne sunucu ne oyuncu sonucu seçebilir. Tohum
//  açıklandığında o tohumla yapılmış her atış herkesçe yeniden hesaplanabilir.
//
//  Kaynak: `sk-prototype/src/sim/dice.ts`.
//
//  ⚠ 52 BİT BİLEREK: HMAC'in ilk 13 hex hanesi (52 bit) `Double`ın tam
//    sayabildiği en büyük aralıktır. Daha fazlası alınsaydı dönüşüm
//    yuvarlanır ve "doğrulanabilir" iddiası bir basamakta çökerdi.
//
//  ⚠ ATIŞ BURADA DOĞRULANIR, ÜRETİLMEZ: tohum sunucudan gelir. İstemci
//    tarafının işi `verifyRoll` — yani "bana söylenen sonuç gerçekten bu
//    tohumdan mı çıkıyor".
//
import Foundation
import CryptoKit

public struct SKTohumTaahhudu: Equatable, Sendable {
    public let sunucuTohumu: String
    public let hash: String
}

public enum SKZar {

    public static func sha256Hex(_ s: String) -> String {
        SHA256.hash(data: Data(s.utf8)).map { String(format: "%02x", $0) }.joined()
    }

    public static func hmacSha256Hex(anahtar: String, mesaj: String) -> String {
        let mac = HMAC<SHA256>.authenticationCode(
            for: Data(mesaj.utf8), using: SymmetricKey(data: Data(anahtar.utf8)))
        return mac.map { String(format: "%02x", $0) }.joined()
    }

    public static func taahhut(sunucuTohumu: String) -> SKTohumTaahhudu {
        SKTohumTaahhudu(sunucuTohumu: sunucuTohumu, hash: sha256Hex(sunucuTohumu))
    }

    /// Baz puan cinsinden atış: 0–9.999.
    public static func atisBps(sunucuTohumu: String, oyuncuTohumu: String, nonce: Int) -> Int {
        let hex = hmacSha256Hex(anahtar: sunucuTohumu, mesaj: "\(oyuncuTohumu):\(nonce)")
        let ilk13 = String(hex.prefix(13))
        let ham = UInt64(ilk13, radix: 16) ?? 0
        return Int((Double(ham) / pow(2, 52)) * 10_000)
    }

    /// Bildirilen atış gerçekten bu tohumdan mı çıkıyor?
    public static func atisDogru(sunucuTohumu: String, hash: String,
                                 oyuncuTohumu: String, nonce: Int, bps: Int) -> Bool {
        sha256Hex(sunucuTohumu) == hash
            && atisBps(sunucuTohumu: sunucuTohumu, oyuncuTohumu: oyuncuTohumu, nonce: nonce) == bps
    }
}
