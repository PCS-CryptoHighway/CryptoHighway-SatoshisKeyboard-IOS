//
//  sk_p15_t9_probe.swift
//  I-P15a-1 · P15 ÇÖZÜM sınavı (`sk_train_guard` T10 yedinci koşu) — `SKTrainModelleri.swift` + kesilen `SKHamJSON` +
//  kesilen `SKTrainHatasi` + aşağıdaki dar taklitler swiftc'e verilir ve GERÇEKTEN koşar. Girdi `sk_p15_t9_fikstur.json`
//  (argv[1]); aynı fikstür Server S-P15-1m Zod şemalarından `sk_p15_sozlesme_zod.ts` ile (Server'ın tsx'i) geçer. Prob iOS'un
//  karar gövdelerini (`SKTrainSikismaIstek.karar`) argv[2]'ye yazar; Zod betiği onları `SikismaKarariSemasi`ndan geçirir.
//  Sınanan: `SeferDto.p15Izleme` (dolu çağrı · boş) · `$` alanları (`sikisan$` · `short$` → `…Usd`) · `cagriRozeti`
//  `kirilimMumMs` · görünür durum (açık · seçildi · okumasız `part`) · sonuç (işlemli · seçimsiz) · karne (ara · bitti) ·
//  önizleme · hoşgörü (yeni akış sınıfı DTO'yu düşürmez).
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
struct P15T9Probe {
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

