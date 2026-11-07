//
//  SKP16Karnesi.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · P16 «Impulse: four paths» defter (kare 4) + tur karnesi (kare 5) · kalıp `itki`
//
//  ═══ NE (P16-PLAN §2 kare 4–5 · §3 I-P16b) ═══════════════════════════════════════════════════════════════════════
//  Sunucunun karnesi (`sefer.karne ?? sefer.araKarne`, Server S-P16-2 `ItkiKarnesiSemasi`: `puanlanan` · `isabet` ·
//  `tembel {yol, isabet}` · `kararsiz` · `kazandi` (yalnız biten seferde) · `secim {DOGRUDAN…YOK} × {n, isabet, iska}` ·
//  `void {n}` · `cumle` · `puan` null) ve sefer sürerken önizlemenin `piyasaYollari`'ı, pilot P16-T106 `renderK4`
//  (:753-797) + `renderK5` (:802-834) sırasıyla:
//    · «Your calls» + tur rozeti (`p15.tur` «ROUND n · k/6», sunucunun `turYeri`) · SEÇİMİN · N · İSABET · ISKA (dört yol +
//      SEÇİLMEDİ; sayım 0 → «—», SEÇİLMEDİ satırında isabet/ıska yok) · İSABET `h/s` · VOID · VERİ YOK; dipnotlar VOID
//      sebebine göre (`nodata` · `offline`; `closed` ürüne girmez — plan §2.1) + gri satır.
//    · «Market paths · last 3 days» + rozet «n · 3 COINS» (`piyasaToplam`) · YOL · N · PAY (dört yol + KARARSIZ; KARARSIZ'ın
//      payı yok «—»). Önizleme yalnız açık seferde okunur (Server CAMPAIGN_CLOSED) → biten seferde «—» (pilot `live ? n : '—'`).
//    · Kare 5 «Impulse round»: PUANLANAN · İSABETİN · TEMBEL İSABET üçlüsü + «Round card» İSABET · TEMBEL SEÇİM · KARARSIZ ·
//      TUR KAZANILDI (EVET/HAYIR, P10 ortak sözü) · VOID · VERİ YOK — yalnız biten seferde (`kazandi` sunucuda doluyken);
//      bitmeden hepsi «—» + `p16.karne.bos`. Ödül (KARAR 148): yalnız sunucunun gold çipi, kazanılan ve kaybedilen turda aynı.
//  «Last impulses» olay listesi defterin kendisidir (`SKDefterSunum.p16Satirlari`, tur başına satır) — burada çizilmez.
//  Öğretmen cümlesi (`cumle`) `SKKarne` › `SKOgretmenCumlesi`.
//
//  ═══ HESAP YOK (§3.11 · KARAR 61 · `sk_train_guard` T1) ═══════════════════════════════════════════════════════════
//  Sayıların hepsi sunucunun; burada yalnız biçim ve satır yerleşimi. Pilotun PAY sütunu (:779) ve rozet toplamı (:780)
//  Server alanıdır (S-P16-3 önizleme `piyasaPayi` 0–1 oran + `piyasaToplam`); oran → % birim çevirisi yalnız `payMetni`de
//  (P10 `isabetOrani` emsali). Alan yoksa «—», istemci türetmez. Bekleme satırının «n»i karnenin `sayilan`ı (S-P16-3).
//
//  ═══ SAF KATMAN ═══════════════════════════════════════════════════════════════════════════════════════════════════
//  `P16K-SAF:BAS … P16K-SAF:SON` yalnız Foundation (`sk_p16_itki_guard` keser, swiftc probe ile derler).
//

import SwiftUI

// P16K-SAF:BAS
/// P16 karnesinin sunumu — girdi sunucunun karnesi ve önizlemesi (ham JSON), çıktı hazır dize + rol.
enum SKP16KarneSunum {
    enum Rol: String, Equatable {
        case metin, soluk, veri, kazanc, zarar, vurgu
    }

