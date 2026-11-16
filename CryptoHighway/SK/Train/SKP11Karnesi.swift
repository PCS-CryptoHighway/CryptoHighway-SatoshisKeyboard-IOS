//
//  SKP11Karnesi.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · P11 «Fees inside R» tur defteri (kare 4) + karne (kare 5) · kalıp `tp-sl-tur`
//
//  ═══ NE (P11-PLAN §2 kare 4–5 · §2.1 · §3 I-P11b · §6 KARAR S1/S2/S3) ════════════════════════════════════════════
//  Sunucunun karnesi (`sefer.karne ?? sefer.araKarne`, Server `p11Karne`: `n · tp · sl · kayip · brutP1x · ucretP1x ·
//  netP1x · ort1m · n1m · ort15m · n15m · enDar · enGenis · void · turlar[] {i, iv, stopYuzde, ucretOrani, res, brutP1x,
//  netP1x, sureS} · cumle`), pilot P11-T130 `draw()` kare 4 (:657-670) ve `fillCard` (:681-687) sırasıyla:
//    · «Round ledger» (rozet `n / N`) · 10 satır # · M · STOP · Ü÷R · ⇥ · BRÜT · NET (pilot `.dft` 7 sütun) — kapanan
//      tur sunucunun `turlar[]`inden; süren tur (S1) `…` · `open` · geçen süre (sunucunun `girisMs`i); boş satır «—».
//    · alt satır: «n rounds left. The ledger keeps them across days.» (çoğul) + « VOID: n.» (çoğul; yalnız VOID > 0).
//    · TP HITS (`tp / n`) · TP HITS LOST TO FEES · GROSS RESULT · FEE · NET RESULT · FEE ÷ R · 1M AVG (· n) ·
//      FEE ÷ R · 15M AVG (· n); oynanmayan mum «—».
//    · S2: sefer sürerken ve cümle yokken bekleme satırı (`.karakter`, KARAR 141): «The sentence comes after round 10,
//      from your own numbers.» + «n / N rounds so far.» (çoğul). Cümle gelince `SKKarne` › `SKOgretmenCumlesi` çizer —
//      burada ikinci kez yazılmaz. P11 kipi (`SKKalipTpSlTur` `.p11`, 547) bekleme satırı ÇİZMEZ.
//  S3: P11'de oyun yüzeyinde defter yok → defterin TEK sahibi burasıdır, sefer sürerken de `araKarne`'den çizilir.
//
//  ═══ HESAP YOK (§3.11 · KARAR 61 · `sk_train_guard` T1) ═══════════════════════════════════════════════════════════
//  Sayıların hepsi sunucunun: oran, ortalama, sayım, P1X. Burada yalnız biçim (oran 0…1 → %, P1X → $ birim çevirisi)
//  ve satır yerleşimi. Açık turun süresi tek gösterim istisnası: sunucunun giriş anından cihaz saatine (P01 tuşu emsali,
//  `SKP01Sunum.gecenSaniye`). Alan yoksa ya da sayı değilse «—» (soluk rol).
//
//  ═══ SAF KATMAN ═══════════════════════════════════════════════════════════════════════════════════════════════════
//  `P11-SAF:BAS … P11-SAF:SON` yalnız Foundation (`sk_p11_karne_guard` keser, swiftc probe ile derler).
//
//  Anahtarlar Server S-P11-1 kataloğundan (22e6b2be; ayna 547 ca16dc15). Karne alanları Server S-P11-2 `p11Karne`
//  (92f35fc7) çıktısıyla birebir; fikstür `SKP11GenislikFiksturu` o çıktıdan üretilir.
//

import SwiftUI

// P11-SAF:BAS
/// P11 karnesinin sunumu — girdi sunucunun karnesi (+ süren turun görünür durumu), çıktı hazır dize + rol.
enum SKP11KarneSunum {
    enum Rol: String, Equatable {
        case metin, soluk, veri, kazanc, zarar, vurgu, amber
    }

    /// Ortak defter rolü → karne rolü (TP/SL ve $ yönü Train'in tek tablosundan: `SKDefterSunum.seviyeRolu` ·
    /// `yonRolu`; `sk_tf_durur_539` R: elle TP/SL seçimi yok).
    static func rol(_ d: SKDefterRol) -> Rol {
        switch d {
        case .amber: return .amber
        case .zarar: return .zarar
        case .veri: return .veri
        case .vurgu: return .vurgu
        case .soluk: return .soluk
        case .govde, .etiket: return .metin
        }
    }

