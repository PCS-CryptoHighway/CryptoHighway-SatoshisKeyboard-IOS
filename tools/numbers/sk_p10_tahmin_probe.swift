//
//  sk_p10_tahmin_probe.swift
//  I-P10a · P10 bağlama saf katmanı (`SKP10Saf`, `SKP10Parcalari.swift` P10-SAF bloğu) davranış sınavı —
//  `sk_p10_tahmin_guard` bloğu keser, `SKTrainModelleri.swift` + kesilen `SKHamJSON` ile swiftc'e verir ve KOŞAR.
//

import Foundation

@main
struct P10TahminProbe {
    static var dusen = 0
    static var iddiaSayisi = 0

    static func iddia(_ k: Bool, _ ad: String) {
        iddiaSayisi += 1
        if k { print("  ✓ \(ad)") } else { print("  ✕ \(ad)"); dusen += 1 }
    }

    static func onizleme(a: String, b: String, kilitAcik: Bool, neden: String?) -> SKTrainIkiliOnizlemeDTO? {
        let j: [String: Any] = ["kalip": "ikili", "a": a, "b": b, "pencereMs": 1793836800000.0, "okunduMs": 1793883720000.0,
                                "seri": NSNull(), "eksik": NSNull(), "kilitAcik": kilitAcik, "neden": neden ?? NSNull(),
                                "canli": ["a": NSNull(), "b": NSNull()]]
        return try? JSONDecoder().decode(SKTrainIkiliOnizlemeDTO.self, from: JSONSerialization.data(withJSONObject: j))
    }

    static func tahmin(_ id: String, _ n: Int, st: String, isabet: Bool?) -> SKTrainIkiliGorunurDurumu.Tahmin? {
        var j: [String: Any] = ["id": id, "n": n, "a": "BTC", "b": "ETH", "pencereMs": 1.0, "kilitMs": 2.0, "tahminAdim": 4, "tahmin": 0.2,
                                "deneme": 1, "st": st, "olcum": NSNull(), "bolge": NSNull(), "tahminBolge": "GEVSEK", "isabet": isabet ?? NSNull(),
                                "fark": NSNull(), "eksikSeri": NSNull(), "olay": NSNull()]
        if st == "void" { j["eksikSeri"] = "b" }
        guard let h = try? JSONDecoder().decode(SKHamJSON.self, from: JSONSerialization.data(withJSONObject: j)) else { return nil }
        return SKTrainIkiliGorunurDurumu.Tahmin(h)
    }