    struct Hucre: Equatable {
        let metin: String
        let rol: Rol
    }

    struct Satir: Equatable {
        let etiket: String
        let deger: Hucre
        /// Pilot `.genis` (:828): değer etiketin altında tam satır (ROUND WON).
        var genis = false
    }

    /// Sözlük: uygulamada `AppLocale.t`, sınavda `Localizable.strings`.
    struct Sozluk {
        let dil: SKParaDili
        let t: (_ anahtar: String, _ varsayilan: String) -> String
    }

    struct Kare4: Equatable {
        let cagriBaslik: String
        /// «ROUND n · k/6» (sunucunun tur yeri) · yoksa «—».
        let turRozeti: String
        let secimSutunlari: [String]
        /// Beş satır (dört yol + SEÇİLMEDİ): ad · N · İSABET · ISKA.
        let secimSatirlari: [[Hucre]]
        let ozet: [Satir]
        let dipnotlar: [String]
        let piyasaBaslik: String
        /// «n · 3 COINS» · önizleme yoksa «—».
        let piyasaRozeti: String
        let piyasaSutunlari: [String]
        /// Beş satır (dört yol + KARARSIZ): ad · N · PAY.
        let piyasaSatirlari: [[Hucre]]
    }

    struct Kare5: Equatable {
        /// Sefer bitti, karne kesin (sunucunun `kazandi`ı dolu).
        let bitti: Bool
        let baslik: String
        /// PUANLANAN · İSABETİN · TEMBEL İSABET.
        let uclu: [Satir]
        let turKarnesiBaslik: String
        let karne: [Satir]
        /// Bitmemiş turun dürüst boş hâli; bittiyse `nil`.
        let bos: String?
    }

    /// Pilot `PATHS` + `none` (:621, Server `ITKI_YOLLARI` + `YOK`).
    static let secimSirasi = ["DOGRUDAN", "GERI_TEST", "DINLENME", "BASARISIZ", "YOK"]
    /// Pilot `PATHS.concat(['U'])` (:777).
    static let piyasaSirasi = ["DOGRUDAN", "GERI_TEST", "DINLENME", "BASARISIZ", "KARARSIZ"]

    static let bos = Hucre(metin: "—", rol: .soluk)