    struct Hucre: Equatable {
        let metin: String
        let rol: Rol
    }

    /// Defter satırı: # · MUM · STOP % · Ü÷R · ⇥ · BRÜT · NET (pilot `.dft` sütun sırası).
    struct DefterSatiri: Equatable {
        let hucreler: [Hucre]
        /// Süren tur satırı (NET sütunu geçen süredir; görünüm saniyede bir tazeler).
        let acik: Bool
    }

    /// Süren turun sunucu alanları (`tur.gorunurDurum`: `iv` · `ucretOrani` · `girisMs`; P11-PLAN §3 uçlar).
    /// Satırı `tur.sira` DEĞİL (Server `sira = max+1`, VOID de sıra harcar — `tur.service.ts`); defterde yeri sunucunun
    /// kapanan sayısı `n`in bir sonrası (`acikSirasi`, pilot «sıradaki kapanış satırı»; iniş denetimi I-P11b 1).
    struct AcikTur: Equatable {
        let iv: String?
        let ucretOrani: Double?
        let girisMs: Double?
    }

    struct Kare4: Equatable {
        /// Defter rozeti `n / N` (sunucunun kapanan tur sayısı / seferin hedefi).
        let rozet: String
        let defter: [DefterSatiri]
        /// «n rounds left …» + « VOID: n.»; sefer bitti ve VOID yoksa `nil`.
        let altSatir: String?
        let tp: Hucre
        let kayip: Hucre
        let brut: Hucre
        /// Pilot `FEE · 0.1%` (P06 karne rolü): etiket dersin `FEE` oranıyla, değer turların ödediği ücret (−$, zarar).
        let ucretEtiketi: String
        let ucret: Hucre
        let net: Hucre
        let ort1m: Hucre
        let ort15m: Hucre
    }

    /// Sözlük: uygulamada `AppLocale`, sınavda `Localizable.strings` + stringsdict.
    struct Sozluk {
        let dil: SKParaDili
        let t: (_ anahtar: String, _ varsayilan: String) -> String
        /// Çoğul söz (stringsdict; `n` biçimi seçer, `metinler` sırayla `%1$@ %2$@ …`). Uygulamada `AppLocale.plural`.
        let cogul: (_ anahtar: String, _ metinler: [String], _ n: Int) -> String
    }

    /// Defterin satır sayısı = seferin hedefi (pilot `N`, ders sabiti `N` 10; sunucunun `hedefTur`u) — asla fazlası
    /// değil. Hedef yoksa yalnız gelen satırlar (+ açık tur). Üst sınır `azamiSatir` (sunucudan aşırı değer gelirse
    /// döngü/tuzak yok).
    static let azamiSatir = 100

    /// Açık turun defter sırası: sunucunun kapanan tur sayısı `n` + 1 (`n` yoksa gelen kapanış satırı sayısı).
    /// Hedef varsa ve `n` + 1 hedefi aşıyorsa satır yok (`nil`).
    static func acikSirasi(n: Double?, kapanan: Int, hedef: Int?) -> Int? {
        let k = n.flatMap { $0 >= 0 && $0 == $0.rounded() && $0 < Double(azamiSatir) ? Int($0) : nil } ?? kapanan
        let sira = k + 1
        if let hedef, sira > min(hedef, azamiSatir) { return nil }
        return sira <= azamiSatir ? sira : nil
    }

