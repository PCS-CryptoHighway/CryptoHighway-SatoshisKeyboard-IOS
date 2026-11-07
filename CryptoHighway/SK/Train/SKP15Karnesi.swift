//
//  SKP15Karnesi.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · P15 «Forced exits feed the move» defter (kare 4) + tur karnesi (kare 5)
//  · kalıp `sikisma`
//
//  ═══ NE (P15-PLAN §2 kare 4–5 · §3 I-P15b) ═══════════════════════════════════════════════════════════════════════
//  Sunucunun karnesi (`sefer.karne ?? sefer.araKarne`, Server S-P15-2 `sikismaKarnesi` e5acedb2 → `SKTrainSikismaKarnesi`:
//  `akis {on,off,part} × {n, tuttu, geriDondu}` · `secim {GIT,TERS,GEC,YOK} × {n, netP1x}` · `kirilim` · `tuttu` ·
//  `geriDondu` · `brutP1x` · `ucretP1x` · `netP1x` · `void {n, ucretP1x}` · `cumle` · `puan` null), pilot P15-T099
//  `renderK4` (:795-832) ve `renderK5` (:847-875) sırasıyla:
//    · «Breaks by forced flow» tablosu AKIŞ · N · TUT · DÖN — satır ZORUNLU AKIŞ / AKIŞ YOK / KISMEN ÖLÇÜLDÜ (pilot `FL`,
//      rol: on veri · off soluk · part metin — 539 R, bkz. `akisRolu`); sayım 0 → «—» (pilot `has`).
//    · «Your choices» tablosu SEÇİM · N · NET K/Z — GİT · TERS · GEÇ · SEÇİLMEDİ (pilot `CH`); işlem yoksa NET «—».
//    · ÜCRET · %0,1 (−ücret) · BRÜT → NET · VOID · VERİ YOK (n · ücret); dipnotlar: VOID varsa `p15.void.nodata`,
//      seçimsiz çağrı varsa `p15.griSatir`.
//    · Kare 5: KIRILIM · ZORUNLU AKIŞ · TUTTU üçlüsü + «Round card» satırları ZORUNLU AKIŞ · TUTTU (`tuttu/n`) · AKIŞSIZ ·
//      TUTTU · BRÜT · ÜCRET · NET K/Z · VOID · VERİ YOK; başlık `p15.karne.baslik`.
//    · Sefer sürerken ve cümle yokken bekleme satırı (`.karakter`, KARAR 141): `p15.karakter.bekliyor` + «Counted so far:
//      n» (`p03.karakter.sayilan`, ortak rol sözü). Cümle gelince `SKKarne` › `SKOgretmenCumlesi` çizer.
//  «Last breaks» olay listesi defterin kendisidir (`SKDefterSunum.p15Satirlari`, tur başına satır) — burada ikinci kez
//  çizilmez.
//
//  ═══ HESAP YOK (§3.11 · KARAR 61 · `sk_train_guard` T1) ═══════════════════════════════════════════════════════════
//  Sayıların hepsi sunucunun karnesinden; burada yalnız biçim (P1X → $ birim çevirisi, oran → %) ve satır yerleşimi.
//  Karne çözülemezse her değer «—» (uydurma 0 yok).
//
//  ═══ SAF KATMAN ═══════════════════════════════════════════════════════════════════════════════════════════════════
//  `P15-SAF:BAS … P15-SAF:SON` yalnız Foundation (nöbet keser, swiftc probe ile derler).
//

import SwiftUI

// P15-SAF:BAS
/// P15 karnesinin sunumu — girdi sunucunun karnesi, çıktı hazır dize + rol.
enum SKP15KarneSunum {
    enum Rol: String, Equatable {
        case metin, soluk, veri, zarar, vurgu
    }

    struct Hucre: Equatable {
        let metin: String
        let rol: Rol
    }

    struct Satir: Equatable {
        let etiket: String
        let deger: Hucre
    }

    struct Kare: Equatable {
        let akisBaslik: String
        /// Sütun başlıkları AKIŞ · N · TUT · DÖN.
        let akisSutunlari: [String]
        /// Üç satır (on · off · part): ad · N · TUT · DÖN.
        let akisSatirlari: [[Hucre]]
        let secimBaslik: String
        /// SEÇİM · N · NET K/Z.
        let secimSutunlari: [String]
        /// Dört satır (GİT · TERS · GEÇ · SEÇİLMEDİ): ad · N · NET.
        let secimSatirlari: [[Hucre]]
        /// ÜCRET · %0,1 · BRÜT → NET · VOID · VERİ YOK.
        let ozet: [Satir]
        let dipnotlar: [String]
        let karneBaslik: String
        /// KIRILIM · ZORUNLU AKIŞ · TUTTU (etiket + büyük sayı).
        let uclu: [Satir]
        let turKarnesiBaslik: String
        let karne: [Satir]
    }

