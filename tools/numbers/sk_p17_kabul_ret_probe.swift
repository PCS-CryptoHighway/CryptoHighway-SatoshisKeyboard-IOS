// sk_p17_kabul_ret_probe.swift — iOS I-P17a (P17-PLAN §3 kabul I-P17a) P17 oyun ekranı saf katmanı DAVRANIŞ sınavı.
// `sk_p17_kabul_ret_guard.py` bunu `SKP17Parcalari.swift`in `P17-SAF:BAS…SON` bloğu + çekirdek (`SKSayi` · `SKSanalDolar` …)
// ile swiftc'de derler. Fikstür `sk_p17_t9_fikstur.json` — I-P17a-1'de Server `train.schema.ts` Zod şemasıyla doğrulanan
// (`sk_p17_sozlesme_zod.ts`) `gorunurDurum` · `onizleme` yanıtları. Beklenenler pilot P17-T110 kuralından elle.
// Satır başı yasa adıdır (D1 çözüm · D2 çıktı); çıkış 0 = her vaka beklenenle birebir. Son satır `PROBE ✅ n iddia`.
import Foundation

typealias S = SKP17Sunum

struct FOlcu: Decodable { let fitil: Double?; let govde1: Int; let govde4: Int; let ziyaret: Int }
struct FUzaklik: Decodable { let fiyat: Double; let atr: Double }
struct FBolge: Decodable {
    let id: String; let n: Int; let y0: Double; let y1: Double; let side: String; let st: String; let okuma: String; let ol: FOlcu
    let lockT: Double; let lockP: Double; let touchT: Double?; let touchP: Double?; let resT: Double?; let closes: Int?
    let bestAtr: Double?; let tutmaEsigi: Double; let kirilmaKapanisi: Double; let puanMumu: Int; let uzaklik: FUzaklik?; let dogru: Bool?
}
struct FSayac: Decodable { let acik: Int; let puanlanan: Int; let dogru: Int; let serbest: Int }
struct FGor: Decodable { let bolgeler: [FBolge]; let kayitBekleniyor: Bool; let sayac: FSayac; let atr: Double? }
struct FTaslak: Decodable { let y0: Double; let y1: Double; let side: String; let wAtr: Double; let dAtr: Double; let ret: String? }
struct FOn: Decodable { let atr: Double?; let kilitAcik: Bool; let neden: String?; let serbest: Int; let taslak: FTaslak? }
struct Ad<T: Decodable>: Decodable { let ad: String; let yanit: T }
struct Fikstur: Decodable { let gorunurDurum: [Ad<FGor>]; let onizleme: [Ad<FOn>] }

@main
struct P17KabulRetProbe {
    static var hata = 0
    static var iddia = 0
    static func yaz(_ yasa: String, _ m: String) { print("\(yasa) \(m)"); hata += 1 }
    static func esit<T: Equatable>(_ a: T, _ b: T, _ ne: String) {
        iddia += 1
        if a != b { yaz("D2", "\(ne): \(a) ≠ \(b)") }
    }
    static func bolge(_ b: FBolge) -> S.Bolge {
        S.Bolge(id: b.id, n: b.n, side: b.side, st: b.st, okuma: b.okuma, y0: b.y0, y1: b.y1,
                ol: S.Olcu(fitil: b.ol.fitil, govde1: b.ol.govde1, govde4: b.ol.govde4, ziyaret: b.ol.ziyaret),
                lockT: b.lockT, lockP: b.lockP, touchT: b.touchT, touchP: b.touchP, resT: b.resT, closes: b.closes, bestAtr: b.bestAtr,
                uzaklikAtr: b.uzaklik?.atr, uzaklikFiyat: b.uzaklik?.fiyat, tutmaEsigi: b.tutmaEsigi, kirilmaKapanisi: b.kirilmaKapanisi,
                puanMumu: b.puanMumu, dogru: b.dogru)
    }
    static let saat: (Double) -> String = { _ in "10:00" }

