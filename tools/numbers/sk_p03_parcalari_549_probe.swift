// sk_p03_parcalari_549_probe.swift — iOS Brif 549 (R3 I7) P03 parçaları saf katmanı DAVRANIŞ sınavı.
// `sk_p03_parcalari_549_guard.py` bunu `SKP03Parcalari.swift`in `P03-SAF:BAS…SON` bloğu + çekirdek (`SKSayi` ·
// `SKSanalDolar` …) + dosyadan kesilen `SKHamJSON` · `SKM3Bicim` ile swiftc'de derler. Fikstürün `izleme` satırları ve
// `karneler`i Server `p03Izleme` · `cagriKarnesi`nin GERÇEK çıktısıdır (tsx); beklenenler pilot P03-T014 kuralından elle.
// Satır başı yasa adıdır (D1 çözüm · D2 çıktı); çıkış 0 = her vaka beklenenle birebir.
import Foundation

struct FUz: Decodable { let yuzde: Double; let fiyat: Double }
struct FSatir: Decodable {
    let sembol: String
    let ust: Double
    let alt: Double
    let fiyat: Double
    let yukariUzaklik: FUz
    let asagiUzaklik: FUz
    let hal: String
    let disariYon: Int?
    let puanlanan: Int?
    let puanMumu: Int
    let olayMumuMs: Double?
}
struct FTur: Decodable { let sembol: String; let yon: Int?; let secim: String? }
struct FBek: Decodable { let senaryo: String; let sembol: String; let dil: String; let beklenen: String; let rol: String }
struct FUzaklik: Decodable { let yuzde: Double; let fiyat: Double; let referans: Double; let disarida: Bool; let en: String; let tr: String }
struct FUzYuzde: Decodable { let yuzde: Double; let en: String; let tr: String }
struct FSayac: Decodable { let kalan: Double?; let cagri: Double?; let oran: Double? }
struct FBekleme: Decodable { let bitisler: [Double]; let acildi: Double?; let simdi: Double; let bas: Double?; let metin: String? }
struct FGrafik: Decodable { let cagri: String?; let secili: String?; let puan: String?; let beklenen: String? }
struct FSeviye: Decodable { let seviye: Double?; let ust: Double?; let alt: Double?; let ayri: Bool }
struct FIsaret: Decodable { let ms: Double?; let yon: Int?; let zaman: Double?; let yukari: Bool? }
struct FUclu: Decodable { let karne: String?; let beklenen: [String]; let seferAcik: Bool?; let cumleVar: Bool? }

struct Fikstur: Decodable {
    let izleme: [String: [FSatir]?]
    let turlar: [String: [FTur]]
    let karneler: [String: [String: SKHamJSON]]
    let sekme: [FBek]
    let izlemeBeklenen: [FBek]
    let uzaklik: [FUzaklik]
    let uzaklikYuzde: [FUzYuzde]
    let sayac: [FSayac]
    let bekleme: [FBekleme]
    let grafik: [FGrafik]
    let seviye: [FSeviye]
    let isaret: [FIsaret]
    let uclu: [FUclu]
    let kisa: [[String]]
}

typealias S = SKP03Sunum

func satir(_ r: FSatir) -> S.Satir {
    S.Satir(sembol: r.sembol, ust: r.ust, alt: r.alt, fiyat: r.fiyat, yukariYuzde: r.yukariUzaklik.yuzde, yukariFiyat: r.yukariUzaklik.fiyat,
            asagiYuzde: r.asagiUzaklik.yuzde, asagiFiyat: r.asagiUzaklik.fiyat, hal: r.hal, disariYon: r.disariYon,
            puanlanan: r.puanlanan, puanMumu: r.puanMumu, olayMumuMs: r.olayMumuMs)
}

func kanon(_ s: S.Sekme) -> String {
    switch s {
    case .kirilim(let ok): return "kirilim|" + ok
    case .puan(let sayac): return "puan|" + sayac
    case .disarida(let ok): return "disarida|" + ok
    case .uzaklik(let m): return "uzaklik|" + m
    }
}

func kanon(_ i: S.Izleme) -> String {
    switch i {
    case .izliyor(let d): return "izliyor|" + d
    case .kirilim(let ok): return "kirilim|" + ok
    case .puanlaniyor(let ok, let secim, let sayac): return "puanlaniyor|\(ok)|\(secim ?? "")|\(sayac)"
    case .disarida(let ok): return "disarida|" + ok
    }
}

