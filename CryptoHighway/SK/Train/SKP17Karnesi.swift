//
//  SKP17Karnesi.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · P17 «Accepted or rejected» tur + ders karnesi (kare 4–5) · kalıp `kabul-ret`
//
//  ═══ NE (P17-PLAN §3 I-P17b · pilot P17-T110 `renderF4` :654-680 · `renderF5` :697-722) ═══════════════════════════════
//  `SeferDto.karne ?? araKarne` = `{tur, ders, puan}` (`SKTrainKabulRetTurKarnesi` · `SKTrainKabulRetDersKarnesi`):
//    · Kare 4 «Your reads»: BÖLGE · OKUMA · FİTİL · SONUÇ · doğru/yanlış tablosu (satırlar turun bölgeleri: kapanan turda
//      `sonuc.bolgeKayitlari`, açık turda `gorunurDurum.bolgeler`) · OKUNAN · FİYAT ULAŞTI · DOĞRU OKUMA · RET → DÖNDÜ ·
//      KABUL → DÖNMEDİ · KİLİTTE ATR · VOID dipnotu · «Round close» rozeti · TÜM TURLAR.
//    · Kare 5: DOĞRU OKUMA (büyük) · ORT. FİTİL · ORT. ZİYARET · HİÇ ULAŞILMADI · KİLİTTE ATR. `puanlanan` < 3 iken sunucu bu
//      alanları null yazar: «—» + `p17.karakter.bekliyor` (KARAR 141). Cümle `SKKarne` › `SKOgretmenCumlesi`.
//  Pilotun «ROUND r · n/3 CLOSED» başlığı YOK: sunucu karnesinde `yer` · `kapanan` alanı yok, istemci saymaz (KARAR 61).
//
//  ═══ HESAP YOK (§3.11 · KARAR 61) ══════════════════════════════════════════════════════════════════════════════════════
//  Her sayı sunucunun; rozet sunucunun sefer/tur durumundan seçilir. Tek birim çevirisi oran → % (`SKP17Sunum.fitil`).
//  Renk (X102 · plan §4 S7 «renk piyasayı söyler, ✓/✗ okumayı»): okumanın sonucu (RIGHT · DOĞRU OKUMA) `kazanc` (P09 · P10 ·
//  P16 karnesiyle aynı rol); piyasanın sonucu (DÖNDÜ · GEÇTİ) `veri` / `zarar`. Defter (534 kanonu, `kazanc` yok) `veri` yazar.
//
//  ═══ SAF KATMAN ════════════════════════════════════════════════════════════════════════════════════════════════════════
//  `P17K-SAF:BAS … P17K-SAF:SON` yalnız Foundation (`sk_p17_kabul_ret_guard` keser, swiftc probe ile derler).
//

import SwiftUI

// P17K-SAF:BAS

enum SKP17KarneSunum {
    enum Rol: String, Equatable { case soluk, amber, veri, metin, zarar, kazanc, vurgu }

    struct Hucre: Equatable {
        let metin: String
        let rol: Rol
    }

    struct Satir: Equatable {
        let etiket: String
        let deger: Hucre
    }

    /// Tablo satırı: ad · okuma · fitil · sonuç · doğru/yanlış.
    struct BolgeSatiri: Equatable {
        let ad: Hucre
        let okuma: Hucre
        let fitil: Hucre
        let sonuc: Hucre
        let isaret: Hucre
    }

    /// `SKTrainKabulRetTurKarnesi` aynası (alan alan, hesap yok).
    struct TurGirdisi: Equatable {
        let okunan: Int
        let ulasti: Int
        let dogruA: Int
        let dogruB: Int
        let retA: Int
        let retB: Int
        let kabulA: Int
        let kabulB: Int
        let kilitAtr: Double?
        let voidN: Int
    }