    /// Kare 4. `piyasa` = önizlemenin `piyasaYollari`'ı (yalnız açık seferde; yoksa `nil`). `turYeri` = sunucunun
    /// son tur yeri (`turNo`, `yer`), `turBoyu` = ders sabiti `ROUND`. `voidSebepleri` = seferin VOID turlarının
    /// `sonuc.void`u (`SKKarne` okur); `nil` → VOID dipnotu yazılmaz (yanlış sebep söylenmez, P15 emsali).
    static func kare4(_ k: [String: SKHamJSON], piyasa: [String: SKHamJSON]?, turYeri: (turNo: Int, yer: Int)?,
                      turBoyu: Int?, voidSebepleri: [String]?, soz: Sozluk) -> Kare4 {
        let dil = soz.dil
        let secim = nesne(k["secim"])
        let secimSatirlari: [[Hucre]] = secimSirasi.map { y in
            let s = nesne(secim[y])
            let ad = Hucre(metin: yolAdi(y, soz), rol: y == "YOK" ? .soluk : .metin)
            guard let n = tamsayi(s["n"]), n > 0 else { return [ad, bos, bos, bos] }
            guard y != "YOK" else { return [ad, Hucre(metin: tam(n, dil), rol: .soluk), bos, bos] }
            return [ad, Hucre(metin: tam(n, dil), rol: .metin),
                    tamsayi(s["isabet"]).map { Hucre(metin: tam($0, dil), rol: .veri) } ?? bos,
                    tamsayi(s["iska"]).map { Hucre(metin: tam($0, dil), rol: .zarar) } ?? bos]
        }
        let voidN = tamsayi(nesne(k["void"])["n"])
        var dipnotlar: [String] = []
        if let s = voidSebepleri, (voidN ?? 0) > 0 {
            if s.contains(where: { $0 != "offline" && $0 != "closed" }) {
                dipnotlar.append(soz.t("sk.train.p16.void.nodata", "VOID: the exchange record for its candles never came. No score."))
            }
            if s.contains("offline") {
                dipnotlar.append(soz.t("sk.train.p16.void.offline",
                                       "VOID: the connection dropped during the call, so the choice moment wasn't measured. No score."))
            }
        }
        if (tamsayi(nesne(secim["YOK"])["n"]) ?? 0) > 0 {
            dipnotlar.append(soz.t("sk.train.p15.griSatir", "Grey rows: time ran out. Not counted toward the round."))
        }
        let turRozeti: String = {
            guard let y = turYeri, let b = turBoyu else { return "—" }
            return String(format: soz.t("sk.train.p15.tur", "ROUND %1$@ · %2$@/%3$@"), tam(y.turNo, dil), tam(y.yer, dil), tam(b, dil))
        }()
        let piyasaSatirlari: [[Hucre]] = piyasaSirasi.map { y in
            let ad = Hucre(metin: yolAdi(y, soz), rol: y == "KARARSIZ" ? .soluk : .metin)
            guard let p = piyasa, let n = tamsayi(p[y]) else { return [ad, bos, bos] }
            // PAY: sunucunun oranı (S-P16-3 `piyasaPayi`; KARARSIZ anahtarı yok → «—», pilot).
            return [ad, Hucre(metin: tam(n, dil), rol: .metin), payMetni(nesne(p["piyasaPayi"])[y], dil: dil)]
        }
        // Rozet «n · 3 COINS»: `n` sunucunun `piyasaToplam`ı (S-P16-3); yoksa «—».
        let piyasaRozeti = piyasa.flatMap { tamsayi($0["piyasaToplam"]) }.map { tam($0, dil) + " · " + soz.t("sk.train.p16.ucCoin", "3 COINS") } ?? "—"
        return Kare4(
            cagriBaslik: soz.t("sk.train.p16.defter.cagri", "Your calls"),
            turRozeti: turRozeti,
            secimSutunlari: [soz.t("sk.train.ikiplan.secimin", "YOUR PICK"), "N", soz.t("sk.train.p10.isabet", "HIT"),
                             soz.t("sk.train.p10.iska", "MISS")],
            secimSatirlari: secimSatirlari,
            ozet: [Satir(etiket: soz.t("sk.train.p10.isabetOrani", "HIT RATE"), deger: isabetOrani(k, dil: dil)),
                   Satir(etiket: soz.t("sk.train.durum.void", "VOID · NO DATA"),
                         deger: voidN.flatMap { $0 > 0 ? Hucre(metin: tam($0, dil), rol: .soluk) : nil } ?? bos)],
            dipnotlar: dipnotlar,
            piyasaBaslik: soz.t("sk.train.p16.defter.piyasa", "Market paths · last 3 days"),
            piyasaRozeti: piyasaRozeti,
            piyasaSutunlari: [soz.t("sk.train.p16.tablo.yol", "PATH"), "N", soz.t("sk.train.p16.tablo.pay", "SHARE")],
            piyasaSatirlari: piyasaSatirlari)
    }

