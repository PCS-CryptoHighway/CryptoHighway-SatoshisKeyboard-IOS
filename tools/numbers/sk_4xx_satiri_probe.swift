// sk_4xx_satiri_probe.swift — dürüst 4xx satırı DAVRANIŞ sınavı (2026-11-02).
// `sk_4xx_satiri_guard.py` bunu `SKTerminalServisi.swift`ten kesilen `enum SKTerminalHatasi` + aşağıdaki `APIError`
// ayağıyla (gerçek `APIClient.swift`in `.server(status:message:)` + `backendCode` yüzeyi) swiftc'de derler ve koşar.
// Satır başı vaka adıdır; çıkış 0 = hepsi beklenen sınıf.
import Foundation

enum APIError: Error {
    case invalidURL
    case network(URLError)
    case server(status: Int, message: String?)
    case emptyResponse

    var backendCode: String? {
        guard case .server(_, let message) = self, let message, let data = message.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return nil }
        return json["code"] as? String
    }
}

@main
struct Probe {
    static func main() {
        var hata = 0
        func vaka(_ ad: String, _ e: Error, _ beklenen: SKTerminalHatasi) {
            let r = SKTerminalHatasi.sinifla(e)
            if r != beklenen { print("🔴 \(ad): \(r) (beklenen \(beklenen))"); hata += 1 } else { print("✅ \(ad)") }
        }
        func sunucu(_ s: Int, _ kod: String? = nil) -> APIError {
            .server(status: s, message: kod.map { "{\"code\":\"\($0)\"}" })
        }
        vaka("400 kodsuz → istekReddi (P09 ham sembol: «Invalid request», «ulaşılamadı» değil)", sunucu(400), .istekReddi)
        vaka("400 bilinmeyen kod → istekReddi", sunucu(400, "VALIDATION"), .istekReddi)
        vaka("403 bilinmeyen kod → istekReddi", sunucu(403, "FORBIDDEN"), .istekReddi)
        vaka("403 ACCOUNT_LINK_REQUIRED → hesapBagla (tanınan kod önce)", sunucu(403, "ACCOUNT_LINK_REQUIRED"), .hesapBagla)
        vaka("405 → istekReddi", sunucu(405), .istekReddi)
        vaka("418 → istekReddi", sunucu(418), .istekReddi)
        vaka("429 → sinirli (çok istek; «ulaşılamadı» değil)", sunucu(429), .sinirli)
        vaka("422 → tetikGecersiz", sunucu(422, "TRIGGER_INVALID"), .tetikGecersiz(nil))
        vaka("404 → modulKapali", sunucu(404), .modulKapali)
        vaka("409 PRICE_OFFLINE → fiyatYok", sunucu(409, "PRICE_OFFLINE"), .fiyatYok)
        vaka("401 → hesapGerekli", sunucu(401), .hesapGerekli)
        vaka("503 → kaynakYok", sunucu(503), .kaynakYok)
        vaka("500 → ulasilamadi (5xx)", sunucu(500), .ulasilamadi)
        vaka("502 → ulasilamadi", sunucu(502), .ulasilamadi)
        vaka("ağ hatası → ulasilamadi", APIError.network(URLError(.notConnectedToInternet)), .ulasilamadi)
        vaka("bilinmeyen hata → ulasilamadi", NSError(domain: "x", code: 1), .ulasilamadi)
        if SKTerminalHatasi.istekReddi.metinAnahtari != "errors.http.badRequest" { print("🔴 istekReddi anahtarı: \(SKTerminalHatasi.istekReddi.metinAnahtari)"); hata += 1 } else { print("✅ istekReddi → errors.http.badRequest") }
        if SKTerminalHatasi.sinirli.metinAnahtari != "errors.backend.rateLimited" { print("🔴 sinirli anahtarı"); hata += 1 } else { print("✅ sinirli → errors.backend.rateLimited") }
        if SKTerminalHatasi.ulasilamadi.metinAnahtari != "sk.terminal.hata.ag" { print("🔴 ulasilamadi anahtarı"); hata += 1 } else { print("✅ ulasilamadi → sk.terminal.hata.ag") }
        exit(hata == 0 ? 0 : 1)
    }
}
