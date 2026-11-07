// sk_p16_itki_probe.swift — iOS I-P16a (P16-PLAN §3) P16 nöbet + çağrı kartı saf katmanı DAVRANIŞ sınavı.
// `sk_p16_itki_guard.py` bunu `SKP16Parcalari.swift`in `P16-SAF:BAS…SON` bloğu + çekirdek (`SKSayi` · `SKSanalDolar` …)
// ile swiftc'de derler. Fikstür `sk_p16_t9_fikstur.json` — I-P16a-1'de Server `train.schema.ts` Zod şemasıyla doğrulanan
// (`sk_p16_sozlesme_zod.ts`) `p16Izleme` · `gorunurDurum` · `sonuc` yanıtları. Beklenenler pilot P16-T106 kuralından elle.
// Satır başı yasa adıdır (D1 çözüm · D2 çıktı); çıkış 0 = her vaka beklenenle birebir.
import Foundation

typealias S = SKP16Sunum

struct FOlcu: Decodable { let aralikBirim: Double; let hacimKati: Double; let govdeYuzdesi: Double }
struct FItki: Decodable { let sembol: String; let mumMs: Double; let yon: Int; let yol: String?; let cagri: Bool }
struct FSatir: Decodable { let sembol: String; let aralikBirim: Double; let fiyat: Double; let ortHacim: Double; let buMum: FOlcu?; let sonItkiler: [FItki] }
struct FGor: Decodable { let sym: String; let yon: Int; let itkiMumMs: Double; let ol: FOlcu; let sonKararMs: Double; let yol: String?; let mumSayisi: Int; let kayitBekleniyor: Bool }
struct FSon: Decodable { let yol: String; let secim: String; let isabet: Bool? }
struct Ad<T: Decodable>: Decodable { let ad: String; let yanit: T }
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
    static func itki(_ i: FItki) -> S.Itki { S.Itki(sembol: S.kisa(i.sembol), mumMs: i.mumMs, yon: i.yon, yol: i.yol, cagri: i.cagri) }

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

        if hata == 0 { print("PROBE ✅ \(iddia) iddia") } else { exit(1) }
    }
}
