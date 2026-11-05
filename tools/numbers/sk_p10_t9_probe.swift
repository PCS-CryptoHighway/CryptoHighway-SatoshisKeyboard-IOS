//
//  sk_p10_t9_probe.swift
//  I-P10a-1 · P10 ÇÖZÜM + SÖZLEŞME sınavı (`sk_train_guard` T10 dördüncü koşu) — `SKTrainModelleri.swift` + kesilen
//  `SKHamJSON` + kesilen `SKTrainHatasi` (`SKTrainServisi.swift`) + aşağıdaki dar taklitler swiftc'e verilir ve
//  GERÇEKTEN koşar. Girdi `sk_p10_t9_fikstur.json` (argv[1]); argv[2] = iOS'un kurduğu isteklerin yazılacağı dosya.
//  Fikstür ve istekler Server S-P10-1 Zod şemalarından `sk_p10_sozlesme_zod.ts` ile (Server'ın tsx'i) geçer.
//  Sınanan: önizleme dolu/eksik/OFFLINE/kilit nedenleri + bilinmeyen neden hoşgörüsü · görünür durum üç tahmin durumu
//  alan alan, bilinmeyen kod → nil · kart `tahmin` · `sinifla` 409 PENCERE_ESKI + P10 400 reddi + TUR_DOLU `dersle` ·
//  istek kurucu `SKTrainIkiliIstek` (coin kodu, tamsayı adım) A_SYMS × B_SYMS × adımlar.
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
struct P10T9Probe {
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
        let arg = Array(CommandLine.arguments.dropFirst())
        let kok = try JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: arg.first ?? ""))) as? [String: Any] ?? [:]

        // ── Önizleme ──
        let onizleme = kok["onizleme"] as? [[String: Any]] ?? []
        iddia(onizleme.count >= 5, "önizleme ≥ 5 örnek (\(onizleme.count))")
        for o in onizleme {
            let ad = o["ad"] as? String ?? "?"
            let h = o["yanit"] as? [String: Any] ?? [:]
            guard let dto = try? JSONDecoder().decode(SKTrainIkiliOnizlemeDTO.self, from: JSONSerialization.data(withJSONObject: h)) else {
                iddia(false, "önizleme \(ad): çözülmedi"); continue
            }
            let hs = h["seri"] as? [String: Any], hc = h["canli"] as? [String: Any]
            iddia(dto.kalip == "ikili" && dto.a == h["a"] as? String && dto.b == h["b"] as? String
                  && dto.pencereMs == sayi(h["pencereMs"]) && dto.okunduMs == sayi(h["okunduMs"])
                  && dto.kilitAcik == (h["kilitAcik"] as? Bool) && dto.neden?.rawValue == h["neden"] as? String
                  && dto.eksik?.rawValue == h["eksik"] as? String && (dto.seri == nil) == (hs == nil)
                  && (dto.canli.a == nil) == (hc?["a"] is NSNull) && (dto.canli.b == nil) == (hc?["b"] is NSNull)
                  && dto.canli.a?.fiyat == sayi((hc?["a"] as? [String: Any])?["fiyat"]),
                  "önizleme \(ad): üst alanlar ham ile aynı (neden \(dto.neden?.rawValue ?? "nil") · eksik \(dto.eksik?.rawValue ?? "nil"))")
            if let s = dto.seri {
                let t = (hs?["t"] as? [NSNumber])?.map(\.doubleValue), a = (hs?["a"] as? [NSNumber])?.map(\.doubleValue)
                iddia(s.t == t && s.a == a && s.b.count == s.t.count && s.a.first == 100 && s.b.first == 100,
                      "önizleme \(ad): seri \(s.t.count) nokta, ilk = 100, ham ile aynı")
            }
        }
        // Bilinmeyen kilit nedeni önizlemeyi düşürmez (hoşgörü).
        if var h = onizleme.last?["yanit"] as? [String: Any] {
            h["neden"] = "YENI_NEDEN"
            let dto = try? JSONDecoder().decode(SKTrainIkiliOnizlemeDTO.self, from: JSONSerialization.data(withJSONObject: h))
            iddia(dto?.neden == .bilinmeyen, "bilinmeyen kilit nedeni → .bilinmeyen (önizleme düşmez)")
        }

        // ── Görünür durum ──
        let gd = kok["gorunurDurum"] as? [[String: Any]] ?? []
        iddia(gd.count >= 3, "görünür durum ≥ 3 örnek (\(gd.count))")
        var durumlar = Set<String>()
        for o in gd {
            let ad = o["ad"] as? String ?? "?"
            let h = o["yanit"] as? [String: Any] ?? [:]
            guard case .nesne(let n) = try ham(h), let g = SKTrainIkiliGorunurDurumu(n) else {
                iddia(false, "görünür durum \(ad): çözülmedi"); continue
            }
            let hs = h["sayac"] as? [String: Any] ?? [:], ht = h["tahminler"] as? [[String: Any]] ?? []
            let hc = hs["sonCift"] as? [String: Any]
            iddia(g.tahminler.count == ht.count && Double(g.sayac.olculen) == sayi(hs["olculen"]) && Double(g.sayac.boyu) == sayi(hs["boyu"])
                  && Double(g.sayac.isabet) == sayi(hs["isabet"]) && g.sayac.sonCift?.a == hc?["a"] as? String
                  && g.sayac.sonCift?.b == hc?["b"] as? String && g.sayac.sonOlcum == sayi(hs["sonOlcum"])
                  && (g.canli == nil) == (h["canli"] is NSNull) && (g.turYeri == nil) == (h["turYeri"] is NSNull),
                  "görünür durum \(ad): \(g.tahminler.count) tahmin · sayaç · canlı · tur yeri ham ile aynı")
            for (s, x) in zip(g.tahminler, ht) {
                durumlar.insert(s.st.rawValue)
                let ol = x["olcum"] as? [String: Any]
                iddia(s.id == x["id"] as? String && Double(s.n) == sayi(x["n"]) && s.a == x["a"] as? String && s.b == x["b"] as? String
                      && s.pencereMs == sayi(x["pencereMs"]) && s.kilitMs == sayi(x["kilitMs"]) && Double(s.tahminAdim) == sayi(x["tahminAdim"])
                      && s.tahmin == sayi(x["tahmin"]) && Double(s.deneme) == sayi(x["deneme"]) && s.st.rawValue == x["st"] as? String
                      && s.olcum?.r15 == sayi(ol?["r15"]) && s.olcum?.r30 == sayi(ol?["r30"]) && s.olcum?.r90 == sayi(ol?["r90"])
                      && s.olcum?.r120 == sayi(ol?["r120"]) && s.olcum?.ort == sayi(ol?["ort"])
                      && s.bolge?.rawValue == x["bolge"] as? String && s.tahminBolge.rawValue == x["tahminBolge"] as? String
                      && s.isabet == x["isabet"] as? Bool && s.fark == sayi(x["fark"]) && s.eksikSeri?.rawValue == x["eksikSeri"] as? String
                      && s.olay?.anahtar == (x["olay"] as? [String: Any])?["anahtar"] as? String,
                      "\(ad) #\(s.n) \(s.st.rawValue): alan alan ham ile aynı")
            }
        }
        iddia(durumlar == ["bekliyor", "olculdu", "void"], "üç tahmin durumu da sınandı (\(durumlar.sorted()))")
        // Bilinmeyen durum / bölge kodu → bütün durum `nil` (yarım liste yok, uydurma yok).
        if let ilk = gd.first?["yanit"] as? [String: Any], let liste = ilk["tahminler"] as? [[String: Any]], var t = liste.first {
            for (alan, deger) in [("st", "breakout"), ("bolge", "YAKIN"), ("eksikSeri", "c")] {
                t = liste[0]
                t[alan] = deger
                var bozuk = ilk
                bozuk["tahminler"] = [t] + liste.dropFirst()
                if case .nesne(let n) = try ham(bozuk) { iddia(SKTrainIkiliGorunurDurumu(n) == nil, "bilinmeyen `\(alan)` → durum nil") }
            }
        }

        // ── Kart `tahmin` ──
        func kartJSON(_ kalip: String, tahmin: Any) -> [String: Any] {
            ["id": "P10", "baslik": "Correlation", "vaat": "v", "kalip": kalip, "tur": "ALGI", "yol": NSNull(), "sure": NSNull(),
             "yayma": NSNull(), "turSuresi": NSNull(), "bitis": NSNull(), "okuma": NSNull(), "tahmin": tahmin, "kaynakIzleri": [],
             "oyuncuDurumu": "acik", "kosul": NSNull(), "sunucuAcar": false, "yeniSeferAcilis": NSNull()]
        }
        for o in kok["kart"] as? [[String: Any]] ?? [] {
            let ad = o["ad"] as? String ?? "?"
            guard let dto = try? JSONDecoder().decode(SKTrainDersKartiDTO.self,
                                                      from: JSONSerialization.data(withJSONObject: kartJSON("ikili", tahmin: o["tahmin"] ?? NSNull()))) else {
                iddia(false, "kart \(ad): çözülmedi"); continue
            }
            iddia(dto.kalip == .ikili && dto.tahmin.map { Double($0.sayi) } == sayi((o["tahmin"] as? [String: Any])?["sayi"]) && dto.okuma == nil,
                  "kart \(ad): tahmin \(dto.tahmin.map { "\($0.sayi)" } ?? "nil")")
        }

        // ── sinifla + dersle ──
        for o in kok["hata"] as? [[String: Any]] ?? [] {
            let ad = o["ad"] as? String ?? "?"
            let govde = String(data: try JSONSerialization.data(withJSONObject: o["govde"] ?? [:]), encoding: .utf8)
            let s = SKTrainHatasi.sinifla(APIError.server(status: (o["status"] as? Int) ?? 0, message: govde))
            func adi(_ h: SKTrainHatasi) -> String {
                switch h {
                case .ikiliReddi(let n): return "ikiliReddi.\(n.rawValue)"
                case .rejimReddi(let n, _): return "rejimReddi.\(n.rawValue)"
                case .bolgeReddi(let n, _): return "bolgeReddi.\(n.rawValue)"
                default: return "\(h)"
                }
            }
            iddia(adi(s) == o["beklenen"] as? String, "sinifla \(ad): \(adi(s))")
            for (kalip, bek) in (o["dersle"] as? [String: String] ?? [:]).sorted(by: { $0.key < $1.key }) {
                var detay = kartJSON(kalip, tahmin: NSNull())
                detay["nasilCalisir"] = []; detay["sabitler"] = [String: Any](); detay["sonucCumleleri"] = [String: Any]()
                guard let ders = try? JSONDecoder().decode(SKTrainDersDetayDTO.self, from: JSONSerialization.data(withJSONObject: detay)) else {
                    iddia(false, "dersle \(ad) \(kalip): ders çözülmedi"); continue
                }
                iddia(adi(s.dersle(ders)) == bek, "dersle \(ad) · \(kalip): \(adi(s.dersle(ders)))")
            }
        }
        iddia(SKTrainHatasi.pencereEski.metinAnahtari.0 == "sk.train.hata.PENCERE_ESKI" && !SKTrainHatasi.pencereEski.kararReddi
              && SKTrainHatasi.ikiliReddi(neden: .AYNI_COIN).metinAnahtari.0 == "sk.train.p10.kilit.AYNI_COIN"
              && SKTrainHatasi.ikiliReddi(neden: .BEKLEYEN_VAR).kararReddi
              && SKTrainHatasi.ikiliReddi(neden: .ADIM).metinAnahtari.0 == "sk.train.hata.INVALID_DECISION",
              "PENCERE_ESKI soluk (karar reddi değil) · P10 400 reddi kırmızı · ADIM/LISTE_DISI genel 400 satırı")

        // ── Sözleşme: iOS'un KURDUĞU istekler (Server Zod'u `sk_p10_sozlesme_zod.ts` sınar) ──
        let sz = kok["sozlesme"] as? [String: Any] ?? [:]
        let A = (sz["A_SYMS"] as? String ?? "").split(separator: ",").map(String.init)
        let B = (sz["B_SYMS"] as? String ?? "").split(separator: ",").map(String.init)
        let adimlar = (sz["adimlar"] as? [Int]) ?? []
        let pencere = sayi(sz["pencereMs"]) ?? 0
        let parite = (sz["pariteGirdisi"] as? [String]) ?? []
        iddia(SKTrainIkiliIstek.coin("BTCUSDT") == "BTC" && SKTrainIkiliIstek.coin("PAXGUSDT") == "PAXG"
              && SKTrainIkiliIstek.coin("JUP") == "JUP" && SKTrainIkiliIstek.coin("USDT") == "USDT",
              "coin kodu: parite adı kesilir, coin kodu değişmez")
        var ciftler: [(String, String)] = []
        for a in A { for b in B where a != b { ciftler.append((a, b)) } }
        if parite.count >= 2 { ciftler.append((parite[0], parite[1])) }
        var sorgular: [[String: String]] = []
        var govdeler: [Any] = []
        for (a, b) in ciftler {
            sorgular.append(Dictionary(uniqueKeysWithValues: SKTrainIkiliIstek.onizlemeSorgusu(a: a, b: b).map { ($0.ad, $0.deger) }))
            for adim in adimlar {
                let g = SKTrainTurAcGovdesi(kalip: .ikili, karar: SKTrainIkiliIstek.kilitKarari(a: a, b: b, pencereMs: pencere, tahminAdim: adim))
                govdeler.append(try JSONSerialization.jsonObject(with: JSONEncoder().encode(g)))
            }
        }
        iddia(sorgular.count == ciftler.count && govdeler.count == ciftler.count * adimlar.count && ciftler.count >= 10,
              "sözleşme: \(sorgular.count) önizleme sorgusu · \(govdeler.count) kilit gövdesi kuruldu")
        if arg.count > 1 {
            let cikti = try JSONSerialization.data(withJSONObject: ["sorgular": sorgular, "govdeler": govdeler], options: [.sortedKeys])
            try cikti.write(to: URL(fileURLWithPath: arg[1]))
        }

        print("IDDIA \(iddiaSayisi) DUSEN \(dusen)")
        exit(dusen == 0 ? 0 : 1)
    }
}