    /// Kare 5. Değerler yalnız biten seferde (sunucunun `kazandi`ı dolu — Server: «`kazandi` yalnız karnede»); sürerken
    /// hepsi «—» + `p16.karne.bos` (pilot `real`).
    static func kare5(_ k: [String: SKHamJSON], soz: Sozluk) -> Kare5 {
        let dil = soz.dil
        let kazandi: Bool?
        if case .mantik(let b)? = k["kazandi"] { kazandi = b } else { kazandi = nil }
        let puanlanan = tamsayi(k["puanlanan"])
        let isabet = tamsayi(k["isabet"])
        let tembel = nesne(k["tembel"])
        let tembelYol = metin(tembel["yol"])
        let tembelIsabet = tamsayi(tembel["isabet"])
        let bitti = kazandi != nil && puanlanan != nil && isabet != nil
        func say(_ x: Int?, _ r: Rol) -> Hucre {
            guard bitti, let x else { return bos }
            return Hucre(metin: tam(x, dil), rol: r)
        }
        let tembelSecim: Hucre = {
            guard bitti, let y = tembelYol, let h = tembelIsabet, let s = puanlanan else { return bos }
            return Hucre(metin: yolAdi(y, soz) + " · " + tam(h, dil) + "/" + tam(s, dil), rol: .soluk)
        }()
        let kazandiHucre: Hucre = {
            guard bitti, let b = kazandi else { return bos }
            return b ? Hucre(metin: soz.t("sk.train.p10.karne.evet", "YES · beat the lazy pick"), rol: .kazanc)
                     : Hucre(metin: soz.t("sk.train.p10.karne.hayir", "NO · not above the lazy pick"), rol: .zarar)
        }()
        return Kare5(
            bitti: bitti,
            baslik: soz.t("sk.train.p16.karne.baslik", "Impulse round"),
            uclu: [Satir(etiket: soz.t("sk.train.p10.karne.puanlanan", "SCORED"), deger: say(puanlanan, .metin)),
                   // Renk = doğruluk (P09 AÇIK-2 · P10 emsali): isabet yoksa kazanç rengi yok.
                   Satir(etiket: soz.t("sk.train.p10.karne.isabetin", "YOUR HITS"), deger: say(isabet, (isabet ?? 0) > 0 ? .kazanc : .metin)),
                   Satir(etiket: soz.t("sk.train.p10.karne.tembel", "LAZY HITS"), deger: say(tembelIsabet, .vurgu))],
            turKarnesiBaslik: soz.t("sk.train.p10.karne.baslik", "Round card"),
            karne: [Satir(etiket: soz.t("sk.train.p10.isabetOrani", "HIT RATE"), deger: bitti ? isabetOrani(k, dil: dil) : bos),
                    Satir(etiket: soz.t("sk.train.p16.karne.tembelSecim", "LAZY PICK"), deger: tembelSecim),
                    Satir(etiket: soz.t("sk.train.p09.durum.mixed", "UNDECIDED"), deger: say(tamsayi(k["kararsiz"]), .soluk)),
                    Satir(etiket: soz.t("sk.train.p10.karne.kazandi", "ROUND WON"), deger: kazandiHucre, genis: true),
                    Satir(etiket: soz.t("sk.train.durum.void", "VOID · NO DATA"), deger: say(tamsayi(nesne(k["void"])["n"]), .soluk))],
            bos: bitti ? nil : soz.t("sk.train.p16.karne.bos", "No round finished yet. Rewards come after 6 called impulses."))
    }

    /// PAY hücresi: sunucunun 0–1 oranı → % (pilot `pc0`, 0 ondalık; EN `30%` · TR `%30`). Oran yoksa ya da aralık dışıysa «—».
    /// Tek birim çevirisi burada (P10 `isabetOrani` emsali); nöbet `* 100`'ü yalnız bu işlevde kabul eder.
    static func payMetni(_ v: SKHamJSON?, dil: SKParaDili) -> Hucre {
        guard case .sayi(let o)? = v, o.isFinite, o >= 0, o <= 1 else { return bos }
        return Hucre(metin: SKSayi.yuzdeIsaretsiz(o * 100, dil: dil, hane: 0), rol: .soluk)
    }