    static func kare4(_ k: [String: SKHamJSON], hedef: Int?, acik: AcikTur?, ucretOrani: Double?, simdiMs: Double,
                      soz: Sozluk) -> Kare4 {
        let dil = soz.dil
        let n = sayi(k["n"])
        let turlar: [Int: [String: SKHamJSON]] = Dictionary((dizi(k["turlar"]) ?? []).compactMap { v -> (Int, [String: SKHamJSON])? in
            let z = nesne(v)
            guard let i = sayi(z["i"]), i >= 1, i <= Double(azamiSatir), i == i.rounded() else { return nil }
            return (Int(i), z)
        }, uniquingKeysWith: { a, _ in a })
        let acikSira = acik == nil ? nil : acikSirasi(n: n, kapanan: turlar.count, hedef: hedef)
        let satirSayisi = hedef.map { min(max($0, 0), azamiSatir) } ?? max(turlar.keys.max() ?? 0, acikSira ?? 0)
        let defter: [DefterSatiri] = satirSayisi > 0 ? (1...satirSayisi).map { i in
            if let z = turlar[i] { return kapananSatir(i, z, dil: dil) }
            if let a = acik, acikSira == i { return acikSatir(a, sira: i, simdiMs: simdiMs, soz: soz) }
            return DefterSatiri(hucreler: [Hucre(metin: tam(Double(i), dil), rol: .soluk)] + Array(repeating: bos, count: 6), acik: false)
        } : []
        let rozet: String = n.map { x in hedef.map { tam(x, dil) + " / " + tam(Double($0), dil) } ?? tam(x, dil) } ?? "—"
        let oynandi = (n ?? 0) > 0
        return Kare4(
            rozet: rozet,
            defter: defter,
            altSatir: altSatir(n: n, hedef: hedef, void: sayi(k["void"]), soz: soz),
            tp: oynandi ? (sayi(k["tp"]).map { Hucre(metin: tam($0, dil) + " / " + tam(n ?? 0, dil), rol: .metin) } ?? bos) : bos,
            kayip: oynandi ? hucre(sayi(k["kayip"]), .vurgu) { tam($0, dil) } : bos,
            brut: oynandi ? para(sayi(k["brutP1x"]), dil) : bos,
            ucretEtiketi: String(format: soz.t("sk.train.etiket.ucret", "FEE · %@"),
                                 ucretOrani.map { SKSayi.bps($0 * 10_000, dil: dil) } ?? "—"),
            // X198 · ücret −$ değeri: renk BASILAN değerden (`para` → `yonRolu`; sente sıfır «$0.00» soluk, ham `> 0` değil).
            ucret: oynandi ? para(sayi(k["ucretP1x"]).map { -$0 }, dil) : bos,
            net: oynandi ? para(sayi(k["netP1x"]), dil) : bos,
            ort1m: ortalama(sayi(k["ort1m"]), sayi(k["n1m"]), dil),
            ort15m: ortalama(sayi(k["ort15m"]), sayi(k["n15m"]), dil))
    }

    /// S2 · bekleme satırı (pilot :672-673; KARAR 141 `.karakter`): yalnız sefer sürerken ve sunucunun cümlesi yokken.
    /// İki satır: «… after round N …» + «n / N rounds so far.» (P01 bekleme sözleri). Hedef yoksa `nil`.
    static func bekleme(seferAcik: Bool, karne k: [String: SKHamJSON]?, bitenTur: Int, hedef: Int?, soz: Sozluk) -> String? {
        guard seferAcik, (dizi(k?["cumle"]) ?? []).isEmpty, let hedef else { return nil }
        let dil = soz.dil
        let h = tam(Double(hedef), dil)
        let ilk = String(format: soz.t("sk.train.p01.karakter.bekliyor", "The sentence comes after round %@, from your own numbers."), h)
        // Pilot :673 «n / N rounds so far.» = P01 bekleme sayacı (aynı rol, aynı söz; `p01.karakter.sayac`, isim N'yi sayar).
        return ilk + "\n" + String(format: soz.t("sk.train.p01.karakter.sayac", "%1$@ / %2$@ rounds so far."), tam(Double(bitenTur), dil), h)
    }

    // MARK: Satırlar

    private static func kapananSatir(_ i: Int, _ z: [String: SKHamJSON], dil: SKParaDili) -> DefterSatiri {
        // Pilot `r.res==='TP'?'vurgu':'dn'` → Train'in TP/SL rol tablosu (TP amber · SL zarar); tanınmayan sonuç «—».
        let cikis = metin(z["res"]).flatMap { r in SKDefterSunum.seviyeRolu(cikis: r).map { Hucre(metin: r, rol: rol($0)) } } ?? bos
        return DefterSatiri(hucreler: [
            Hucre(metin: tam(Double(i), dil), rol: .soluk),
            metin(z["iv"]).map { Hucre(metin: SKTrainZaman.aralik($0, dil: dil), rol: .metin) } ?? bos,
            hucre(sayi(z["stopYuzde"]), .metin) { SKSayi.yuzdeIsaretsiz($0, dil: dil, hane: 2) },
            hucre(sayi(z["ucretOrani"]), .vurgu) { oran($0, dil) },
            cikis,
            para(sayi(z["brutP1x"]), dil),
            para(sayi(z["netP1x"]), dil),
        ], acik: false)
    }