    /// `SKTrainKabulRetDersKarnesi` aynası.
    struct DersGirdisi: Equatable {
        let okunan: Int
        let puanlanan: Int
        let dogruSayisi: Int
        let dogruOk: Int?
        let dogruN: Int?
        let ortFitil: Double?
        let ortZiyaret: Double?
        let hicUlasilmadi: Int
        let kilitAtr: Double?
    }

    struct Kapanis: Equatable {
        let rozet: Hucre
        let aciklama: String?
    }

    struct Ders: Equatable {
        let baslik: String
        let dogru: Hucre
        let sayilar: [Satir]
        let bos: String?
    }

    struct Sozluk {
        let dil: SKParaDili
        let t: (_ anahtar: String, _ varsayilan: String) -> String
    }

    /// Satır çizilecek okuma var mı — karnenin sunucu sayısı (`tur.okunan`); sefer sürerken karne yalnız o zaman görünür.
    static func okunanVar(_ k: [String: SKHamJSON]?) -> Bool {
        (k?["tur"]?["okunan"].sayi ?? 0) > 0
    }

    /// Sunucunun bölge kaydı → tablo satırı. Şekli tutmayan kayıt düşer (uydurma satır yok). Durum sözü ve rolü ekranla aynı
    /// (`SKP17Sunum`); doğru/yanlış yalnız sunucu `dogru` yazdıysa.
    static func bolgeSatirlari(_ ham: [SKHamJSON], soz: Sozluk) -> [BolgeSatiri] {
        ham.compactMap { h in
            guard let n = h["n"].sayi, n.isFinite, let side = h["side"].metinDegeri, let st = h["st"].metinDegeri else { return nil }
            let ad = SKP17Sunum.ad(side: side, n: Int(n))
            let okuma = SKP17Sunum.okumaAnahtari(h["okuma"].metinDegeri).map { soz.t($0.0, $0.1) } ?? "—"
            let durum = SKP17Sunum.durumAnahtari(st)
            let isaret: Hucre
            switch h["dogru"] {
            case .mantik(true): isaret = Hucre(metin: soz.t("sk.train.p09.dogru", "RIGHT"), rol: .kazanc)
            case .mantik(false): isaret = Hucre(metin: soz.t("sk.train.p09.yanlis", "WRONG"), rol: .zarar)
            default: isaret = Hucre(metin: "—", rol: .soluk)
            }
            return BolgeSatiri(ad: Hucre(metin: ad, rol: side == "S" ? .veri : .zarar),
                               okuma: Hucre(metin: okuma, rol: .soluk),
                               fitil: Hucre(metin: SKP17Sunum.fitil(h["ol"]["fitil"].sayi, dil: soz.dil), rol: .metin),
                               sonuc: Hucre(metin: soz.t(durum.0, durum.1), rol: rol(SKP17Sunum.durumRolu(st))),
                               isaret: isaret)
        }
    }

    /// VOID dipnotu: VOID bölge başına sunucunun sözü (`p17.olay.void`; KARAR 140: tur yalnız üç VOID'de VOID).
    static func voidDipnotlari(_ ham: [SKHamJSON], soz: Sozluk) -> [String] {
        ham.compactMap { h in
            guard h["st"].metinDegeri == "void", let n = h["n"].sayi, n.isFinite, let side = h["side"].metinDegeri else { return nil }
            return String(format: soz.t("sk.train.p17.olay.void", "%@: no trade record for its touch. VOID, no points."),
                          SKP17Sunum.ad(side: side, n: Int(n)))
        }
    }