    static let akisSirasi: [SKTrainAkisSinifi] = [.on, .off, .part]
    static let secimSirasi: [SKTrainSikismaSecimi] = [.GIT, .TERS, .GEC, .YOK]

    /// `voidSebepleri`: seferin VOID turlarının `sonuc.void` sebepleri (`SKKarne` turlardan OKUR; sayma yok). Dipnot sebebe
    /// göre (pilot :828-830, plan §2.1 ara hâl 8): `offline`/`closed` dışı sebep → nodata · `offline` → kopuş. Sebep
    /// bilinmiyorsa (`nil`) VOID dipnotu yazılmaz — yanlış sebep söylenmez (iniş denetimi I-P15b engel 1).
    static func kur(_ ham: [String: SKHamJSON], seferAcik: Bool, ucretOrani: Double?, voidSebepleri: [String]? = nil, soz: SKDefterSozlugu) -> Kare {
        let k = SKTrainSikismaKarnesi(.nesne(ham))
        let dil = soz.dil
        let bos = Hucre(metin: "—", rol: .soluk)

        let akisSatirlari: [[Hucre]] = akisSirasi.map { s in
            let ad = Hucre(metin: akisAdi(s, soz), rol: akisRolu(s))
            guard let say = k.map({ sayim($0.akis, s) }), say.n > 0 else { return [ad, bos, bos, bos] }
            return [ad, Hucre(metin: tam(say.n, dil), rol: .metin), Hucre(metin: tam(say.tuttu, dil), rol: .veri),
                    Hucre(metin: tam(say.geriDondu, dil), rol: .zarar)]
        }
        let secimSatirlari: [[Hucre]] = secimSirasi.map { s in
            let ad = Hucre(metin: secimAdi(s, soz), rol: .metin)
            guard let r = k.map({ satir($0.secim, s) }), r.n > 0 else { return [ad, bos, bos] }
            return [ad, Hucre(metin: tam(r.n, dil), rol: .metin), r.netP1x.map { pnl($0, dil) } ?? bos]
        }

        let islem = k.map { kk in secimSirasi.contains(where: { s in satir(kk.secim, s).netP1x != nil }) } ?? false
        let ucretEtiketi = String(format: soz.t("sk.train.etiket.ucret", "FEE · %@"),
                                  ucretOrani.map { SKSayi.yuzdeIsaretsiz($0 * 100, dil: dil, hane: 1...2) } ?? "—")
        let ucret = k.flatMap { $0.ucretP1x > 0 ? Hucre(metin: SKSanalDolar.pnl(-SKTrainPara.dolar($0.ucretP1x), dil: dil),
                                                       rol: .zarar) : nil } ?? bos
        let brutNet = k.flatMap { k in islem ? Hucre(metin: SKSanalDolar.pnl(SKTrainPara.dolar(k.brutP1x), dil: dil) + " → "
                                                       + SKSanalDolar.pnl(SKTrainPara.dolar(k.netP1x), dil: dil),
                                                       rol: rol(SKDefterSunum.yonRolu(SKTrainPara.dolar(k.netP1x)))) : nil } ?? bos
        let voidEtiketi = soz.t("sk.train.durum.void", "VOID · NO DATA")
        let voidHucre: Hucre = {
            guard let v = k?.void, v.n > 0 else { return bos }
            let ek = v.ucretP1x > 0 ? " · " + String(format: soz.t("sk.train.p15.ucret", "fee %@"),
                                                       SKSanalDolar.pnl(-SKTrainPara.dolar(v.ucretP1x), dil: dil)) : ""
            return Hucre(metin: tam(v.n, dil) + ek, rol: .soluk)
        }()

        var dipnotlar: [String] = []
        if let s = voidSebepleri, (k?.void.n ?? 0) > 0 {
            if s.contains(where: { $0 != "offline" && $0 != "closed" }) {
                dipnotlar.append(soz.t("sk.train.p15.void.nodata",
                                       "VOID: the exchange record for its candles never came. No score; an entry fee paid stays paid."))
            }
            if s.contains("offline") {
                dipnotlar.append(soz.t("sk.train.p15.void.offline",
                                       "VOID: the connection dropped during the call, so the choice moment wasn't measured. No score."))
            }
        }
        if (k?.secim.YOK.n ?? 0) > 0 {
            dipnotlar.append(soz.t("sk.train.p15.griSatir", "Grey rows: time ran out. Not counted toward the round."))
        }

        // Kare 5 (X29, pilot `renderK5` `real` = «5'lik tur bitti»): tur bitene dek bütün değerler «—» — sefer sürüyorsa
        // ve sunucu cümleyi henüz vermediyse ara sayı gösterilmez (P03 üçlüsüyle aynı kural, `SKP03Sunum.uclu`). Kırılım
        // yokken de «—». Dolunca pilot biçimi `String(n)` · «h/n» (0/0 dahil) · FEE `minus(feeSum)` (işlemsizde $0.00) · VOID.
        let k5 = k.flatMap { (!seferAcik || $0.cumle != nil) && $0.kirilim > 0 ? $0 : nil }
        let on = k5.map { $0.akis.on }
        let off = k5.map { $0.akis.off }
        func oran(_ s: SKTrainSikismaKarnesi.Sayim?) -> Hucre {
            guard let s else { return bos }
            return Hucre(metin: tam(s.tuttu, dil) + "/" + tam(s.n, dil), rol: .metin)
        }
        func sayiHucresi(_ x: Int?, _ r: Rol) -> Hucre { x.map { Hucre(metin: tam($0, dil), rol: r) } ?? bos }
        let uclu = [
            Satir(etiket: soz.t("sk.train.p03.uclu.kirilim", "BREAKS"), deger: sayiHucresi(k5?.kirilim, .metin)),
            Satir(etiket: soz.t("sk.train.p15.akis.on", "FORCED FLOW"), deger: sayiHucresi(on?.n, akisRolu(.on))),
            Satir(etiket: soz.t("sk.train.p03.tuttu", "HELD"), deger: sayiHucresi(k5?.tuttu, .veri)),
        ]
        let karneSatirlari = [
            Satir(etiket: soz.t("sk.train.p15.karne.akisTuttu", "FORCED FLOW · HELD"), deger: oran(on)),
            Satir(etiket: soz.t("sk.train.p15.karne.akissizTuttu", "NO FLOW · HELD"), deger: oran(off)),
            Satir(etiket: soz.t("sk.train.etiket.brutKisa", "GROSS"),
                  deger: k5.flatMap { islem ? pnl($0.brutP1x, dil) : nil } ?? bos),
            Satir(etiket: ucretEtiketi, deger: k5.map { pnl(-$0.ucretP1x, dil) } ?? bos),
            Satir(etiket: soz.t("sk.train.p03.tablo.net", "NET P&L"),
                  deger: k5.flatMap { islem ? pnl($0.netP1x, dil) : nil } ?? bos),
            Satir(etiket: voidEtiketi, deger: k5.map { Hucre(metin: tam($0.void.n, dil), rol: .soluk) } ?? bos),
        ]

        return Kare(
            akisBaslik: soz.t("sk.train.p15.defter.akis", "Breaks by forced flow"),
            akisSutunlari: [soz.t("sk.train.p15.akisKisa.on", "FLOW"), "N", soz.t("sk.train.p03.tablo.tuttu", "HELD"),
                            soz.t("sk.train.p03.tablo.geriDondu", "BACK")],
            akisSatirlari: akisSatirlari,
            secimBaslik: soz.t("sk.train.p15.defter.secim", "Your choices"),
            secimSutunlari: [soz.t("sk.train.p03.tablo.secim", "CHOICE"), "N", soz.t("sk.train.p03.tablo.net", "NET P&L")],
            secimSatirlari: secimSatirlari,
            ozet: [Satir(etiket: ucretEtiketi, deger: ucret),
                   Satir(etiket: soz.t("sk.train.p03.brutNet", "GROSS → NET"), deger: brutNet),
                   Satir(etiket: voidEtiketi, deger: voidHucre)],
            dipnotlar: dipnotlar,
            karneBaslik: soz.t("sk.train.p15.karne.baslik", "Squeeze round"),
            uclu: uclu,
            turKarnesiBaslik: soz.t("sk.train.p10.karne.baslik", "Round card"),
            karne: karneSatirlari)
    }