    /// Bekleme satırı (pilot `renderK5` bekleme dalı k5-c1/c2, P15 emsali): sefer sürerken ve cümle yokken
    /// `p16.karakter.bekliyor` + «Counted so far: n» (`p03.karakter.sayilan`, ortak rol sözü); `n` karnenin `sayilan`ı
    /// (S-P16-3; istemci saymaz, alan yoksa «—»). Sefer bittiyse ya da cümle geldiyse `nil` (cümleyi `SKKarne` çizer).
    static func bekleme(seferAcik: Bool, _ k: [String: SKHamJSON], soz: Sozluk) -> String? {
        guard seferAcik else { return nil }
        if case .dizi? = k["cumle"] { return nil }
        let ilk = soz.t("sk.train.p16.karakter.bekliyor", "The sentence comes after 6 called impulses, from your own calls.")
        return ilk + "\n" + String(format: soz.t("sk.train.p03.karakter.sayilan", "Counted so far: %@"),
                                   tamsayi(k["sayilan"]).map { tam($0, soz.dil) } ?? "—")
    }

    /// İSABET `h/s` (pilot `d-hit`): hiç puanlanan yoksa «—».
    static func isabetOrani(_ k: [String: SKHamJSON], dil: SKParaDili) -> Hucre {
        guard let s = tamsayi(k["puanlanan"]), s > 0, let h = tamsayi(k["isabet"]) else { return bos }
        return Hucre(metin: tam(h, dil) + "/" + tam(s, dil), rol: .metin)
    }

    /// Yolun kısa adı (pilot `PL`): dört yol Server `p16.yolKisa.<yol>` · KARARSIZ `p09.durum.mixed` · YOK `p03.secilmedi`.
    static func yolAdi(_ y: String, _ soz: Sozluk) -> String {
        switch y {
        case "DOGRUDAN": return soz.t("sk.train.p16.yolKisa.DOGRUDAN", "STRAIGHT ON")
        case "GERI_TEST": return soz.t("sk.train.p16.yolKisa.GERI_TEST", "RETEST, GO")
        case "DINLENME": return soz.t("sk.train.p16.yolKisa.DINLENME", "REST, GO")
        case "BASARISIZ": return soz.t("sk.train.p16.yolKisa.BASARISIZ", "FAILS")
        case "KARARSIZ": return soz.t("sk.train.p09.durum.mixed", "UNDECIDED")
        case "YOK": return soz.t("sk.train.p03.secilmedi", "NO CHOICE")
        default: return "—"
        }
    }

    static func tam(_ n: Int, _ dil: SKParaDili) -> String { SKSayi.sayi(Double(n), hane: 0, dil: dil) }

    private static func nesne(_ v: SKHamJSON?) -> [String: SKHamJSON] {
        if case .nesne(let o)? = v { return o }
        return [:]
    }

    private static func metin(_ v: SKHamJSON?) -> String? {
        if case .metin(let s)? = v { return s }
        return nil
    }

    /// Sunucunun negatif olmayan tamsayısı; değilse `nil` (uydurma 0 yok).
    private static func tamsayi(_ v: SKHamJSON?) -> Int? {
        guard case .sayi(let n)? = v, n.isFinite, n >= 0, n == n.rounded() else { return nil }
        return Int(n)
    }
}
// P16K-SAF:SON

// MARK: - Görünüm

/// P16 karne bölümü (`SKKalipKarnesi` › `case "P16"`): kare 4 iki tablo + özet, kare 5 üçlü + tur karnesi.
struct SKP16Karnesi: View {
    let karne: [String: SKHamJSON]
    var seferId: String? = nil
    var seferAcik = false
    var gold: Int? = nil
    var turYeri: SKTrainTurYeri? = nil
    var turBoyu: Int? = nil
    var voidSebepleri: [String]? = nil

    /// Önizlemenin `piyasaYollari`'ı (yalnız açık seferde; Server biten seferde CAMPAIGN_CLOSED verir → «—»).
    @State private var piyasa: [String: SKHamJSON]?

