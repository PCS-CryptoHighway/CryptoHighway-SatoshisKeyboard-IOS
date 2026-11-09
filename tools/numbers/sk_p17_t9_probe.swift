//
//  sk_p17_t9_probe.swift
//  I-P17a-1 · P17 ÇÖZÜM sınavı (`sk_train_guard` T10 dokuzuncu koşu) — `SKTrainModelleri.swift` + kesilen `SKHamJSON` +
//  kesilen `SKTrainHatasi` + aşağıdaki dar taklitler swiftc'e verilir ve GERÇEKTEN koşar. Girdi `sk_p17_t9_fikstur.json`
//  (argv[1]); aynı fikstür Server S-P17-1 Zod şemalarından `sk_p17_sozlesme_zod.ts` ile (Server'ın tsx'i) geçer. Prob iOS'un
//  karar gövdelerini (`SKTrainKabulRetIstek.karar`) ve önizleme sorgularını argv[2]'ye yazar; Zod betiği onları
//  `KabulRetKarariSemasi` / `KabulRetOnizlemeSorgusuSemasi`ndan geçirir.
//  Sınanan: görünür durum (bekleme · kilitli OFFLINE + kayıt bekleniyor · okunmuş DÖNDÜ/GEÇTİ/VOID) · P04 tiplerinin yeniden
//  kullanımı (taraf · durum · uzaklık · cümle) · önizleme (taslak açık · ZIYARET_YOK · FIYATA_YAKIN · taslaksız · OFFLINE ·
//  TUR_DOLU) · tur karnesi (ara · bitti · boş) · ders karnesi (bekleme · hazır) · hoşgörü · söz anahtarları · istek.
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
struct P17T9Probe {
    static var dusen = 0
    static var iddiaSayisi = 0

    static func iddia(_ kosul: Bool, _ ad: String) {
        iddiaSayisi += 1
        if kosul { print("  ✓ \(ad)") } else { print("  ✕ \(ad)"); dusen += 1 }
    }

    static func ham(_ x: Any) throws -> SKHamJSON {
        try JSONDecoder().decode(SKHamJSON.self, from: JSONSerialization.data(withJSONObject: x, options: [.fragmentsAllowed]))
    }

    static func coz<T: Decodable>(_ x: Any, _ t: T.Type) -> T? {
        guard let v = try? JSONSerialization.data(withJSONObject: x, options: [.fragmentsAllowed]) else { return nil }
        return try? JSONDecoder().decode(T.self, from: v)
    }

    static func vakalar(_ f: [String: Any], _ anahtar: String) -> [(String, Any)] {
        ((f[anahtar] as? [[String: Any]]) ?? []).compactMap { o in
            guard let ad = o["ad"] as? String, let y = o["yanit"] else { return nil }
            return (ad, y)
        }
    }

