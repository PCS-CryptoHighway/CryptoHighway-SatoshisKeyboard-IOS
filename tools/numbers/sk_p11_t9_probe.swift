//
//  sk_p11_t9_probe.swift
//  I-P11a-1 · P11 ÇÖZÜM + SÖZLEŞME sınavı (`sk_train_guard` T10 beşinci koşu) — `SKTrainModelleri.swift` + kesilen
//  `SKHamJSON` + kesilen `SKTrainHatasi` + aşağıdaki dar taklitler swiftc'e verilir ve GERÇEKTEN koşar. Girdi
//  `sk_p11_t9_fikstur.json` (argv[1]); argv[2] = iOS'un kurduğu isteklerin yazılacağı dosya. Fikstür ve istekler Server
//  S-P11-1 Zod şemalarından `sk_p11_sozlesme_zod.ts` ile (Server'ın tsx'i) geçer.
//  Sınanan: önizleme dolu / ATR yok (eşik `x` nil) / OFFLINE alan alan · tp-sl görünür durum `iv` + `ucretOrani` (P11 dolu,
//  P01 nil) · kart `mumSecimi` · istek kurucu `SKTrainP11Istek` (mum × stop ızgarası; gövdede `tpAtr` yok).
//

import Foundation

// ── Dar taklitler (yalnız `SKTrainHatasi`nın dokunduğu yüzey; çeviri yok, anahtar döner) ──
enum APIError: Error {
    case server(status: Int, message: String?)

    var backendCode: String? {
        guard case .server(_, let message) = self, let message, let data = message.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return nil }
        return json["code"] as? String
    }
}

struct SKParaDili {}

enum AppLocale {
    static var paraDili: SKParaDili { SKParaDili() }
    static func t(_ key: String, value: String) -> String { key }
    static func t(_ key: String, _ args: CVarArg...) -> String { key }
    static func plural(_ key: String, _ args: CVarArg...) -> String { "\(key)#\(args.last.map { "\($0)" } ?? "")" }
}

enum SKSayi {
    static func sayi(_ n: Double, hane: Int, dil: SKParaDili) -> String { String(Int(n)) }
    static func sayi(_ n: Double, hane: ClosedRange<Int>, dil: SKParaDili) -> String { String(n) }
}

enum SKTrainZaman {
    static func yeniSeferSatiri(_ iso: String?) -> String? { nil }
}

@main
struct P11T9Probe {
    static var dusen = 0
    static var iddiaSayisi = 0

    static func iddia(_ kosul: Bool, _ ad: String) {
        iddiaSayisi += 1
        if kosul { print("  ✓ \(ad)") } else { print("  ✕ \(ad)"); dusen += 1 }
    }

    static func ham(_ x: Any) throws -> SKHamJSON {
        try JSONDecoder().decode(SKHamJSON.self, from: JSONSerialization.data(withJSONObject: x, options: [.fragmentsAllowed]))
    }

