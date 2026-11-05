// sk_4xx_satiri_kok_probe.swift — kök hâli birleştirme DAVRANIŞ sınavı (4xx-satiri-3 iniş d1 D1, 2026-11-02).
// `sk_4xx_satiri_guard.py` bunu `SKM3KokIskeleti.swift`ten kesilen `enum SKM3KokDurumu` + `SKM3KokYoklamasi.swift`ten
// kesilen `static func birlestir` (sarmal `enum SKM3KokSiniflama`) ile swiftc'de derler ve koşar. Dokuz M3 kökü
// (Inventory · Legend · Council · Vote · Hall · Boards · Invite & Gift · Transparency · Alerts) `yokla()` → `birlestir`
// üzerinden hâl alır: `durum` `.istekReddi` dese de `birlestir` tanımazsa ekran OFFLINE kalır (d1 bulgusu).
// Satır başı vaka adıdır; çıkış 0 = hepsi beklenen hâl.
import Foundation

/// Gerçek `AppLocale` yüzeyinin ayağı: `t(_:value:)` yedeği döner; `t(_:)` katalogda yoksa anahtarın KENDİSİNİ döner
/// (NSLocalizedString davranışı) — `sinirli` kapısı bunu okur (sk-m3-sinirli). `katalog` vaka içinde doldurulur.
enum AppLocale {
    static var katalog: [String: String] = [:]
    static func t(_ key: String, value: String) -> String { katalog[key] ?? value }
    static func t(_ key: String) -> String { katalog[key] ?? key }
}

/// Gerçek `APIClient.swift` `APIError` yüzeyinin ayağı (`.server(status:message:)` + `backendCode` + `.decoding`) —
/// `SKM3KokSiniflama.durum` / `hesapIster` kesimi bununla derlenir (sk-m3-sinirli d1 Z2: sınıflama DAVRANIŞI).
enum APIError: Error {
    case network(URLError)
    case server(status: Int, message: String?)
    case decoding(DecodingError)

    var backendCode: String? {
        guard case .server(_, let message) = self, let message, let data = message.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return nil }
        return json["code"] as? String
    }
}