    static func main() {
        let arg = Array(CommandLine.arguments.dropFirst())
        guard let yol = arg.first, let veri = FileManager.default.contents(atPath: yol),
              let f = try? JSONDecoder().decode(Fikstur.self, from: veri) else { yaz("D1", "fikstür çözülmedi"); exit(1) }
        let gd = Dictionary(uniqueKeysWithValues: f.gorunurDurum.map { ($0.ad, $0.yanit) })
        let on = Dictionary(uniqueKeysWithValues: f.onizleme.map { ($0.ad, $0.yanit) })
        guard let bekleme = gd["bekleme"], let kilitli = gd["kilitli"], let okunmus = gd["okunmus"],
              let tAcik = on["taslak-acik"], let tZiyaret = on["taslak-ziyaret-yok"], let tYakin = on["taslak-fiyata-yakin"],
              let taslaksiz = on["taslaksiz"], let kOffline = on["kilit-offline"], let kDolu = on["kilit-tur-dolu"] else {
            yaz("D1", "fikstür vakaları eksik (bekleme · kilitli · okunmus · önizleme altısı)"); exit(1)
        }
        let w = bolge(bekleme.bolgeler[0])            // S1 wait RET, uzaklık 2,01 ATR · $829,6
        let e = bolge(kilitli.bolgeler[1])            // R2 eval KABUL, closes 2, bestAtr 0,29, fitil null
        let held = bolge(okunmus.bolgeler[0])         // S1 held RET dogru true, closes 3, bestAtr 1,04
        let broken = bolge(okunmus.bolgeler[1])       // R2 broken RET dogru false, closes 4
        let void = bolge(okunmus.bolgeler[2])         // S3 void KABUL dogru nil

        // ── Durum sözü + rolü (P04 tablosu; held/broken P17 anahtarı; plan §4 S7)
        esit(S.durumAnahtari("held").0, "sk.train.p17.durum.held", "DÖNDÜ P17 anahtarı")
        esit(S.durumAnahtari("broken").0, "sk.train.p17.durum.broken", "GEÇTİ P17 anahtarı")
        esit(S.durumAnahtari("wait").0, "sk.train.durum.bekliyor", "BEKLİYOR ortak anahtar")
        esit(S.durumAnahtari("eval").0, "sk.train.p04.durum.eval", "PUANLANIYOR P04 anahtarı")
        esit(S.durumAnahtari("flat").0, "sk.train.p04.durum.flat", "TEPKİSİZ P04 anahtarı")
        esit(S.durumAnahtari("expired").0, "sk.train.p04.durum.expired", "SINANMADI P04 anahtarı")
        esit(S.durumAnahtari("void").0, "sk.train.p04.durum.void", "VOID P04 anahtarı")
        esit(S.durumAnahtari("·yeni·").0, "sk.train.p04.durum.void", "bilinmeyen durum VOID sözüne düşer (bölge zaten DTO'da düşer)")
        esit(S.durumRolu("held"), .veri, "DÖNDÜ veri")
        esit(S.durumRolu("broken"), .zarar, "GEÇTİ zarar")
        esit(S.durumRolu("eval"), .amber, "PUANLANIYOR amber")
        esit([S.durumRolu("wait"), S.durumRolu("flat"), S.durumRolu("expired"), S.durumRolu("void")], [.soluk, .soluk, .soluk, .soluk],
             "bekleyen · tepkisiz · sınanmadı · VOID soluk (yargısız, KARAR 10)")
        esit(S.aktif("wait") && S.aktif("eval") && !S.aktif("held") && !S.aktif("void"), true, "aktif = wait · eval")
        esit(S.sinanmis("held") && S.sinanmis("broken") && S.sinanmis("flat") && !S.sinanmis("expired") && !S.sinanmis("void"), true,
             "sınanmış = held · broken · flat")

        // ── Doğru / yanlış (yalnız sunucu `dogru` yazdıysa)
        esit(S.dogruAnahtari(true)?.0, "sk.train.p09.dogru", "DOĞRU P09 ortak sözü")
        esit(S.dogruAnahtari(false)?.0, "sk.train.p09.yanlis", "YANLIŞ P09 ortak sözü")
        esit(S.dogruAnahtari(nil) == nil, true, "dogru nil → rozet yok")
        esit(S.dogruRolu(true), .kazanc, "DOĞRU kazanç (S7: okumanın sonucu)")
        esit(S.dogruRolu(false), .zarar, "YANLIŞ zarar")
        esit(S.kuyrukAnahtari(true)?.0, "sk.train.p17.olay.dogru", "tost kuyruğu doğru")
        esit(S.kuyrukAnahtari(false)?.0, "sk.train.p17.olay.yanlis", "tost kuyruğu yanlış")
        esit(S.kuyrukAnahtari(nil) == nil, true, "dogru nil → kuyruk yok (VOID · bekleyen)")
        esit(S.dogruAnahtari(held.dogru)?.0, "sk.train.p09.dogru", "fikstür DÖNDÜ · RET → doğru")
        esit(S.dogruAnahtari(broken.dogru)?.0, "sk.train.p09.yanlis", "fikstür GEÇTİ · RET → yanlış")
        esit(S.dogruAnahtari(void.dogru) == nil && S.dogruAnahtari(w.dogru) == nil && S.dogruAnahtari(e.dogru) == nil, true,
             "fikstür VOID · bekleyen · puanlanan → rozet yok")

        // ── Okuma sözü
        esit(S.okumaAnahtari("KABUL")?.0, "sk.train.p17.okuma.KABUL", "KABUL anahtarı")
        esit(S.okumaAnahtari("RET")?.0, "sk.train.p17.okuma.RET", "RET anahtarı")
        esit(S.okumaAnahtari(nil) == nil && S.okumaAnahtari("YENIDEN") == nil, true, "bilinmeyen okuma sözsüz")

        // ── Biçim EN + TR
        esit(S.ad(side: "S", n: 1), "S1", "ad S1")
        esit(S.ad(side: "R", n: 2), "R2", "ad R2")
        esit(S.ad(side: held.side, n: held.n), "S1", "fikstür adı")
        esit(S.fitil(0.62, dil: .en), "62%", "fitil EN 0,62 → 62%")
        esit(S.fitil(0.62, dil: .tr), "%62", "fitil TR → %62")
        esit(S.fitil(nil, dil: .en), "—", "fitil null → —")
        esit(S.fitil(1.2, dil: .en), "—", "fitil aralık dışı → —")
        esit(S.fitil(0, dil: .en), "0%", "fitil 0 → 0%")
        esit(S.fitil(e.ol.fitil, dil: .en), "—", "fikstür puanlanan bölgenin fitili null → —")
        esit(S.fitil(w.ol.fitil, dil: .tr), "%62", "fikstür bekleyen fitil TR")
        esit(S.govde(3, 1, dil: .en), "3 · 1", "gövde 1sa · 4sa")
        esit(S.govde(w.ol.govde1, w.ol.govde4, dil: .tr), "3 · 1", "fikstür gövde")
        esit(S.ziyaret(w.ol.ziyaret, dil: .en), "2", "ziyaret")
        esit(S.aralik(97150, 97420.5, dil: .en), SKSanalDolar.fiyat(97150, dil: .en) + " – " + SKSanalDolar.fiyat(97420.5, dil: .en), "aralık iki fiyat")
        esit(S.aralik(97150, 97420.5, dil: .en).contains("97,150"), true, "aralık EN binlik")
        esit(S.aralik(97150, 97420.5, dil: .tr).contains("97.150"), true, "aralık TR binlik")
        esit(S.uzaklik(atr: 2.01, fiyat: 829.6, dil: .en), "2.01 ATR · $830", "uzaklık EN (fiyat farkı tam dolar, pilot f0)")
        esit(S.uzaklik(atr: 2.01, fiyat: 829.6, dil: .tr), "2,01 ATR · $830", "uzaklık TR ondalık virgül")
        esit(S.uzaklik(atr: nil, fiyat: nil, dil: .en), "—", "uzaklık yok → —")
        esit(S.uzaklik(atr: w.uzaklikAtr, fiyat: w.uzaklikFiyat, dil: .en).hasPrefix("2.01 ATR"), true, "fikstür bekleyen uzaklık sunucunun")
        esit(S.uzaklik(atr: e.uzaklikAtr, fiyat: e.uzaklikFiyat, dil: .en), "—", "puanlanan bölgenin uzaklığı yok")
        esit(S.geriHareket(bestAtr: 0.29, away: 1, dil: .en), "0.29 / 1.00 ATR", "geri hareket EN")
        esit(S.geriHareket(bestAtr: 0.29, away: 1, dil: .tr), "0,29 / 1,00 ATR", "geri hareket TR")
        esit(S.geriHareket(bestAtr: nil, away: 1, dil: .en), "— / 1.00 ATR", "geri hareket yok → —")
        esit(S.geriHareket(bestAtr: 1.04, away: nil, dil: .en), "1.04 / — ATR", "AWAY sabiti yok → —")
        esit(S.geriHareket(bestAtr: held.bestAtr, away: 1, dil: .en), "1.04 / 1.00 ATR", "fikstür DÖNDÜ geri hareket")
        esit(S.yukseklik(0.66, dil: .en), "0.66", "yükseklik EN")
        esit(S.yukseklik(0.66, dil: .tr), "0,66", "yükseklik TR")
        esit(S.anVeFiyat(ms: 1, fiyat: 98250.1, saat: saat, dil: .en), "10:00 · " + SKSanalDolar.fiyat(98250.1, dil: .en), "an · fiyat")
        esit(S.anVeFiyat(ms: nil, fiyat: 98250.1, saat: saat, dil: .en), "—", "an yok → —")
        esit(S.anVeFiyat(ms: 1, fiyat: nil, saat: saat, dil: .en), "—", "fiyat yok → —")

        // ── MUM n/K (pilot :571 · :634): puanlananda closes+1, sonuçlananda closes; K'de kıstır; bekleyen/VOID yok
        esit(S.mum(st: "eval", closes: 2, k: 6), 3, "puanlanan: okunan mum closes+1")
        esit(S.mum(st: "eval", closes: nil, k: 6), 1, "puanlanan closes null → 1")
        esit(S.mum(st: "eval", closes: 9, k: 6), 6, "puanlanan K'de kıstır")
        esit(S.mum(st: "held", closes: 3, k: 6), 3, "sonuçlanan closes")
        esit(S.mum(st: "broken", closes: 9, k: 6), 6, "sonuçlanan K'de kıstır")
        esit(S.mum(st: "flat", closes: nil, k: 6), 0, "tepkisiz closes null → 0")
        esit(S.mum(st: "wait", closes: nil, k: 6), nil, "bekleyen MUM yok")
        esit(S.mum(st: "void", closes: nil, k: 6), nil, "VOID MUM yok")
        esit(S.mum(st: "expired", closes: 2, k: 6), nil, "SINANMADI MUM yok")
        esit(S.mum(st: "eval", closes: 2, k: 0), 1, "K 0 → tavan 1")
        esit(S.mum(st: e.st, closes: e.closes, k: e.puanMumu), 3, "fikstür puanlanan 2 → 3/6")
        esit(S.mum(st: held.st, closes: held.closes, k: held.puanMumu), 3, "fikstür DÖNDÜ 3/6")
        esit(S.mumSozu(3, 6, dil: .en), "3 / 6", "MUM sözü")

        // ── N1: ATR(14) başlığı
        esit(S.atrBaslik(gorunurAtr: 412.75, onizlemeAtr: 400), 412.75, "N1: görünür durumun ATR'si önce")
        esit(S.atrBaslik(gorunurAtr: nil, onizlemeAtr: 400), 400, "N1: görünür null → önizlemenin ATR'si")
        esit(S.atrBaslik(gorunurAtr: nil, onizlemeAtr: nil), nil, "N1: ikisi de yok → —")
        esit(S.atrBaslik(gorunurAtr: kilitli.atr, onizlemeAtr: tAcik.atr), 412.75, "fikstür: kilitli durum ATR null → önizleme 412,75")
        esit(S.atrBaslik(gorunurAtr: bekleme.atr, onizlemeAtr: nil), 412.75, "fikstür: bekleme ATR sunucunun")

        // ── Liste (pilot `listZones`): açıklar n sırası, sonuçlananlar son önce, ≤ 3
        let hepsi = [void, broken, held, e, w]
        esit(S.liste(hepsi).map(\.id), ["kr-1", "kr-2", "kr-2"], "liste: açıklar (S1 wait · R2 eval) + en son sonuçlanan (GEÇTİ resT büyük); 3'e kesilir")
        esit(S.liste([void, broken, held]).map(\.st), ["broken", "held", "void"], "liste: sonuçlananlar resT azalan (GEÇTİ · DÖNDÜ · VOID)")
        esit(S.liste([e, w]).map(\.n), [1, 2], "liste: açıklar n artan")
        esit(S.liste([]).isEmpty, true, "liste boş")
        esit(S.liste([void, broken, held, e, w]).count, 3, "liste en çok 3")

        // ── Odak (pilot `focusZone`): puanlanan › son sonuçlanan › en yakın bekleyen
        esit(S.odak([w, e, held])?.id, e.id, "odak: puanlanan önce")
        esit(S.odak([w, held, broken])?.st, "broken", "odak: puanlanan yoksa son sonuçlanan (resT büyük GEÇTİ)")
        esit(S.odak([w, void])?.id, w.id, "odak: VOID sınanmış değil → bekleyen")
        esit(S.odak([void]) == nil, true, "odak: yalnız VOID → yok")
        let uzak = S.Bolge(id: "u", n: 9, side: "R", st: "wait", okuma: "KABUL", y0: 1, y1: 2, ol: w.ol, lockT: 0, lockP: 1, touchT: nil, touchP: nil,
                           resT: nil, closes: nil, bestAtr: nil, uzaklikAtr: 5, uzaklikFiyat: 2000, tutmaEsigi: 1, kirilmaKapanisi: 2, puanMumu: 6, dogru: nil)
        let uzakliksiz = S.Bolge(id: "x", n: 8, side: "R", st: "wait", okuma: "KABUL", y0: 1, y1: 2, ol: w.ol, lockT: 0, lockP: 1, touchT: nil, touchP: nil,
                                 resT: nil, closes: nil, bestAtr: nil, uzaklikAtr: nil, uzaklikFiyat: nil, tutmaEsigi: 1, kirilmaKapanisi: 2, puanMumu: 6, dogru: nil)
        esit(S.odak([uzak, w, uzakliksiz])?.id, w.id, "odak: bekleyende sunucunun ATR uzaklığı en küçük; uzaklıksız (OFFLINE) sayılmaz")
        esit(S.odak([uzakliksiz]) == nil, true, "odak: yalnız uzaklıksız bekleyen → yok (uydurma yok)")

        // ── Bant (P04 kuralı)
        let b = S.bantlar([w, e, held, void], pencereBasMs: 1762490000000)
        esit(b.map(\.rol), [.destek, .direnc, .soluk], "bant: aktifler taraf rengi, sonuçlanan penceredeyse soluk, VOID penceresi dışında düşer")
        esit(b.map(\.dolgu), [0.16, 0.16, 0.10], "bant dolguları .16 · .10 (P04)")
        esit(S.bantlar([held], pencereBasMs: nil).isEmpty, true, "pencere yoksa biten bant yok")
        esit(S.bantlar([w], pencereBasMs: nil).count, 1, "pencere yokken aktif bant çizilir")
        esit(b[0].ust == 97420.5 && b[0].alt == 97150, true, "bant üst/alt sıralı")
        esit(S.taslakBandi(y0: 97420.5, y1: 97150), S.Bant(id: "taslak", ust: 97420.5, alt: 97150, rol: .taslak, dolgu: 0.22), "taslak bandı amber .22, ters uçlar düzelir")
        esit(S.taslakBandi(y0: tAcik.taslak!.y0, y1: tAcik.taslak!.y1).ust, 97420.5, "fikstür taslağı")

        // ── Panel kipi (öncelik)
        esit(S.panel(okumaDustu: true, grafikCevrimdisi: false, onizlemeVar: true, onizlemeNeden: nil, kayitBekleniyor: true, taslakVar: true, serbest: 3), .cevrimdisi,
             "panel: okuma düştü her şeyi ezer")
        esit(S.panel(okumaDustu: false, grafikCevrimdisi: true, onizlemeVar: true, onizlemeNeden: nil, kayitBekleniyor: false, taslakVar: true, serbest: 3), .cevrimdisi,
             "panel: grafik OFFLINE taslağı ezer")
        esit(S.panel(okumaDustu: false, grafikCevrimdisi: false, onizlemeVar: true, onizlemeNeden: kOffline.neden, kayitBekleniyor: false, taslakVar: false, serbest: 3), .cevrimdisi,
             "panel: önizleme OFFLINE → ÇEVRİMDIŞI")
        esit(S.panel(okumaDustu: false, grafikCevrimdisi: false, onizlemeVar: true, onizlemeNeden: nil, kayitBekleniyor: true, taslakVar: true, serbest: 3), .kayit,
             "panel: kayıt bekleniyor taslaktan önce")
        esit(S.panel(okumaDustu: false, grafikCevrimdisi: false, onizlemeVar: true, onizlemeNeden: "MAXZ", kayitBekleniyor: false, taslakVar: true, serbest: 0), .taslak,
             "panel: taslak varken kilit nedeni kartta (ret satırı)")
        esit(S.panel(okumaDustu: false, grafikCevrimdisi: false, onizlemeVar: true, onizlemeNeden: "HAZIR_DEGIL", kayitBekleniyor: false, taslakVar: false, serbest: 3),
             .kilit(neden: "HAZIR_DEGIL"), "panel: seri yetersiz")
        esit(S.panel(okumaDustu: false, grafikCevrimdisi: false, onizlemeVar: true, onizlemeNeden: kDolu.neden, kayitBekleniyor: false, taslakVar: false, serbest: kDolu.serbest),
             .kilit(neden: "TUR_DOLU"), "panel: fikstür TUR_DOLU")
        esit(S.panel(okumaDustu: false, grafikCevrimdisi: false, onizlemeVar: true, onizlemeNeden: "·yeni·", kayitBekleniyor: false, taslakVar: false, serbest: 3),
             .kilit(neden: "·yeni·"), "panel: bilinmeyen neden de kilit")
        esit(S.panel(okumaDustu: false, grafikCevrimdisi: false, onizlemeVar: true, onizlemeNeden: taslaksiz.neden, kayitBekleniyor: false, taslakVar: false, serbest: taslaksiz.serbest),
             .bos(serbest: 3), "panel: fikstür taslaksız → boş ipucu 3 yuva")
        esit(S.panel(okumaDustu: false, grafikCevrimdisi: false, onizlemeVar: true, onizlemeNeden: nil, kayitBekleniyor: false, taslakVar: false, serbest: nil),
             .bos(serbest: nil), "panel: serbest yoksa — (uydurma sayı yok)")
        esit(S.panel(okumaDustu: false, grafikCevrimdisi: false, onizlemeVar: false, onizlemeNeden: nil, kayitBekleniyor: false, taslakVar: false, serbest: nil),
             .yukleniyor, "panel: önizleme gelmedi → bağlanıyor (ara hâl 1)")
        esit(S.panel(okumaDustu: false, grafikCevrimdisi: false, onizlemeVar: false, onizlemeNeden: nil, kayitBekleniyor: true, taslakVar: false, serbest: nil),
             .kayit, "panel: kayıt bekleniyor bağlanıyordan önce (görünür durum var)")
        esit(S.panel(okumaDustu: false, grafikCevrimdisi: false, onizlemeVar: true, onizlemeNeden: nil, kayitBekleniyor: kilitli.kayitBekleniyor, taslakVar: false, serbest: kilitli.sayac.serbest),
             .kayit, "panel: fikstür kilitli → kayıt bekleniyor")

        // ── Kilit / ret sözleri
        esit(S.kilitAnahtari("MAXZ"), "sk.train.p17.ret.MAXZ", "kilit MAXZ = 400 sözü")
        esit(S.kilitAnahtari("TUR_DOLU"), "sk.train.p17.ret.TUR_DOLU", "kilit TUR_DOLU = 400 sözü")
        esit(S.kilitAnahtari("HAZIR_DEGIL"), "sk.train.p17.kilit.HAZIR_DEGIL", "kilit HAZIR_DEGIL")
        esit(S.kilitAnahtari("OFFLINE"), "sk.train.p17.kilit.OFFLINE", "kilit OFFLINE")
        esit(S.kilitAnahtari("·yeni·") == nil, true, "bilinmeyen kilit nedeni sözsüz")
        for r in ["MAXZ", "FIYATI_KAPSIYOR", "FIYATA_YAKIN", "TUR_DOLU", "ZIYARET_YOK"] {
            esit(S.retAnahtari(r), "sk.train.p17.ret." + r, "ret \(r) → p17.ret")
        }
        esit(S.retAnahtari("·yeni·") == nil, true, "bilinmeyen ret sözsüz (genel 400 satırı)")
        esit(S.retAnahtari(tZiyaret.taslak!.ret!), "sk.train.p17.ret.ZIYARET_YOK", "fikstür ZIYARET_YOK sözü")
        esit(S.retAnahtari(tYakin.taslak!.ret!), "sk.train.p17.ret.FIYATA_YAKIN", "fikstür FIYATA_YAKIN sözü")

        // ── Tuşlar
        esit(S.tusSirasi, ["KABUL", "RET", "YENIDEN"], "üç tuş sırası KABUL · RET · YENİDEN")
        esit(S.tusAcik(kilitAcik: tAcik.kilitAcik, ret: tAcik.taslak?.ret, mesgul: false, cevrimdisi: false), true, "fikstür taslak açık → tuş açık")
        esit(S.tusAcik(kilitAcik: tZiyaret.kilitAcik, ret: tZiyaret.taslak?.ret, mesgul: false, cevrimdisi: false), false, "ZIYARET_YOK → tuş kapalı")
        esit(S.tusAcik(kilitAcik: kDolu.kilitAcik, ret: kDolu.taslak?.ret, mesgul: false, cevrimdisi: false), false, "TUR_DOLU → tuş kapalı")
        esit(S.tusAcik(kilitAcik: true, ret: nil, mesgul: true, cevrimdisi: false), false, "istek sürerken kapalı")
        esit(S.tusAcik(kilitAcik: true, ret: nil, mesgul: false, cevrimdisi: true), false, "çevrimdışı kapalı")
        esit(S.tusAcik(kilitAcik: true, ret: "·yeni·", mesgul: false, cevrimdisi: false), false, "tanınmayan ret de kapatır")
        esit(S.tusAcik(kilitAcik: false, ret: nil, mesgul: false, cevrimdisi: false), false, "Server kilit kapalı → kapalı")

        // ── Çizim kilidi
        esit(S.cizimKilitli(cevrimdisi: false, kilitAcik: true, cizimAraligi: true), false, "çizim açık")
        esit(S.cizimKilitli(cevrimdisi: true, kilitAcik: true, cizimAraligi: true), true, "çevrimdışı kilitli")
        esit(S.cizimKilitli(cevrimdisi: false, kilitAcik: false, cizimAraligi: true), true, "Server kapalı → kilitli")
        esit(S.cizimKilitli(cevrimdisi: false, kilitAcik: nil, cizimAraligi: true), true, "önizleme yok → kilitli (pilot ready)")
        esit(S.cizimKilitli(cevrimdisi: false, kilitAcik: true, cizimAraligi: false), true, "4SA bakışında çizim kilitli")

        // ── Taslak tarafı (P04 kuralı, Server `bolgeYargisi`)
        esit(S.taslakTarafi(bas: 100, son: 120, canliY: 90), "S", "bant fiyatın altında (y büyük) → DESTEK")
        esit(S.taslakTarafi(bas: 100, son: 120, canliY: 200), "R", "bant fiyatın üstünde → DİRENÇ")
        esit(S.taslakTarafi(bas: 100, son: 120, canliY: nil) == nil, true, "fiyat y'si yok → etiket yok")

        karneSinavi()

        if hata == 0 { print("PROBE ✅ \(iddia) iddia") } else { exit(1) }
    }