    /// Sefer sürerken ve cümle yokken (pilot `renderK5` bekleme dalı): bekleme cümlesi + «Counted so far: n». Sefer bittiyse
    /// ya da cümle geldiyse `nil` (cümleyi `SKKarne` çizer).
    ///
    /// «Sayılan» sunucunun `sayilan`ıdır (X27, Server 40cf238a: biten seçimli çağrılar; istemci saymaz, KARAR 61).
    /// ESKİ KARNE YEDEĞİ (orkestra kararı, gerekçeli): X27'den önce saklanan karneJson'da alan yok → aynı tanım seçim
    /// satırlarından okunur (GİT + TERS + GEÇ, `sayilir = secim !== 'YOK'`). Alan varsa yedek hiç koşmaz.
    static func bekleme(seferAcik: Bool, _ ham: [String: SKHamJSON], soz: SKDefterSozlugu) -> String? {
        let k = SKTrainSikismaKarnesi(.nesne(ham))
        guard seferAcik, k?.cumle == nil else { return nil }
        let ilk = soz.t("sk.train.p15.karakter.bekliyor",
                        "The sentence comes after 5 counted breaks, from your own breaks and choices.")
        let sayilan = k.map { $0.sayilan ?? ($0.secim.GIT.n + $0.secim.TERS.n + $0.secim.GEC.n) }
        return ilk + "\n" + String(format: soz.t("sk.train.p03.karakter.sayilan", "Counted so far: %@"),
                                   sayilan.map { tam($0, soz.dil) } ?? "—")
    }