/// `durum`un `.success` dalı için: kayıt yok sayılır (sınav yalnız hata dallarını ölçer).
enum SKHamJSON { case yok }
enum SKM3KokUcu {
    case sinav
    func kayitVar(_ j: SKHamJSON) -> Bool { false }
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
        // d1 Z2 — tek ucun SINIFLAMASI (gerçek `SKM3KokSiniflama.durum` kesimi): 429 ayrı hâl, öteki 4xx ret.
        func sinif(_ ad: String, _ e: Error, _ beklenen: SKM3KokDurumu) {
            let r = SKM3KokSiniflama.durum(.failure(e), uc: .sinav)
            if r != beklenen { print("🔴 sınıf · \(ad): \(r) (beklenen \(beklenen))"); hata += 1 } else { print("✅ sınıf · \(ad)") }
        }
        func sunucu(_ s: Int, _ kod: String? = nil) -> APIError { .server(status: s, message: kod.map { "{\"code\":\"\($0)\"}" }) }
        sinif("429 → sinirli (ret değil)", sunucu(429), .sinirli)
        sinif("429 kodlu → sinirli", sunucu(429, "RATE_LIMITED"), .sinirli)
        sinif("400 → istekReddi", sunucu(400), .istekReddi)
        sinif("422 → istekReddi", sunucu(422), .istekReddi)
        sinif("404 → kapali", sunucu(404), .kapali)
        sinif("401 → hesap", sunucu(401), .hesap)
        sinif("409 ACCOUNT_REQUIRED → hesap", sunucu(409, "ACCOUNT_REQUIRED"), .hesap)
        sinif("403 ACCOUNT_LINK_REQUIRED → hesap", sunucu(403, "ACCOUNT_LINK_REQUIRED"), .hesap)
        sinif("500 → offline", sunucu(500), .offline)
        sinif("503 → offline", sunucu(503), .offline)
        sinif("ağ → offline", APIError.network(URLError(.notConnectedToInternet)), .offline)
        let bos = SKM3KokSiniflama.durum(.success(.yok), uc: .sinav)
        if bos != .bos { print("🔴 sınıf · 200 kayıtsız → \(bos) (beklenen bos)"); hata += 1 } else { print("✅ sınıf · 200 kayıtsız → bos") }
        // sk-m3-sinirli (Onay 213 notu): 429 kök ailesinde ayrı hâl; ret kalıcı, bekleme geçici → ret önce.
        vaka("tek uç sınırlandı (429) → sinirli (ret değil, bekleme)", [.sinirli], .sinirli)
        vaka("Invite & Gift: biri sınırlandı, biri 404 → sinirli", [.sinirli, .kapali], .sinirli)
        vaka("biri ulaşılamadı, biri sınırlandı → sinirli (sunucu cevap verdi)", [.offline, .sinirli], .sinirli)
        vaka("ret sınırın önünde (beklemek reddi düzeltmez)", [.sinirli, .istekReddi], .istekReddi)
        vaka("hesap sınırın önünde", [.sinirli, .hesap], .hesap)
        vaka("boş sınırın önünde", [.sinirli, .bos], .bos)
        vaka("açık sınırın önünde", [.sinirli, .acik], .acik)
        if SKM3KokDurumu.istekReddi.metin != "REQUEST NOT ACCEPTED" {
            print("🔴 kök satırı yedeği: \(SKM3KokDurumu.istekReddi.metin)"); hata += 1
        } else { print("✅ istekReddi kök satırı → «REQUEST NOT ACCEPTED» (sk.m3.durum.istekReddi)") }
        // d1 Z3 — kapının dayandığı Foundation sözleşmesi ÖLÇÜLÜR (ayak değil, gerçek `Bundle`): `value: nil` ile
        // bulunamayan anahtar, anahtarın KENDİSİNİ döner. Sözleşme değişirse kapı sessizce açılır ya da kapanır.
        let yokAnahtar = "sk.m3.durum.sinirli.sinav-yok"
        let gercek = Bundle.main.localizedString(forKey: yokAnahtar, value: nil, table: nil)
        if gercek != yokAnahtar {
            print("🔴 Foundation sözleşmesi: bulunamayan anahtar «\(gercek)» döndü (beklenen anahtarın kendisi)"); hata += 1
        } else { print("✅ Foundation sözleşmesi: bulunamayan anahtar → anahtarın kendisi (kapı bunu okur)") }
        // Kapı KAPALI: anahtar katalogda yok → bugünkü ret satırı (İngilizce yedek her dile sızmaz).
        if SKM3KokDurumu.sinirli.metin != "REQUEST NOT ACCEPTED" {
            print("🔴 kapı kapalı: sinirli satırı \(SKM3KokDurumu.sinirli.metin) (beklenen ret satırı)"); hata += 1
        } else { print("✅ kapı kapalı: sinirli satırı → ret satırı (sk.m3.durum.sinirli katalogda yok)") }
        // Kapı AÇIK: Server anahtarı aynaya gelince satır kendiliğinden açılır.
        AppLocale.katalog[SKM3KokDurumu.sinirliAnahtar] = "TOO MANY REQUESTS · WAIT A MINUTE"
        if SKM3KokDurumu.sinirli.metin != "TOO MANY REQUESTS · WAIT A MINUTE" {
            print("🔴 kapı açık: sinirli satırı \(SKM3KokDurumu.sinirli.metin) (beklenen katalog satırı)"); hata += 1
        } else { print("✅ kapı açık: sinirli satırı → katalogdaki sk.m3.durum.sinirli") }
        if SKM3KokDurumu.istekReddi.metin != "REQUEST NOT ACCEPTED" {
            print("🔴 kapı açıkken ret satırı değişti: \(SKM3KokDurumu.istekReddi.metin)"); hata += 1
        } else { print("✅ kapı açıkken ret satırı aynı") }
        exit(hata == 0 ? 0 : 1)
    }
}