@main
struct Probe {
    static func main() {
        let a = CommandLine.arguments
        guard a.count > 1, let veri = FileManager.default.contents(atPath: a[1]) else {
            print("D1 fikstür okunamadı"); exit(1)
        }
        let f: Fikstur
        do { f = try JSONDecoder().decode(Fikstur.self, from: veri) } catch {
            print("D1 fikstür çözülemedi: \(error)"); exit(1)
        }
        var hata = 0
        func yaz(_ s: String) { print("D2 " + s); hata += 1 }
        func dil(_ d: String) -> SKParaDili { d == "tr" ? .tr : .en }
        func bul(_ b: FBek) -> (S.Satir, S.Tur?)? {
            guard let rows = f.izleme[b.senaryo] ?? nil, let r = rows.first(where: { $0.sembol == b.sembol }) else { return nil }
            let t = f.turlar[b.senaryo]?.first { $0.sembol == b.sembol }.map { S.Tur(sembol: $0.sembol, yon: $0.yon, secim: $0.secim) }
            return (satir(r), t)
        }

        // Sekme sözü + rolü (pilot :702-710 · Server 542 K5: puanlanan 0 → SCORING 0/5).
        for b in f.sekme {
            guard let (s, t) = bul(b) else { print("D1 sekme \(b.senaryo)/\(b.sembol): satır yok"); hata += 1; continue }
            let k = S.sekme(s, tur: t, dil: dil(b.dil))
            if kanon(k) != b.beklenen { yaz("sekme \(b.senaryo)/\(b.sembol)/\(b.dil): \(kanon(k)) ≠ \(b.beklenen)") }
            if S.sekmeRolu(k).rawValue != b.rol { yaz("sekme rolü \(b.senaryo)/\(b.sembol): \(S.sekmeRolu(k).rawValue) ≠ \(b.rol)") }
        }
        // İzleme hâl tablosu (pilot :724-730 · brif: izliyor soluk · puanlanıyor amber · dışarıda amber + veri).
        for b in f.izlemeBeklenen {
            guard let (s, t) = bul(b) else { print("D1 izleme \(b.senaryo)/\(b.sembol): satır yok"); hata += 1; continue }
            let i = S.izleme(s, tur: t, dil: dil(b.dil))
            if kanon(i) != b.beklenen { yaz("izleme \(b.senaryo)/\(b.sembol)/\(b.dil): \(kanon(i)) ≠ \(b.beklenen)") }
            let r = S.izlemeRolu(i)
            if "\(r.soz.rawValue)/\(r.deger.rawValue)" != b.rol { yaz("izleme rolü \(b.senaryo)/\(b.sembol): \(r.soz.rawValue)/\(r.deger.rawValue) ≠ \(b.rol)") }
        }
        // OFFLINE: Server null verir → fikstürde null kalır (istemci satır uydurmaz).
        if (f.izleme["offline"] ?? nil) != nil { yaz("offline senaryosu null değil") }
        // Uzaklık (pilot :719): içeride yüzde + $fiyat, dışarıda yalnız yüzde.
        // Dolar farkının hanesi sembol fiyatının hanesi (canlı pencere 21:52: TR «$164,000» 164 bin gibi okunuyordu).
        for u in f.uzaklik {
            for (d, bek) in [(SKParaDili.en, u.en), (.tr, u.tr)] {
                let r = S.uzaklik(yuzde: u.yuzde, fiyat: u.fiyat, referans: u.referans, dil: d)
                if r.disarida != u.disarida || r.metin != bek { yaz("uzaklık \(u.yuzde)/\(d): \(r) ≠ \(u.disarida) \(bek)") }
            }
        }
        // Karar bekleniyor = BEKLIYOR + seçim yok (KARAR 145 iki renk).
        for (b, s, bek) in [(true, nil, true), (true, "YOK", false), (true, "BEKLE", false), (false, nil, false)] as [(Bool, String?, Bool)]
            where S.kararBekliyorMu(bekliyor: b, secim: s) != bek {
            yaz("karar bekliyor \(b)/\(s ?? "nil") ≠ \(bek)")
        }
        for u in f.uzaklikYuzde {
            if S.yuzde(u.yuzde, hane: 3, dil: .en) != u.en || S.yuzde(u.yuzde, hane: 3, dil: .tr) != u.tr {
                yaz("yüzde \(u.yuzde): \(S.yuzde(u.yuzde, hane: 3, dil: .en)) / \(S.yuzde(u.yuzde, hane: 3, dil: .tr)) ≠ \(u.en) / \(u.tr)")
            }
        }
        // Sayaç oranı (pilot :694 `sec/CALL_S`, sec = ceil).
        for c in f.sayac {
            let o = S.sayacOrani(kalanSn: c.kalan, cagriSn: c.cagri)
            let ayni = (o == nil && c.oran == nil) || (o != nil && c.oran != nil && abs(o! - c.oran!) < 1e-12)
            if !ayni { yaz("sayaç \(String(describing: c.kalan))/\(String(describing: c.cagri)): \(String(describing: o)) ≠ \(String(describing: c.oran))") }
        }
        // Bekliyor iki renk (KARAR 145).
        if S.bekliyorRolu(kararBekliyor: true) != .amber || S.bekliyorRolu(kararBekliyor: false) != .soluk {
            yaz("bekliyor rolleri: karar \(S.bekliyorRolu(kararBekliyor: true)) · piyasa \(S.bekliyorRolu(kararBekliyor: false)) ≠ amber · soluk")
        }
        for b in f.bekleme {
            let bas = S.beklemeBasiMs(cagriBitisleri: b.bitisler, seferAcildiMs: b.acildi)
            if bas != b.bas { yaz("bekleme başı \(b.bitisler): \(String(describing: bas)) ≠ \(String(describing: b.bas))") }
            let m = S.beklemeMetni(basMs: bas, simdiMs: b.simdi)
            if m != b.metin { yaz("bekleme metni \(b.simdi): \(m ?? "nil") ≠ \(b.metin ?? "nil")") }
        }
        // Grafik sembolü önceliği: çağrı › seçili › puanlanan › ilk.
        let sembol = ["BTC", "ETH", "SOL"]
        for g in f.grafik {
            let satirlar = sembol.map { s in
                S.Satir(sembol: s, ust: 2, alt: 1, fiyat: 1.5, yukariYuzde: 1, yukariFiyat: 1, asagiYuzde: 1, asagiFiyat: 1,
                        hal: s == g.puan ? "puanlaniyor" : "izliyor", disariYon: nil, puanlanan: s == g.puan ? 1 : nil, puanMumu: 5, olayMumuMs: nil)
            }
            let r = S.grafikSembolu(cagri: g.cagri, secili: g.secili, satirlar: satirlar, semboller: sembol)
            if r != g.beklenen { yaz("grafik sembolü \(g): \(r ?? "nil") ≠ \(g.beklenen ?? "nil")") }
        }
        for v in f.seviye where S.seviyeAyri(v.seviye, ust: v.ust, alt: v.alt) != v.ayri {
            yaz("seviye ayrı \(String(describing: v.seviye)) \(String(describing: v.ust)) \(String(describing: v.alt)) ≠ \(v.ayri)")
        }
        for v in f.isaret {
            let r = S.isaret(olayMumuMs: v.ms, yon: v.yon)
            if r?.zamanSn != v.zaman || r?.yukari != v.yukari { yaz("işaret \(String(describing: v.ms))/\(String(describing: v.yon)): \(String(describing: r))") }
        }
        // Üçlü: sunucunun karnesi; kırılım 0 / karne yok → «—»; roller metin · veri · zarar.
        for u in f.uclu {
            let k = u.karne.flatMap { f.karneler[$0] } ?? [:]
            for d in [SKParaDili.en, .tr] {
                let r = S.uclu(kirilim: k["kirilim"]?.sayi, tuttu: k["tuttu"]?.sayi, geriDondu: k["geriDondu"]?.sayi,
                               seferAcik: u.seferAcik ?? false, cumleVar: u.cumleVar ?? false, dil: d)
                if [r.kirilim, r.tuttu, r.geriDondu] != u.beklenen { yaz("üçlü \(u.karne ?? "nil") açık=\(u.seferAcik ?? false) cümle=\(u.cumleVar ?? false)/\(d): \(r) ≠ \(u.beklenen)") }
            }
        }
        let rr = S.ucluRolleri
        if rr.kirilim != .metin || rr.tuttu != .veri || rr.geriDondu != .zarar { yaz("üçlü rolleri \(rr) ≠ metin · veri · zarar") }
        for k in f.kisa where S.kisa(k[0]) != k[1] { yaz("kısa \(k[0]): \(S.kisa(k[0])) ≠ \(k[1])") }
        // KARAR 145 rol tablosu (şerit + defter): BEKLIYOR + yazılmış seçim soluk; seçim yok amber; öteki durumlar aynı.
        for (dd, y, bek) in [(SKTrainTurDurumu.bekliyor, false, SKDefterRol.amber), (.bekliyor, true, .soluk), (.acik, true, .vurgu),
                             (.kapandi, true, .soluk), (.acik, false, .vurgu)] where SKDefterSunum.durumRolu(dd, secimYazili: y) != bek {
            yaz("durum rolü \(dd)/\(y) ≠ \(bek)")
        }
        if SKDefterSunum.durumRolu(.bekliyor) != .amber { yaz("durum rolü varsayılanı amber değil (öteki dersler değişir)") }
        for (g, bek) in [(["secim": SKHamJSON.metin("YOK")], true), (["secim": .metin("BEKLE")], true), (["secim": .yok], false),
                         ([:], false)] as [([String: SKHamJSON], Bool)] where SKDefterSunum.secimYazili(g) != bek {
            yaz("seçim yazılı \(g) ≠ \(bek)")
        }
        if SKDefterSunum.secimYazili(nil) { yaz("seçim yazılı nil → true") }
        // K9 a: sıradaki kırılım (pilot next=(idx%ROUND)+1).
        for (n, t, bek) in [(0, 5, "1/5"), (2, 5, "3/5"), (5, 5, "1/5"), (7, 5, "3/5")] as [(Int, Int?, String)]
            where S.siradaki(sayilan: n, tur: t, dil: .en) != bek {
            yaz("sıradaki \(n)/\(String(describing: t)) ≠ \(bek)")
        }
        if S.siradaki(sayilan: 1, tur: nil, dil: .en) != "—" { yaz("sıradaki ROUND yokken «—» değil") }
        // K9 c: dolgu son n mumun ilkinden (pilot i0); mum yetmezse yok.
        let ac = [0.0, 900, 1800, 2700, 3600]
        if let b = SKTrainIsaretSunum.baslangicMumlari(son: 3, acilislar: ac), b.ilk == 1800, b.onceki == 900 {} else { yaz("bant başlangıcı son 3 ≠ 1800/900") }
        if let b = SKTrainIsaretSunum.baslangicMumlari(son: 5, acilislar: ac), b.ilk == 0, b.onceki == nil {} else { yaz("bant başlangıcı son 5 ≠ 0/nil") }
        if SKTrainIsaretSunum.baslangicMumlari(son: 6, acilislar: ac) != nil { yaz("bant başlangıcı mum yetmezken nil değil") }
        // K3: işaret çizgi etiketinin dışına (▲ yukarı, ▼ aşağı); çizgi uzaksa yerinde.
        if SKTrainIsaretSunum.isaretY(uc: 100, yukari: true, pay: 8, cizgiler: [300], etiket: 18) != 92 { yaz("işaret y çizgisizken 92 değil") }
        if SKTrainIsaretSunum.isaretY(uc: 100, yukari: true, pay: 8, cizgiler: [95], etiket: 18) != 82 { yaz("▲ etiketin üstüne itilmedi (82)") }
        if SKTrainIsaretSunum.isaretY(uc: 100, yukari: false, pay: 8, cizgiler: [105], etiket: 18) != 118 { yaz("▼ etiketin altına itilmedi (118)") }
        // d5 · sembol geçişi (canlı 22:47): yüklenen anahtar şimdiki değilse grafiğe mum gitmez (eski seri yeni sembole yazılmaz).
        let m3 = [1, 2, 3]
        for (ad, yuklu, simdi, bek) in [("P03 sekme BTC→ETH", "BTC|15m", "ETH|15m", 0), ("P02 teklif SOL → SYM BTC", "SOL|15m", "BTC|15m", 0),
                                        ("P04 sabit sembol", "BTC|5m", "BTC|5m", 3), ("ilk yükleme", "", "BTC|15m", 0),
                                        ("aralık değişimi", "BTC|15m", "BTC|5m", 0)]
            where SKTrainSembolGecisi.mumlar(m3, yukluAnahtar: yuklu, anahtar: simdi).count != bek {
            yaz("sembol geçişi \(ad) ≠ \(bek) mum")
        }
        // Olay mumu işaretinin fiyatı: grafiğin mumu, ▲ fitil üstü (high) · ▼ fitil altı (low); mum yoksa yok (pilot :607-611).
        let mm = [SKTrainIsaretSunum.Mum(acilis: 900, high: 105, low: 95), SKTrainIsaretSunum.Mum(acilis: 1800, high: 110, low: 99)]
        for (z, y, bek) in [(1800.0, true, 110.0), (1800.0, false, 99.0), (900.0, true, 105.0), (2700.0, true, nil)] as [(Double, Bool, Double?)]
            where SKTrainIsaretSunum.fiyat(zamanSn: z, yukari: y, mumlar: mm) != bek {
            yaz("işaret fiyatı \(z)/\(y) ≠ \(String(describing: bek))")
        }
        if hata > 0 { exit(1) }
        print("PROBE ✅ sekme \(f.sekme.count) · izleme \(f.izlemeBeklenen.count) · uzaklık \(f.uzaklik.count) · sayaç \(f.sayac.count) · bekleme \(f.bekleme.count) · grafik \(f.grafik.count) · seviye \(f.seviye.count) · işaret \(f.isaret.count) · üçlü \(f.uclu.count) (EN+TR)")
    }
}
