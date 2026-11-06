//
//  sk_p14_t9_probe.swift
//  I-P14a · P14 ÇÖZÜM + SÖZLEŞME sınavı (`sk_p14_gosterge_guard` G9) — `SKTrainModelleri.swift` + kesilen `SKHamJSON`
//  swiftc'e verilir ve GERÇEKTEN koşar. argv[1] = Server'ın gerçek `p14Onizlemesi` cevapları (`sk_p14_sozlesme_zod.ts
//  uret`), argv[2] = iOS'un kurduğu isteklerin yazılacağı dosya (aynı betiğin `sina` kipi Server Zod'undan geçirir).
//  Sınanan: önizleme dolu / gösterge yok (`nil`) / ETH OFFLINE (`canli` değeri `nil`) alan alan · istek kurucu
//  `SKTrainP14Istek` (sembol × tutar × adım × aralık × başlangıç ızgarası; gövdede SEÇİM, `gunler` yok).
//

import Foundation

@main
struct P14Probe {
    static var dusen = 0
    static var iddiaSayisi = 0

    static func iddia(_ kosul: Bool, _ ad: String) {
        iddiaSayisi += 1
        if kosul { print("  ✓ \(ad)") } else { print("  ✕ \(ad)"); dusen += 1 }
    }

    static func main() {
        let arg = CommandLine.arguments
        guard arg.count >= 3, let veri = FileManager.default.contents(atPath: arg[1]),
              let kok = try? JSONSerialization.jsonObject(with: veri) as? [String: Any],
              let liste = kok["onizleme"] as? [[String: Any]] else {
            print("  ✕ fikstür okunamadı"); print("IDDIA 0 DUSEN 1"); exit(1)
        }
        var vaka: [String: SKTrainP14OnizlemeDTO] = [:]
        for o in liste {
            guard let ad = o["ad"] as? String, let y = o["yanit"],
                  let d = try? JSONSerialization.data(withJSONObject: y) else { continue }
            do { vaka[ad] = try JSONDecoder().decode(SKTrainP14OnizlemeDTO.self, from: d) } catch {
                iddia(false, "\(ad) çözülemedi: \(error)")
            }
        }
        iddia(vaka.count == 5, "beş Server cevabı çözüldü (\(vaka.count))")
        if let o = vaka["dolu-varsayilan"] {
            iddia(o.kalip == "zamana-yayma" && o.kip == "p14", "kalıp + kip ayırıcı")
            iddia(o.plan == o.varsayilan && o.plan.baslangic == "gentle", "varsayılan plan = CFG_* + ilk başlangıç")
            iddia(o.gosterge != nil && (0...100).contains(o.gosterge!.puan), "gösterge dolu, puan 0–100")
            iddia(["cheap", "mid", "exp"].contains(o.gosterge?.bolge ?? ""), "bölge ham değeri plan kümesinde")
            iddia((o.gosterge?.gun ?? 0) >= 60, "gün ≥ GOSTERGE_PENCERE min")
            iddia(o.secenekler.adimlar == [7, 14, 30, 60] && o.secenekler.baslangiclar == ["gentle", "catch"], "seçenekler sabitlerden")
            iddia(abs(o.duzUsd - 5000.0 / 30.0) < 1e-9, "düz adım tutarı sunucudan (nakit ÷ adım)")
            iddia(o.ucret.duz > 0 && o.ucret.duz < 5000 * 0.01, "S-P14-2b düz toplam ücreti sunucudan (`ucret.duz`)")
            iddia((o.canli["BTCUSDT"] ?? nil) != nil, "BTC canlı fiyatı var")
        } else { iddia(false, "dolu-varsayilan yok") }
        if let o = vaka["dolu-14-catch"] {
            iddia(o.plan.adim == 14 && o.plan.baslangic == "catch", "sorgudaki adım + başlangıç plana yansır")
        } else { iddia(false, "dolu-14-catch yok") }
        if let o = vaka["dolu-sol-1h"] {
            iddia(o.plan.sembol == "SOLUSDT" && o.plan.tutar == 10000 && o.plan.aralik == "1h", "sembol · tutar · aralık plana yansır")
        } else { iddia(false, "dolu-sol-1h yok") }
        if let o = vaka["gosterge-yok"] {
            iddia(o.gosterge == nil, "günler yok → gösterge nil (ara hâl 2)")
        } else { iddia(false, "gosterge-yok yok") }
        if let o = vaka["eth-offline"] {
            iddia(o.canli.keys.contains("ETHUSDT") && (o.canli["ETHUSDT"] ?? nil) == nil, "ETH anahtarı var, değeri nil (OFFLINE)")
        } else { iddia(false, "eth-offline yok") }

        // İstek ızgarası — iOS'un TEK kurucusu.
        var sorgular: [[String: String]] = []
        var govdeler: [[String: Any]] = []
        for s in ["BTCUSDT", "ETHUSDT", "SOLUSDT"] {
            for (t, n) in [(1000, 7), (5000, 30), (10000, 60)] {
                for a in ["1m", "1h", "1d"] {
                    for b in ["gentle", "catch"] {
                        let p = SKTrainP14OnizlemeDTO.Plan(sembol: s, tutar: t, adim: n, aralik: a, baslangic: b)
                        let q = SKTrainP14Istek.onizlemeSorgusu(p)
                        iddia(q.map(\.ad) == ["sembol", "tutar", "adim", "aralik", "baslangic"], "sorgu sırası \(s) \(t) \(n) \(a) \(b)")
                        sorgular.append(Dictionary(uniqueKeysWithValues: q.map { ($0.ad, $0.deger) }))
                        for secim in ["flat", "paced"] {
                            let k = SKTrainP14Istek.turKarari(p, secim: secim)
                            govdeler.append(["kalip": "zamana-yayma", "karar": k.mapValues(duz)])
                        }
                    }
                }
            }
        }
        if let d = try? JSONSerialization.data(withJSONObject: ["sorgular": sorgular, "govdeler": govdeler]) {
            FileManager.default.createFile(atPath: arg[2], contents: d)
        }
        print("IDDIA \(iddiaSayisi) DUSEN \(dusen)")
        exit(dusen == 0 ? 0 : 1)
    }

    static func duz(_ h: SKHamJSON) -> Any {
        switch h {
        case .metin(let m): return m
        case .sayi(let s): return s == s.rounded() && abs(s) < 1e15 ? Int(s) as Any : s
        default: return NSNull()
        }
    }
}