    /// Pilot :662 süren tur: # · MUM · STOP · Ü÷R · `…` (veri) · `open` (veri) · geçen süre (soluk).
    /// STOP %: sunucunun görünür durumunda alan yok (P11-PLAN §3 `gorunurDurum` = P01 alanları + `iv` + `ucretOrani`) →
    /// «—» (istemci `giris`/`sl`den yüzde türetmez, T1). Açık soru: Server `gorunurDurum.stopYuzde`.
    private static func acikSatir(_ a: AcikTur, sira: Int, simdiMs: Double, soz: Sozluk) -> DefterSatiri {
        let dil = soz.dil
        let sure = a.girisMs.map { SKM3Bicim.gecen(TimeInterval(gecenSaniye(girisMs: $0, simdiMs: simdiMs))) } ?? "—"
        return DefterSatiri(hucreler: [
            Hucre(metin: tam(Double(sira), dil), rol: .soluk),
            a.iv.map { Hucre(metin: SKTrainZaman.aralik($0, dil: dil), rol: .metin) } ?? bos,
            bos,
            hucre(a.ucretOrani, .vurgu) { oran($0, dil) },
            Hucre(metin: "…", rol: .veri),
            // Pilot `open`/`açık`: kalıp-üstü durum sözü (`train:durum.acik`, ders kartı rozetiyle aynı rol sözü).
            Hucre(metin: soz.t("sk.train.durum.acik", "OPEN"), rol: .veri),
            Hucre(metin: sure, rol: .soluk),
        ], acik: true)
    }

    /// Pilot :669 `${N-n} rounds left. The ledger keeps them across days.` (Server `p11.kalan`, çoğul) + ` VOID: n.`.
    private static func altSatir(n: Double?, hedef: Int?, void: Double?, soz: Sozluk) -> String? {
        let dil = soz.dil
        var parca: [String] = []
        // HESAP İSTİSNASI (gerekçeli, `sk_p11_karne_guard` K5): `kalan = hedef − n` — pilot `N-n` aynen; Server
        // `p11Karne`'de «kalan» alanı yok, iki sunucu sayısının farkı yalnız sözün sayısıdır (karar/puan değil).
        if let hedef, let n, n >= 0, n < Double(hedef) {
            let kalan = Double(hedef) - n
            parca.append(soz.cogul("sk.train.p11.kalan", [tam(kalan, dil)], Int(kalan)))
        }
        if let v = void, v > 0 {
            // Server `p11.voidSayisi` «VOID: %@» (sayıdan sonra isim yok → çoğul çifti gerekmez).
            parca.append(String(format: soz.t("sk.train.p11.voidSayisi", "VOID: %@"), tam(v, dil)))
        }
        return parca.isEmpty ? nil : parca.joined(separator: " ")
    }

    // MARK: Biçim

    /// Boş değer: «—» her yerde soluk rol.
    static let bos = Hucre(metin: "—", rol: .soluk)

    static func hucre(_ x: Double?, _ rol: Rol, _ bicim: (Double) -> String) -> Hucre {
        x.map { Hucre(metin: bicim($0), rol: rol) } ?? bos
    }

    /// Pilot `pr`: oran (0…1) tam yüzde — EN `81%` · TR `%81` (biçim, hesap değil).
    static func oran(_ f: Double, _ dil: SKParaDili) -> String { SKSayi.yuzdeIsaretsiz(f * 100, dil: dil, hane: 0) }

    /// Pilot `fillCard` `pr(f) · n`: oynanmayan mum (adet 0 ya da yok) «—».
    static func ortalama(_ f: Double?, _ n: Double?, _ dil: SKParaDili) -> Hucre {
        guard let f, let n, n > 0 else { return bos }
        return Hucre(metin: oran(f, dil) + " · " + tam(n, dil), rol: .vurgu)
    }

    /// İşaretli $ (pilot `sg`) — P1X birim çevirisi; renk yönden (Train defterinin tek kuralı `SKDefterSunum.yonRolu`).
    static func para(_ p1x: Double?, _ dil: SKParaDili) -> Hucre {
        guard let p1x else { return bos }
        let usd = SKTrainPara.dolar(ortalama: p1x)
        return Hucre(metin: SKSanalDolar.pnl(usd, dil: dil), rol: rol(SKDefterSunum.yonRolu(usd)))
    }

    static func tam(_ x: Double, _ dil: SKParaDili) -> String { SKSayi.sayi(x, hane: 0, dil: dil) }

    /// Geçen süre (sn, aşağı yuvarlanır; negatif 0) — `SKP01Sunum.gecenSaniye` ile aynı kural (pilot `mmss` `floor`).
    /// Üst sınır `azamiSure` (sunucudan aşırı giriş anı gelirse `Int` tuzağı yok; ~31 yıl).
    static let azamiSure: Double = 1_000_000_000