    /// Kare 4 sayıları. Okuma yokken hepsi «—»; `b` 0 iken oran «—» (pilot `nd` · `fr`).
    static func sayilar(_ t: TurGirdisi, soz: Sozluk) -> [Satir] {
        let dil = soz.dil
        let var_ = t.okunan > 0
        func n(_ x: Int) -> String { var_ ? SKSayi.sayi(Double(x), hane: 0, dil: dil) : "—" }
        func oran(_ a: Int, _ b: Int) -> String {
            guard var_, b > 0 else { return "—" }
            return SKSayi.sayi(Double(a), hane: 0, dil: dil) + " / " + SKSayi.sayi(Double(b), hane: 0, dil: dil)
        }
        func satir(_ k: String, _ v: String, _ d: String, _ r: Rol = .metin) -> Satir {
            Satir(etiket: soz.t(k, v), deger: Hucre(metin: d, rol: d == "—" ? .soluk : r))
        }
        var s = [
            satir("sk.train.p17.karne.okunan", "CALLED", n(t.okunan)),
            satir("sk.train.p17.karne.ulasti", "REACHED BY PRICE", n(t.ulasti)),
            satir("sk.train.p09.dogruOkuma", "READ RIGHT", oran(t.dogruA, t.dogruB), .kazanc),
            satir("sk.train.p17.karne.retDondu", "REJECTED → TURNED", oran(t.retA, t.retB)),
            satir("sk.train.p17.karne.kabulDonmedi", "ACCEPTED → NO TURN", oran(t.kabulA, t.kabulB)),
            satir("sk.train.p17.karne.kilitAtr", "ATR AT LOCK · AVG", var_ ? atr(t.kilitAtr, dil: dil) : "—", .veri),
        ]
        if t.voidN > 0 {
            s.append(satir("sk.train.p12.void", "VOID", SKSayi.sayi(Double(t.voidN), hane: 0, dil: dil), .soluk))
        }
        return s
    }

    /// «Round close» rozeti — sunucunun sefer ve tur durumu; satırı sunucunun cümlesi (`turCumlesi` · `sureSatiri`).
    /// Sıra: ACIK · SURESI_DOLDU · (tur VOID ya da sefer VOID) · BITTI. Tanınmayan durum «—», satır yok.
    static func kapanis(seferDurumu: String, turVoid: Bool, turCumlesi: String?, sureSatiri: String?, seriSatiri: String?,
                        soz: Sozluk) -> Kapanis {
        if seferDurumu == "ACIK" {
            return Kapanis(rozet: Hucre(metin: soz.t("sk.train.p09.acik", "OPEN"), rol: .soluk), aciklama: turCumlesi)
        }
        if seferDurumu == "SURESI_DOLDU" {
            return Kapanis(rozet: Hucre(metin: soz.t("sk.train.durum.suresiDoldu", "EXPIRED"), rol: .soluk), aciklama: sureSatiri)
        }
        if turVoid || seferDurumu == "VOID" {
            return Kapanis(rozet: Hucre(metin: soz.t("sk.train.p09.durum.void", "VOID · NO DATA"), rol: .vurgu), aciklama: nil)
        }
        if seferDurumu == "BITTI" {
            return Kapanis(rozet: Hucre(metin: soz.t("sk.train.etiket.seri", "Daily Streak"), rol: .kazanc), aciklama: seriSatiri)
        }
        return Kapanis(rozet: Hucre(metin: "—", rol: .soluk), aciklama: nil)
    }

    /// TÜM TURLAR: `okunan · puanlanan · doğru`, ders karnesinin üç sayısı; hiç okuma yoksa «—».
    static func tumTurlar(_ d: DersGirdisi?, soz: Sozluk) -> String {
        guard let d, d.okunan > 0 else { return "—" }
        let dil = soz.dil
        return String(format: soz.t("sk.train.p17.tumTurlarSatir", "%1$@ called · %2$@ scored · %3$@ right"),
                      SKSayi.sayi(Double(d.okunan), hane: 0, dil: dil), SKSayi.sayi(Double(d.puanlanan), hane: 0, dil: dil),
                      SKSayi.sayi(Double(d.dogruSayisi), hane: 0, dil: dil))
    }

