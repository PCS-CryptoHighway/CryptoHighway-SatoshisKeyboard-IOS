// TELEMETRİ GÖNDERİM PROBE'U — `telemetri_gonderim_guard.py` bunu
// `CryptoHighway/Service/TelemetriKurallari.swift` ile swiftc'de derler ve koşar.
// Kaynak KOPYALANMAZ: probe gerçek dosyayı derler. (DENETIM-IAP-RESTORE-2026-09-28 §5)
//
// Tablolar:
//   F2 PENCERE — 8 saat açık süreç telemetriyi SUSTURMAZ; hiçbir 10 dk'da > 120 yok.
//   F3 HIZ     — birikmiş 60'lık kuyruk hiçbir 60 sn'de > 20 gönderim yapmaz.
//   F4 KORUMA  — kuyruk taşmasında para olayı düşmez; gönderim sırası paradan başlar.
//   F5 SÖZLÜK  — `AppStore.sync()` hatası kapalı sözlüğe düşer (serbest metin yok).

import Foundation
import StoreKit

var iddia = 0
var dusen = 0

func bekle(_ kosul: Bool, _ ad: String) {
    iddia += 1
    if kosul {
        print("✓ \(ad)")
    } else {
        dusen += 1
        print("✕ \(ad)")
    }
}

/// Kuyruk hiç boşalmıyormuş gibi (birikmiş iş) izin verildiği anda gönderir.
func acgozluGonderici(_ kural: inout TelemetriGonderimKurali, sure: TimeInterval) -> [TimeInterval] {
    var t: TimeInterval = 0
    var anlar: [TimeInterval] = []
    while t <= sure {
        let b = kural.bekleme(simdi: t)
        if b > 0 { t += b; continue }
        kural.kaydet(simdi: t)
        anlar.append(t)
    }
    return anlar
}

func kayanPencereEnCok(_ anlar: [TimeInterval], _ pencere: TimeInterval) -> Int {
    var enCok = 0
    var j = 0
    for i in anlar.indices {
        while anlar[i] - anlar[j] >= pencere { j += 1 }
        enCok = max(enCok, i - j + 1)
    }
    return enCok
}