    static func gecenSaniye(girisMs: Double, simdiMs: Double) -> Int {
        let s = min((simdiMs - girisMs) / 1000, azamiSure)
        guard s.isFinite, s > 0 else { return 0 }
        return Int(s.rounded(.down))
    }

    private static func nesne(_ v: SKHamJSON?) -> [String: SKHamJSON] {
        if case .nesne(let o)? = v { return o }
        return [:]
    }

    private static func dizi(_ v: SKHamJSON?) -> [SKHamJSON]? {
        if case .dizi(let a)? = v { return a }
        return nil
    }

    private static func metin(_ v: SKHamJSON?) -> String? {
        if case .metin(let s)? = v { return s }
        return nil
    }

    private static func sayi(_ v: SKHamJSON?) -> Double? {
        guard case .sayi(let n)? = v, n.isFinite else { return nil }
        return n
    }
}
// P11-SAF:SON

// MARK: - Görünüm

/// P11 karne bölümü (`SKKalipKarnesi` › `case "P11"`): kare 4 defter + karne satırları, S2 bekleme satırı.
struct SKP11Karnesi: View {
    let karne: [String: SKHamJSON]
    /// Seferin hedefi (`sefer.hedefTur`, ders sabiti `N`).
    var hedef: Int? = nil
    /// Sefer sürüyor mu (`SKKarne`: `sefer.durum == .acik`); S2 bekleme satırı yalnız sürerken.
    var seferAcik = false
    var bitenTur = 0
    /// S1: süren tur (`SKKarne` `sefer.turlar` içinden ACIK olan); yoksa `nil`.
    var acik: SKP11KarneSunum.AcikTur? = nil
    /// Dersin `FEE` sabiti (pilot `FEE · 0.1%` etiketi; P06 emsali).
    var ucretOrani: Double? = nil
    /// Sabit «şimdi» (ms) — yalnız tek kare çizimi (375 pt ölçümü, ImageRenderer): verilirse saniyelik TimelineView kurulmaz.
    var sabitSimdiMs: Double? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            if let sabitSimdiMs {
                govde(simdiMs: sabitSimdiMs)
            } else if acik?.girisMs != nil {
                // Süren turun süresi saniyede bir (P01 tuşu emsali; kadans tek yardımcıdan, `countdown_kadans` K1).
                SKSayacTakvimi(CountdownSchedule(deadline: nil, saniyelik: true)) { an in
                    govde(simdiMs: SKTrainZaman.simdi(an.date).timeIntervalSince1970 * 1000)
                }
            } else {
                govde(simdiMs: SKTrainZaman.simdi(Date()).timeIntervalSince1970 * 1000)
            }
            if let b = SKP11KarneSunum.bekleme(seferAcik: seferAcik, karne: karne, bitenTur: bitenTur, hedef: hedef, soz: .uygulama) {
                SKKarakterSatiri(metin: b)
            }
        }
    }

    private func govde(simdiMs: Double) -> some View {
        let k = SKP11KarneSunum.kare4(karne, hedef: hedef, acik: acik, ucretOrani: ucretOrani, simdiMs: simdiMs, soz: .uygulama)
        return VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            defter(k)
            Rectangle().fill(Color.rdlCizgi).frame(height: 1)
            satirlar(k)
        }
    }

    private func defter(_ k: SKP11KarneSunum.Kare4) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            HStack(spacing: normalizeWidth(6)) {
                Text(verbatim: AppLocale.t("sk.train.p01.defter", value: "Round ledger"))
                    .rdlYazi(.satirMetni).foregroundStyle(Color.rdlMetin).skTekSatir()
                Spacer(minLength: 0)
                SKRozet(metin: k.rozet, renk: .rdlSoluk)
            }
            SKP11DefterSatiri(hucreler: Self.basliklar.map { SKP11KarneSunum.Hucre(metin: $0, rol: .soluk) }, baslik: true)
            ForEach(Array(k.defter.enumerated()), id: \.offset) { _, s in
                SKP11DefterSatiri(hucreler: s.hucreler, baslik: false)
            }
            if let alt = k.altSatir {
                Text(verbatim: alt).rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    /// Pilot `.dft` başlığı: # · C/M · STOP · F÷R/Ü÷R · ⇥ · GROSS/BRÜT · NET.
    private static var basliklar: [String] {
        ["#", AppLocale.t("sk.train.p11.defter.mum", value: "C"), AppLocale.t("sk.train.p11.sutun.stop", value: "STOP"),
         AppLocale.t("sk.train.p11.ucretRKisa", value: "F÷R"), "⇥",
         AppLocale.t("sk.train.etiket.brutKisa", value: "GROSS"), AppLocale.t("sk.train.etiket.netKisa", value: "NET")]
    }

    private func satirlar(_ k: SKP11KarneSunum.Kare4) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p11.tpIsabeti", value: "TP HITS"), deger: k.tp.metin,
                             degerRengi: Self.renk(k.tp.rol))
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p11.ucretleEksi", value: "TP HITS LOST TO FEES"), deger: k.kayip.metin,
                             degerRengi: Self.renk(k.kayip.rol))
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.etiket.brut", value: "GROSS RESULT"), deger: k.brut.metin,
                             degerRengi: Self.renk(k.brut.rol))
            // Pilot `FEE · 0.1%` + `.dn` değer (P06 karne rolü): oran etikette, ödenen ücret değer sütununda.
            SKKotasyonSatiri(etiket: k.ucretEtiketi, deger: k.ucret.metin, degerRengi: Self.renk(k.ucret.rol))
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.etiket.net", value: "NET RESULT"), deger: k.net.metin,
                             degerRengi: Self.renk(k.net.rol))
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p11.ort.1m", value: "FEE ÷ R · 1M AVG"), deger: k.ort1m.metin,
                             degerRengi: Self.renk(k.ort1m.rol))
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p11.ort.15m", value: "FEE ÷ R · 15M AVG"), deger: k.ort15m.metin,
                             degerRengi: Self.renk(k.ort15m.rol))
        }
    }

    /// Rol → renk (P06–P10 karnesiyle aynı tablo).
    static func renk(_ r: SKP11KarneSunum.Rol) -> Color {
        switch r {
        case .metin: return .rdlMetin
        case .soluk: return .rdlSoluk
        case .veri: return .rdlVeri
        case .kazanc: return .rdlKazanc
        case .zarar: return .rdlZarar
        case .vurgu: return .rdlVurgu
        case .amber: return .rdlAmber
        }
    }
}

