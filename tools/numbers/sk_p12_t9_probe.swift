//
//  sk_p12_t9_probe.swift
//  I-P12a-1 · P12 ÇÖZÜM sınavı (`sk_train_guard` T10 altıncı koşu) — `SKTrainModelleri.swift` + kesilen `SKHamJSON` +
//  kesilen `SKTrainHatasi` + aşağıdaki dar taklitler swiftc'e verilir ve GERÇEKTEN koşar. Girdi `sk_p12_t9_fikstur.json`
//  (argv[1]); aynı fikstür Server S-P12-1 Zod şemalarından `sk_p12_sozlesme_zod.ts` ile (Server'ın tsx'i) geçer.
//  Sınanan: `/ilerleme` üst düzey `kayipAynasi` (karışık · hepsi kazanç: `hl`/`oran` null → nil · biten P12 seferi yok →
//  nil) alan alan · tp-sl görünür durum P12 `kapatIstegiMs` (dolu → ms Int birebir · istek yok → nil) · I-P12a: P12 önizleme
//  (`SKTrainP12OnizlemeDTO`; dolu · offline · atrYok alan alan) + argv[2] verilirse iOS'un KURDUĞU istekler
//  (`SKTrainP12Istek`: önizleme sorgusu · tur kararı · ŞİMDİ KAPAT kararı) JSON'a yazılır → `sk_p12_sozlesme_zod` Server Zod'una.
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
struct P12T9Probe {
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

        // ── /ilerleme · kayipAynasi ──
        var adlar: [String] = []
        for o in (f["ilerleme"] as? [[String: Any]]) ?? [] {
            let ad = o["ad"] as? String ?? "?"
            adlar.append(ad)
            guard let h = o["yanit"] as? [String: Any],
                  let d = try? JSONDecoder().decode(SKTrainIlerlemeDTO.self, from: JSONSerialization.data(withJSONObject: h)) else {
                iddia(false, "ilerleme \(ad) çözülmedi"); continue
            }
            let k = h["kayipAynasi"] as? [String: Any]
            func sayi(_ a: String) -> Double? { (k?[a] as? NSNumber)?.doubleValue }
            func tam(_ a: String) -> Int? { (k?[a] as? NSNumber)?.intValue }
            switch ad {
            case "karisik", "hepsiKazanc":
                guard let a = d.kayipAynasi else { iddia(false, "ilerleme \(ad): kayipAynasi nil"); continue }
                iddia(a.n == tam("n") && a.w == tam("w") && a.l == tam("l") && a.h == tam("h"), "ilerleme \(ad): n · w · l · h birebir")
                iddia(a.hw == sayi("hw") && a.hl == sayi("hl") && a.oran == sayi("oran"),
                      "ilerleme \(ad): hw · hl · oran birebir (null → nil, kesirli ms korunur)")
                iddia(a.hwTp == tam("hwTp") && a.hwBitti == tam("hwBitti") && a.hwIzleniyor == tam("hwIzleniyor")
                      && a.hwVoid == tam("hwVoid"), "ilerleme \(ad): elle kazanç izleme sayaçları birebir")
                iddia(a.hlSl == tam("hlSl") && a.hlBitti == tam("hlBitti") && a.hlIzleniyor == tam("hlIzleniyor")
                      && a.hlVoid == tam("hlVoid"), "ilerleme \(ad): elle kayıp izleme sayaçları birebir (VOID ayrı)")
                iddia(a.netP1x == tam("netP1x") && a.ucretP1x == tam("ucretP1x") && a.seferId == k?["seferId"] as? String,
                      "ilerleme \(ad): net · ücret · sefer birebir")
                if ad == "hepsiKazanc" { iddia(a.hl == nil && a.oran == nil, "hepsi kazanç: hl · oran nil (uydurma 0 yok)") }
                if ad == "karisik" { iddia(a.hl != nil && a.oran != nil && a.hw != nil, "karışık: hw · hl · oran dolu") }
            case "yok":
                iddia(d.kayipAynasi == nil && d.kisiselSure == nil, "ilerleme yok: kayipAynasi null → nil")
            default:
                iddia(false, "bilinmeyen ilerleme vakası \(ad)")
            }
        }
        iddia(adlar.sorted() == ["hepsiKazanc", "karisik", "yok"], "ilerleme vakaları tam (\(adlar.count))")

