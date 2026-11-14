//
//  sk_p18_t9_probe.swift
//  I-P18a-1 · P18 ÇÖZÜM sınavı (`sk_train_guard` T10 dokuzuncu koşu) — `SKTrainModelleri.swift` + kesilen `SKHamJSON` +
//  kesilen `SKTrainHatasi` + aşağıdaki dar taklitler swiftc'e verilir ve GERÇEKTEN koşar. Girdi `sk_p18_t9_fikstur.json`
//  (argv[1]); aynı fikstür Server S-P18-1m Zod şemalarından `sk_p18_sozlesme_zod.ts` ile (Server'ın tsx'i) geçer. Prob iOS'un
//  karar gövdelerini (`SKTrainAkisIstek.kart` / `.sec`) argv[2]'ye yazar; Zod betiği onları `AkisKarariSemasi`ndan geçirir.
//  Sınanan: kart `akis` (dolu · null · alan yok) · `SeferDto.p18Izleme` (dolu · boş · ATR null · şerit deliği · hüküm/kesik
//  birliği) · görünür durum (PENCERE · KAYIT deneme · CAGRI bant + son + defter · boş) · karne (ara · bitti) · önizleme · hoşgörü ·
//  okuma adı anahtarı (`p18.okuma.<kod>`) · istek.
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

/// Kartın yalnız `akis` alanı: Server alanı opsiyonel → alan yok / null / dolu üçü de çözülür.
struct KartKesiti: Decodable { let akis: SKTrainAkisKartDTO? }

@main
struct P18T9Probe {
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
        let W = 1762470000000

        // ── kart `akis` (opsiyonel) ──
        let ka = vakalar(f, "kart")
        let kDolu = ka.first { $0.0 == "dolu" }.flatMap { coz(["akis": $0.1], KartKesiti.self) }
        let kNull = coz(["akis": NSNull()], KartKesiti.self)
        let kYok = coz([String: Any](), KartKesiti.self)
        iddia(ka.count == 2 && kDolu?.akis == SKTrainAkisKartDTO(sayi: 6, sembolSayisi: 3, aralik: "15m"),
              "kart akis dolu: sayı · sembol sayısı · aralık birebir")
        iddia(kNull != nil && kNull?.akis == nil && kYok != nil && kYok?.akis == nil, "kart akis null / alan yok → nil (kart düşmez)")