    /// Kare 5. Hazır = sunucu `dogru` yazmış (≥ 3 puanlanan); değilse dört satır «—» + bekleme sözü (sayı sunucunun `puanlanan`ı).
    static func ders(_ d: DersGirdisi, soz: Sozluk) -> Ders {
        let dil = soz.dil
        guard let ok = d.dogruOk, let n = d.dogruN else {
            func bos(_ k: String, _ v: String) -> Satir { Satir(etiket: soz.t(k, v), deger: Hucre(metin: "—", rol: .soluk)) }
            return Ders(baslik: soz.t("sk.train.p17.okumaSonuclari", "READ RESULTS"), dogru: Hucre(metin: "—", rol: .soluk),
                        sayilar: [bos("sk.train.p17.ortFitil", "AVG WICK SHARE"), bos("sk.train.p17.ortZiyaret", "AVG VISITS"),
                                  bos("sk.train.p17.hicUlasilmadi", "NEVER REACHED"), bos("sk.train.p17.karne.kilitAtr", "ATR AT LOCK · AVG")],
                        bos: String(format: soz.t("sk.train.p17.karakter.bekliyor", "The sentence comes after 3 scored zones, from your own reads. Scored so far: %@."),
                                    SKSayi.sayi(Double(d.puanlanan), hane: 0, dil: dil)))
        }
        func satir(_ k: String, _ v: String, _ m: String, _ r: Rol = .metin) -> Satir {
            Satir(etiket: soz.t(k, v), deger: Hucre(metin: m, rol: m == "—" ? .soluk : r))
        }
        return Ders(baslik: String(format: soz.t("sk.train.p17.sonra", "AFTER %@ SCORED ZONES"), SKSayi.sayi(Double(d.puanlanan), hane: 0, dil: dil)),
                    dogru: Hucre(metin: SKSayi.sayi(Double(ok), hane: 0, dil: dil) + " / " + SKSayi.sayi(Double(n), hane: 0, dil: dil), rol: .kazanc),
                    sayilar: [satir("sk.train.p17.ortFitil", "AVG WICK SHARE", SKP17Sunum.fitil(d.ortFitil, dil: dil)),
                              satir("sk.train.p17.ortZiyaret", "AVG VISITS", d.ortZiyaret.map { SKSayi.sayi($0, hane: 1, dil: dil) } ?? "—"),
                              satir("sk.train.p17.hicUlasilmadi", "NEVER REACHED", SKSayi.sayi(Double(d.hicUlasilmadi), hane: 0, dil: dil)),
                              satir("sk.train.p17.karne.kilitAtr", "ATR AT LOCK · AVG", atr(d.kilitAtr, dil: dil), .veri)],
                    bos: nil)
    }

    /// Kilitteki ATR ortalaması (`$` · sanal dolar biçimi); yoksa «—».
    static func atr(_ x: Double?, dil: SKParaDili) -> String {
        guard let x, x.isFinite else { return "—" }
        return SKSanalDolar.metin(x, dil: dil)
    }

    private static func rol(_ r: SKP17Sunum.Rol) -> Rol { Rol(rawValue: r.rawValue) ?? .soluk }
}

// P17K-SAF:SON

/// P17 karne bölümü (`SKKalipKarnesi` › `case "P17"`).
struct SKP17Karnesi: View {
    let karne: [String: SKHamJSON]
    /// Turun bölge kayıtları (`SKKarne.p17Bolgeler`); satır sayısı ve durum sunucunun.
    var bolgeler: [SKHamJSON] = []
    var seferDurumu = ""
    var turVoid = false
    var gold: Int? = nil
    var sablonlar: [String: String] = [:]

    private var soz: SKP17KarneSunum.Sozluk { .init(dil: AppLocale.paraDili, t: { AppLocale.t($0, value: $1) }) }