    static func main() throws {
        let arg = Array(CommandLine.arguments.dropFirst())
        guard let yol = arg.first, let veri = FileManager.default.contents(atPath: yol),
              let f = try JSONSerialization.jsonObject(with: veri) as? [String: Any] else {
            print("  ✕ fikstür okunamadı"); print("IDDIA 0 DUSEN 1"); exit(1)
        }

        // ── Önizleme ──
        var kaydirici: SKTrainP01OnizlemeDTO.Kaydirici?
        for o in (f["onizleme"] as? [[String: Any]]) ?? [] {
            let ad = o["ad"] as? String ?? "?"
            guard let h = o["yanit"], let d = try? JSONDecoder().decode(SKTrainP11OnizlemeDTO.self, from: JSONSerialization.data(withJSONObject: h)) else {
                iddia(false, "önizleme \(ad) çözülmedi"); continue
            }
            iddia(d.ders == "P11" && d.sembol == "BTCUSDT", "önizleme \(ad): ders · sembol")
            switch ad {
            case "dolu-15m":
                kaydirici = d.kaydirici
                iddia(d.iv == "15m" && d.slAtr == 1 && d.canli?.fiyat == 76006.11 && d.atr?.deger == 209.84 && d.atr?.aralik == "15m",
                      "dolu: iv · slAtr · canlı · seçili mumun ATR'si")
                iddia(d.plan?.ucretOrani == 0.4198 && d.plan?.hedefNetP1x == 7390 && d.plan?.stopNetP1x == -10000
                      && d.plan?.ucretSlP1x == 4198 && d.plan?.basaBas.d == 152.17, "dolu: plan P01 alanları + ucretOrani")
                iddia(d.esik == .init(d: 76.08, p: 0.1001, x: 0.3626), "dolu: eşik d · p · x")
                iddia(d.ayniUcret?.map(\.iv) == ["1m", "1m", "15m", "15m"] && d.ayniUcret?.map(\.slAtr) == [1, 3, 1, 3]
                      && d.ayniUcret?.first?.hedefNetP1x == -4361 && d.ayniUcret?.last?.ucretOrani == 0.19,
                      "dolu: «aynı ücret» 4 satır, sabitin sırası")
                iddia(d.secenekler?.sl.count == 11 && d.secenekler?.sl.first?.kat == 0.5, "dolu: stop seçenekleri (tp yok)")
            case "atr-yok":
                iddia(d.atr == nil && d.plan == nil && d.secenekler == nil && d.ayniUcret == nil && d.canli != nil,
                      "ATR yok: plan · seçenek · tablo nil, canlı dolu")
                iddia(d.esik?.d == 76.08 && d.esik?.x == nil, "ATR yok: eşik yalnız canlı fiyatla, `x` nil")
            case "offline":
                iddia(d.canli == nil && d.atr == nil && d.plan == nil && d.esik == nil && d.ayniUcret == nil && d.secenekler == nil,
                      "OFFLINE: bütün ölçüler nil (dürüst «—»)")
            default:
                iddia(false, "bilinmeyen önizleme vakası \(ad)")
            }
        }

        // ── tp-sl görünür durum ──
        for o in (f["gorunurDurum"] as? [[String: Any]]) ?? [] {
            let ad = o["ad"] as? String ?? "?"
            guard let h = o["yanit"], case .nesne(let n) = try ham(h), let g = SKTrainTpSlGorunurDurumu(n) else {
                iddia(false, "görünür durum \(ad) çözülmedi"); continue
            }
            if ad == "p11-pozisyon-1m" {
                iddia(g.ders == "P11" && g.iv == "1m" && g.ucretOrani == 0.81 && g.plan?.hedefNetP1x == -4361
                      && g.kapatIstegiMs == nil,
                      "görünür durum P11: ders · iv · ucretOrani · kilitli plan · kapatIstegiMs nil (S-P12-1)")
            } else {
                iddia(g.ders == "P01" && g.iv == nil && g.ucretOrani == nil && g.kapatIstegiMs == nil,
                      "görünür durum P01: iv · ucretOrani · kapatIstegiMs nil")
            }
        }

        // ── kart `mumSecimi` ──
        for o in (f["kart"] as? [[String: Any]]) ?? [] {
            let ad = o["ad"] as? String ?? "?"
            let m = o["mumSecimi"]
            if m is NSNull || m == nil {
                iddia(true, "kart \(ad): mumSecimi nil")
            } else if let m, let k = try? JSONDecoder().decode(SKTrainMumSecimiDTO.self, from: JSONSerialization.data(withJSONObject: m)) {
                iddia(k.tur == 10 && k.araliklar == ["1m", "15m"], "kart \(ad): mumSecimi {tur, araliklar}")
            } else {
                iddia(false, "kart \(ad): mumSecimi çözülmedi")
            }
        }

        // ── Sözleşme: iOS'un KURDUĞU istekler (Server Zod'u `sk_p11_sozlesme_zod.ts` sınar) ──
        let araliklar = ((f["istek"] as? [String: Any])?["araliklar"] as? [String]) ?? []
        guard let k = kaydirici else { iddia(false, "kaydırıcı yok (dolu önizleme)"); print("IDDIA \(iddiaSayisi) DUSEN \(dusen)"); exit(1) }
        let stoplar = Array(stride(from: k.min, through: k.max + k.adim / 1000, by: k.adim))
        var sorgular: [[String: String]] = []
        var govdeler: [Any] = []
        for iv in araliklar {
            for s in stoplar {
                sorgular.append(Dictionary(uniqueKeysWithValues: SKTrainP11Istek.onizlemeSorgusu(iv: iv, slAtr: s).map { ($0.ad, $0.deger) }))
                let g = SKTrainTurAcGovdesi(kalip: .tpSlTur, karar: SKTrainP11Istek.turKarari(iv: iv, slAtr: s))
                govdeler.append(try JSONSerialization.jsonObject(with: JSONEncoder().encode(g)))
            }
        }
        let tpYok = govdeler.allSatisfy { (($0 as? [String: Any])?["karar"] as? [String: Any])?["tpAtr"] == nil }
        iddia(sorgular.count == araliklar.count * stoplar.count && stoplar.count == 11 && tpYok,
              "sözleşme: \(sorgular.count) önizleme sorgusu · \(govdeler.count) tur gövdesi (tpAtr yok)")
        if arg.count > 1 {
            let cikti = try JSONSerialization.data(withJSONObject: ["sorgular": sorgular, "govdeler": govdeler], options: [.sortedKeys])
            try cikti.write(to: URL(fileURLWithPath: arg[1]))
        }

        print("IDDIA \(iddiaSayisi) DUSEN \(dusen)")
        exit(dusen == 0 ? 0 : 1)
    }
}
