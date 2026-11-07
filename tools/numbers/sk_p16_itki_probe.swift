// sk_p16_itki_probe.swift — iOS I-P16a (P16-PLAN §3) P16 nöbet + çağrı kartı saf katmanı DAVRANIŞ sınavı.
// `sk_p16_itki_guard.py` bunu `SKP16Parcalari.swift`in `P16-SAF:BAS…SON` bloğu + çekirdek (`SKSayi` · `SKSanalDolar` …)
// ile swiftc'de derler. Fikstür `sk_p16_t9_fikstur.json` — I-P16a-1'de Server `train.schema.ts` Zod şemasıyla doğrulanan
// (`sk_p16_sozlesme_zod.ts`) `p16Izleme` · `gorunurDurum` · `sonuc` yanıtları. Beklenenler pilot P16-T106 kuralından elle.
// Satır başı yasa adıdır (D1 çözüm · D2 çıktı); çıkış 0 = her vaka beklenenle birebir.
import Foundation

typealias S = SKP16Sunum

struct FOlcu: Decodable { let aralikBirim: Double; let hacimKati: Double; let govdeYuzdesi: Double }
struct FItki: Decodable { let sembol: String; let mumMs: Double; let yon: Int; let yol: String?; let j: Int?; let cagri: Bool }
struct FSatir: Decodable { let sembol: String; let aralikBirim: Double; let fiyat: Double; let ortHacim: Double; let buMum: FOlcu?; let sonItkiler: [FItki] }
struct FGor: Decodable { let sym: String; let yon: Int; let itkiMumMs: Double; let ol: FOlcu; let sonKararMs: Double; let yol: String?; let mumSayisi: Int; let kayitBekleniyor: Bool }
struct FSon: Decodable { let yol: String; let secim: String; let isabet: Bool? }
struct Ad<T: Decodable>: Decodable { let ad: String; let yanit: T }
/// I-P16b: karne ve sonuç yanıtları ham (sunucunun JSON'u olduğu gibi; karne/defter saf katmanı ham okur).
struct FHam: Decodable {
    let karne: [Ad<SKHamJSON>]
    let sonuc: [Ad<SKHamJSON>]
}
typealias K = SKP16KarneSunum

struct Fikstur: Decodable {
    let izleme: [Ad<[FSatir]>]
    let gorunurDurum: [Ad<FGor>]
    let sonuc: [Ad<FSon>]
}

@main
struct P16ItkiProbe {
    static var hata = 0
    static var iddia = 0
    static func yaz(_ yasa: String, _ m: String) { print("\(yasa) \(m)"); hata += 1 }
    static func esit<T: Equatable>(_ a: T, _ b: T, _ ne: String) {
        iddia += 1
        if a != b { yaz("D2", "\(ne): \(a) ≠ \(b)") }
    }
    static func olcu(_ o: FOlcu?) -> S.Olcu? { o.map { S.Olcu(aralikBirim: $0.aralikBirim, hacimKati: $0.hacimKati, govdeYuzdesi: $0.govdeYuzdesi) } }
    static func itki(_ i: FItki) -> S.Itki { S.Itki(sembol: S.kisa(i.sembol), mumMs: i.mumMs, yon: i.yon, yol: i.yol, cagri: i.cagri, j: i.j) }

    static func h(_ m: String, _ r: K.Rol) -> K.Hucre { K.Hucre(metin: m, rol: r) }
    static let bosH = K.Hucre(metin: "—", rol: .soluk)
    static func n(_ x: Double) -> SKHamJSON { .sayi(x) }
    static func nesne(_ v: SKHamJSON?) -> [String: SKHamJSON] {
        if case .nesne(let o)? = v { return o }
        return [:]
    }

