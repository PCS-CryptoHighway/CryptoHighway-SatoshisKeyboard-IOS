// HESAP JETONU · İKİ TARAF AYNI UUID'Yİ ÜRETİYOR MU (21.301 · 2026-09-18)
//
// Koşum (uygulamanın GERÇEK kaynağıyla derlenir, kopyasıyla değil):
//   DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer xcrun swiftc -parse-as-library \
//     CryptoHighway/Service/HesapJetonu.swift tools/numbers/hesap_jetonu_probe.swift \
//     -o "$TMPDIR/hesap_jetonu_probe" && "$TMPDIR/hesap_jetonu_probe"
//
// Vektörler sunucunun `tests/store-provider/hesap-jetonu.test.ts`indekiyle
// AYNI ve üçüncü bir uygulamayla (Python hashlib+uuid) bağımsız hesaplandı.
// Apple `appAccountToken`u UUID olarak döndürür; sunucu küçük harfle kıyaslar.

import Foundation

let vektorler: [(String, String)] = [
    ("Ab3dEfGhIjKlMnOpQrStUvWxYz12", "74f8c4f9-485f-85c0-a285-67f6bee5144e"),
    ("ç-ğ-ü", "44e008f2-a020-84da-bbbc-3ca6e7183d3a"),
]

@main
struct HesapJetonuProbe {
    static func main() {
        var kirik = 0
        for (uid, beklenen) in vektorler {
            let gercek = HesapJetonu.uret(uid).uuidString.lowercased()
            let iyi = gercek == beklenen
            if !iyi { kirik += 1 }
            print("\(iyi ? "✓" : "🔴") \(uid) → \(gercek)\(iyi ? "" : "  (beklenen \(beklenen))")")
        }
        // Vakum koruması: hiç vektör koşmadıysa yeşil DEĞİL.
        if vektorler.isEmpty { print("🔴 VAKUM: vektör yok"); exit(1) }
        print(kirik == 0 ? "SONUÇ: ✓ iOS jetonu sunucuyla bayt bayt aynı" : "SONUÇ: 🔴 \(kirik) vektör ayrıştı")
        exit(kirik == 0 ? 0 : 1)
    }
}
