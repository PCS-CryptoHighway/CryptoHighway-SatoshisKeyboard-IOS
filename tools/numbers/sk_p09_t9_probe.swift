//
//  sk_p09_t9_probe.swift
//  I-P09a-1 · P09 ÇÖZÜM sınavı (`sk_train_guard` T10 üçüncü koşu) — `SKTrainModelleri.swift` + kesilen
//  `SKHamJSON` + kesilen `SKTrainHatasi` (`SKTrainServisi.swift`) + aşağıdaki dar taklitler swiftc'e verilir ve
//  GERÇEKTEN koşar. Girdi `sk_p09_t9_fikstur.json` (argv[1]): her örnek Server S-P09-1 Zod şemalarından geçer
//  (`RejimOnizlemeDtoSemasi` · `RejimGorunurDurumSemasi` · `DersKartiDtoSemasi.okuma`, `.strict()`).
//  Sınanan: önizleme dolu/null dalları · görünür durum (run/mixed/void, konum/sonKonum, olay, bekliyor) · kart
//  `okuma` · `sinifla` 409 BOX_CHANGED iki neden + nedensiz · 400 P09 ret üçü (SPACE `kalanMum`) · P04 reddi
//  değişmedi · bilinmeyen 409 → `.istekReddi` (4xx dilimi: sunucu cevap verdi, isteği kabul etmedi — «ulaşılamadı»
//  yalan olurdu; P09'da tetiklenmez: BOX_CHANGED bilinir).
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
struct P09T9Probe {
    static var dusen = 0
    static var iddiaSayisi = 0

    static func iddia(_ kosul: Bool, _ ad: String) {
        iddiaSayisi += 1
        if kosul { print("  ✓ \(ad)") } else { print("  ✕ \(ad)"); dusen += 1 }
    }

    static func ham(_ x: Any) throws -> SKHamJSON {
        try JSONDecoder().decode(SKHamJSON.self, from: JSONSerialization.data(withJSONObject: x, options: [.fragmentsAllowed]))
    }

    static func sayi(_ x: Any?) -> Double? { (x as? NSNumber)?.doubleValue }