    var body: some View {
        let soz = SKP16KarneSunum.Sozluk.uygulama
        let k4 = SKP16KarneSunum.kare4(karne, piyasa: seferAcik ? piyasa : nil, turYeri: turYeri.map { ($0.turNo, $0.yer) },
                                       turBoyu: turBoyu, voidSebepleri: voidSebepleri, soz: soz)
        let k5 = SKP16KarneSunum.kare5(karne, soz: soz)
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                basliklar(k4.cagriBaslik, rozet: k4.turRozeti)
                tabloSatiri(k4.secimSutunlari.map { SKP16KarneSunum.Hucre(metin: $0, rol: .soluk) }, baslik: true)
                ForEach(Array(k4.secimSatirlari.enumerated()), id: \.offset) { _, s in tabloSatiri(s) }
                ForEach(Array(k4.ozet.enumerated()), id: \.offset) { _, s in
                    SKKotasyonSatiri(etiket: s.etiket, deger: s.deger.metin, degerRengi: Self.renk(s.deger.rol))
                }
                ForEach(k4.dipnotlar, id: \.self) { d in
                    Text(verbatim: d).rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                basliklar(k4.piyasaBaslik, rozet: k4.piyasaRozeti)
                tabloSatiri(k4.piyasaSutunlari.map { SKP16KarneSunum.Hucre(metin: $0, rol: .soluk) }, baslik: true)
                ForEach(Array(k4.piyasaSatirlari.enumerated()), id: \.offset) { _, s in tabloSatiri(s) }
            }
            Rectangle().fill(Color.rdlCizgi).frame(height: 1)
            VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                Text(verbatim: k5.baslik).rdlYazi(.satirMetni).foregroundStyle(Color.rdlMetin).skTekSatir()
                // Pilot kare 5 `.uc`: üç büyük değer, etiket üstte (P10 emsali).
                HStack(alignment: .top, spacing: normalizeWidth(6)) {
                    ForEach(Array(k5.uclu.enumerated()), id: \.offset) { _, s in
                        VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                            Text(verbatim: s.etiket).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                            Text(verbatim: s.deger.metin).rdlYazi(.buyukDeger).monospacedDigit()
                                .foregroundStyle(Self.renk(s.deger.rol)).skTekSatir()
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .accessibilityElement(children: .combine)
                    }
                }
                .padding(.bottom, normalizeHeight(4))
                Text(verbatim: k5.turKarnesiBaslik).rdlYazi(.satirMetni).foregroundStyle(Color.rdlMetin).skTekSatir()
                ForEach(Array(k5.karne.enumerated()), id: \.offset) { _, s in
                    if s.genis {
                        // Pilot `.genis` (:828, BRIF-488 A1): değer etiketin altında tam satır — TR «HAYIR · tembel seçimin
                        // üstünde değil» tek satıra sığmaz (KUYRUK 12 / W7, burada ölçülür).
                        VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                            Text(verbatim: s.etiket).rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk).skTekSatir()
                            Text(verbatim: s.deger.metin).rdlYazi(.satirMetni).foregroundStyle(Self.renk(s.deger.rol))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .accessibilityElement(children: .combine)
                    } else {
                        SKKotasyonSatiri(etiket: s.etiket, deger: s.deger.metin, degerRengi: Self.renk(s.deger.rol))
                    }
                }
                // KARAR 148: ödül kazanılan ve kaybedilen turda aynı — yalnız sunucunun gerçek gold'u.
                if let gold {
                    HStack {
                        Spacer(minLength: 0)
                        SKParaCipi(deger: "+\(gold)", birim: .gold)
                    }
                }
                if let b = k5.bos {
                    Text(verbatim: b).rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk)
                        .fixedSize(horizontal: false, vertical: true)
                }
                // Pilot kare 5 `.karakter` (k5-c1/c2, KARAR 141): sefer sürerken ve cümle yokken bekleme sözü + sayılan.
                if let b = SKP16KarneSunum.bekleme(seferAcik: seferAcik, karne, soz: soz) {
                    SKKarakterSatiri(metin: b)
                }
            }
        }
        .task(id: seferAcik ? seferId : nil) { await piyasaOku() }
    }

    /// Sefer açıkken bir kez (görünüm açılınca) önizlemeyi okur; okunamazsa tablo «—» kalır (uydurma yok).
    private func piyasaOku() async {
        guard seferAcik, let id = seferId else { return }
        var okunan: SKTrainItkiOnizlemeDTO?
        #if DEBUG
        // I-P16b görsel kabul vitrini (`-sk_p16_vitrin`): ağ yerine Server Zod'lu fikstürün önizlemesi.
        if SKP16Vitrini.acik { okunan = SKP16Vitrini.onizleme }
        #endif
        if okunan == nil, SKTrainServisi.istenebilir {
            okunan = try? await SKTrainServisi.ortak.itkiOnizleme(seferId: id)
        }
        guard let p = okunan?.piyasaYollari else { return }
        let pay = okunan?.piyasaPayi
        func oran(_ x: Double?) -> SKHamJSON { x.map { .sayi($0) } ?? .yok }
        piyasa = [
            "piyasaPayi": pay.map { .nesne(["DOGRUDAN": oran($0.DOGRUDAN), "GERI_TEST": oran($0.GERI_TEST),
                                            "DINLENME": oran($0.DINLENME), "BASARISIZ": oran($0.BASARISIZ)]) } ?? .yok,
            "piyasaToplam": okunan?.piyasaToplam.map { .sayi(Double($0)) } ?? .yok,
            "DOGRUDAN": .sayi(Double(p.DOGRUDAN)), "GERI_TEST": .sayi(Double(p.GERI_TEST)), "DINLENME": .sayi(Double(p.DINLENME)),
            "BASARISIZ": .sayi(Double(p.BASARISIZ)), "KARARSIZ": .sayi(Double(p.KARARSIZ)), "bekleyen": .sayi(Double(p.bekleyen)),
        ]
    }

    private func basliklar(_ m: String, rozet: String) -> some View {
        HStack(spacing: normalizeWidth(6)) {
            Text(verbatim: m).rdlYazi(.satirMetni).foregroundStyle(Color.rdlMetin).skTekSatir()
            Spacer(minLength: 0)
            SKRozet(metin: rozet, renk: .rdlSoluk)
        }
    }

    /// Pilot `.defter` ızgarası: ilk hücre solda esnek, kalanlar sağa dayalı sabit sütun (P15 emsali).
    private func tabloSatiri(_ h: [SKP16KarneSunum.Hucre], baslik: Bool = false) -> some View {
        HStack(spacing: normalizeWidth(6)) {
            ForEach(Array(h.enumerated()), id: \.offset) { i, c in
                Text(verbatim: c.metin)
                    .rdlYazi(baslik || i == 0 ? .etiket : .satirMetni)
                    .monospacedDigit()
                    .foregroundStyle(baslik ? Color.rdlSoluk : Self.renk(c.rol))
                    .skTekSatir()
                    .frame(width: i == 0 ? nil : normalizeWidth(h.count > 3 ? 48 : 64), alignment: i == 0 ? .leading : .trailing)
                    .frame(maxWidth: i == 0 ? .infinity : nil, alignment: .leading)
            }
        }
        .accessibilityElement(children: .combine)
    }

    static func renk(_ r: SKP16KarneSunum.Rol) -> Color {
        switch r {
        case .metin: return .rdlMetin
        case .soluk: return .rdlSoluk
        case .veri: return .rdlVeri
        case .kazanc: return .rdlKazanc
        case .zarar: return .rdlZarar
        case .vurgu: return .rdlVurgu
        }
    }
}

extension SKP16KarneSunum.Sozluk {
    /// Uygulama dili (`AppLocale`).
    static var uygulama: Self { .init(dil: AppLocale.paraDili, t: { AppLocale.t($0, value: $1) }) }
}