        // ── tp-sl görünür durum · P12 kapatIstegiMs ──
        var gAdlar: [String] = []
        for o in (f["gorunurDurum"] as? [[String: Any]]) ?? [] {
            let ad = o["ad"] as? String ?? "?"
            gAdlar.append(ad)
            guard let h = o["yanit"] as? [String: Any], case .nesne(let n) = try ham(h), let g = SKTrainTpSlGorunurDurumu(n) else {
                iddia(false, "görünür durum \(ad) çözülmedi"); continue
            }
            iddia(g.ders == "P12" && g.iv == nil && g.ucretOrani == nil, "görünür durum \(ad): ders P12 · iv · ucretOrani nil")
            switch ad {
            case "p12-kapat-istegi":
                iddia(g.kapatIstegiMs == (h["kapatIstegiMs"] as? NSNumber)?.intValue && g.kapatIstegiMs != nil,
                      "görünür durum \(ad): kapatIstegiMs birebir (ms Int)")
            case "p12-istek-yok":
                iddia(g.kapatIstegiMs == nil, "görünür durum \(ad): kapatIstegiMs null → nil")
            default:
                iddia(false, "bilinmeyen görünür durum vakası \(ad)")
            }
        }
        iddia(gAdlar.sorted() == ["p12-istek-yok", "p12-kapat-istegi"], "görünür durum vakaları tam (\(gAdlar.count))")

        // ── I-P12a · P12 önizleme (S-P12-2 `P12OnizlemeDtoSemasi`) ──
        var oAdlar: [String] = []
        for o in (f["onizleme"] as? [[String: Any]]) ?? [] {
            let ad = o["ad"] as? String ?? "?"
            oAdlar.append(ad)
            guard let h = o["yanit"] as? [String: Any],
                  let d = try? JSONDecoder().decode(SKTrainP12OnizlemeDTO.self, from: JSONSerialization.data(withJSONObject: h)) else {
                iddia(false, "önizleme \(ad) çözülmedi"); continue
            }
            let c = h["canli"] as? [String: Any], a = h["atr"] as? [String: Any], pl = h["plan"] as? [String: Any]
            iddia(d.ders == "P12" && d.sembol == h["sembol"] as? String, "önizleme \(ad): ders · sembol birebir")
            iddia(d.canli?.fiyat == (c?["fiyat"] as? NSNumber)?.doubleValue && d.canli?.zaman == c?["zaman"] as? String
                  && (c == nil) == (d.canli == nil), "önizleme \(ad): canlı birebir (null → nil)")
            iddia(d.atr?.deger == (a?["deger"] as? NSNumber)?.doubleValue && d.atr?.aralik == a?["aralik"] as? String
                  && (a == nil) == (d.atr == nil), "önizleme \(ad): ATR birebir (null → nil)")
            let sayi = { (k: String) in (pl?[k] as? NSNumber)?.doubleValue }
            let tam = { (k: String) in (pl?[k] as? NSNumber)?.intValue }
            iddia((pl == nil) == (d.plan == nil) && d.plan?.giris == sayi("giris") && d.plan?.tp == sayi("tp") && d.plan?.sl == sayi("sl")
                  && d.plan?.adet == sayi("adet") && d.plan?.hedefNetP1x == tam("hedefNetP1x") && d.plan?.stopNetP1x == tam("stopNetP1x")
                  && d.plan?.ucretTpP1x == tam("ucretTpP1x") && d.plan?.ucretSlP1x == tam("ucretSlP1x"),
                  "önizleme \(ad): plan alan alan birebir (null → nil)")
            switch ad {
            case "dolu": iddia(d.canli != nil && d.atr != nil && d.plan != nil, "önizleme dolu: canlı · ATR · plan dolu")
            case "offline": iddia(d.canli == nil && d.plan == nil, "önizleme offline: canlı · plan nil (uydurma yok)")
            case "atrYok": iddia(d.atr == nil && d.plan == nil, "önizleme atrYok: ATR · plan nil")
            default: iddia(false, "bilinmeyen önizleme vakası \(ad)")
            }
        }
        iddia(oAdlar.sorted() == ["atrYok", "dolu", "offline"], "önizleme vakaları tam (\(oAdlar.count))")

        // ── I-P12a · iOS'un kurduğu istekler → Server Zod (`sk_p12_sozlesme_zod`) ──
        if arg.count > 1 {
            struct Istekler: Encodable {
                let onizlemeSorgusu: [String: String]
                let turKarari: [String: SKHamJSON]
                let kapatKarari: [String: SKHamJSON]
            }
            let i = Istekler(onizlemeSorgusu: Dictionary(uniqueKeysWithValues: SKTrainP12Istek.onizlemeSorgusu.map { ($0.ad, $0.deger) }),
                             turKarari: SKTrainP12Istek.turKarari, kapatKarari: SKTrainP12Istek.kapatKarari)
            try JSONEncoder().encode(i).write(to: URL(fileURLWithPath: arg[1]))
            iddia(SKTrainP12Istek.turKarari.isEmpty && SKTrainP12Istek.kapatKarari.count == 1, "istekler yazıldı (tur kararı boş · kapat tek alan)")
        }

        print("IDDIA \(iddiaSayisi) DUSEN \(dusen)")
        exit(dusen == 0 ? 0 : 1)
    }
}