    /// I-P16b · kare 4–5 (pilot renderK4 :753-797 · renderK5 :802-834) + defter olay satırı (:784-786). EN varsayılanlar
    /// katalog baytıdır (nöbet `varsayilan` denetler); TR yalnız sayı biçimi (`dil: .tr`).
    static func karneVeDefter(_ veri: Data) {
        guard let f = try? JSONDecoder().decode(FHam.self, from: veri) else { yaz("D1", "ham karne/sonuç çözülmedi"); return }
        let karne = Dictionary(uniqueKeysWithValues: f.karne.map { ($0.ad, nesne($0.yanit)) })
        let sonuc = Dictionary(uniqueKeysWithValues: f.sonuc.map { ($0.ad, nesne($0.yanit)) })
        guard let ara = karne["ara"], let bitti = karne["bitti"], let isabet = sonuc["isabet"], let ks = sonuc["kararsiz-secimsiz"] else {
            yaz("D1", "karne ara/bitti ya da sonuç vakası yok"); return
        }
        let en = K.Sozluk(dil: .en, t: { _, v in v })
        let tr = K.Sozluk(dil: .tr, t: { _, v in v })
        let piyasa: [String: SKHamJSON] = ["DOGRUDAN": n(3), "GERI_TEST": n(1), "DINLENME": n(0), "BASARISIZ": n(6), "KARARSIZ": n(2), "bekleyen": n(1),
            "piyasaPayi": .nesne(["DOGRUDAN": n(0.3), "GERI_TEST": n(0.1), "DINLENME": n(0), "BASARISIZ": n(0.6)]), "piyasaToplam": n(13)]

        // ── Kare 4 · Server'ın kendi ara karnesi (T9 fikstürü, Zod'lu)
        let k4 = K.kare4(ara, piyasa: piyasa, turYeri: (1, 5), turBoyu: 6, voidSebepleri: ["nodata", "offline"], soz: en)
        esit(k4.secimSutunlari, ["YOUR PICK", "N", "HIT", "MISS"], "k4 seçim sütunları (pilot :755)")
        esit(k4.secimSatirlari[0], [h("STRAIGHT ON", .metin), h("2", .metin), h("1", .veri), h("1", .zarar)], "k4 DOĞRUDAN n·isabet·ıska")
        esit(k4.secimSatirlari[1], [h("RETEST, GO", .metin), h("1", .metin), h("1", .veri), h("0", .zarar)], "k4 GERİ TEST (ıska 0 yazılır)")
        esit(k4.secimSatirlari[2], [h("REST, GO", .metin), bosH, bosH, bosH], "k4 n 0 → «—» (pilot has)")
        esit(k4.secimSatirlari[3], [h("FAILS", .metin), h("1", .metin), h("0", .veri), h("1", .zarar)], "k4 BAŞARISIZ")
        esit(k4.secimSatirlari[4], [h("NO CHOICE", .soluk), h("1", .soluk), bosH, bosH], "k4 SEÇİLMEDİ isabet/ıska yok (pilot p!=='none')")
        esit(k4.secimSatirlari.count, 5, "k4 beş seçim satırı")
        esit(k4.ozet[0], K.Satir(etiket: "HIT RATE", deger: h("2/4", .metin)), "k4 İSABET h/s")
        esit(k4.ozet[1], K.Satir(etiket: "VOID · NO DATA", deger: h("1", .soluk)), "k4 VOID sayısı")
        esit(k4.dipnotlar.count, 3, "k4 dipnot nodata + offline + gri")
        esit(k4.dipnotlar.first, "VOID: the exchange record for its candles never came. No score.", "k4 nodata dipnotu")
        esit(k4.dipnotlar.last, "Grey rows: time ran out. Not counted toward the round.", "k4 gri satır dipnotu")
        esit(k4.turRozeti, "ROUND 1 · 5/6", "k4 tur rozeti sunucunun tur yeri + ROUND")
        // PAY (`piyasaPayi` 0–1) ve rozet toplamı (`piyasaToplam`) sunucunun (S-P16-3); istemci yalnız % biçimler.
        esit(k4.piyasaSatirlari[0], [h("STRAIGHT ON", .metin), h("3", .metin), h("30%", .soluk)], "k4 PAY sunucunun oranı → %")
        esit(k4.piyasaSatirlari[3], [h("FAILS", .metin), h("6", .metin), h("60%", .soluk)], "k4 BAŞARISIZ PAY")
        esit(k4.piyasaSatirlari[2], [h("REST, GO", .metin), h("0", .metin), h("0%", .soluk)], "k4 0 oran 0% (pilot n=0)")
        esit(k4.piyasaSatirlari[4], [h("UNDECIDED", .soluk), h("2", .metin), bosH], "k4 KARARSIZ payı yok «—»")
        esit(k4.piyasaRozeti, "13 · 3 COINS", "k4 rozet sunucunun toplamı")
        var payBos = piyasa
        payBos["piyasaPayi"] = .nesne(["DOGRUDAN": .yok, "GERI_TEST": n(1.5), "DINLENME": .metin("0.2"), "BASARISIZ": n(-0.1)])
        payBos["piyasaToplam"] = .yok
        let k4pb = K.kare4(ara, piyasa: payBos, turYeri: nil, turBoyu: nil, voidSebepleri: nil, soz: en)
        esit(k4pb.piyasaSatirlari.map { $0[2] }, [bosH, bosH, bosH, bosH, bosH], "k4 oran null / aralık dışı / bozuk → «—»")
        esit(k4pb.piyasaRozeti, "—", "k4 toplam null → rozet «—»")
        esit(k4.piyasaSutunlari, ["PATH", "N", "SHARE"], "k4 piyasa sütunları")
        let k4tr = K.kare4(ara, piyasa: piyasa, turYeri: (1, 5), turBoyu: 6, voidSebepleri: nil, soz: tr)
        esit(k4tr.piyasaSatirlari[0][2].metin, "%30", "k4 TR PAY biçimi %n (KARAR 52 i)")
        esit(k4tr.dipnotlar, ["Grey rows: time ran out. Not counted toward the round."], "k4 sebep bilinmiyorsa VOID dipnotu yok")
        let k4yok = K.kare4(ara, piyasa: nil, turYeri: nil, turBoyu: 6, voidSebepleri: ["closed"], soz: en)
        esit(k4yok.piyasaRozeti, "—", "k4 önizleme yok → rozet «—» (biten sefer)")
        esit(k4yok.piyasaSatirlari[0], [h("STRAIGHT ON", .metin), bosH, bosH], "k4 önizleme yok → N «—»")
        esit(k4yok.turRozeti, "—", "k4 tur yeri yok → «—»")
        esit(k4yok.dipnotlar.count, 1, "k4 closed sebebi dipnot yazmaz (plan §2.1 düşer)")
        var eksik = piyasa
        eksik["DOGRUDAN"] = .metin("3")
        esit(K.kare4(ara, piyasa: eksik, turYeri: nil, turBoyu: nil, voidSebepleri: nil, soz: en).piyasaSatirlari[0][1], bosH,
             "k4 bozuk sayım uydurulmaz")

        // ── Kare 5 · süren (ara) → hepsi «—» + boş hâl
        let k5a = K.kare5(ara, soz: en)
        esit(k5a.bitti, false, "k5 sürerken bitmedi (kazandi null)")
        esit(k5a.uclu.map(\.deger), [bosH, bosH, bosH], "k5 sürerken üçlü «—»")
        esit(k5a.karne.map(\.deger), [bosH, bosH, bosH, bosH, bosH], "k5 sürerken karne «—»")
        esit(k5a.bos, "No round finished yet. Rewards come after 6 called impulses.", "k5 boş hâl satırı")
        // ── Bekleme satırı (S-P16-3 `sayilan` + `p16.karakter.bekliyor`)
        let bekle = "The sentence comes after 6 called impulses, from your own calls.\nCounted so far: "
        esit(K.bekleme(seferAcik: true, ara, soz: en), bekle + "4", "bekleme sayılan sunucunun `sayilan`ı")
        esit(K.bekleme(seferAcik: false, ara, soz: en), nil, "bekleme biten seferde yok")
        var cumleli = ara
        cumleli["cumle"] = .dizi([])
        esit(K.bekleme(seferAcik: true, cumleli, soz: en), nil, "bekleme cümle gelince yok")
        var sayilansiz = ara
        sayilansiz["sayilan"] = nil
        esit(K.bekleme(seferAcik: true, sayilansiz, soz: en), bekle + "—", "bekleme alansız eski karnede «—» (istemci saymaz)")
        // ── Kare 5 · Server'ın biten boş karnesi (puanlanan 0, kazandı false)
        let k5b = K.kare5(bitti, soz: en)
        esit(k5b.bitti, true, "k5 biten karne")
        esit(k5b.uclu.map(\.deger), [h("0", .metin), h("0", .metin), bosH], "k5 0 puanlanan: isabet rengi yok, tembel yok")
        esit(k5b.karne[0].deger, bosH, "k5 hiç puanlanan yokken İSABET «—»")
        esit(k5b.karne[3], K.Satir(etiket: "ROUND WON", deger: h("NO · not above the lazy pick", .zarar), genis: true), "k5 HAYIR zarar, geniş")
        esit(k5b.bos, nil, "k5 bitince boş satır yok")
        // ── Kare 5 · kazanılan tur (elle, şema şekli)
        var kazan = ara
        kazan["puanlanan"] = n(6); kazan["isabet"] = n(4); kazan["kararsiz"] = n(1); kazan["kazandi"] = .mantik(true)
        kazan["tembel"] = .nesne(["yol": .metin("GERI_TEST"), "isabet": n(3)]); kazan["void"] = .nesne(["n": n(2)])
        let k5c = K.kare5(kazan, soz: en)
        esit(k5c.uclu.map(\.deger), [h("6", .metin), h("4", .kazanc), h("3", .vurgu)], "k5 üçlü puanlanan · isabetin · tembel")
        esit(k5c.karne[0].deger, h("4/6", .metin), "k5 İSABET h/s")
        esit(k5c.karne[1].deger, h("RETEST, GO · 3/6", .soluk), "k5 TEMBEL SEÇİM yol · isabet/puanlanan")
        esit(k5c.karne[2], K.Satir(etiket: "UNDECIDED", deger: h("1", .soluk)), "k5 KARARSIZ")
        esit(k5c.karne[3].deger, h("YES · beat the lazy pick", .kazanc), "k5 EVET kazanç (P10 ortak sözü + rolü)")
        esit(k5c.karne[4].deger, h("2", .soluk), "k5 VOID")
        esit(K.kare5(kazan, soz: tr).karne[0].deger.metin, "4/6", "k5 TR")
        // ── Bozuk karne → her değer «—», uydurma 0 yok
        let bozuk: [String: SKHamJSON] = ["puanlanan": .metin("6"), "kazandi": .mantik(true), "secim": .dizi([])]
        esit(K.kare5(bozuk, soz: en).bitti, false, "bozuk karne bitti sayılmaz")
        esit(K.kare4(bozuk, piyasa: nil, turYeri: nil, turBoyu: nil, voidSebepleri: nil, soz: en).secimSatirlari[0][1], bosH, "bozuk karne N «—»")
        esit(K.kare4(bozuk, piyasa: nil, turYeri: nil, turBoyu: nil, voidSebepleri: nil, soz: en).ozet[0].deger, bosH, "bozuk karne İSABET «—»")

        // ── Defter olay satırı (SKDefterSunum.p16Satirlari) · Server'ın kendi sonuçları
        let dsoz = SKDefterSozlugu(dil: .en, t: { _, v in v }, cogul: { _, m, _ in m }, buyukHarf: { $0.uppercased() })
        func parca(_ m: String, _ r: SKDefterRol) -> SKDefterParca { SKDefterParca(metin: m, rol: r) }
        esit(SKDefterSunum.p16Satirlari(isabet, sozluk: dsoz),
             [.sutunlar(sol: [parca("▲", .govde), parca("RETEST, GO", .govde), parca("RETEST, GO", .govde), parca("HIT", .veri)],
                        sag: [parca("3", .soluk)])], "defter isabet: ok · seçim · yol · HIT · j")
        esit(SKDefterSunum.p16Satirlari(ks, sozluk: dsoz),
             [.sutunlar(sol: [parca("▼", .soluk), parca("NO CHOICE", .soluk), parca("UNDECIDED", .soluk), parca("—", .soluk)],
                        sag: [parca("—", .soluk)])], "defter seçimsiz + KARARSIZ: gri, isabet ve j yok")
        var iska = isabet
        iska["isabet"] = .mantik(false); iska["secim"] = .metin("DOGRUDAN")
        esit(SKDefterSunum.p16Satirlari(iska, sozluk: dsoz).first,
             .sutunlar(sol: [parca("▲", .govde), parca("STRAIGHT ON", .govde), parca("RETEST, GO", .govde), parca("MISS", .zarar)],
                       sag: [parca("3", .soluk)]), "defter ıska zarar")
        var kararsizSecimli = ks
        kararsizSecimli["secim"] = .metin("BASARISIZ"); kararsizSecimli["j"] = n(12)
        esit(SKDefterSunum.p16Satirlari(kararsizSecimli, sozluk: dsoz).first,
             .sutunlar(sol: [parca("▼", .govde), parca("FAILS", .govde), parca("UNDECIDED", .soluk), parca("—", .soluk)],
                       sag: [parca("—", .soluk)]), "defter KARARSIZ yolda j basılmaz (pilot path==='U')")
        esit(SKDefterSunum.p16Satirlari(nil, sozluk: dsoz), [], "defter sonuçsuz tur satır üretmez")
        var griIsabet = ks
        griIsabet["isabet"] = .mantik(true); griIsabet["yol"] = .metin("DINLENME")
        if case .sutunlar(let sol, _)? = SKDefterSunum.p16Satirlari(griIsabet, sozluk: dsoz).first {
            esit(sol.last, parca("HIT", .soluk), "defter gri satırda sonuç da soluk (pilot disari)")
        } else {
            yaz("D2", "defter gri isabet satırı yok")
        }
        // ── SON İTKİLER karar mumu (S-P16-3 `j`)
        esit(S.mumHucresi(S.Itki(sembol: "BTC", mumMs: 0, yon: 1, yol: "DOGRUDAN", cagri: true, j: 3), dil: .en), "3", "son itkiler j sunucunun")
        esit(S.mumHucresi(S.Itki(sembol: "BTC", mumMs: 0, yon: 1, yol: "KARARSIZ", cagri: true, j: nil), dil: .en), "—", "son itkiler j yoksa «—»")
        let girdi = SKDefterTurGirdisi(sira: 1, sembol: "BTCUSDT", aralik: "15m", durum: .kapandi, kalip: .itki, netP1x: 0,
                                       karar: [:], sonuc: isabet)
        if case .sutunlar(_, let sag) = SKDefterSunum.baslik(girdi, rozet: parca("DONE", .soluk), sozluk: dsoz) {
            esit(sag, [parca("DONE", .soluk)], "defter başlığı parasız P16'da net «$0.00» basmaz")
        } else {
            yaz("D2", "defter başlığı sütun değil")
        }
        var yolsuz = isabet
        yolsuz["yol"] = nil
        esit(SKDefterSunum.p16Satirlari(yolsuz, sozluk: dsoz), [], "defter yolsuz sonuç satır üretmez (uydurma yok)")
    }

