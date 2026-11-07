//
//  sk_p16_t9_probe.swift
//  I-P16a-1 · P16 ÇÖZÜM sınavı (`sk_train_guard` T10 sekizinci koşu) — `SKTrainModelleri.swift` + kesilen `SKHamJSON` +
//  kesilen `SKTrainHatasi` + aşağıdaki dar taklitler swiftc'e verilir ve GERÇEKTEN koşar. Girdi `sk_p16_t9_fikstur.json`
//  (argv[1]); aynı fikstür Server S-P16-1m Zod şemalarından `sk_p16_sozlesme_zod.ts` ile (Server'ın tsx'i) geçer. Prob iOS'un
//  karar gövdelerini (`SKTrainItkiIstek.karar`) argv[2]'ye yazar; Zod betiği onları `ItkiKarariSemasi`ndan geçirir.
//  Sınanan: `SeferDto.p16Izleme` (dolu · boş · `buMum` null) · son itki yolu null / KARARSIZ · görünür durum (açık · seçildi ·
//  seçimsiz `YOK`) · sonuç (isabet · KARARSIZ seçimsiz) · karne (ara · bitti, tembel null) · önizleme · hoşgörü · yol adı
//  anahtarı (`p16.yolKisa.<kod>`, `p16.durum.yol` tutucusu) · istek.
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
struct P16T9Probe {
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
        let ol = SKTrainItkiOlcu(aralikBirim: 1.82, hacimKati: 2.35, govdeYuzdesi: 76.4)

        // ── SeferDto.p16Izleme ──
        let iz = vakalar(f, "izleme")
        iddia(iz.map(\.0).sorted() == ["bos", "dolu"], "izleme vakaları tam (\(iz.count))")
        for (ad, h) in iz {
            guard let d = coz(h, [SKTrainP16IzlemeSatiri].self) else { iddia(false, "izleme \(ad) çözülmedi"); continue }
            if ad == "bos" { iddia(d.isEmpty, "izleme boş: satır yok"); continue }
            let ham0 = ((h as? [[String: Any]]) ?? [])[0]
            iddia(d.count == 2 && d[0].sembol == "BTCUSDT" && d[0].aralikBirim == num(ham0["aralikBirim"]) && d[0].fiyat == num(ham0["fiyat"])
                  && d[0].ortHacim == num(ham0["ortHacim"]), "izleme dolu: sembol · aralık birimi · fiyat · ort. hacim birebir")
            iddia(d[0].buMum == ol && d[1].buMum == nil && d[1].ortHacim == 0, "izleme dolu: bu mum üç ölçü birebir · null → nil · ort. hacim 0 korunur")
            iddia(d[0].sonItkiler.count == 3 && d[1].sonItkiler.isEmpty, "izleme dolu: son itkiler ≤ 3 (3 · 0)")
            let si = d[0].sonItkiler
            iddia(si[0].yol == nil && si[0].cagri && si[0].yon == 1 && si[0].mumMs == 1762470000000,
                  "son itki: yol henüz yok → nil · çağrı açık · yön · mum")
            iddia(si[1].yol == .GERI_TEST && !si[1].cagri && si[1].yon == -1 && si[2].yol == .KARARSIZ,
                  "son itki: GERİ TEST çağrısız (gri) · KARARSIZ piyasa yolu")
        }

        // ── görünür durum ──
        let gd = vakalar(f, "gorunurDurum")
        iddia(gd.map(\.0).sorted() == ["acik", "secildi", "secimsiz"], "görünür durum vakaları tam (\(gd.count))")
        for (ad, h) in gd {
            guard let g = SKTrainItkiGorunurDurumu(try ham(h)) else { iddia(false, "görünür durum \(ad) çözülmedi"); continue }
            switch ad {
            case "acik":
                iddia(g.yol == nil && g.mumSayisi == 0 && !g.kayitBekleniyor && g.turYeri == nil && g.ol == ol && g.yon == 1
                      && g.sym == "BTCUSDT" && g.itkiMumMs == 1762470000000 && g.sonKararMs == 1762470900000,
                      "görünür durum açık: seçim yok → nil · ölçü · zamanlar birebir")
            case "secildi":
                iddia(g.yol == .DINLENME && g.mumSayisi == 3 && g.kayitBekleniyor && g.turYeri?.turNo == 2 && g.turYeri?.yer == 4
                      && g.yon == -1 && g.ol.govdeYuzdesi == 100, "görünür durum seçildi: DİNLENME · mum 3 · borsa kaydı bekleniyor · tur yeri")
            case "secimsiz":
                iddia(g.yol == .YOK && g.mumSayisi == 6 && g.yol?.kisaAnahtar == nil, "görünür durum seçimsiz: YOK · kısa ad yok")
            default:
                iddia(false, "bilinmeyen görünür durum vakası \(ad)")
            }
        }
        iddia(SKTrainItkiGorunurDurumu(nil) == nil && SKTrainItkiGorunurDurumu(.dizi([])) == nil, "görünür durum yok / dizi → nil")