    static func akisAdi(_ s: SKTrainAkisSinifi, _ soz: SKDefterSozlugu) -> String {
        switch s {
        case .on: return soz.t("sk.train.p15.akis.on", "FORCED FLOW")
        case .off: return soz.t("sk.train.p15.akis.off", "NO FORCED FLOW")
        case .part: return soz.t("sk.train.p15.akis.part", "PART MEASURED")
        case .bilinmeyen: return "—"
        }
    }

    /// Pilot `flCls` (:664) on vurgu · off soluk · part veri; Train'de `.vurgu` açık tur rozetinindir (539 R rol tekliği)
    /// → on `veri` · off `soluk` · part `metin`, defterle aynı (`SKDefterSunum.p15Satirlari`). Sınıfın kimliği, yargı değil.
    static func akisRolu(_ s: SKTrainAkisSinifi) -> Rol {
        switch s {
        case .on: return .veri
        case .off, .bilinmeyen: return .soluk
        case .part: return .metin
        }
    }

    /// Pilot `CH` (:658): GİT · TERS · GEÇ · SEÇİLMEDİ (GEÇ ve SEÇİLMEDİ P03'ün ortak rol sözü).
    static func secimAdi(_ s: SKTrainSikismaSecimi, _ soz: SKDefterSozlugu) -> String {
        switch s {
        case .GIT: return soz.t("sk.train.p15.secimKisa.GIT", "RIDE")
        case .TERS: return soz.t("sk.train.p15.secimKisa.TERS", "FADE")
        case .GEC: return soz.t("sk.train.p03.gec", "PASS")
        case .YOK: return soz.t("sk.train.p03.secilmedi", "NO CHOICE")
        case .bilinmeyen: return "—"
        }
    }

    static func sayim(_ a: SKTrainSikismaKarnesi.Akis, _ s: SKTrainAkisSinifi) -> SKTrainSikismaKarnesi.Sayim {
        switch s {
        case .on: return a.on
        case .off: return a.off
        case .part, .bilinmeyen: return a.part
        }
    }

    static func satir(_ a: SKTrainSikismaKarnesi.Secim, _ s: SKTrainSikismaSecimi) -> SKTrainSikismaKarnesi.SecimSatiri {
        switch s {
        case .GIT: return a.GIT
        case .TERS: return a.TERS
        case .GEC: return a.GEC
        case .YOK, .bilinmeyen: return a.YOK
        }
    }

    static func tam(_ n: Int, _ dil: SKParaDili) -> String { SKSayi.sayi(Double(n), hane: 0, dil: dil) }

    static func pnl(_ p1x: Int, _ dil: SKParaDili) -> Hucre {
        let usd = SKTrainPara.dolar(p1x)
        return Hucre(metin: SKSanalDolar.pnl(usd, dil: dil), rol: rol(SKDefterSunum.yonRolu(usd)))
    }

    /// Yön rolü defterle ve öbür karnelerle aynı (P11 artı net `veri` · P03 üçlüsü TUTTU `veri`): kazanç yeşili P15'te yok
    /// (rol kuralı — taslakta TUT/TUTTU/artı net yeşildi, defterde aynı söz camgöbeği).
    static func rol(_ d: SKDefterRol) -> Rol {
        switch d {
        case .zarar: return .zarar
        case .veri: return .veri
        case .vurgu: return .vurgu
        case .soluk: return .soluk
        case .amber, .govde, .etiket: return .metin
        }
    }
}
// P15-SAF:SON