    static func vakalar(_ f: [String: Any], _ anahtar: String) -> [(String, [String: Any])] {
        ((f[anahtar] as? [[String: Any]]) ?? []).compactMap { o in
            guard let ad = o["ad"] as? String, let y = o["yanit"] as? [String: Any] else { return nil }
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

        // ── SeferDto.p15Izleme ──
        let iz = vakalar(f, "izleme")
        iddia(iz.map(\.0).sorted() == ["cagrisiz-bos", "dolu-cagri"], "izleme vakaları tam (\(iz.count))")
        for (ad, h) in iz {
            guard let d = coz(h, SKTrainP15Izleme.self) else { iddia(false, "izleme \(ad) çözülmedi"); continue }
            if ad == "dolu-cagri" {
                let bm = (h["buMum"] as? [[String: Any]]) ?? []
                let em = (h["sonEmirler"] as? [[String: Any]]) ?? []
                let r = h["cagriRozeti"] as? [String: Any]
                let ra = r?["akis"] as? [String: Any]
                iddia(d.satirlar.count == 2 && d.satirlar[0].hal == .kirilim && d.satirlar[0].disariYon == 1
                      && d.satirlar[1].hal == .izliyor, "izleme \(ad): satırlar P03 ızgarasıyla çözülür (kırılım · izliyor)")
                iddia(d.akisKapsam == SKTrainAkisKapsami(tam: false, kapsamBas: 1762469100000), "izleme \(ad): akış kapsamı KISMİ birebir")
                iddia(d.sonEmirler.count == em.count && d.sonEmirler.map(\.taraf) == [.short, .short, .long]
                      && d.sonEmirler.map(\.usd) == em.compactMap { num($0["usd"]) }
                      && d.sonEmirler.map(\.zamanMs) == em.compactMap { (num($0["zamanMs"])).map { Int($0) } },
                      "izleme \(ad): son emirler sıra · taraf · USD · zaman birebir")
                iddia(d.buMum.count == 2 && d.buMum[0].shortUsd == num(bm[0]["short$"]) && d.buMum[0].longUsd == num(bm[0]["long$"])
                      && d.buMum[0].shortUsd != nil, "izleme \(ad): bu mum `short$` · `long$` → shortUsd · longUsd birebir")
                iddia(d.buMum[0].takerPayi == num(bm[0]["takerPayi"]) && d.buMum[0].nShort == 14 && d.buMum[0].nLong == 2
                      && !d.buMum[0].kismi, "izleme \(ad): bu mum taker payı · adetler birebir")
                iddia(d.buMum[1].shortUsd == nil && d.buMum[1].longUsd == nil && d.buMum[1].nShort == nil
                      && d.buMum[1].takerPayi == nil && d.buMum[1].kismi, "izleme \(ad): okunamayan mum null → nil (uydurma 0 yok), kismi")
                if let c = d.cagriRozeti {
                    iddia(c.sembol == r?["sembol"] as? String && c.kirilimMumMs == (num(r?["kirilimMumMs"])).map { Int($0) }
                          && c.yon == 1 && c.takerPayi == num(r?["takerPayi"]), "izleme \(ad): çağrı rozeti sembol + kirilimMumMs (turId değil) · yön · taker")
                    iddia(c.akis.sinif == .on && c.akis.sikisanUsd == num(ra?["sikisan$"]) && c.akis.karsiUsd == num(ra?["karsi$"])
                          && c.akis.nSikisan == 14 && c.akis.nKarsi == 2 && !c.akis.kismi, "izleme \(ad): rozet `sikisan$` · `karsi$` → …Usd · sınıf on")
                } else {
                    iddia(false, "izleme \(ad): cagriRozeti nil")
                }
            } else {
                iddia(d.satirlar.isEmpty && d.akisKapsam == nil && d.sonEmirler.isEmpty && d.buMum.isEmpty && d.cagriRozeti == nil,
                      "izleme \(ad): boş liste + null → nil")
            }
        }

        // ── görünür durum ──
        let gd = vakalar(f, "gorunurDurum")
        iddia(gd.map(\.0).sorted() == ["acik", "okumasiz", "secildi"], "görünür durum vakaları tam (\(gd.count))")
        for (ad, h) in gd {
            guard case .nesne = try ham(h), let g = SKTrainSikismaGorunurDurumu(try ham(h)) else { iddia(false, "görünür durum \(ad) çözülmedi"); continue }
            iddia(g.sonKararMs == (num(h["sonKararMs"])).map { Int($0) } && g.puanlanan == (num(h["puanlanan"])).map { Int($0) }
                  && g.puanMumu == 5, "görünür durum \(ad): sonKararMs · puanlanan · puanMumu birebir")
            switch ad {
            case "acik":
                iddia(g.secim == nil && g.akis == nil && g.takerPayi == nil && g.turYeri == nil, "görünür durum açık: seçim · rozet · yer nil")
            case "secildi":
                iddia(g.secim == .TERS && g.akis?.sinif == .off && g.akis?.sikisanUsd == 0 && g.akis?.karsiUsd == 120.5
                      && g.takerPayi == 0.4 && g.turYeri?.turNo == 1 && g.turYeri?.yer == 3,
                      "görünür durum seçildi: TERS · donmuş rozet off (0 korunur) · taker · tur yeri")
            case "okumasiz":
                iddia(g.secim == .GEC && g.akis?.sinif == .part && g.akis?.kismi == true && g.akis?.sikisanUsd == nil
                      && g.akis?.nKarsi == nil && g.takerPayi == nil, "görünür durum okumasız: part · sayılar nil · kismi")
            default:
                iddia(false, "bilinmeyen görünür durum vakası \(ad)")
            }
        }
        iddia(SKTrainSikismaGorunurDurumu(nil) == nil && SKTrainSikismaGorunurDurumu(.dizi([])) == nil, "görünür durum yok / dizi → nil")

        // ── sonuç ──
        let so = vakalar(f, "sonuc")
        iddia(so.map(\.0).sorted() == ["git-tuttu", "yok-geriDondu"], "sonuç vakaları tam (\(so.count))")
        for (ad, h) in so {
            guard let s = SKTrainSikismaSonucu(try ham(h)) else { iddia(false, "sonuç \(ad) çözülmedi"); continue }
            iddia(s.seviye == num(h["seviye"]) && s.kirilimFiyati == num(h["kirilimFiyati"]) && s.cikis == num(h["cikis"])
                  && s.basaBasYuzdesi == num(h["basaBasYuzdesi"]) && s.kaynakIzi == h["kaynakIzi"] as? String
                  && s.ucretGirisP1x == (num(h["ucretGirisP1x"])).map { Int($0) }, "sonuç \(ad): fiyatlar · başa baş · ücret · iz birebir")
            if ad == "git-tuttu" {
                iddia(s.sonucTuru == .tuttu && s.secim == .GIT && s.islem && s.giris == 98250.1 && s.netP1x == 7434 && s.brutP1x == 7535
                      && s.secimMs == 1762470123500 && s.akis?.sinif == .on && s.takerPayi == 0.6125, "sonuç git: işlem · NET · rozet birebir")
            } else {
                iddia(s.sonucTuru == .geriDondu && s.secim == .YOK && !s.islem && s.giris == nil && s.brutP1x == nil && s.netP1x == nil
                      && s.secimMs == nil && s.akis == nil && s.yon == -1, "sonuç seçimsiz: işlem yok → giriş · brüt · net nil")
            }
        }

        // ── karne ──
        let ka = vakalar(f, "karne")
        iddia(ka.map(\.0).sorted() == ["ara", "bitti"], "karne vakaları tam (\(ka.count))")
        for (ad, h) in ka {
            guard let k = SKTrainSikismaKarnesi(try ham(h)) else { iddia(false, "karne \(ad) çözülmedi"); continue }
            iddia(k.kirilim == (num(h["kirilim"])).map { Int($0) } && k.netP1x == (num(h["netP1x"])).map { Int($0) }
                  && k.brutP1x == (num(h["brutP1x"])).map { Int($0) } && k.ucretP1x == (num(h["ucretP1x"])).map { Int($0) }
                  && k.puan == nil, "karne \(ad): kırılım · brüt · ücret · net birebir, puan nil")
            // X27: `sayilan` sunucudan birebir; X27 öncesi saklı karnede alan yok → nil (karne düşmez, orkestra kararı).
            var eski = h
            eski.removeValue(forKey: "sayilan")
            let ek = SKTrainSikismaKarnesi(try ham(eski))
            iddia(k.sayilan != nil && k.sayilan == (num(h["sayilan"])).map { Int($0) } && ek != nil && ek?.sayilan == nil
                  && ek?.kirilim == k.kirilim, "karne \(ad): sayılan birebir · alansız eski karne çözülür, sayılan nil")
            if ad == "ara" {
                iddia(k.cumle == nil && k.akis.on == .init(n: 2, tuttu: 1, geriDondu: 1) && k.secim.GEC.netP1x == nil
                      && k.secim.TERS.netP1x == -1210 && k.void.n == 1 && k.void.ucretP1x == 50, "karne ara: cümle nil · akış · seçim · void")
            } else {
                iddia(k.cumle?.count == 1 && k.cumle?.first?.anahtar == "train:p15.karakter.bekliyor" && k.akis.off.geriDondu == 2,
                      "karne bitti: cümle satırı çözülür · akış off")
            }
        }

        // ── önizleme ──
        let on = vakalar(f, "onizleme")
        iddia(on.count == 2 && on.allSatisfy { coz($0.1, SKTrainSikismaOnizlemeDTO.self)?.kalip == "sikisma" }
              && coz(on.first { $0.0 == "kapsamli" }?.1 ?? [:], SKTrainSikismaOnizlemeDTO.self)?.akisKapsam?.tam == true
              && coz(on.first { $0.0 == "kapsamsiz" }?.1 ?? [:], SKTrainSikismaOnizlemeDTO.self)?.akisKapsam == nil,
              "önizleme: kalıp sikisma · kapsam TAM / null → nil")

        // ── X20 · S-P15-K: ders kartı `akisKapsam` → satır hâli (yalnız alandan; alansız/null satır yok · olcum null «—») ──
        let kv = vakalar(f, "kart")
        let beklenenHal: [String: SKTrainKartKapsamHali?] = ["alansiz": nil, "bos": nil, "okunamadi": .okunamadi, "tam": .tam, "kismi": .kismi]
        iddia(kv.count == 5 && kv.allSatisfy { v in
            guard let k = coz(v.1, SKTrainDersKartiDTO.self), let b = beklenenHal[v.0] else { return false }
            return k.id == "P15" && SKTrainKartKapsamHali.hal(k.akisKapsam) == b
        }, "kart: akisKapsam alansız/null → satır yok · {olcum:null} → okunamadı · TAM · KISMİ")
        iddia(coz(kv.first { $0.0 == "kismi" }?.1 ?? [:], SKTrainDersKartiDTO.self)?.akisKapsam?.olcum
              == SKTrainAkisKapsami(tam: false, kapsamBas: 1762469100000), "kart: KISMİ kapsam başı birebir")

        // ── hoşgörü: Server'ın yeni akış sınıfı / seçimi DTO'yu düşürmez ──
        if let g = gd.first(where: { $0.0 == "secildi" })?.1, var a = g["akis"] as? [String: Any] {
            a["sinif"] = "·yeni·"
            var g2 = g
            g2["akis"] = a
            g2["secim"] = "·yeni·"
            let d = SKTrainSikismaGorunurDurumu(try ham(g2))
            iddia(d?.akis?.sinif == .bilinmeyen && d?.secim == .bilinmeyen, "hoşgörü: yeni sınıf · seçim → .bilinmeyen (DTO düşmez)")
        } else {
            iddia(false, "hoşgörü vakası kurulamadı")
        }

        // ── istek kurucusu ──
        let kararlar = [SKTrainSikismaSecimi.GIT, .TERS, .GEC].compactMap(SKTrainSikismaIstek.karar)
        iddia(kararlar.count == 3 && kararlar.allSatisfy { $0.count == 1 }, "istek: GİT · TERS · GEÇ gövdesi yalnız `secim`")
        iddia(SKTrainSikismaIstek.karar(.YOK) == nil && SKTrainSikismaIstek.karar(.bilinmeyen) == nil, "istek: YOK / bilinmeyen gönderilmez")
        let yaz = try JSONEncoder().encode(["kararlar": kararlar])
        FileManager.default.createFile(atPath: arg[1], contents: yaz)

        print("IDDIA \(iddiaSayisi) DUSEN \(dusen)")
        exit(dusen == 0 ? 0 : 1)
    }
}