    static func main() throws {
        let yol = CommandLine.arguments.dropFirst().first ?? ""
        let kok = try JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: yol))) as? [String: Any] ?? [:]

        // ── Önizleme ──
        let onizleme = kok["onizleme"] as? [[String: Any]] ?? []
        iddia(onizleme.count >= 5, "önizleme ≥ 5 örnek (\(onizleme.count))")
        for o in onizleme {
            let ad = o["ad"] as? String ?? "?"
            let h = o["yanit"] as? [String: Any] ?? [:]
            guard let dto = try? JSONDecoder().decode(SKTrainRejimOnizlemeDTO.self, from: JSONSerialization.data(withJSONObject: h)) else {
                iddia(false, "önizleme \(ad): çözülmedi"); continue
            }
            let hk = h["kutu"] as? [String: Any], hb = hk?["baslangic"] as? [String: Any]
            iddia(dto.kalip == "rejim" && dto.kilitAcik == (h["kilitAcik"] as? Bool) && dto.neden?.rawValue == h["neden"] as? String
                  && dto.atr == sayi(h["atr"]) && dto.kalanMum.map(Double.init) == sayi(h["kalanMum"])
                  && dto.sonrakiKilitMs == sayi(h["sonrakiKilitMs"]) && dto.sonrakiKapanisMs == sayi(h["sonrakiKapanisMs"])
                  && (dto.canli == nil) == (h["canli"] is NSNull) && (dto.kutu == nil) == (hk == nil),
                  "önizleme \(ad): üst alanlar ham ile aynı (neden \(dto.neden?.rawValue ?? "nil"))")
            if let k = dto.kutu {
                iddia(k.ust == sayi(hk?["ust"]) && k.alt == sayi(hk?["alt"]) && k.ilkMumMs == sayi(hk?["ilkMumMs"])
                      && k.sonMumMs == sayi(hk?["sonMumMs"]) && k.baslangic.bar("15m") == sayi(hb?["15m"])
                      && k.baslangic.bar("1h") == sayi(hb?["1h"]) && k.baslangic.bar("5m") == nil,
                      "önizleme \(ad): kutu + bar zamanı (15m · 1h) ham ile aynı")
            }
        }

        // ── Görünür durum ──
        let gd = kok["gorunurDurum"] as? [[String: Any]] ?? []
        iddia(gd.count >= 2, "görünür durum ≥ 2 örnek (\(gd.count))")
        for o in gd {
            let ad = o["ad"] as? String ?? "?"
            let h = o["yanit"] as? [String: Any] ?? [:]
            guard case .nesne(let n) = try ham(h), let g = SKTrainRejimGorunurDurumu(n) else {
                iddia(false, "görünür durum \(ad): çözülmedi"); continue
            }
            let hs = h["sayac"] as? [String: Any] ?? [:], ho = h["okumalar"] as? [[String: Any]] ?? []
            iddia(g.okumalar.count == ho.count && Double(g.sayac.acik) == sayi(hs["acik"])
                  && Double(g.sayac.puanlanan) == sayi(hs["puanlanan"]) && Double(g.sayac.dogru) == sayi(hs["dogru"])
                  && g.sayac.serbest.map(Double.init) == sayi(hs["serbest"])
                  && g.bekliyor?.rawValue == h["bekliyor"] as? String && (g.canli == nil) == (h["canli"] is NSNull)
                  && (g.turYeri == nil) == (h["turYeri"] is NSNull),
                  "görünür durum \(ad): \(g.okumalar.count) okuma · sayaç · bekliyor · canlı · tur yeri ham ile aynı")
            for (s, x) in zip(g.okumalar, ho) {
                let kn = x["konum"] as? [String: Any], sk = x["sonKonum"] as? [String: Any]
                iddia(s.id == x["id"] as? String && s.rejim.rawValue == x["rejim"] as? String && s.st.rawValue == x["st"] as? String
                      && s.ust == sayi(x["ust"]) && s.alt == sayi(x["alt"]) && s.atr == sayi(x["atr"])
                      && s.trendUst == sayi(x["trendUst"]) && s.trendAlt == sayi(x["trendAlt"])
                      && s.winStart == sayi(x["winStart"]) && s.winEnd == sayi(x["winEnd"])
                      && Double(s.k) == sayi(x["k"]) && Double(s.pencereMum) == sayi(x["pencereMum"])
                      && s.konum?.yer.rawValue == kn?["yer"] as? String && s.konum?.atr == sayi(kn?["atr"])
                      && s.sonKonum?.yer.rawValue == sk?["yer"] as? String && s.sonKapanis == sayi(x["sonKapanis"])
                      && s.yukseklikAtr == sayi(x["yukseklikAtr"]) && s.yonPayi == sayi(x["yonPayi"]) && Double(s.sahte) == sayi(x["sahte"])
                      && s.resT == sayi(x["resT"]) && s.endClose == sayi(x["endClose"])
                      && s.olay?.anahtar == (x["olay"] as? [String: Any])?["anahtar"] as? String
                      && s.baslangic.dk15 == sayi((x["baslangic"] as? [String: Any])?["15m"]),
                      "\(ad) #\(s.n) \(s.st.rawValue): alan alan ham ile aynı")
            }
        }
        // Bilinmeyen durum kodu → bütün durum `nil` (yarım liste yok).
        if let ilk = gd.last?["yanit"] as? [String: Any], var o = (ilk["okumalar"] as? [[String: Any]])?.first {
            o["st"] = "breakout"
            var bozuk = ilk
            bozuk["okumalar"] = [o]
            if case .nesne(let n) = try ham(bozuk) { iddia(SKTrainRejimGorunurDurumu(n) == nil, "bilinmeyen `st` → durum nil") }
        }

        // ── Kart `okuma` ──
        for o in kok["kart"] as? [[String: Any]] ?? [] {
            let ad = o["ad"] as? String ?? "?"
            var kart: [String: Any] = ["id": "P09", "baslik": "Trend or Range", "vaat": "v", "kalip": "rejim", "tur": "ALGI",
                                       "yol": NSNull(), "sure": NSNull(), "yayma": NSNull(), "turSuresi": NSNull(), "bitis": NSNull(),
                                       "kaynakIzleri": [], "oyuncuDurumu": "acik", "kosul": NSNull(), "sunucuAcar": false,
                                       "yeniSeferAcilis": NSNull()]
            kart["okuma"] = o["okuma"] ?? NSNull()
            guard let dto = try? JSONDecoder().decode(SKTrainDersKartiDTO.self, from: JSONSerialization.data(withJSONObject: kart)) else {
                iddia(false, "kart \(ad): çözülmedi"); continue
            }
            let ho = o["okuma"] as? [String: Any]
            iddia(dto.kalip == .rejim && dto.okuma.map { Double($0.sayi) } == sayi(ho?["sayi"])
                  && dto.okuma.map { Double($0.pencereSaat) } == sayi(ho?["pencereSaat"]) && dto.sure == nil,
                  "kart \(ad): okuma \(dto.okuma.map { "\($0.sayi)×\($0.pencereSaat)sa" } ?? "nil")")
        }

        // ── sinifla ──
        for o in kok["hata"] as? [[String: Any]] ?? [] {
            let ad = o["ad"] as? String ?? "?"
            let govde = String(data: try JSONSerialization.data(withJSONObject: o["govde"] ?? [:]), encoding: .utf8)
            let s = SKTrainHatasi.sinifla(APIError.server(status: (o["status"] as? Int) ?? 0, message: govde))
            let gercek: String
            switch s {
            case .kutuDegisti(let n): gercek = "kutuDegisti.\(n?.rawValue ?? "nil")"
            case .rejimReddi(.SPACE, let k): gercek = "rejimReddi.SPACE.\(k.map(String.init) ?? "nil")"
            case .rejimReddi(let n, _): gercek = "rejimReddi.\(n.rawValue)"
            case .bolgeReddi(let n, _): gercek = "bolgeReddi.\(n.rawValue)"
            case .ulasilamadi: gercek = "ulasilamadi"
            default: gercek = "\(s)"
            }
            iddia(gercek == o["beklenen"] as? String, "sinifla \(ad): \(gercek)")
            // Kalıbın evi: `dersle` ortak ret adını (TUR_DOLU) dersin kalıbına göre okur; öteki kodlar değişmez.
            for (kalip, bek) in (o["dersle"] as? [String: String] ?? [:]).sorted(by: { $0.key < $1.key }) {
                let detay: [String: Any] = ["id": "PX", "baslik": "b", "vaat": "v", "kalip": kalip, "tur": "ALGI", "yol": NSNull(),
                                            "sure": NSNull(), "yayma": NSNull(), "turSuresi": NSNull(), "bitis": NSNull(), "okuma": NSNull(),
                                            "kaynakIzleri": [], "oyuncuDurumu": "acik", "kosul": NSNull(), "sunucuAcar": false,
                                            "yeniSeferAcilis": NSNull(), "nasilCalisir": [], "sabitler": [:], "sonucCumleleri": [:]]
                guard let ders = try? JSONDecoder().decode(SKTrainDersDetayDTO.self, from: JSONSerialization.data(withJSONObject: detay)) else {
                    iddia(false, "dersle \(ad) \(kalip): ders çözülmedi"); continue
                }
                let d: String
                switch s.dersle(ders) {
                case .rejimReddi(let n, _): d = "rejimReddi.\(n.rawValue)"
                case .bolgeReddi(let n, _): d = "bolgeReddi.\(n.rawValue)"
                default: d = "\(s.dersle(ders))"
                }
                iddia(d == bek, "dersle \(ad) · \(kalip): \(d)")
            }
        }
        // X58 N2: eşzamanlı istek (400 ESZAMANLI) kendi satırına — genel 400 değil; karar reddi değil (soluk, sessiz).
        iddia(SKTrainHatasi.eszamanli.metinAnahtari.0 == "sk.train.hata.ESZAMANLI" && !SKTrainHatasi.eszamanli.kararReddi,
              "ESZAMANLI satırı kendi anahtarında · karar reddi değil")
        iddia(SKTrainHatasi.kutuDegisti(neden: .KAPANIS).metinAnahtari.0 == "sk.train.p09.kutuDegisti.KAPANIS"
              && SKTrainHatasi.kutuDegisti(neden: nil).metinAnahtari.0 == "sk.train.hata.BOX_CHANGED"
              && !SKTrainHatasi.kutuDegisti(neden: .OTURUYOR).kararReddi && SKTrainHatasi.rejimReddi(neden: .MAXO, kalanMum: nil).kararReddi,
              "BOX_CHANGED satırı soluk (karar reddi değil) · P09 400 reddi kırmızı satır")
        iddia(SKTrainHatasi.rejimReddi(neden: .SPACE, kalanMum: 3).metin == "sk.train.p09.kilit.SPACE#3"
              && SKTrainHatasi.rejimReddi(neden: .SPACE, kalanMum: nil).metin == "sk.train.hata.INVALID_DECISION",
              "SPACE cümlesi çoğul sunucu sayısıyla; sayı yoksa genel 400 satırı")

        print("IDDIA \(iddiaSayisi) DUSEN \(dusen)")
        exit(dusen == 0 ? 0 : 1)
    }
}