        // ── SeferDto.p18Izleme ──
        let iz = vakalar(f, "izleme")
        iddia(iz.map(\.0).sorted() == ["bos", "dolu"], "izleme vakaları tam (\(iz.count))")
        for (ad, h) in iz {
            guard let d = coz(h, [SKTrainP18IzlemeSatiri].self) else { iddia(false, "izleme \(ad) çözülmedi"); continue }
            if ad == "bos" { iddia(d.isEmpty, "izleme boş: satır yok"); continue }
            iddia(d.count == 2 && d[0].sembol == "BTCUSDT" && d[0].atr == 412.75 && d[1].atr == nil && d[1].olusan == nil
                  && d[1].mumlar.isEmpty && d[1].hukumler.isEmpty, "izleme dolu: sembol · ATR · ATR null → nil · boş satır")
            iddia(d[0].mumlar.count == 2 && d[0].mumlar[1] == .init(dakikaMs: W + 60000, o: 98280.25, h: 98310.0, l: 98260.5, c: 98301.75),
                  "izleme: 1m mum o/h/l/c birebir")
            iddia(d[0].serit.count == 3 && d[0].serit[1].birikimli == 35.5 && d[0].serit[2].birikimli == nil
                  && d[0].olusan == .init(dakikaMs: W + 180000, birikimli: -12.25), "izleme: şerit deliği → nil · oluşan dakika")
            iddia(d[0].hukumler == [.hukum(.init(W: W - 900000, sym: "BTCUSDT", okuma: .A, dX: -0.31, pX: 0.12)),
                                    .kesik(.init(W: W - 1800000, sym: "BTCUSDT", kesik: true))],
                  "izleme: hüküm / kesik birliği ikisini ayırır")
            // X223 · X224 ayna: oluşan pencerenin canlı ölçüsü (dolu birebir · null → nil).
            iddia(d[0].pencere == SKTrainAkisOlusanPenceresi(W: W, dX: 0.1464, pX: 0.16, alinan: 25.61, satilan: 19.07, hacim: 44.68)
                  && d[1].pencere == nil, "izleme: pencere dolu birebir (W · dX · pX · alınan · satılan · hacim) · null → nil")
        }
        // X224 ayna: X223 öncesi Server `pencere` alanını hiç taşımaz → satır düşmez, `pencere` nil (eski Server davranışı korunur).
        let eski: [String: Any] = ["sembol": "ETHUSDT", "atr": 20.5, "mumlar": [Any](), "serit": [Any](), "olusan": NSNull(), "hukumler": [Any]()]
        let eskiSatir = coz([eski], [SKTrainP18IzlemeSatiri].self)
        iddia(eskiSatir?.count == 1 && eskiSatir?[0].pencere == nil && eskiSatir?[0].atr == 20.5,
              "izleme: pencere alanı yok (X223 öncesi Server) → satır çözülür, pencere nil")
        // ATR okunamazsa `pX` null (Server şeması `.nullable()`): pencere düşmez, pX nil.
        var pxNull = eski
        pxNull["pencere"] = ["W": W, "dX": -0.25, "pX": NSNull(), "alinan": 3.0, "satilan": 5.0, "hacim": 8.0] as [String: Any]
        let pxSatir = coz([pxNull], [SKTrainP18IzlemeSatiri].self)
        iddia(pxSatir?[0].pencere == SKTrainAkisOlusanPenceresi(W: W, dX: -0.25, pX: nil, alinan: 3, satilan: 5, hacim: 8),
              "izleme: pencere pX null → nil, öteki alanlar birebir")
        // Eksik alt alan (ör. `hacim` yok) sessizce sıfırlanmaz: pencere çözülemez → satır çözülmez (sözleşme kırığı görünür).
        var eksik = eski
        eksik["pencere"] = ["W": W, "dX": 0.1, "pX": 0.2, "alinan": 1.0, "satilan": 0.8] as [String: Any]
        iddia(coz([eksik], [SKTrainP18IzlemeSatiri].self) == nil, "izleme: pencere alt alanı eksikse uydurulmaz (çözüm düşer)")

        // ── görünür durum ──
        let gd = vakalar(f, "gorunurDurum")
        iddia(gd.map(\.0).sorted() == ["bos", "cagri", "kayit", "pencere"], "görünür durum vakaları tam (\(gd.count))")
        for (ad, h) in gd {
            guard let g = SKTrainAkisGorunurDurumu(try ham(h)) else { iddia(false, "görünür durum \(ad) çözülmedi"); continue }
            switch ad {
            case "pencere":
                iddia(g.etkinKart?.durum == .PENCERE && g.etkinKart?.sonKararMs == nil && g.etkinKart?.bant == nil
                      && g.etkinKart?.deneme == nil && g.etkinKart?.seri.count == 3 && g.etkinKart?.seri[2].birikimli == nil
                      && g.etkinKart?.W == W && g.son == nil && g.kartlar.isEmpty && g.turYeri == nil,
                      "görünür durum PENCERE: bant · deneme · son yok, şerit deliği nil")
            case "kayit":
                iddia(g.etkinKart?.durum == .KAYIT && g.etkinKart?.deneme == .init(n: 3, tavan: 10), "görünür durum KAYIT: deneme 3 / 10")
            case "cagri":
                let e = g.etkinKart
                iddia(e?.durum == .CAGRI && e?.sonKararMs == W + 1020000
                      && e?.bant == .init(fiyatAlt: 98100.5, fiyatUst: 98400.25, farkAlt: -120.5, farkUst: 120.5),
                      "görünür durum CAGRI: son karar · bantlar birebir")
                iddia(g.son?.secim == .A && g.son?.isabet == false && g.son?.ol.okuma == .H && g.son?.ol.dX == 0.42
                      && g.son?.ol.alinan == 812.5 && g.son?.ol.satilan == 331.25 && g.son?.ol.atr == 412.75,
                      "görünür durum: son kilitli kart ölçüsü birebir")
                iddia(g.kartlar.map(\.durum) == [.KILITLI, .SECILMEDI, .VOID] && g.kartlar[0].isabet == true && g.kartlar[1].secim == nil
                      && g.kartlar[1].okuma == .D && g.kartlar[2].voidNeden == .nodata && g.kartlar[2].okuma == nil
                      && g.turYeri?.turNo == 2 && g.turYeri?.yer == 4, "görünür durum: defter üç terminal satır · tur yeri")
            case "bos":
                iddia(g.etkinKart == nil && g.son == nil && g.kartlar.isEmpty, "görünür durum boş: etkin kart · son nil")
            default:
                iddia(false, "bilinmeyen görünür durum vakası \(ad)")
            }
        }
        iddia(SKTrainAkisGorunurDurumu(nil) == nil && SKTrainAkisGorunurDurumu(.dizi([])) == nil, "görünür durum yok / dizi → nil")