    static func main() {
        typealias S = SKP10Saf
        let tam = onizleme(a: "BTC", b: "ETH", kilitAcik: true, neden: nil)
        iddia(tam != nil, "önizleme fikstürü çözüldü")
        // ── Ara hâl sırası (ilk tutan) ──
        iddia(S.sebep(a: nil, b: "ETH", onizleme: tam, okunamadi: true, bekleyenVar: true, dokunuldu: true) == .ciftYok, "1 çift yok önce")
        iddia(S.sebep(a: "BTC", b: "BTC", onizleme: tam, okunamadi: true, bekleyenVar: true, dokunuldu: true) == .kapi(.AYNI_COIN), "aynı coin istemcide")
        iddia(S.sebep(a: "BTC", b: "ETH", onizleme: tam, okunamadi: true, bekleyenVar: true, dokunuldu: true) == .kapi(.OFFLINE), "okunamadı → OFFLINE")
        iddia(S.sebep(a: "BTC", b: "ETH", onizleme: tam, okunamadi: false, bekleyenVar: true, dokunuldu: true) == .kapi(.BEKLEYEN_VAR), "bekleyen tahmin → BEKLEYEN_VAR")
        iddia(S.sebep(a: "BTC", b: "SOL", onizleme: tam, okunamadi: false, bekleyenVar: false, dokunuldu: true) == .yukleniyor, "başka çiftin önizlemesi → yükleniyor")
        iddia(S.sebep(a: "BTC", b: "ETH", onizleme: nil, okunamadi: false, bekleyenVar: false, dokunuldu: true) == .yukleniyor, "önizleme yok → yükleniyor")
        iddia(S.sebep(a: "BTC", b: "ETH", onizleme: onizleme(a: "BTC", b: "ETH", kilitAcik: false, neden: "TUR_DOLU"), okunamadi: false,
                      bekleyenVar: false, dokunuldu: true) == .kapi(.TUR_DOLU), "sunucu nedeni")
        iddia(S.sebep(a: "BTC", b: "ETH", onizleme: tam, okunamadi: false, bekleyenVar: false, dokunuldu: false) == .surguyeDokunulmadi, "sürgü dokunulmadı")
        iddia(S.sebep(a: "BTC", b: "ETH", onizleme: tam, okunamadi: false, bekleyenVar: false, dokunuldu: true) == nil, "kapı açık")
        // ── Kilit gövdesi ──
        let g = S.kilitGovdesi(a: "BTC", b: "ETH", onizleme: tam, adim: -7, sebep: nil)
        iddia(g?["tahminAdim"]?.sayi == -7 && g?["pencereMs"]?.sayi == 1793836800000.0 && g?.count == 4, "gövde: adım tamsayı + önizlemenin penceresi")
        iddia(S.kilitGovdesi(a: "BTC", b: "ETH", onizleme: tam, adim: -7, sebep: .surguyeDokunulmadi) == nil, "kapı kapalı → gövde yok")
        if case .metin(let c)? = S.kilitGovdesi(a: "BTCUSDT", b: "ETH", onizleme: tam, adim: 0, sebep: nil)?["a"] {
            iddia(c == "BTC", "gövde coin kodu (USDT kesildi)")
        } else { iddia(false, "gövde coin kodu") }
        // ── Listeler ──
        iddia(S.liste("BTC, ETH,SOLUSDT,") == ["BTC", "ETH", "SOL"], "liste: boşluk + USDT + boş öğe")
        iddia(S.pencereler("120,15,30,90,15") == [15, 30, 90, 120], "pencereler sıralı, tekrarsız")
        // ── Dikey çizgiler (pilot X(n − w), 120 yok) ──
        let t = (0..<120).map { Double($0) * 86_400_000 }
        let d = S.dikeyler(t: t, pencereler: [15, 30, 90, 120])
        iddia(d.map(\.gun) == [15, 30, 90] && d.map(\.zamanMs) == [t[105], t[90], t[30]], "dikeyler 15/30/90 = t[n−w], 120 yok")
        iddia(S.dikeyler(t: Array(t.prefix(20)), pencereler: [15, 30, 90, 120]).map(\.gun) == [15], "kısa seride taşan pencere çizilmez")
        let uzunT = (0..<130).map { Double($0) }
        iddia(S.dikeyler(t: uzunT, pencereler: [15, 30, 90, 120]).map(\.gun) == [15, 30, 90], "en uzun pencere seri uzun olsa da çizilmez (sol kenar)")
        // ── Pencere tarihi (UTC) ──
        let p = S.pencereAraligi(pencereMs: 1793836800000, nmax: 120, ivms: 86_400_000)
        iddia(S.tarih(p.basMs) == "2026-07-08" && S.tarih(p.sonMs) == "2026-11-04", "pencere 2026-07-08 → 2026-11-04 (\(S.tarih(p.basMs)) → \(S.tarih(p.sonMs)))")
        iddia(S.saat(1793883720000, dilim: TimeZone(identifier: "Europe/Istanbul")!) == "16:02", "saat yerel hh:mm")
        // ── Ölçek ──
        iddia(S.olcekKonumu(-1) == 0 && S.olcekKonumu(1) == 1 && S.olcekKonumu(0.5) == 0.75 && S.olcekKonumu(3) == 1, "ölçek konumu sınırlı")
        // ── Olay ──
        let bek = tahmin("t1", 1, st: "bekliyor", isabet: nil)!, olc = tahmin("t1", 1, st: "olculdu", isabet: true)!
        let vd = tahmin("t2", 2, st: "void", isabet: nil)!
        iddia(S.yeniSonuclar(eski: nil, yeni: [olc]).isEmpty, "açılışta olay yok")
        iddia(S.yeniSonuclar(eski: ["t1": .bekliyor], yeni: [olc]).map(\.id) == ["t1"], "bekliyor → ölçüldü olay")
        iddia(S.yeniSonuclar(eski: ["t1": .olculdu], yeni: [olc]).isEmpty, "anlık ölçümde zil yok")
        iddia(S.ses(olc) == .kazanc && S.ses(tahmin("t3", 3, st: "olculdu", isabet: false)!) == .kayip && S.ses(vd) == .soluk, "ses: isabet win · ıska loss · VOID dismiss")
        iddia(S.odak([bek, vd])?.id == "t2", "odak = en son kilit")
        iddia(S.iz([bek, olc]) == ["t1": .olculdu], "yinelenen kimlik çökmez, son satır kazanır (Q6)")
        // ── Şerit çifti (P10 KUYRUK K2) ──
        func gorunur(_ tahminler: [[String: Any]], sonCift: Any) -> SKTrainIkiliGorunurDurumu? {
            let j: [String: Any] = ["tahminler": tahminler, "sayac": ["olculen": 1, "boyu": 5, "isabet": 0, "sonCift": sonCift, "sonOlcum": NSNull()],
                                    "turYeri": NSNull(), "canli": NSNull()]
            guard let h = try? JSONDecoder().decode([String: SKHamJSON].self, from: JSONSerialization.data(withJSONObject: j)) else { return nil }
            return SKTrainIkiliGorunurDurumu(h)
        }
        func th(_ id: String, _ n: Int, _ a: String, _ b: String) -> [String: Any] {
            ["id": id, "n": n, "a": a, "b": b, "pencereMs": 1.0, "kilitMs": 2.0, "tahminAdim": 4, "tahmin": 0.2, "deneme": 1, "st": "bekliyor",
             "olcum": NSNull(), "bolge": NSNull(), "tahminBolge": "GEVSEK", "isabet": NSNull(), "fark": NSNull(), "eksikSeri": NSNull(), "olay": NSNull()]
        }
        let iki = gorunur([th("t1", 1, "BTC", "ETH"), th("t3", 3, "SOL", "PAXG"), th("t2", 2, "JUP", "BTC")], sonCift: ["a": "BTC", "b": "ETH"])
        iddia(iki != nil, "şerit fikstürü çözüldü")
        iddia(S.seritCifti(iki).map { $0.a + "/" + $0.b } == "SOL/PAXG", "şerit çifti = en son kilitlenen tahminin çifti (dizinin ilki/sonu değil)")
        iddia(S.seritCifti(gorunur([], sonCift: ["a": "ETH", "b": "PAXG"])).map { $0.a + "/" + $0.b } == "ETH/PAXG", "tahmin yoksa sunucunun son çifti")
        iddia(S.seritCifti(gorunur([], sonCift: NSNull())) == nil && S.seritCifti(nil) == nil, "çift yoksa etiket yok (uydurulmaz)")
        // ── Canlı rozet coini (P10 KUYRUK K14): şerit çiftinin ilk bacağı, tek kaynak ──
        iddia(S.rozetCoini(iki) == "SOL", "rozet = odak çiftin ilk bacağı (a), ikincisi değil")
        iddia(S.rozetCoini(gorunur([], sonCift: ["a": "ETH", "b": "PAXG"])) == "ETH", "tahmin yoksa son çiftin a'sı")
        iddia(S.rozetCoini(gorunur([], sonCift: NSNull())) == nil && S.rozetCoini(nil) == nil, "çift yoksa nil → ders sabiti/BTC düşüşü oynatıcıda")
        // P10 KUYRUK K7: sürgü sınırı Server `adimSiniri = round(1/STEP)` aynası (gömülü ±20 değil).
        iddia(S.adimSiniri(step: 0.05) == 20 && S.adimSiniri(step: 0.1) == 10 && S.adimSiniri(step: 0.25) == 4, "sürgü sınırı 1/STEP")
        iddia(S.adimSiniri(step: 0.051) == 20 && S.adimSiniri(step: 0.07) == 14, "1/STEP en yakın tama (Server Math.round: 19,6 → 20), kesilmez")
        iddia(S.adimSiniri(step: 1.0 / 3.0) == 3 && S.adimSiniri(step: 0) == 0 && S.adimSiniri(step: -0.05) == 0 && S.adimSiniri(step: .nan) == 0,
              "sürgü sınırı yuvarlanır; geçersiz STEP → 0 (sürgü kilitli, uydurma yok)")
        // ── TF 2015 T1: şerit sayacı = sayaç kartı (sunucunun olculen/boyu) ──
        let ss = S.seritSayaci(iki, turVar: true, turBoyu: 9)
        iddia(ss?.n == iki?.sayac.olculen && ss?.boyu == iki?.sayac.boyu && ss?.boyu == 5, "şerit sayacı = sunucunun sayac.olculen/boyu (ders sabiti değil)")
        iddia(S.seritSayaci(nil, turVar: false, turBoyu: 5).map { "\($0.n)/\($0.boyu)" } == "0/5", "tur yokken 0 / ROUND")
        iddia(S.seritSayaci(nil, turVar: true, turBoyu: 5) == nil, "tur var, görünür durum çözülemedi → nil (uydurma 0 yok)")
        iddia(S.seritSayaci(nil, turVar: false, turBoyu: nil) == nil, "ROUND sabiti yok → nil")
        // ── TF 2015 T3: fiyat tek satır, yalnız seçili çift ──
        let bic: (Double) -> String = { "$\(Int($0))" }
        iddia(S.fiyatSatiri(a: "BTC", b: "PAXG", fiyatlar: ["BTC": 76099, "PAXG": 4057, "ETH": 2237], bicim: bic) == "BTC $76099 · PAXG $4057",
              "fiyat satırı yalnız seçili iki coin (öbürleri yok)")
        iddia(S.fiyatSatiri(a: "BTC", b: "JUP", fiyatlar: ["BTC": 76099], bicim: bic) == "BTC $76099 · JUP —", "okunamayan coin «—»")
        iddia(S.fiyatSatiri(a: "BTC", b: nil, fiyatlar: ["BTC": 1], bicim: bic) == nil, "çift yoksa satır yok")
        print("IDDIA \(iddiaSayisi) DUSEN \(dusen)")
        exit(dusen == 0 ? 0 : 1)
    }
}