    // ── I-P17b · karne + defter (Server sayıları; istemci yalnız biçim) ─────────────────────
    typealias K = SKP17KarneSunum
    static let ksoz = K.Sozluk(dil: .en, t: { _, v in v })
    static let ksozTr = K.Sozluk(dil: .tr, t: { _, v in v })

    static func z(_ n: Double, _ side: String, _ st: String, _ okuma: String?, fitil: Double?, dogru: Bool?) -> SKHamJSON {
        .nesne(["n": .sayi(n), "side": .metin(side), "st": .metin(st), "okuma": okuma.map { .metin($0) } ?? .yok,
                "ol": .nesne(["fitil": fitil.map { .sayi($0) } ?? .yok]), "dogru": dogru.map { .mantik($0) } ?? .yok])
    }

    static func karneSinavi() {
        let zs = [z(1, "S", "held", "RET", fitil: 0.62, dogru: true), z(2, "R", "broken", "KABUL", fitil: nil, dogru: false),
                  z(3, "S", "void", "RET", fitil: 0.5, dogru: nil), z(4, "R", "wait", "?", fitil: 1.2, dogru: nil)]
        let s = K.bolgeSatirlari(zs, soz: ksoz)
        esit(s.count, 4, "tablo satır sayısı = kayıt")
        esit(s[0].ad, K.Hucre(metin: "S1", rol: .veri), "S destek rengi")
        esit(s[1].ad, K.Hucre(metin: "R2", rol: .zarar), "R direnç rengi")
        esit(s[0].okuma.metin, "REJECTED", "RET sözü")
        esit(s[1].okuma.metin, "ACCEPTED", "KABUL sözü")
        esit(s[3].okuma.metin, "—", "bilinmeyen okuma «—»")
        esit(s[0].fitil.metin, "62%", "fitil oran → %")
        esit(s[1].fitil.metin, "—", "fitil yok «—»")
        esit(s[3].fitil.metin, "—", "fitil aralık dışı «—»")
        esit(s[0].sonuc, K.Hucre(metin: "TURNED", rol: .veri), "DÖNDÜ veri")
        esit(s[1].sonuc, K.Hucre(metin: "THROUGH", rol: .zarar), "GEÇTİ zarar")
        esit(s[2].sonuc, K.Hucre(metin: "VOID · NO DATA", rol: .soluk), "VOID soluk")
        esit(s[0].isaret, K.Hucre(metin: "RIGHT", rol: .kazanc), "doğru yalnız sunucu yazınca")
        esit(s[1].isaret, K.Hucre(metin: "WRONG", rol: .zarar), "yanlış")
        esit(s[2].isaret, K.Hucre(metin: "—", rol: .soluk), "sonuçsuz «—»")
        esit(K.bolgeSatirlari([.nesne(["n": .metin("x")]), .metin("y")], soz: ksoz).count, 0, "bozuk kayıt düşer")
        esit(K.voidDipnotlari(zs, soz: ksoz), ["S3: no trade record for its touch. VOID, no points."], "VOID dipnotu bölge başına")
        esit(K.voidDipnotlari([zs[0]], soz: ksoz).count, 0, "VOID yoksa dipnot yok")

        let t = K.TurGirdisi(okunan: 3, ulasti: 2, dogruA: 1, dogruB: 2, retA: 1, retB: 2, kabulA: 0, kabulB: 0, kilitAtr: 319.28, voidN: 1)
        let say = K.sayilar(t, soz: ksoz)
        esit(say.map(\.etiket), ["CALLED", "REACHED BY PRICE", "READ RIGHT", "REJECTED → TURNED", "ACCEPTED → NO TURN", "ATR AT LOCK · AVG", "VOID"], "kare 4 satır sırası")
        esit(say.map(\.deger.metin), ["3", "2", "1 / 2", "1 / 2", "—", "$319.28", "1"], "kare 4 değerler")
        esit(say[2].deger.rol, .kazanc, "DOĞRU OKUMA okumanın sonucu (S7)")
        esit(say[4].deger.rol, .soluk, "b = 0 «—» soluk")
        esit(say[5].deger.rol, .veri, "ATR veri")
        let bos = K.sayilar(K.TurGirdisi(okunan: 0, ulasti: 0, dogruA: 0, dogruB: 0, retA: 0, retB: 0, kabulA: 0, kabulB: 0, kilitAtr: nil, voidN: 0), soz: ksoz)
        esit(bos.count, 6, "VOID 0 iken satır yok")
        esit(Set(bos.map(\.deger.metin)), ["—"], "okuma yokken hepsi «—»")
        esit(K.sayilar(t, soz: ksozTr)[5].deger.metin, "$319,28", "TR ondalık")
        esit(K.okunanVar(["tur": .nesne(["okunan": .sayi(1)])]), true, "okuma var")
        esit(K.okunanVar(["tur": .nesne(["okunan": .sayi(0)])]), false, "okuma yok")
        esit(K.okunanVar(nil), false, "karne yok")

        func kap(_ d: String, void v: Bool = false) -> K.Kapanis {
            K.kapanis(seferDurumu: d, turVoid: v, turCumlesi: "TUR", sureSatiri: "SURE", seriSatiri: "SERI", soz: ksoz)
        }
        esit(kap("ACIK"), K.Kapanis(rozet: K.Hucre(metin: "OPEN", rol: .soluk), aciklama: "TUR"), "açık")
        esit(kap("ACIK", void: true).rozet.metin, "OPEN", "açık sefer VOID demez")
        esit(kap("SURESI_DOLDU"), K.Kapanis(rozet: K.Hucre(metin: "EXPIRED", rol: .soluk), aciklama: "SURE"), "süre doldu")
        esit(kap("SURESI_DOLDU", void: true).rozet.metin, "EXPIRED", "süre önce gelir")
        esit(kap("BITTI", void: true), K.Kapanis(rozet: K.Hucre(metin: "VOID · NO DATA", rol: .vurgu), aciklama: nil), "tur VOID: seri yok")
        esit(kap("VOID").rozet.metin, "VOID · NO DATA", "sefer VOID")
        esit(kap("BITTI"), K.Kapanis(rozet: K.Hucre(metin: "Daily Streak", rol: .kazanc), aciklama: "SERI"), "bitti: seri")
        esit(kap("·bilinmeyen·"), K.Kapanis(rozet: K.Hucre(metin: "—", rol: .soluk), aciklama: nil), "tanınmayan durum")

        let hazir = K.DersGirdisi(okunan: 6, puanlanan: 5, dogruSayisi: 3, dogruOk: 3, dogruN: 5, ortFitil: 0.558, ortZiyaret: 2.4, hicUlasilmadi: 1, kilitAtr: 319.28)
        let d = K.ders(hazir, soz: ksoz)
        esit(d.baslik, "AFTER 5 SCORED ZONES", "ders başlığı sunucu sayısı")
        esit(d.dogru, K.Hucre(metin: "3 / 5", rol: .kazanc), "büyük değer")
        esit(d.sayilar.map(\.deger.metin), ["56%", "2.4", "1", "$319.28"], "kare 5 değerler")
        esit(d.bos == nil, true, "hazırken bekleme yok")
        let bek = K.ders(K.DersGirdisi(okunan: 9, puanlanan: 2, dogruSayisi: 1, dogruOk: nil, dogruN: nil, ortFitil: nil, ortZiyaret: nil, hicUlasilmadi: 7, kilitAtr: nil), soz: ksoz)
        esit(bek.baslik, "READ RESULTS", "hazır değil başlığı")
        esit(bek.dogru, K.Hucre(metin: "—", rol: .soluk), "hazır değil büyük değer")
        esit(Set(bek.sayilar.map(\.deger.metin)), ["—"], "hazır değil dört satır «—» (hicUlasilmadi dahil)")
        esit(bek.bos, "The sentence comes after 3 scored zones, from your own reads. Scored so far: 2.", "bekleme sözü puanlanan")
        esit(K.tumTurlar(hazir, soz: ksoz), "6 called · 5 scored · 3 right", "TÜM TURLAR")
        esit(K.tumTurlar(nil, soz: ksoz), "—", "ders karnesi yok")
        esit(K.tumTurlar(K.DersGirdisi(okunan: 0, puanlanan: 0, dogruSayisi: 0, dogruOk: nil, dogruN: nil, ortFitil: nil, ortZiyaret: nil, hicUlasilmadi: 0, kilitAtr: nil), soz: ksoz), "—", "okuma yok")
        esit(K.atr(nil, dil: .en), "—", "ATR yok")

        // Defter (`SKDefterSunum.p17Satirlari`): ekranla aynı söz ve rol; açık turda satır yok.
        let dsoz = SKDefterSozlugu(dil: .en, t: { _, v in v }, cogul: { _, m, _ in m }, buyukHarf: { $0 })
        esit(SKDefterSunum.p17Satirlari(nil, sozluk: dsoz).count, 0, "sonuç yok: satır yok")
        let satirlar = SKDefterSunum.p17Satirlari(["bolgeKayitlari": .dizi(zs + [.metin("bozuk")])], sozluk: dsoz)
        esit(satirlar.count, 4, "defter bölge başına satır, bozuk düşer")
        for (i, st) in ["held", "broken", "void", "wait"].enumerated() {
            guard case .sutunlar(let sol, let sag) = satirlar[i] else { yaz("D2", "defter satırı sütun değil"); continue }
            let a = S.durumAnahtari(st)
            esit(sol[2].metin, a.1, "defter durum sözü ekranla aynı: \(st)")
            esit(sol[2].rol.rawValue, S.durumRolu(st).rawValue, "defter durum rolü ekranla aynı: \(st)")
            esit(sag.count, 1, "defter sağ sütun")
        }
        if case .sutunlar(let sol, let sag) = satirlar[0] {
            esit(sol[0].metin, "S1", "defter ad")
            esit(sol[0].rol, .veri, "defter S rengi")
            esit(sol[1].metin, "REJECTED", "defter okuma")
            esit(sag[0].metin, "RIGHT", "defter doğru")
        }
        if case .sutunlar(_, let sag) = satirlar[1] { esit(sag[0].metin, "WRONG", "defter yanlış") }
        if case .sutunlar(_, let sag) = satirlar[2] { esit(sag[0].metin, "—", "defter sonuçsuz") }
    }
}