        // ── karne ──
        let kr = vakalar(f, "karne")
        iddia(kr.map(\.0).sorted() == ["ara", "bitti"], "karne vakaları tam (\(kr.count))")
        for (ad, hx) in kr {
            guard let k = SKTrainAkisKarnesi(try ham(hx)) else { iddia(false, "karne \(ad) çözülmedi"); continue }
            iddia(k.puan == nil && k.tur.puan == nil && k.ders.puan == nil, "karne \(ad): puan nil (üst · tur · ders)")
            if ad == "ara" {
                let t = k.tur
                iddia(t.sayilan == 3 && t.isabet == 2 && t.tembel == .init(okuma: .H, isabet: 2) && t.kazandi == nil && t.cumle == nil
                      && t.secim.A == .init(n: 2, isabet: 1) && t.secim.D.n == 0 && t.piyasa == .init(H: 2, A: 1, D: 0, B: 0)
                      && t.secilmedi == 1 && t.void == .init(n: 2, nodata: 1, offline: 1) && t.rozet == nil && t.sureSatiri == nil,
                      "karne ara · tur: sayılan · tembel · seçim · piyasa · seçilmedi · void birebir; rozet yok")
                iddia(k.ders.sefer == 2 && k.ders.sayilan == 9 && k.ders.tembel == .init(okuma: .H, isabet: 4)
                      && k.ders.secim.A == .init(n: 4, isabet: 2) && k.ders.cumle?.first?.anahtar == "train:p18.karne.baslik",
                      "karne ara · ders: sefer · sayılan · tembel · seçim · cümle birebir")
            } else {
                iddia(k.tur.rozet == "SURESI_DOLDU" && k.tur.sureSatiri?.anahtar == "train:p18.sure.kapandi" && k.tur.cumle == nil
                      && k.tur.tembel == nil && k.tur.kazandi == nil,
                      "karne bitti · tur: SURESI_DOLDU rozeti + süre satırı çözülür · cümle nil")
                iddia(k.ders.sefer == 0 && k.ders.cumle == nil, "karne bitti · ders: sefer 0 · cümle nil")
            }
        }