// MARK: - Görünüm

/// P15 karne bölümü (`SKKalipKarnesi` › `case "P15"`): kare 4 iki tablo + özet, kare 5 üçlü + tur karnesi, bekleme satırı.
struct SKP15Karnesi: View {
    let karne: [String: SKHamJSON]
    var seferAcik = false
    /// Dersin `FEE` sabiti (pilot `FEE · 0.1%` etiketi; P06/P11 emsali).
    var ucretOrani: Double? = nil
    /// Seferin VOID turlarının sebepleri (`SKKarne` › `p15VoidSebepleri`); dipnot sebebe göre.
    var voidSebepleri: [String]? = nil

    var body: some View {
        let k = SKP15KarneSunum.kur(karne, seferAcik: seferAcik, ucretOrani: ucretOrani, voidSebepleri: voidSebepleri, soz: .uygulama)
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                baslik(k.akisBaslik)
                tabloSatiri(k.akisSutunlari.map { SKP15KarneSunum.Hucre(metin: $0, rol: .soluk) }, baslik: true)
                ForEach(Array(k.akisSatirlari.enumerated()), id: \.offset) { _, s in tabloSatiri(s) }
            }
            VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                baslik(k.secimBaslik)
                tabloSatiri(k.secimSutunlari.map { SKP15KarneSunum.Hucre(metin: $0, rol: .soluk) }, baslik: true)
                ForEach(Array(k.secimSatirlari.enumerated()), id: \.offset) { _, s in tabloSatiri(s) }
                ForEach(Array(k.ozet.enumerated()), id: \.offset) { _, s in
                    SKKotasyonSatiri(etiket: s.etiket, deger: s.deger.metin, degerRengi: Self.renk(s.deger.rol))
                }
                ForEach(k.dipnotlar, id: \.self) { d in
                    Text(verbatim: d).rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                baslik(k.karneBaslik)
                HStack(spacing: normalizeWidth(8)) {
                    ForEach(Array(k.uclu.enumerated()), id: \.offset) { _, s in
                        VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                            Text(verbatim: s.etiket).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                            Text(verbatim: s.deger.metin).rdlYazi(.buyukDeger).monospacedDigit()
                                .foregroundStyle(Self.renk(s.deger.rol)).skTekSatir()
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
            VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                baslik(k.turKarnesiBaslik)
                ForEach(Array(k.karne.enumerated()), id: \.offset) { _, s in
                    SKKotasyonSatiri(etiket: s.etiket, deger: s.deger.metin, degerRengi: Self.renk(s.deger.rol))
                }
            }
            if let b = SKP15KarneSunum.bekleme(seferAcik: seferAcik, karne, soz: .uygulama) {
                SKKarakterSatiri(metin: b)
            }
        }
    }

    private func baslik(_ m: String) -> some View {
        Text(verbatim: m).rdlYazi(.satirMetni).foregroundStyle(Color.rdlMetin).skTekSatir()
    }

    /// Pilot `.defter` ızgarası: ilk hücre solda esnek, kalanlar sağa dayalı sabit sütun (P11a ölçüm dersi: sabit genişlik).
    private func tabloSatiri(_ h: [SKP15KarneSunum.Hucre], baslik: Bool = false) -> some View {
        HStack(spacing: normalizeWidth(6)) {
            ForEach(Array(h.enumerated()), id: \.offset) { i, c in
                Text(verbatim: c.metin)
                    .rdlYazi(baslik || i == 0 ? .etiket : .satirMetni)
                    .monospacedDigit()
                    .foregroundStyle(baslik ? Color.rdlSoluk : Self.renk(c.rol))
                    .skTekSatir()
                    .frame(width: i == 0 ? nil : normalizeWidth(h.count > 3 ? 40 : 84), alignment: i == 0 ? .leading : .trailing)
                    .frame(maxWidth: i == 0 ? .infinity : nil, alignment: .leading)
            }
        }
        .accessibilityElement(children: .combine)
    }

    static func renk(_ r: SKP15KarneSunum.Rol) -> Color {
        switch r {
        case .metin: return .rdlMetin
        case .soluk: return .rdlSoluk
        case .veri: return .rdlVeri
        case .zarar: return .rdlZarar
        case .vurgu: return .rdlVurgu
        }
    }
}