/// Defter satırı (pilot `.dft`: `16px 28px 50px 40px 22px 1fr 1fr`, gap 7 → ritim alfabesinin 6sı, `kap_dili` K4): # ve ⇥ dar, BRÜT/NET esnek sağa dayalı.
private struct SKP11DefterSatiri: View {
    let hucreler: [SKP11KarneSunum.Hucre]
    let baslik: Bool

    /// Pilot sütun genişlikleri (px → pt, `normalizeWidth`); `nil` = esnek.
    private static let genislikler: [CGFloat?] = [16, 28, 50, 40, 22, nil, nil]
    /// Sağa dayalı sütunlar (pilot `.r`): STOP · Ü÷R · BRÜT · NET.
    private static let saga: Set<Int> = [2, 3, 5, 6]

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(6)) {
            ForEach(Array(hucreler.enumerated()), id: \.offset) { i, h in
                let w = i < Self.genislikler.count ? Self.genislikler[i] : nil
                Text(verbatim: h.metin)
                    .rdlYazi(baslik ? .etiket : .satirMetni)
                    .monospacedDigit()
                    .foregroundStyle(SKP11Karnesi.renk(h.rol))
                    .skTekSatir()
                    .frame(width: w.map(normalizeWidth), alignment: Self.saga.contains(i) ? .trailing : .leading)
                    .frame(maxWidth: w == nil ? .infinity : nil, alignment: Self.saga.contains(i) ? .trailing : .leading)
            }
        }
        // Satır tek VoiceOver öğesi (P09 Z5 emsali).
        .accessibilityElement(children: .combine)
    }
}

extension SKP11KarneSunum.Sozluk {
    /// Uygulama dili (`AppLocale`).
    static var uygulama: Self {
        .init(dil: AppLocale.paraDili, t: { AppLocale.t($0, value: $1) },
              cogul: { anahtar, metinler, n in SKP11KarneSunum.cogulUygulama(anahtar, metinler, n) })
    }
}

extension SKP11KarneSunum {
    /// Stringsdict çoğulu (`%1$@ … %N$#@n@`; `n` son argüman) — `AppLocale.cogul(tablo: nil, …)` dizi alan yol.
    fileprivate static func cogulUygulama(_ anahtar: String, _ m: [String], _ n: Int) -> String {
        AppLocale.cogul(tablo: nil, anahtar, m.map { $0 as CVarArg } + [n])
    }
}