    static func main() {
        guard CommandLine.arguments.count > 1,
              let veri = FileManager.default.contents(atPath: CommandLine.arguments[1]),
              let f = try? JSONDecoder().decode(Fikstur.self, from: veri) else {
            yaz("D1", "fikstür çözülmedi")
            exit(1)
        }
        let izleme = Dictionary(uniqueKeysWithValues: f.izleme.map { ($0.ad, $0.yanit) })
        let gor = Dictionary(uniqueKeysWithValues: f.gorunurDurum.map { ($0.ad, $0.yanit) })
        let son = Dictionary(uniqueKeysWithValues: f.sonuc.map { ($0.ad, $0.yanit) })
        guard let dolu = izleme["dolu"], let acik = gor["acik"], let secildi = gor["secildi"], let secimsiz = gor["secimsiz"],
              let isabet = son["isabet"], let kararsiz = son["kararsiz-secimsiz"] else {
            yaz("D1", "fikstür vakası eksik (dolu · acik · secildi · secimsiz · isabet · kararsiz-secimsiz)")
            exit(1)
        }

        // ── Biçim (pilot base · dirL · xK · pc0)
        esit(S.kisa("BTCUSDT"), "BTC", "kisa BTCUSDT")
        esit(S.kisa("USDT"), "USDT", "kisa USDT (tek başına düşmez)")
        esit(S.ok(1), "↑", "ok +1"); esit(S.ok(-1), "↓", "ok −1"); esit(S.ok(0), "", "ok 0")
        esit(S.kat(1.5, dil: .en), "1.50x", "kat EN"); esit(S.kat(2.35, dil: .tr), "2,35x", "kat TR")
        esit(S.govde(76.4, dil: .en), "76%", "gövde EN"); esit(S.govde(70, dil: .tr), "%70", "gövde TR")
        esit(S.sayac(3, 12, dil: .en), "3/12", "sayaç")

        // ── Kip (pilot renderK2 :711): okuma düştü > çağrı > izleme yok > satır yok > bekleme
        esit(S.kip(okumaDustu: true, izlemeVar: true, seciliSatirVar: true, cagriVar: true), .cevrimdisi, "kip okuma düştü")
        esit(S.kip(okumaDustu: false, izlemeVar: false, seciliSatirVar: false, cagriVar: true), .cagri, "kip çağrı (izleme null)")
        esit(S.kip(okumaDustu: false, izlemeVar: false, seciliSatirVar: false, cagriVar: false), .cevrimdisi, "kip izleme null")
        esit(S.kip(okumaDustu: false, izlemeVar: true, seciliSatirVar: false, cagriVar: false), .isinma, "kip ısınma")
        esit(S.kip(okumaDustu: false, izlemeVar: true, seciliSatirVar: true, cagriVar: false), .bekleme, "kip bekleme")

        // ── Sekme (pilot :698-705) — Server gorunurDurum yanıtlarından kartlar
        let kartlar = [acik, secildi, secimsiz].map {
            S.Kart(sembol: S.kisa($0.sym), yon: $0.yon, secim: $0.yol, mumSayisi: $0.mumSayisi, kayitBekleniyor: $0.kayitBekleniyor)
        }
        let btcOlcu = olcu(dolu.first { $0.sembol == "BTCUSDT" }?.buMum)
        esit(S.sekme(sembol: "BTC", kartlar: kartlar, buMum: btcOlcu, m: 12, dil: .en), .itki(ok: "↑"), "sekme çağrı açık BTC")
        esit(S.sekme(sembol: "ETH", kartlar: kartlar, buMum: nil, m: 12, dil: .en), .kayit(sayac: "3/12"), "sekme kayıt bekleniyor ETH")
        let solSayac = S.sayac(min(secimsiz.mumSayisi, 12), 12, dil: .en)
        esit(S.sekme(sembol: "SOL", kartlar: kartlar, buMum: nil, m: 12, dil: .en),
             secimsiz.kayitBekleniyor ? .kayit(sayac: solSayac) : .mum(sayac: solSayac), "sekme seçimsiz puanlanan SOL")
        esit(S.sekme(sembol: "BTC", kartlar: [], buMum: btcOlcu, m: 12, dil: .en), .olcu("1.82x · 76%"), "sekme ölçü EN")
        esit(S.sekme(sembol: "BTC", kartlar: [], buMum: btcOlcu, m: 12, dil: .tr), .olcu("1,82x · %76"), "sekme ölçü TR")
        esit(S.sekme(sembol: "ETH", kartlar: [], buMum: olcu(dolu.first { $0.sembol == "ETHUSDT" }?.buMum), m: 12, dil: .en), .yok,
             "sekme ölçüsüz (Server buMum null)")
        let kartMum = S.Kart(sembol: "BTC", yon: 1, secim: "DOGRUDAN", mumSayisi: 15, kayitBekleniyor: false)
        esit(S.sekme(sembol: "BTC", kartlar: [kartMum], buMum: nil, m: 12, dil: .en), .mum(sayac: "12/12"), "sekme mum M'de kıstırılır")
        esit(S.sekmeRolu(.itki(ok: "↑")), .amber, "sekme rolü çağrı"); esit(S.sekmeRolu(.mum(sayac: "")), .amber, "sekme rolü mum")
        esit(S.sekmeRolu(.kayit(sayac: "")), .amber, "sekme rolü kayıt"); esit(S.sekmeRolu(.olcu("")), .veri, "sekme rolü ölçü")
        esit(S.sekmeRolu(.yok), .soluk, "sekme rolü yok")

        // ── Bu mum ✓ (pilot :713-715; HESAP İSTİSNASI): ≥ RANGE_K · > VOL_K (kesin) · ≥ BODY_MIN
        let sinir = S.Olcu(aralikBirim: 1.5, hacimKati: 1.0, govdeYuzdesi: 70)
        esit(S.olcuSatirlari(sinir, rangeK: 1.5, volK: 1.0, bodyMin: 0.7, dil: .en),
             S.OlcuSatirlari(aralik: "1.50x", hacim: "1.00x", govde: "70%", aralikTik: true, hacimTik: false, govdeTik: true), "✓ eşik sınırı (hacim eşitlikte itki değil)")
        esit(S.olcuSatirlari(btcOlcu, rangeK: 1.5, volK: 1.0, bodyMin: 0.7, dil: .tr),
             S.OlcuSatirlari(aralik: "1,82x", hacim: "2,35x", govde: "%76", aralikTik: true, hacimTik: true, govdeTik: true), "✓ Server buMum TR")
        esit(S.olcuSatirlari(btcOlcu, rangeK: nil, volK: nil, bodyMin: nil, dil: .en),
             S.OlcuSatirlari(aralik: "1.82x", hacim: "2.35x", govde: "76%"), "✓ sabitsiz (uydurma eşik yok)")
        esit(S.olcuSatirlari(S.Olcu(aralikBirim: 1.0, hacimKati: 0.9, govdeYuzdesi: 65), rangeK: 1.5, volK: 1.0, bodyMin: 0.7, dil: .en),
             S.OlcuSatirlari(aralik: "1.00x", hacim: "0.90x", govde: "65%"), "✓ üçü de eşiğin altında (BODY_MIN oran → yüzde)")
        esit(S.olcuSatirlari(nil, rangeK: 1.5, volK: 1.0, bodyMin: 0.7, dil: .en), S.OlcuSatirlari(aralik: "—", hacim: "—", govde: "—"),
             "ölçüsüz «—»")
        esit(S.cagriOlculeri(S.Olcu(aralikBirim: secildi.ol.aralikBirim, hacimKati: secildi.ol.hacimKati, govdeYuzdesi: secildi.ol.govdeYuzdesi), dil: .en),
             S.OlcuSatirlari(aralik: "1.50x", hacim: "1.01x", govde: "100%"), "çağrı ölçüsü ✓'siz")

        // ── Son itkiler (pilot :719): üç sembol tek liste, en yeni üstte, ≤ 3
        let tum = dolu.map { $0.sonItkiler.map(itki) }
        let ekli = tum + [[S.Itki(sembol: "SOL", mumMs: 1762460000000, yon: -1, yol: "DOGRUDAN", cagri: true)]]
        esit(S.sonItkiler(ekli).map(\.mumMs), [1762470000000, 1762460000000, 1762380000000], "son itkiler sıra + kesim")
        esit(S.sonItkiler([[], []]), [], "son itkiler boş (Server boş yanıt)")
        esit(S.itkiRolu(itki(dolu[0].sonItkiler[0])), .soluk, "yolu bekleyen itki soluk")
        esit(S.itkiRolu(itki(dolu[0].sonItkiler[1])), .soluk, "çağrısız itki soluk")
        esit(S.itkiRolu(S.Itki(sembol: "SOL", mumMs: 0, yon: 1, yol: "DOGRUDAN", cagri: true)), .metin, "çağrılı yollu itki metin")

        // ── Sayaç (pilot sec/CALL_S, ceil)
        esit(S.sayacOrani(kalanSn: 29.2, cagriSn: 60), 0.5, "sayaç oranı ceil")
        esit(S.sayacOrani(kalanSn: -3, cagriSn: 60), 0, "sayaç 0'da durur")
        esit(S.sayacOrani(kalanSn: 90, cagriSn: 60), 1, "sayaç 1'de kıstırılır")
        esit(S.sayacOrani(kalanSn: 10, cagriSn: nil), nil, "CALL_S yoksa çubuk yok")

        // ── Alt satır (pilot :680-686) — Server gorunurDurum + sonuc
        esit(S.alt(secim: acik.yol, voidMu: false, voidSebep: nil, sonucYol: nil, isabet: nil, mumSayisi: acik.mumSayisi,
                   kayitBekleniyor: acik.kayitBekleniyor), .talimat, "alt karar penceresi")
        esit(S.alt(secim: secildi.yol, voidMu: false, voidSebep: nil, sonucYol: nil, isabet: nil, mumSayisi: secildi.mumSayisi,
                   kayitBekleniyor: secildi.kayitBekleniyor), .kayit(secim: "DINLENME"), "alt kayıt bekleniyor")
        esit(S.alt(secim: "DINLENME", voidMu: false, voidSebep: nil, sonucYol: nil, isabet: nil, mumSayisi: 3, kayitBekleniyor: false),
             .puan(secim: "DINLENME", mum: 3), "alt puanlanıyor")
        esit(S.alt(secim: secimsiz.yol, voidMu: false, voidSebep: nil, sonucYol: nil, isabet: nil, mumSayisi: 0, kayitBekleniyor: false),
             secimsiz.yol == "YOK" ? .secimsiz : .talimat, "alt seçimsiz (Server YOK)")
        esit(S.alt(secim: isabet.secim, voidMu: false, voidSebep: nil, sonucYol: isabet.yol, isabet: isabet.isabet, mumSayisi: 12,
                   kayitBekleniyor: false), .yol(secim: "GERI_TEST", yol: "GERI_TEST", isabet: true), "alt İSABET")
        esit(S.alt(secim: "DOGRUDAN", voidMu: false, voidSebep: nil, sonucYol: "BASARISIZ", isabet: false, mumSayisi: 2, kayitBekleniyor: false),
             .yol(secim: "DOGRUDAN", yol: "BASARISIZ", isabet: false), "alt ISKA")
        esit(S.alt(secim: "DOGRUDAN", voidMu: false, voidSebep: nil, sonucYol: "KARARSIZ", isabet: nil, mumSayisi: 12, kayitBekleniyor: false),
             .kararsiz(secim: "DOGRUDAN"), "alt KARARSIZ")
        esit(S.alt(secim: kararsiz.secim, voidMu: false, voidSebep: nil, sonucYol: kararsiz.yol, isabet: kararsiz.isabet, mumSayisi: 12,
                   kayitBekleniyor: false), .secimsiz, "alt seçimsiz + KARARSIZ → seçimsiz")
        esit(S.alt(secim: "DOGRUDAN", voidMu: true, voidSebep: "offline", sonucYol: nil, isabet: nil, mumSayisi: 0, kayitBekleniyor: false),
             .void(sebep: "offline"), "alt VOID offline")
        esit(S.alt(secim: nil, voidMu: true, voidSebep: "nodata", sonucYol: nil, isabet: nil, mumSayisi: 0, kayitBekleniyor: false),
             .void(sebep: "nodata"), "alt VOID nodata (seçimden önce)")
        esit(S.alt(secim: nil, voidMu: true, voidSebep: "closed", sonucYol: nil, isabet: nil, mumSayisi: 0, kayitBekleniyor: false),
             .void(sebep: nil), "alt VOID bilinmeyen sebep dipnotsuz")
        esit(S.altRolu(.yol(secim: "", yol: "", isabet: true)), .veri, "alt rolü İSABET")
        esit(S.altRolu(.yol(secim: "", yol: "", isabet: false)), .zarar, "alt rolü ISKA")
        esit(S.altRolu(.kararsiz(secim: "")), .soluk, "alt rolü KARARSIZ yargısız")
        esit(S.altRolu(.void(sebep: "offline")), .soluk, "alt rolü VOID yargısız")
        esit(S.altRolu(.talimat), .soluk, "alt rolü talimat")

        // ── Dört yol (Server ITKI_YOLLARI sırası) + kilitten sonra tuş rolü (pilot :677-679)
        esit(S.yollar, ["DOGRUDAN", "GERI_TEST", "DINLENME", "BASARISIZ"], "dört yol sırası")
        esit(S.tusRolu(yol: "DOGRUDAN", secim: nil, sonucYol: nil), .secilebilir, "tuş varsayılansız")
        esit(S.tusRolu(yol: "DOGRUDAN", secim: nil, sonucYol: "DOGRUDAN"), .secilebilir, "tuş seçimden önce yol göstermez")
        esit(S.tusRolu(yol: "GERI_TEST", secim: "GERI_TEST", sonucYol: "GERI_TEST"), .secildiVeDogru, "tuş seçildi+doğru")
        esit(S.tusRolu(yol: "DOGRUDAN", secim: "DOGRUDAN", sonucYol: "BASARISIZ"), .secildi, "tuş seçildi (ıska)")
        esit(S.tusRolu(yol: "BASARISIZ", secim: "DOGRUDAN", sonucYol: "BASARISIZ"), .dogru, "tuş işleyen yol")
        esit(S.tusRolu(yol: "DINLENME", secim: "DOGRUDAN", sonucYol: nil), .soluk, "tuş öteki (puan yok → doğru yok)")
        esit(S.tusRolu(yol: "DOGRUDAN", secim: "YOK", sonucYol: "KARARSIZ"), .soluk, "tuş seçimsiz kartta soluk")

        // ── Kapanış satırı `c-kap` (pilot kapTxt :645-651; S-P16-1n anahtarları)
        esit(S.kap(secim: nil, voidMu: false, voidSebep: nil, sonucYol: nil, j: nil, mumSayisi: 0, kayitBekleniyor: false, m: 12),
             .kapanis, "kap seçimden önce puansız not")
        esit(S.kap(secim: nil, voidMu: true, voidSebep: "offline", sonucYol: nil, j: nil, mumSayisi: 0, kayitBekleniyor: false, m: 12),
             .kapanis, "kap seçimsiz VOID'de de kapanış notu (pilot sırası: seçim önce)")
        esit(S.kap(secim: "DOGRUDAN", voidMu: true, voidSebep: "nodata", sonucYol: nil, j: nil, mumSayisi: 2, kayitBekleniyor: false, m: 12),
             .void(sebep: "nodata"), "kap VOID nodata")
        esit(S.kap(secim: "DOGRUDAN", voidMu: true, voidSebep: "closed", sonucYol: nil, j: nil, mumSayisi: 2, kayitBekleniyor: false, m: 12),
             .void(sebep: nil), "kap VOID bilinmeyen sebep")
        esit(S.kap(secim: "DOGRUDAN", voidMu: false, voidSebep: nil, sonucYol: nil, j: nil, mumSayisi: 4, kayitBekleniyor: true, m: 12),
             .kayit, "kap borsa kaydı bekleniyor")
        esit(S.kap(secim: "DOGRUDAN", voidMu: false, voidSebep: nil, sonucYol: nil, j: nil, mumSayisi: 4, kayitBekleniyor: false, m: 12),
             .okunuyor(mum: 5), "kap okunan mum = okunan + 1")
        esit(S.kap(secim: "DOGRUDAN", voidMu: false, voidSebep: nil, sonucYol: nil, j: nil, mumSayisi: 0, kayitBekleniyor: false, m: 12),
             .okunuyor(mum: 1), "kap ilk mum 1/M")
        esit(S.kap(secim: "DOGRUDAN", voidMu: false, voidSebep: nil, sonucYol: nil, j: nil, mumSayisi: 12, kayitBekleniyor: false, m: 12),
             .okunuyor(mum: 12), "kap okunan mum M ile sınırlı")
        esit(S.kap(secim: "DOGRUDAN", voidMu: false, voidSebep: nil, sonucYol: "KARARSIZ", j: nil, mumSayisi: 12, kayitBekleniyor: false, m: 12),
             .kararsiz, "kap KARARSIZ")
        esit(S.kap(secim: "GERI_TEST", voidMu: false, voidSebep: nil, sonucYol: "GERI_TEST", j: 3, mumSayisi: 3, kayitBekleniyor: false, m: 12),
             .karar(j: 3), "kap karar mumu sunucunun j'si")
        esit(S.kap(secim: "YOK", voidMu: false, voidSebep: nil, sonucYol: "DINLENME", j: 7, mumSayisi: 7, kayitBekleniyor: false, m: 12),
             .karar(j: 7), "kap seçimsiz kart da puanlanır (pilot: oyuncu yokken de)")

        // ── Çağrı satırı aralık sırası (pilot :668-669)
        let yukari = S.aralikSirasi(yon: 1, alt: 10, ust: 20), asagi = S.aralikSirasi(yon: -1, alt: 10, ust: 20)
        esit(yukari.0, 10, "yukarı itki aralığı alt–üst (baş)"); esit(yukari.1, 20, "yukarı itki aralığı alt–üst (son)")
        esit(asagi.0, 20, "aşağı itki aralığı üst–alt (baş)"); esit(asagi.1, 10, "aşağı itki aralığı üst–alt (son)")

        karneVeDefter(veri)

        if hata == 0 { print("PROBE ✅ \(iddia) iddia") } else { exit(1) }
    }
}