    var body: some View {
        let soz = soz
        let tur = SKTrainKabulRetTurKarnesi(karne["tur"])
        let ders = SKTrainKabulRetDersKarnesi(karne["ders"])
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            if let tur {
                turBolumu(tur, ders: ders, soz: soz)
            } else {
                // Şekil tutmadı: uydurma sayı yok.
                Text(verbatim: "—").rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk)
            }
            Rectangle().fill(Color.rdlCizgi).frame(height: 1)
            if let ders {
                dersBolumu(SKP17KarneSunum.ders(Self.girdi(ders), soz: soz))
            } else {
                Text(verbatim: "—").rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk)
            }
        }
    }

    private func turBolumu(_ t: SKTrainKabulRetTurKarnesi, ders: SKTrainKabulRetDersKarnesi?, soz: SKP17KarneSunum.Sozluk) -> some View {
        let satirlar = SKP17KarneSunum.bolgeSatirlari(bolgeler, soz: soz)
        let cumle = t.cumle?.compactMap { $0.metin(sablonlar) }.joined(separator: " ")
        let seri = gold != nil ? AppLocale.t("sk.train.p09.seriSatiri", value: "Gold · counts for Daily Quests and the season.") : nil
        let k = SKP17KarneSunum.kapanis(seferDurumu: seferDurumu, turVoid: turVoid, turCumlesi: cumle,
                                        sureSatiri: t.sureSatiri?.metin(sablonlar), seriSatiri: seri, soz: soz)
        return VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            Text(verbatim: AppLocale.t("sk.train.p17.okumalarin", value: "Your reads"))
                .rdlYazi(.satirMetni).foregroundStyle(Color.rdlMetin).skTekSatir()
            SKP17Tablo(baslik: [
                .init(metin: AppLocale.t("sk.train.p04.tablo.bolge", value: "ZONE"), rol: .soluk),
                .init(metin: AppLocale.t("sk.train.p17.tablo.okuma", value: "CALL"), rol: .soluk),
                .init(metin: AppLocale.t("sk.train.p17.tablo.fitil", value: "WICK"), rol: .soluk),
                .init(metin: AppLocale.t("sk.train.p04.tablo.sonuc", value: "RESULT"), rol: .soluk),
                .init(metin: "", rol: .soluk),
            ], satirlar: satirlar.map { [$0.ad, $0.okuma, $0.fitil, $0.sonuc, $0.isaret] })
            Text(verbatim: AppLocale.t("sk.train.p17.tablo.not", value: "WICK SHARE AT LOCK, 5 DAYS OF 1H"))
                .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
            ForEach(Array(SKP17KarneSunum.sayilar(Self.girdi(t), soz: soz).enumerated()), id: \.offset) { _, s in
                SKKotasyonSatiri(etiket: s.etiket, deger: s.deger.metin, degerRengi: Self.renk(s.deger.rol))
            }
            ForEach(SKP17KarneSunum.voidDipnotlari(bolgeler, soz: soz), id: \.self) { d in
                Text(verbatim: d).rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk)
                    .fixedSize(horizontal: false, vertical: true)
            }
            HStack(spacing: normalizeWidth(6)) {
                Text(verbatim: AppLocale.t("sk.train.p09.turKapanisi", value: "Round close"))
                    .rdlYazi(.satirMetni).foregroundStyle(Color.rdlMetin).skTekSatir()
                Spacer(minLength: 0)
                SKRozet(metin: k.rozet.metin.buyukHarf(.dil), renk: Self.renk(k.rozet.rol))
            }
            .padding(.top, normalizeHeight(4))
            if k.aciklama?.isEmpty == false || (k.rozet.rol == .kazanc && gold != nil) {
                HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(8)) {
                    if let a = k.aciklama, !a.isEmpty {
                        Text(verbatim: a).rdlYazi(.satirMetni).foregroundStyle(k.rozet.rol == .kazanc ? Color.rdlMetin : Color.rdlSoluk)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 0)
                    // KARAR 148: yalnız sunucunun gerçek gold'u.
                    if k.rozet.rol == .kazanc, let gold {
                        SKParaCipi(deger: "+\(gold)", birim: .gold)
                    }
                }
            }
            let tum = SKP17KarneSunum.tumTurlar(ders.map(Self.girdi), soz: soz)
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p09.tumTurlar", value: "ALL ROUNDS"), deger: tum,
                             degerRengi: tum == "—" ? .rdlSoluk : .rdlMetin)
        }
    }

    private func dersBolumu(_ d: SKP17KarneSunum.Ders) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            Text(verbatim: d.baslik).rdlYazi(.etiket).monospacedDigit().foregroundStyle(Color.rdlSoluk).skTekSatir()
            Text(verbatim: AppLocale.t("sk.train.p09.dogruOkuma", value: "READ RIGHT"))
                .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
            Text(verbatim: d.dogru.metin)
                .rdlYazi(.buyukDeger).monospacedDigit().foregroundStyle(Self.renk(d.dogru.rol)).skTekSatir()
                .padding(.bottom, normalizeHeight(4))
            ForEach(Array(d.sayilar.enumerated()), id: \.offset) { _, s in
                SKKotasyonSatiri(etiket: s.etiket, deger: s.deger.metin, degerRengi: Self.renk(s.deger.rol))
            }
            // Pilot kare 5 boş hâli: cümle 3 puanlanmış bölgeden sonra (KARAR 141, tek rol bileşeni).
            if let bos = d.bos {
                SKKarakterSatiri(metin: bos)
            }
        }
    }

    private static func girdi(_ t: SKTrainKabulRetTurKarnesi) -> SKP17KarneSunum.TurGirdisi {
        .init(okunan: t.okunan, ulasti: t.ulasti, dogruA: t.dogru.a, dogruB: t.dogru.b, retA: t.retDondu.a, retB: t.retDondu.b,
              kabulA: t.kabulDonmedi.a, kabulB: t.kabulDonmedi.b, kilitAtr: t.kilitAtrOrt, voidN: t.void.n)
    }

    private static func girdi(_ d: SKTrainKabulRetDersKarnesi) -> SKP17KarneSunum.DersGirdisi {
        .init(okunan: d.okunan, puanlanan: d.puanlanan, dogruSayisi: d.dogruSayisi, dogruOk: d.dogru?.ok, dogruN: d.dogru?.n,
              ortFitil: d.ortFitil, ortZiyaret: d.ortZiyaret, hicUlasilmadi: d.hicUlasilmadi, kilitAtr: d.kilitAtrOrt)
    }

    static func renk(_ r: SKP17KarneSunum.Rol) -> Color {
        switch r {
        case .soluk: return .rdlSoluk
        case .amber: return .rdlAmber
        case .veri: return .rdlVeri
        case .metin: return .rdlMetin
        case .zarar: return .rdlZarar
        case .kazanc: return .rdlKazanc
        case .vurgu: return .rdlVurgu
        }
    }
}

