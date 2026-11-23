// DİL KODU ÖNBELLEĞİ — prob (#478, 2026-11-23)
//
// `dil_onbellek_478_guard.py` bu dosyayı GERÇEK `CryptoHighway/Utils/BuyukHarf.swift`
// ile `swiftc` derler. Prob kendi UserDefaults alanında (süreç adı) yazar/okur;
// her satır `YASA durum ayrıntı` biçimindedir, nöbet satırları okur.
//
// Kullanım:  prob            → D1–D4 (süreç içi)
//            prob bekle      → D5: "en" yazar, HAZIR basar, stdin satırı bekler
//                              (nöbet arada `defaults write` ile süreç dışı yazar),
//                              sonra 3 sn'ye dek `kod`u yoklar.

import Foundation

let anahtar = "app_language"
let ud = UserDefaults.standard

func satir(_ yasa: String, _ ok: Bool, _ ayrinti: String) {
    print("\(yasa) \(ok ? "OK" : "KIRMIZI") \(ayrinti)")
}

@main
struct DilOnbellekProbu {
    static func main() {
        let a = CommandLine.arguments
        if a.count > 1 && a[1] == "bekle" {
            ud.set("en", forKey: anahtar)
            _ = UygulamaDili.kod
            print("HAZIR \(UygulamaDili.kod)")
            fflush(stdout)
            _ = readLine()
            let son = Date().addingTimeInterval(3)
            var k = UygulamaDili.kod
            while k != "tr" && Date() < son {
                RunLoop.current.run(until: Date().addingTimeInterval(0.05))
                k = UygulamaDili.kod
            }
            satir("D5", k == "tr", "süreç dışı yazım sonrası kod=\(k)")
            ud.removeObject(forKey: anahtar)
            return
        }

        // D1 — dil yazılınca bir sonraki okuma yeni dili döner (önbellek dolu iken).
        ud.set("en", forKey: anahtar)
        let k0 = UygulamaDili.kod
        _ = UygulamaDili.kod
        ud.set("tr", forKey: anahtar)
        let k1 = UygulamaDili.kod
        ud.set("en", forKey: anahtar)
        let k2 = UygulamaDili.kod
        satir("D1", k0 == "en" && k1 == "tr" && k2 == "en", "en→tr→en okunan \(k0)→\(k1)→\(k2)")
        // Yerel de aynı yolu izler (rdlYazi, appBuyukHarf).
        ud.set("tr", forKey: anahtar)
        let y = UygulamaDili.yerel.identifier
        satir("D1y", y == "tr", "yerel=\(y)")

        // D2 — anahtar silinince varsayılan "en".
        ud.removeObject(forKey: anahtar)
        let k3 = UygulamaDili.kod
        satir("D2", k3 == "en", "silme sonrası kod=\(k3)")

        // D3 — başka UserDefaults örneğiyle yazım da (aynı alan) tazeler.
        _ = UygulamaDili.kod
        UserDefaults().set("tr", forKey: anahtar)
        let k4 = UygulamaDili.kod
        satir("D3", k4 == "tr", "başka örnek yazımı sonrası kod=\(k4)")

        // D3b — başka iş parçacığından yazım: yazma döndüğünde okuma taze.
        let g = DispatchGroup()
        g.enter()
        DispatchQueue.global().async { ud.set("en", forKey: anahtar); g.leave() }
        g.wait()
        let k5 = UygulamaDili.kod
        satir("D3b", k5 == "en", "arka iş parçacığı yazımı sonrası kod=\(k5)")

        // D4 — önbellek gerçekten çalışır: değişmeyen dilde `kod` okuması
        // doğrudan UserDefaults okumasından en az 5 kat hızlı (en iyi 5 tur).
        let n = 200_000
        var enIyiOnbellek = Double.infinity, enIyiDogrudan = Double.infinity
        var toplam = 0
        for _ in 0..<5 {
            var t = DispatchTime.now().uptimeNanoseconds
            for _ in 0..<n { toplam &+= UygulamaDili.kod.utf8.count }
            enIyiOnbellek = min(enIyiOnbellek, Double(DispatchTime.now().uptimeNanoseconds - t))
            t = DispatchTime.now().uptimeNanoseconds
            for _ in 0..<n { toplam &+= (ud.string(forKey: anahtar) ?? "en").utf8.count }
            enIyiDogrudan = min(enIyiDogrudan, Double(DispatchTime.now().uptimeNanoseconds - t))
        }
        let oran = enIyiDogrudan / max(enIyiOnbellek, 1)
        satir("D4", oran >= 5, String(format: "önbellek %.1f ns/okuma · doğrudan %.1f ns/okuma · oran %.1fx (toplam %d)",
                                      enIyiOnbellek / Double(n), enIyiDogrudan / Double(n), oran, toplam % 7))
        ud.removeObject(forKey: anahtar)
    }
}