        // ── önizleme ──
        let on = vakalar(f, "onizleme")
        let onD = on.first { $0.0 == "dolu" }.flatMap { coz($0.1, SKTrainAkisOnizlemeDTO.self) }
        let onB = on.first { $0.0 == "bos" }.flatMap { coz($0.1, SKTrainAkisOnizlemeDTO.self) }
        iddia(on.count == 2 && onD?.kalip == "akis" && onD?.piyasa?.count == 3
              && onD?.piyasa?[1] == .kesik(.init(W: W - 900000, sym: "ETHUSDT", kesik: true))
              && onD?.piyasa?[2] == .hukum(.init(W: W - 900000, sym: "SOLUSDT", okuma: .D, dX: -1, pX: 2.4)),
              "önizleme dolu: piyasa hükümleri birebir (kesik dahil)")
        iddia(onB?.kalip == "akis" && onB?.piyasa == nil, "önizleme boş: piyasa null → nil")
        // X132: PAY sunucunun oranı (okuma başına; KESİK paydada değil); boşta ve alansız (eski Server) nil → «—».
        iddia(onD?.piyasaPayi?.oran(.D) == 0.5 && onD?.piyasaPayi?.oran(.B) == 0.5 && onD?.piyasaPayi?.oran(.H) == 0
              && onD?.piyasaPayi?.oran(.bilinmeyen) == nil && onB?.piyasaPayi == nil, "önizleme PAY: sunucu oranı birebir · boşta nil")
        if var eski = on.first(where: { $0.0 == "dolu" })?.1 as? [String: Any] {
            eski.removeValue(forKey: "piyasaPayi")
            let o = try? JSONDecoder().decode(SKTrainAkisOnizlemeDTO.self, from: JSONSerialization.data(withJSONObject: eski))
            iddia(o?.piyasa?.count == 3 && o?.piyasaPayi == nil, "önizleme PAY: alansız eski Server çözülür, PAY nil (tablo düşmez)")
        } else {
            iddia(false, "önizleme PAY: eski Server vakası kurulamadı")
        }

        // ── hoşgörü: Server'ın yeni okuması / kart durumu DTO'yu düşürmez ──
        if let g = gd.first(where: { $0.0 == "cagri" })?.1 as? [String: Any], var kartlar = g["kartlar"] as? [[String: Any]] {
            var g2 = g
            kartlar[0]["okuma"] = "·yeni·"
            kartlar[1]["durum"] = "·yeni·"
            g2["kartlar"] = kartlar
            let d = SKTrainAkisGorunurDurumu(try ham(g2))
            iddia(d?.kartlar[0].okuma == .bilinmeyen && d?.kartlar[0].okuma?.anahtar == nil && d?.kartlar[1].durum == .bilinmeyen,
                  "hoşgörü: yeni okuma / durum → .bilinmeyen (DTO düşmez, ad uydurulmaz)")
        } else {
            iddia(false, "hoşgörü vakası kurulamadı")
        }

        // ── okuma adı: Server anahtarı, istemcide doğmaz ──
        iddia(SKTrainAkisOkuma.allCases.compactMap(\.anahtar) == ["sk.train.p18.okuma.H", "sk.train.p18.okuma.A",
              "sk.train.p18.okuma.D", "sk.train.p18.okuma.B"], "okuma adı: dört okuma `p18.okuma.<kod>`")

        // ── istek kurucusu ──
        let secler = SKTrainAkisOkuma.allCases.compactMap(SKTrainAkisIstek.sec)
        let kart = SKTrainAkisIstek.kart("BTCUSDT")
        iddia(secler.count == 4 && secler.allSatisfy { $0.count == 2 && $0["islem"] == .metin("sec") && $0["okuma"] != nil },
              "istek: dört seçim gövdesi yalnız `islem` + `okuma`")
        iddia(kart == ["islem": .metin("kart"), "sym": .metin("BTCUSDT")], "istek: kart gövdesi yalnız `islem` + `sym` (W yok)")
        iddia(SKTrainAkisIstek.sec(.bilinmeyen) == nil && SKTrainAkisIstek.kart("btcusdt") == nil && SKTrainAkisIstek.kart("B") == nil
              && SKTrainAkisIstek.kart("BTC-USDT") == nil, "istek: bilinmeyen okuma / biçimsiz sembol gönderilmez")
        let yaz = try JSONEncoder().encode(["kararlar": (kart.map { [$0] } ?? []) + secler])
        FileManager.default.createFile(atPath: arg[1], contents: yaz)

        print("IDDIA \(iddiaSayisi) DUSEN \(dusen)")
        exit(dusen == 0 ? 0 : 1)
    }
}
