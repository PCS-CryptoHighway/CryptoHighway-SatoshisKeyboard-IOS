//
//  RenkHex.swift
//  CryptoHighway
//
//  M1-E E-1 süpürme (d) — arşiv Parti 4 hükmü, iki adımın ikincisi.
//
//  NİYE VAR: M1-B1 renk süpürmesi altı ViewModel/Service dosyasına yalnız
//  `Color.<token>Hex` DİZESİ için `import SwiftUI` sokmuştu (report §3b).
//  `Color.swift`in kendi kuralı bunu yasaklar (`KimlikRenkleri` notu: "tek bir
//  dize uğruna oraya SwiftUI sokmak, kusuru düzeltirken mimariyi bozmak").
//  Bu dosya o dizelerin Foundation-only evi: `Color.swift` buradan OKUR
//  (`Color(hex: RenkHex.x)`), ViewModel'ler SwiftUI'siz kalır.
//
//  KANON: `rdl_token_guard.KANON` ve `kanon_hex_guard.RENKHEX` bu dosyayı
//  kanon sayar (ham kopya değil). Buraya `import SwiftUI` GİRMEZ —
//  `import_swiftui_guard` ölçer.
//
import Foundation

enum RenkHex {
    /// Rehber / bilgi tonu (statusRehber) — bildirim `userInfo["color"]`.
    static let statusRehber = "FFB86C"
    /// Hata mercanı (hataMercan) — hata tostunun rengi.
    static let hataMercan = "FF6467"
}