@main
struct Probe {
    static func main() {
        // ── F3 HIZ ────────────────────────────────────────────────────────
        var k = TelemetriGonderimKurali(pencere: 600, tavan: 120, aralik: 3)
        bekle(k.bekleme(simdi: 0) == 0, "F3 ilk gönderim beklemez")
        k.kaydet(simdi: 0)
        bekle(k.bekleme(simdi: 0) == 3, "F3 aynı saniyede ikinci gönderim 3 sn bekler")
        bekle(k.bekleme(simdi: 1) == 2, "F3 1 sn sonra 2 sn kalır")
        bekle(k.bekleme(simdi: 3) == 0, "F3 3 sn sonra serbest")

        var yigin = TelemetriGonderimKurali(pencere: 600, tavan: 120, aralik: 3)
        let ilkDakika = acgozluGonderici(&yigin, sure: 59.9)
        bekle(ilkDakika.count <= 20, "F3 birikmiş kuyruk ilk dakikada ≤ 20 gönderir (\(ilkDakika.count))")
        var yigin2 = TelemetriGonderimKurali(pencere: 600, tavan: 120, aralik: 3)
        let onDakika = acgozluGonderici(&yigin2, sure: 600)
        bekle(kayanPencereEnCok(onDakika, 60) <= 20,
              "F3 hiçbir 60 sn'de > 20 yok (en çok \(kayanPencereEnCok(onDakika, 60)))")
        // Sunucu cihaz kovası dakikada 30: 16:31:07'deki gibi 30 satır tek saniyede gitmez.
        bekle(kayanPencereEnCok(onDakika, 1) == 1, "F3 tek saniyede en çok 1 gönderim")

        // ── F2 PENCERE ────────────────────────────────────────────────────
        var uzun = TelemetriGonderimKurali(pencere: 600, tavan: 120, aralik: 3)
        let sekizSaat = acgozluGonderici(&uzun, sure: 8 * 3600)
        let sonOnDakika = sekizSaat.filter { $0 > 8 * 3600 - 600 }.count
        bekle(sonOnDakika > 0, "F2 8 saat açık süreç hâlâ gönderiyor (son 10 dk: \(sonOnDakika))")
        bekle(sekizSaat.count > 120, "F2 süreç ömrü tavanı YOK (8 saatte \(sekizSaat.count) > 120)")
        bekle(kayanPencereEnCok(sekizSaat, 600) <= 120,
              "F2 hiçbir 10 dk'da > 120 yok (en çok \(kayanPencereEnCok(sekizSaat, 600)))")

        var dolu = TelemetriGonderimKurali(pencere: 600, tavan: 120, aralik: 0)
        for i in 0..<120 { dolu.kaydet(simdi: TimeInterval(i)) }
        bekle(dolu.bekleme(simdi: 200) == 400, "F2 pencere dolunca en eskinin çıkışına (t=600) dek bekler")
        bekle(dolu.bekleme(simdi: 600) == 0, "F2 en eski pencereden çıkınca serbest")
        bekle(dolu.gonderimler.count == 119, "F2 pencereden çıkan (t=0) defterden düşer (119)")
        dolu.kaydet(simdi: 700)
        bekle(dolu.gonderimler.count <= 120, "F2 eski kayıtlar budanır (\(dolu.gonderimler.count))")

        // ── F4 KORUMA ─────────────────────────────────────────────────────
        let para: (String) -> Bool = { $0.hasPrefix("m") }
        let normal60 = (0..<60).map { "n\($0)" }
        var q = TelemetriKuyrugu.ekle(normal60, "m-yeni", tavan: 60, korunur: para)
        bekle(q.count == 60 && q.last == "m-yeni" && q.first == "n1", "F4 taşmada en eski sıradan olay düşer")

        let parali = ["m0"] + (1..<60).map { "n\($0)" }
        q = TelemetriKuyrugu.ekle(parali, "n-yeni", tavan: 60, korunur: para)
        bekle(q.count == 60 && q.first == "m0" && !q.contains("n1"),
              "F4 en eski satır PARA ise korunur, ondan sonraki sıradan düşer")

        let hepsiPara = (0..<60).map { "m\($0)" }
        q = TelemetriKuyrugu.ekle(hepsiPara, "n-yeni", tavan: 60, korunur: para)
        bekle(q == hepsiPara, "F4 kuyruk tamamen paraysa gelen sıradan olay düşer")
        q = TelemetriKuyrugu.ekle(hepsiPara, "m-yeni", tavan: 60, korunur: para)
        bekle(q.count == 60 && q.first == "m1" && q.last == "m-yeni", "F4 yalnız para varsa en eski para düşer")

        bekle(TelemetriKuyrugu.siradaki(["n0", "n1", "m2", "n3"], korunur: para) == 2,
              "F4 gönderim sırası para olayından başlar")
        bekle(TelemetriKuyrugu.siradaki(["n0", "n1"], korunur: para) == 0, "F4 para yoksa FIFO")
        bekle(TelemetriKuyrugu.siradaki([String](), korunur: para) == nil, "F4 boş kuyruk nil")

        let zarf: [String: Any] = ["message": "funnel restore_outcome",
                                   "meta": ["event": "restore_outcome", "outcome": "sync_failed"]]
        let govde = try! JSONSerialization.data(withJSONObject: zarf)
        bekle(TelemetriKuyrugu.olayAdi(govde) == "restore_outcome", "F4 zarftan olay adı okunur")
        bekle(TelemetriKuyrugu.olayAdi(Data("bozuk".utf8)) == nil, "F4 bozuk gövde nil (çökmez)")

        // ── F5 SÖZLÜK ─────────────────────────────────────────────────────
        typealias R = RestoreOlcu
        bekle(R.syncHatasi(nil) == "none", "F5 hata yok → none")
        bekle(R.syncHatasi(CancellationError()) == "cancelled", "F5 CancellationError → cancelled")
        bekle(R.syncHatasi(StoreKitError.userCancelled) == "cancelled", "F5 userCancelled → cancelled")
        bekle(R.syncHatasi(StoreKitError.networkError(URLError(.notConnectedToInternet))) == "network",
              "F5 networkError → network")
        bekle(R.syncHatasi(URLError(.timedOut)) == "network", "F5 URLError → network")
        let asd = NSError(domain: "ASDErrorDomain", code: 509)
        bekle(R.syncHatasi(StoreKitError.systemError(asd)) == "system", "F5 systemError → system")
        bekle(R.syncKodu(StoreKitError.systemError(asd)) == "509", "F5 systemError alttaki kodu taşır (509)")
        bekle(R.syncAlani(StoreKitError.systemError(asd)) == "asd", "F5 systemError alttaki alanı taşır (asd)")
        bekle(R.syncHatasi(StoreKitError.notAvailableInStorefront) == "storefront", "F5 storefront")
        bekle(R.syncHatasi(StoreKitError.notEntitled) == "not_entitled", "F5 notEntitled")
        bekle(R.syncHatasi(StoreKitError.unknown) == "unknown", "F5 unknown")
        let yabanci = NSError(domain: "kisi@ornek.com", code: 7,
                              userInfo: [NSLocalizedDescriptionKey: "serbest metin"])
        bekle(R.syncHatasi(yabanci) == "other", "F5 tanınmayan hata → other")
        bekle(R.syncAlani(yabanci) == "other", "F5 tanınmayan alan adı sızmaz → other")
        bekle(R.syncKodu(nil) == "0" && R.syncAlani(nil) == "none", "F5 hata yoksa kod 0 · alan none")
        bekle(R.syncKodu(NSError(domain: "x", code: 123_456_789)) == "99999", "F5 kod kırpılır")

        let jeton = try! NSRegularExpression(pattern: "^[a-z0-9_:-]{1,32}$")
        let ornekler: [Error?] = [nil, CancellationError(), StoreKitError.unknown, StoreKitError.userCancelled,
                                  StoreKitError.networkError(URLError(.badURL)), StoreKitError.systemError(asd),
                                  StoreKitError.notAvailableInStorefront, StoreKitError.notEntitled,
                                  URLError(.timedOut), yabanci]
        let hepsiJeton = ornekler.allSatisfy { h in
            [R.syncHatasi(h), R.syncKodu(h), R.syncAlani(h)].allSatisfy { s in
                jeton.firstMatch(in: s, range: NSRange(s.startIndex..., in: s)) != nil
            }
        }
        bekle(hepsiJeton, "F5 her değer kısa jeton (acceptToken kapısından geçer)")

        print("IDDIA \(iddia) DUSEN \(dusen)")
        exit(dusen == 0 ? 0 : 1)
    }
}
