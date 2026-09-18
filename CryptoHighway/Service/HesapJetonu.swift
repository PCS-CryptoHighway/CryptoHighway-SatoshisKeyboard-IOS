//
//  HesapJetonu.swift
//  CryptoHighway
//
//  HESAP JETONU — bir satın almanın HANGİ OYUN HESABINDAN başlatıldığının
//  Apple imzalı kanıtı (21.301 · 2026-09-18).
//
//  `product.purchase(options: [.appAccountToken(…)])` ile Apple'a verilir;
//  Apple onu imzalı işlem yükünde AYNEN geri döndürür ve sunucu ödemeyi yapan
//  hesabı çağırana güvenmeden bilir.
//
//  NEDEN GEREKTİ: Apple aboneliği oyun hesabına değil APPLE KİMLİĞİNE bağlar.
//  TestFlight 395'te Premium ve Ultimate ödendi; o kimliğin aboneliği başka
//  bir oyun hesabına kayıtlı olduğu için sunucu reddetti ve hak ESKİ hesapta
//  uzadı. Jeton, ödeyen hesabı kanıtlar ve sunucu satırı ona devreder.
//
//  🔴 SUNUCU İKİZİ: `CryptoHighwayServer/src/features/store-provider/hesap-jetonu.ts`.
//  Biçim BAYT BAYT aynı olmalı — ayrışırsa her jetonlu alım "başkasının"
//  sayılır. Ortak vektörler: `tools/numbers/hesap_jetonu_probe.swift` ↔
//  sunucu `tests/store-provider/hesap-jetonu.test.ts`.
//
//  Biçim: SHA-256("chw-hesap-jetonu:v1:" + uid) ilk 16 bayt, RFC 9562
//  sürüm 8 + varyant bitleri.
//

import CryptoKit
import Foundation

enum HesapJetonu {
    static let onek = "chw-hesap-jetonu:v1:"

    static func uret(_ uid: String) -> UUID {
        var b = Array(SHA256.hash(data: Data((onek + uid).utf8)).prefix(16))
        b[6] = (b[6] & 0x0f) | 0x80 // sürüm 8
        b[8] = (b[8] & 0x3f) | 0x80 // RFC varyantı
        return UUID(uuid: (b[0], b[1], b[2], b[3], b[4], b[5], b[6], b[7],
                           b[8], b[9], b[10], b[11], b[12], b[13], b[14], b[15]))
    }
}