/// Beş sütunlu tablo. `Grid` sütun genişliğini en geniş hücreden alır: satırlar hizalı, sabit genişlik yok (TR sözler uzun).
private struct SKP17Tablo: View {
    let baslik: [SKP17KarneSunum.Hucre]
    let satirlar: [[SKP17KarneSunum.Hucre]]

    var body: some View {
        Grid(alignment: .leading, horizontalSpacing: normalizeWidth(6), verticalSpacing: normalizeHeight(4)) {
            satir(baslik, baslik: true)
            ForEach(Array(satirlar.enumerated()), id: \.offset) { _, s in satir(s, baslik: false) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func satir(_ h: [SKP17KarneSunum.Hucre], baslik: Bool) -> some View {
        GridRow {
            ForEach(Array(h.enumerated()), id: \.offset) { i, c in
                Text(verbatim: c.metin)
                    .rdlYazi(baslik ? .etiket : .satirMetni)
                    .monospacedDigit()
                    .foregroundStyle(baslik ? Color.rdlSoluk : SKP17Karnesi.renk(c.rol))
                    .skTekSatir()
                    // SONUÇ sütunu kalan yeri alır: doğru/yanlış kartın sağ kenarına dayanır (öteki karne değerleri gibi).
                    .frame(maxWidth: i == 3 ? .infinity : nil, alignment: .leading)
                    .gridColumnAlignment(i == 2 || i == 4 ? .trailing : .leading)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