        // ── sonuç ──
        let so = vakalar(f, "sonuc")
        iddia(so.map(\.0).sorted() == ["isabet", "kararsiz-secimsiz"], "sonuç vakaları tam (\(so.count))")
        for (ad, hx) in so {
            let h = (hx as? [String: Any]) ?? [:]
            guard let s = SKTrainItkiSonucu(try ham(h)) else { iddia(false, "sonuç \(ad) çözülmedi"); continue }
            iddia(s.ust == num(h["ust"]) && s.alt == num(h["alt"]) && s.kapanis == num(h["kapanis"]) && s.kaynakIzi == h["kaynakIzi"] as? String
                  && s.itkiMumMs == (num(h["itkiMumMs"])).map { Int($0) }, "sonuç \(ad): üst · alt · kapanış · iz · mum birebir")
            if ad == "isabet" {
                iddia(s.sonucTuru == .GERI_TEST && s.yol == .GERI_TEST && s.secim == .GERI_TEST && s.isabet == true && s.j == 3 && s.sayilir
                      && s.ol == ol, "sonuç isabet: yol = seçim · j 3 · sayılır")
            } else {
                iddia(s.sonucTuru == .KARARSIZ && s.secim == .YOK && s.isabet == nil && s.j == nil && !s.sayilir && s.yon == -1,
                      "sonuç kararsız seçimsiz: isabet · j nil · sayılmaz")
            }
        }

        // ── karne ──
        let ka = vakalar(f, "karne")
        iddia(ka.map(\.0).sorted() == ["ara", "bitti"], "karne vakaları tam (\(ka.count))")
        for (ad, hx) in ka {
            let h = (hx as? [String: Any]) ?? [:]
            guard let k = SKTrainItkiKarnesi(try ham(h)) else { iddia(false, "karne \(ad) çözülmedi"); continue }
            iddia(k.puanlanan == (num(h["puanlanan"])).map { Int($0) } && k.isabet == (num(h["isabet"])).map { Int($0) }
                  && k.kararsiz == (num(h["kararsiz"])).map { Int($0) } && k.puan == nil, "karne \(ad): puanlanan · isabet · kararsız birebir, puan nil")
            if ad == "ara" {
                iddia(k.cumle == nil && k.kazandi == nil && k.tembel == .init(yol: .DOGRUDAN, isabet: 1)
                      && k.secim.DOGRUDAN == .init(n: 2, isabet: 1, iska: 1) && k.secim.YOK.n == 1 && k.secim.BASARISIZ.iska == 1
                      && k.void.n == 1, "karne ara: cümle · kazandı nil · tembel · seçim satırları · void")
            } else {
                iddia(k.cumle?.count == 1 && k.cumle?.first?.anahtar == "train:p16.karne.baslik" && k.tembel == nil && k.kazandi == false,
                      "karne bitti: cümle satırı çözülür · tembel nil · kazandı false")
            }
        }

        // ── önizleme ──
        let on = vakalar(f, "onizleme")
        let onD = on.first { $0.0 == "dolu" }.flatMap { coz($0.1, SKTrainItkiOnizlemeDTO.self) }
        let onB = on.first { $0.0 == "bos" }.flatMap { coz($0.1, SKTrainItkiOnizlemeDTO.self) }
        iddia(on.count == 2 && onD?.kalip == "itki" && onD?.sonItki?.yol == .BASARISIZ && onD?.buMum == ol
              && onD?.piyasaYollari == .init(DOGRUDAN: 5, GERI_TEST: 3, DINLENME: 2, BASARISIZ: 4, KARARSIZ: 1, bekleyen: 2),
              "önizleme dolu: son itki · bu mum · piyasanın yolları birebir")
        iddia(onB?.kalip == "itki" && onB?.sonItki == nil && onB?.buMum == nil && onB?.piyasaYollari == nil, "önizleme boş: üç alan null → nil")

        // ── hoşgörü: Server'ın yeni yolu DTO'yu düşürmez ──
        if let g = gd.first(where: { $0.0 == "secildi" })?.1 as? [String: Any] {
            var g2 = g
            g2["yol"] = "·yeni·"
            let d = SKTrainItkiGorunurDurumu(try ham(g2))
            iddia(d?.yol == .bilinmeyen && d?.yol?.kisaAnahtar == nil, "hoşgörü: yeni yol → .bilinmeyen (DTO düşmez, ad uydurulmaz)")
        } else {
            iddia(false, "hoşgörü vakası kurulamadı")
        }

        // ── yol adı: Server anahtarı, istemcide doğmaz (`p16.durum.yol` tutucusuna KISA ad) ──
        iddia(SKTrainItkiYolu.secilebilir.compactMap(\.kisaAnahtar) == ["sk.train.p16.yolKisa.DOGRUDAN", "sk.train.p16.yolKisa.GERI_TEST",
              "sk.train.p16.yolKisa.DINLENME", "sk.train.p16.yolKisa.BASARISIZ"]
              && SKTrainItkiYolu.secilebilir.compactMap(\.tamAnahtar).count == 4
              && SKTrainItkiYolu.KARARSIZ.kisaAnahtar == nil && SKTrainItkiYolu.KARARSIZ.tamAnahtar == nil,
              "yol adı: dört yol `p16.yolKisa.<kod>` / `p16.yol.<kod>` · KARARSIZ adsız")

        // ── istek kurucusu ──
        let kararlar = SKTrainItkiYolu.secilebilir.compactMap(SKTrainItkiIstek.karar)
        iddia(kararlar.count == 4 && kararlar.allSatisfy { $0.count == 1 && $0["yol"] != nil }, "istek: dört yol gövdesi yalnız `yol`")
        iddia(SKTrainItkiIstek.karar(.YOK) == nil && SKTrainItkiIstek.karar(.KARARSIZ) == nil && SKTrainItkiIstek.karar(.bilinmeyen) == nil,
              "istek: YOK / KARARSIZ / bilinmeyen gönderilmez")
        let yaz = try JSONEncoder().encode(["kararlar": kararlar])
        FileManager.default.createFile(atPath: arg[1], contents: yaz)

        print("IDDIA \(iddiaSayisi) DUSEN \(dusen)")
        exit(dusen == 0 ? 0 : 1)
    }
}