    static func main() throws {
        let arg = Array(CommandLine.arguments.dropFirst())
        guard arg.count == 2, let veri = FileManager.default.contents(atPath: arg[0]),
              let f = try JSONSerialization.jsonObject(with: veri) as? [String: Any] else {
            print("  ✕ fikstür / istek yolu okunamadı"); print("IDDIA 0 DUSEN 1"); exit(1)
        }
        func num(_ x: Any?) -> Double? { (x as? NSNumber)?.doubleValue }

        // ── görünür durum ──
        let gd = vakalar(f, "gorunurDurum")
        iddia(gd.map(\.0).sorted() == ["bekleme", "kilitli", "okunmus"], "görünür durum vakaları tam (\(gd.count))")
        for (ad, hx) in gd {
            let h = (hx as? [String: Any]) ?? [:]
            guard let g = SKTrainKabulRetGorunurDurumu(try ham(h)) else { iddia(false, "görünür durum \(ad) çözülmedi"); continue }
            let hb = (h["bolgeler"] as? [[String: Any]]) ?? []
            iddia(g.bolgeler.count == hb.count && zip(g.bolgeler, hb).allSatisfy { b, x in
                b.id == x["id"] as? String && b.y0 == num(x["y0"]) && b.y1 == num(x["y1"]) && b.lockP == num(x["lockP"])
                    && b.atr == num(x["atr"]) && b.wAtr == num(x["wAtr"]) && b.dAtr == num(x["dAtr"]) && b.tutmaEsigi == num(x["tutmaEsigi"])
                    && b.kirilmaKapanisi == num(x["kirilmaKapanisi"]) && b.puanMumu == num(x["puanMumu"]).map { Int($0) }
                    && b.ol.govde1 == num((x["ol"] as? [String: Any])?["govde1"]).map { Int($0) }
                    && b.ol.ziyaret == num((x["ol"] as? [String: Any])?["ziyaret"]).map { Int($0) }
            }, "görünür durum \(ad): bölge sayısı · fiyatlar · ATR · eşikler · ölçüler birebir")
            switch ad {
            case "bekleme":
                let b = g.bolgeler.first
                iddia(b?.st == .wait && b?.side == .S && b?.okuma == .RET && b?.bitisMs == 1762732800000 && b?.touchT == nil
                      && b?.closes == nil && b?.dogru == nil && b?.olay == nil && b?.ol.fitil == 0.62,
                      "bekleme: P04 durum · taraf · RET · geri sayım · değmedi → nil · fitil")
                iddia(b?.uzaklik == SKTrainBolgeGorunurDurumu.Bolge.Uzaklik(fiyat: 829.6, atr: 2.01),
                      "bekleme: uzaklık P04 tipiyle birebir")
                iddia(g.sayac == .init(acik: 1, puanlanan: 0, dogru: 0, serbest: 2) && g.atr == 412.75 && !g.kayitBekleniyor
                      && g.turYeri?.turNo == 1 && g.turYeri?.yer == 1 && g.canli?.fiyat == 98662,
                      "bekleme: sayaç (serbest sunucudan) · canlı ATR · tur yeri · canlı fiyat")
            case "kilitli":
                let b = g.bolgeler.last
                iddia(b?.st == .eval && b?.side == .R && b?.okuma == .KABUL && b?.ol.fitil == nil && b?.closes == 2 && b?.uzaklik == nil
                      && b?.bestAtr == 0.29, "kilitli: PUANLANIYOR · KABUL · fitil null → nil · kapanış 2 · uzaklık yok")
                iddia(b?.olay?.anahtar == "train:p04.olay.degdi" && b?.olay?.katalogAnahtari == "sk.train.p04.olay.degdi"
                      && b?.olay?.siraliDegerler?.count == 3, "kilitli: olay.degdi P04 anahtarı (yeni anahtar yok) · üç değer")
                iddia(g.canli == nil && g.atr == nil && g.kayitBekleniyor && g.sayac.serbest == 1,
                      "kilitli: OFFLINE canlı / ATR nil · kayıt bekleniyor · serbest 1")
            case "okunmus":
                let s = g.bolgeler.map(\.st)
                iddia(s == [.held, .broken, .void] && g.bolgeler.map(\.dogru) == [true, false, nil],
                      "okunmuş: DÖNDÜ doğru · GEÇTİ yanlış · VOID nil")
                iddia(g.bolgeler.map { $0.olay?.katalogAnahtari } == ["sk.train.p17.olay.held", "sk.train.p17.olay.broken", "sk.train.p17.olay.void"],
                      "okunmuş: olay `train:p17.olay.*` katalog anahtarı")
                iddia(g.sayac == .init(acik: 0, puanlanan: 2, dogru: 1, serbest: 0) && g.bolgeler[0].resT == 1762491600000,
                      "okunmuş: sayaç · sonuç anı")
            default:
                iddia(false, "bilinmeyen görünür durum vakası \(ad)")
            }
        }
        iddia(SKTrainKabulRetGorunurDurumu(nil) == nil && SKTrainKabulRetGorunurDurumu(.dizi([])) == nil, "görünür durum yok / dizi → nil")

        // ── hoşgörü: yeni okuma DTO'yu düşürmez; P04 kuralı: tanınmayan durum yalnız o bölgeyi düşürür ──
        if var g = gd.first(where: { $0.0 == "okunmus" })?.1 as? [String: Any], var b = g["bolgeler"] as? [[String: Any]] {
            b[0]["okuma"] = "·yeni·"
            b[1]["st"] = "·yeni·"
            g["bolgeler"] = b
            let d = SKTrainKabulRetGorunurDurumu(try ham(g))
            iddia(d?.bolgeler.count == 2 && d?.bolgeler.first?.okuma == .bilinmeyen && d?.bolgeler.first?.okuma.metinAnahtari == nil
                  && d?.bolgeler.last?.id == "kr-3", "hoşgörü: yeni okuma → .bilinmeyen (söz yok) · yeni durum kodu bölgeyi düşürür, durum kalır")
            var g2 = g
            g2.removeValue(forKey: "sayac")
            iddia(SKTrainKabulRetGorunurDurumu(try ham(g2)) == nil, "sayaç yoksa durum nil (uydurma sayaç yok)")
        } else {
            iddia(false, "hoşgörü vakası kurulamadı")
        }

        // ── önizleme ──
        let on = Dictionary(uniqueKeysWithValues: vakalar(f, "onizleme").map { ($0.0, coz($0.1, SKTrainKabulRetOnizlemeDTO.self)) })
        iddia(on.count == 7 && on.values.allSatisfy { $0?.kalip == "kabul-ret" }, "önizleme: yedi vaka çözülür, kalıp kabul-ret")
        let ta = on["taslak-acik"] ?? nil
        iddia(ta?.kilitAcik == true && ta?.neden == nil && ta?.serbest == 3 && ta?.atr == 412.75 && ta?.canli?.fiyat == 98662
              && ta?.taslak?.y0 == 97150 && ta?.taslak?.y1 == 97420.5 && ta?.taslak?.side == .S && ta?.taslak?.wAtr == 0.66
              && ta?.taslak?.dAtr == 2.04 && ta?.taslak?.ret == nil, "önizleme taslak açık: kıstırılmış aralık · taraf · boy · uzaklık · ret yok")
        iddia((on["taslak-ziyaret-yok"] ?? nil)?.taslak?.ret == .ZIYARET_YOK && (on["taslak-ziyaret-yok"] ?? nil)?.taslak?.side == .R
              && (on["taslak-fiyata-yakin"] ?? nil)?.taslak?.ret == .FIYATA_YAKIN, "önizleme ret: ZIYARET_YOK (R) · FIYATA_YAKIN")
        iddia((on["taslaksiz"] ?? nil)?.taslak == nil && (on["taslaksiz"] ?? nil)?.kilitAcik == true, "önizleme taslaksız: taslak nil")
        let off = on["kilit-offline"] ?? nil
        iddia(off?.kilitAcik == false && off?.neden == .OFFLINE && off?.canli == nil && off?.atr == nil && off?.taslak == nil,
              "önizleme OFFLINE: kilit kapalı · canlı / ATR / taslak nil")
        let hd = on["kilit-hazir-degil"] ?? nil
        iddia(hd?.neden == .HAZIR_DEGIL && hd?.kilitMum == 21 && (on["kilit-offline"] ?? nil)?.kilitMum == nil,
              "önizleme HAZIR_DEGIL: gereken mum sunucudan · öteki hâlde alan yok")
        let dolu = on["kilit-tur-dolu"] ?? nil
        iddia(dolu?.neden == .TUR_DOLU && dolu?.serbest == 0 && dolu?.taslak?.ret == .TUR_DOLU, "önizleme TUR_DOLU: serbest 0 · ret")
        if var h = vakalar(f, "onizleme").first(where: { $0.0 == "taslak-acik" })?.1 as? [String: Any], var t = h["taslak"] as? [String: Any] {
            t["ret"] = "·yeni·"
            h["taslak"] = t
            h["neden"] = "·yeni·"
            let d = coz(h, SKTrainKabulRetOnizlemeDTO.self)
            iddia(d?.taslak?.ret == .bilinmeyen && d?.neden == .bilinmeyen, "hoşgörü: yeni ret / kilit nedeni → .bilinmeyen (ret ≠ nil → tuş kapalı)")
        } else {
            iddia(false, "önizleme hoşgörü vakası kurulamadı")
        }

        // ── tur karnesi ──
        let tk = vakalar(f, "turKarnesi")
        iddia(tk.map(\.0).sorted() == ["ara", "bitti", "bos", "sure"], "tur karnesi vakaları tam (\(tk.count))")
        for (ad, hx) in tk {
            let h = (hx as? [String: Any]) ?? [:]
            guard let k = SKTrainKabulRetTurKarnesi(try ham(h)) else { iddia(false, "tur karnesi \(ad) çözülmedi"); continue }
            let d = (h["dogru"] as? [String: Any]) ?? [:]
            iddia(k.okunan == num(h["okunan"]).map { Int($0) } && k.ulasti == num(h["ulasti"]).map { Int($0) }
                  && k.dogru == .init(a: Int(num(d["a"]) ?? -1), b: Int(num(d["b"]) ?? -1)) && k.kilitAtrOrt == num(h["kilitAtrOrt"])
                  && k.puan == nil, "tur karnesi \(ad): okunan · ulaştı · doğru a/b · kilit ATR · puan nil birebir")
            switch ad {
            case "ara": iddia(k.cumle == nil && k.retDondu == .init(a: 1, b: 1) && k.void.n == 0 && k.sureSatiri == nil, "tur karnesi ara: cümle nil · RET→DÖNDÜ · süre satırı yok")
            case "sure":
                iddia(k.cumle == nil && k.sureSatiri?.katalogAnahtari == "sk.train.p17.sure.kapandi", "tur karnesi X59 SURESI_DOLDU: süre satırı `p17.sure.kapandi` · cümle nil")
                if var hb = h["sureSatiri"] as? [String: Any] {
                    hb["anahtar"] = 5; var h2 = h; h2["sureSatiri"] = hb
                    iddia(SKTrainKabulRetTurKarnesi(try ham(h2)).map { $0.sureSatiri == nil } == true, "tur karnesi: bozuk süre satırı → nil (karne yaşar)")
                }
            case "bitti": iddia(k.cumle?.first?.katalogAnahtari == "sk.train.p17.olay.dogru" && k.sureSatiri == nil && k.void.n == 1 && k.kabulDonmedi == .init(a: 0, b: 0),
                                "tur karnesi bitti: cümle · void 1 · KABUL→DÖNMEDİ 0/0")
            default: iddia(k.kilitAtrOrt == nil && k.okunan == 0, "tur karnesi boş: kilit ATR nil")
            }
        }

        // ── ders karnesi ──
        let dk = Dictionary(uniqueKeysWithValues: vakalar(f, "dersKarnesi").map { ($0.0, $0.1) })
        let bek = try dk["bekleme"].map { SKTrainKabulRetDersKarnesi(try ham($0)) } ?? nil
        let haz = try dk["hazir"].map { SKTrainKabulRetDersKarnesi(try ham($0)) } ?? nil
        iddia(bek?.puanlanan == 2 && bek?.dogruSayisi == 1 && bek?.dogru == nil && bek?.ortFitil == nil && bek?.ortZiyaret == nil
              && bek?.kilitAtrOrt == nil && bek?.cumle == nil && bek?.puan == nil, "ders karnesi bekleme: < 3 puanlanan → değerler nil")
        iddia(haz?.dogru == .init(ok: 3, n: 5) && haz?.ortFitil == 0.48 && haz?.ortZiyaret == 1.8 && haz?.hicUlasilmadi == 2
              && haz?.kilitAtrOrt == 402.6 && haz?.okunan == 7 && haz?.cumle?.count == 1, "ders karnesi hazır: ok/n · ort. fitil · ort. ziyaret · hiç ulaşılmadı")
        if var h = dk["hazir"] as? [String: Any] {
            h["cumle"] = [["anahtar": 5]]
            iddia(SKTrainKabulRetDersKarnesi(try ham(h))?.cumle == nil, "ders karnesi: bozuk cümle satırı → bütün cümle nil (yarım yok)")
        }

        // ── söz anahtarları: Server'da doğmuş, istemcide uydurulmaz ──
        iddia(SKTrainKabulRetOkumasi.allCases.compactMap(\.metinAnahtari) == ["sk.train.p17.okuma.KABUL", "sk.train.p17.okuma.RET"],
              "okuma sözü `p17.okuma.<kod>`")
        iddia(SKTrainKabulRetReddi.allCases.compactMap(\.metinAnahtari) == ["sk.train.p17.ret.MAXZ", "sk.train.p17.ret.FIYATI_KAPSIYOR",
              "sk.train.p17.ret.FIYATA_YAKIN", "sk.train.p17.ret.TUR_DOLU", "sk.train.p17.ret.ZIYARET_YOK"]
              && SKTrainKabulRetReddi.bilinmeyen.metinAnahtari == nil, "ret sözü `p17.ret.<kod>` (beşi) · bilinmeyen sözsüz")
        iddia(SKTrainKabulRetKilitNedeni.allCases.compactMap(\.metinAnahtari) == ["sk.train.p17.ret.MAXZ", "sk.train.p17.ret.TUR_DOLU",
              "sk.train.p17.kilit.HAZIR_DEGIL", "sk.train.p17.kilit.OFFLINE"], "kilit sözü: MAXZ / TUR_DOLU `p17.ret` · HAZIR_DEGIL / OFFLINE `p17.kilit`")

        // ── istek kurucusu ──
        let kararlar = [SKTrainKabulRetIstek.karar(a: 97150, b: 97420.5, dokunus: false, okuma: .RET),
                        SKTrainKabulRetIstek.karar(a: 99380, b: 99100, dokunus: false, okuma: .KABUL),
                        SKTrainKabulRetIstek.karar(a: 97300.25, b: 97300.25, dokunus: true, okuma: .RET)].compactMap { $0 }
        iddia(kararlar.count == 3 && kararlar.allSatisfy { Set($0.keys) == ["cizim", "okuma"] }
              && kararlar[2]["cizim"] == .nesne(["a": .sayi(97300.25), "b": .sayi(97300.25), "dokunus": .mantik(true)]),
              "istek: gövde yalnız cizim{a,b,dokunus} + okuma")
        iddia(SKTrainKabulRetIstek.karar(a: 1, b: 2, dokunus: false, okuma: .bilinmeyen) == nil, "istek: bilinmeyen okuma gönderilmez")
        let s1 = SKTrainKabulRetIstek.onizlemeSorgusu(a: 97150, b: 97420.5, dokunus: false)
        let s2 = SKTrainKabulRetIstek.onizlemeSorgusu(a: 97300.25, b: 97300.25, dokunus: true)
        iddia(s1.map(\.ad) == ["a", "b", "dokunus"] && s1.last?.deger == "0" && s2.last?.deger == "1" && SKTrainKabulRetIstek.taslaksizSorgu.isEmpty,
              "sorgu: a · b · dokunus (0/1) · taslaksız boş")
        let sorgular = [s1, s2, SKTrainKabulRetIstek.taslaksizSorgu].map { Dictionary(uniqueKeysWithValues: $0.map { ($0.ad, $0.deger) }) }
        let kHam = kararlar.map { SKHamJSON.nesne($0) }
        let yaz = try JSONEncoder().encode(["kararlar": SKHamJSON.dizi(kHam),
                                            "sorgular": .dizi(sorgular.map { .nesne($0.mapValues { SKHamJSON.metin($0) }) })])
        FileManager.default.createFile(atPath: arg[1], contents: yaz)

        print("IDDIA \(iddiaSayisi) DUSEN \(dusen)")
        exit(dusen == 0 ? 0 : 1)
    }
}
