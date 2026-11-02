// sk_4xx_satiri_kok_probe.swift — kök hâli birleştirme DAVRANIŞ sınavı (4xx-satiri-3 iniş d1 D1, 2026-11-02).
// `sk_4xx_satiri_guard.py` bunu `SKM3KokIskeleti.swift`ten kesilen `enum SKM3KokDurumu` + `SKM3KokYoklamasi.swift`ten
// kesilen `static func birlestir` (sarmal `enum SKM3KokSiniflama`) ile swiftc'de derler ve koşar. Dokuz M3 kökü
// (Inventory · Legend · Council · Vote · Hall · Boards · Invite & Gift · Transparency · Alerts) `yokla()` → `birlestir`
// üzerinden hâl alır: `durum` `.istekReddi` dese de `birlestir` tanımazsa ekran OFFLINE kalır (d1 bulgusu).
// Satır başı vaka adıdır; çıkış 0 = hepsi beklenen hâl.
import Foundation

/// Gerçek `AppLocale.t(_:value:)` yüzeyinin ayağı: katalog yok, yedek değer döner.
enum AppLocale {
    static func t(_ key: String, value: String) -> String { value }
}

@main
struct Probe {
    static func main() {
        var hata = 0
        func vaka(_ ad: String, _ parcalar: [SKM3KokDurumu], _ beklenen: SKM3KokDurumu) {
            let r = SKM3KokSiniflama.birlestir(parcalar)
            if r != beklenen { print("🔴 \(ad): \(r) (beklenen \(beklenen))"); hata += 1 } else { print("✅ \(ad)") }
        }
        vaka("tek uç reddetti → istekReddi (dokuz M3 kökü; d1: OFFLINE kalıyordu)", [.istekReddi], .istekReddi)
        vaka("Invite & Gift: biri reddetti, biri 404 → istekReddi (bağlantı VAR, kapalı değil)", [.istekReddi, .kapali], .istekReddi)
        vaka("iki uç da reddetti → istekReddi", [.istekReddi, .istekReddi], .istekReddi)
        vaka("biri ulaşılamadı, biri reddetti → istekReddi (sunucu en az bir kez cevap verdi)", [.offline, .istekReddi], .istekReddi)
        vaka("hesap reddin önünde", [.istekReddi, .hesap], .hesap)
        vaka("boş reddin önünde (sunucu cevap verdi, kayıt yok)", [.istekReddi, .bos], .bos)
        vaka("açık reddin önünde", [.istekReddi, .acik], .acik)
        vaka("kontrol: tek 404 → kapalı", [.kapali], .kapali)
        vaka("kontrol: hepsi 404 → kapalı", [.kapali, .kapali], .kapali)
        vaka("kontrol: biri 404, biri ulaşılamadı → offline", [.kapali, .offline], .offline)
        vaka("kontrol: uç yok → offline", [], .offline)
        if SKM3KokDurumu.istekReddi.metin != "REQUEST NOT ACCEPTED" {
            print("🔴 kök satırı yedeği: \(SKM3KokDurumu.istekReddi.metin)"); hata += 1
        } else { print("✅ istekReddi kök satırı → «REQUEST NOT ACCEPTED» (sk.m3.durum.istekReddi)") }
        exit(hata == 0 ? 0 : 1)
    }
}
