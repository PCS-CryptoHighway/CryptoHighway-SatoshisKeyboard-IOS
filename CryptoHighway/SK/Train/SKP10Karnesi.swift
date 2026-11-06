//
//  SKP10Karnesi.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · P10 korelasyon tablosu + tahmin defteri (kare 4) + tur karnesi (kare 5)
//  · kalıp `ikili`
//
//  ═══ NE (P10-PLAN §2 kare 4–5 · §2.1 · §3 I-P10b) ═══════════════════════════
//  Sunucunun karnesi (`ikiliEki.karne`: `tur` = Server `ikiliTurKarnesi` + `tahminler[]` (görünür durum biçimi),
//  `ders` = `tablo[]` · `tahminSayisi` · `isabetOrani` · `ortFark` · `void` · `cumle`), pilot P10-Y014 `renderK4`
//  (:599-623) ve `renderK5` (:624-640) sırasıyla:
//    · kare 4: «Your correlation table» PAIR · 15 · 30 · 90 · 120 · AVG (çift başına son ölçüm; en yeni 6 satır üstte;
//      boşsa «Empty until your first locked guess.») · «Your guesses» (rozet `ölçülen/boyu`) saat · çift ·
//      `tahmin → ölçüm` · HIT / MISS / VOID (en yeni 6) + VOID dipnotu · HIT RATE · AVERAGE GAP · VOID · NO DATA.
//    · kare 5: «Round card» · SCORED · YOUR HITS · LAZY HITS (büyük, yalnız tur bitince) · AVERAGE GAP ·
//      15 DAYS VS AVERAGE · ROUND WON YES/NO + sebep (değer etiketin altında tam satır, pilot d1 `.genis`); bitmeden
//      dürüst boş hâl «No round finished yet. Rewards come after n measured guesses.» (n = sunucunun `boyu`);
//      süresi dolan turda rozet + sunucunun sebep satırı.
//  Öğretmen cümlesi (`ders.cumle`, yalnız 5 ölçülen tahminden sonra) `SKKarne` › `SKOgretmenCumlesi` yolundan — burada
//  ikinci kez yazılmaz. Ödül (KARAR 148): kazanılan ve kaybedilen turda aynı — yalnız `SKTrainOdulDTO.gold` çipi;
//  `kazandi` yalnız ROUND WON satırında görünür, ödülü açıp kapatmaz.
//
//  ═══ HESAP YOK (§3.11 · KARAR 61 · `sk_train_guard` T1) ════════════════════
//  Her sayı karneden: r'ler, ortalama, fark, isabet, tembel, oran, sayımlar sunucunun. Burada yalnız biçim (oran → %
//  birim çevirisi, P1X → $ emsali), sıralama ve ilk 6 satırın seçimi (pilot `slice`). Alan yoksa ya da sayı değilse «—».
//
//  ═══ SAF KATMAN ═════════════════════════════════════════════════════════════
//  `P10-SAF:BAS … P10-SAF:SON` yalnız Foundation: `sk_p10_karne_guard` bloğu keser, swiftc'de probe ile derler ve
//  Server S-P10-2 kalıbının kendi karnesine (`ikiliEki.karne`) karşı pilot kuralıyla EN + TR sınar.
//

import SwiftUI

// P10-SAF:BAS
/// P10 karnesinin sunumu — girdi sunucunun karnesi, çıktı hazır dize + rol.
enum SKP10KarneSunum {
    enum Rol: String, Equatable {
        case metin, soluk, veri, kazanc, zarar, vurgu
    }

    struct Hucre: Equatable {
        let metin: String
        let rol: Rol
    }

    /// Korelasyon tablosunun satırı: çift + 15 · 30 · 90 · 120 · ORT (ORT veri rolü, pilot `.orta.veri`).
    struct TabloSatiri: Equatable {
        let cift: String
        let degerler: [Hucre]
    }

    /// Tahmin defterinin satırı (pilot `.olay`): kilit saati · çift · `tahmin → ölçüm` · sonuç.
    struct DefterSatiri: Equatable {
        let saat: String
        let cift: String
        let deger: Hucre
        let sonuc: Hucre
        /// Kaçan seri tavanında VOID olan tahmin (dipnot bunu sayar).
        let void: Bool
    }

    struct Kare4: Equatable {
        let tablo: [TabloSatiri]
        /// Tablo boşken pilotun satırı; doluysa `nil`.
        let tabloBos: String?
        /// Defter başlığının rozeti: `ölçülen/boyu` (sunucunun iki sayısı) · «—».
        let turRozeti: String
        let defter: [DefterSatiri]
        let defterBos: String?
        /// Defterde VOID varsa pilotun dipnotu.
        let voidNotu: String?
        let isabetOrani: Hucre
        let ortFark: Hucre
        let void: Hucre
    }

    struct Kare5: Equatable {
        /// Tur 5 ölçülen tahminle kapandı (sunucunun `olculen` = `boyu`).
        let bitti: Bool
        let puanlanan: Hucre
        let isabet: Hucre
        let tembel: Hucre
        let ortFark: Hucre
        let kisaUzaklik: Hucre
        /// ROUND WON değeri (YES/NO + sebep); bitmeden `nil`.
        let kazandi: Hucre?
        /// SÜRESİ DOLDU rozeti; yoksa `nil`.
        let rozet: Hucre?
        /// Rozetin sebep satırı (`tur.sureSatiri`) ya da bitmemiş turun boş hâli; yoksa `nil`.
        let satir: String?
    }

    /// Sözlük: uygulamada `AppLocale.t`, sınavda `Localizable.strings`.
    struct Sozluk {
        let dil: SKParaDili
        let t: (_ anahtar: String, _ varsayilan: String) -> String
        /// Çoğul söz (stringsdict; `n` biçimi seçer, `metin` ekrana basılan sayı). Uygulamada `AppLocale.plural`.
        let cogul: (_ anahtar: String, _ metin: String, _ n: Int) -> String
    }

    /// Tablonun ve defterin en çok satırı (pilot `slice(-6)` · `slice(0,6)`).
    static let enCokSatir = 6
    /// Tablonun ölçüm sütunları (Server `IkiliTabloSatiri` alanları, pilot `WINS` + `avg`); başlık sütunun adından.
    static let sutunlar = ["r15", "r30", "r90", "r120", "ort"]

    /// Kare 4. `tz` = cihazın saat dilimi (kilit saati, pilot `hhmm`); sınav UTC verir. `simdi` = uygulama saati
    /// (`SKTrainZaman.simdi`): bugünün kilidi yalnız saatle, başka günün kilidi gün + saatle (K24).
    static func kare4(_ k: [String: SKHamJSON], soz: Sozluk, tz: TimeZone, simdi: Date) -> Kare4 {
        let dil = soz.dil
        let t = nesne(k["tur"])
        let d = nesne(k["ders"])
        let satirlar: [TabloSatiri] = (dizi(d["tablo"]) ?? []).compactMap { v in
            let z = nesne(v)
            guard let a = metin(z["a"]), let b = metin(z["b"]) else { return nil }
            return TabloSatiri(cift: cift(a, b), degerler: sutunlar.map { s in
                hucre(sayi(z[s]), s == "ort" ? .veri : .metin) { r($0, dil) }
            })
        }
        // Pilot `s.slice(-6).reverse()`: sunucu satırları son ölçüm sırasıyla verir → en yeni 6, en yenisi üstte.
        let tablo = Array(satirlar.suffix(enCokSatir).reversed())
        let tahminler: [(kilit: Double, n: Double, z: [String: SKHamJSON])] = (dizi(t["tahminler"]) ?? []).compactMap { v in
            let z = nesne(v)
            guard let kilit = sayi(z["kilitMs"]), let n = sayi(z["n"]) else { return nil }
            return (kilit, n, z)
        }
        // Pilot: kilit anına göre en yeni üstte, ilk 6.
        let defter: [DefterSatiri] = tahminler.sorted { $0.kilit != $1.kilit ? $0.kilit > $1.kilit : $0.n > $1.n }
            .prefix(enCokSatir).compactMap { x in
                guard let a = metin(x.z["a"]), let b = metin(x.z["b"]), let st = metin(x.z["st"]) else { return nil }
                let saat = saatMetni(x.kilit, tz, dil: dil, simdi: simdi)
                if st == "void" {
                    return DefterSatiri(saat: saat, cift: cift(a, b), deger: bos,
                                        sonuc: Hucre(metin: soz.t("sk.train.p10.void", "VOID · NO DATA"), rol: .soluk), void: true)
                }
                let olcum = nesne(x.z["olcum"])
                let deger = r(sayi(x.z["tahmin"]), dil) + " → " + r(sayi(olcum["ort"]), dil)
                return DefterSatiri(saat: saat, cift: cift(a, b), deger: Hucre(metin: deger, rol: .metin), sonuc: isaret(x.z["isabet"], soz), void: false)
            }
        let voidVar = defter.contains { $0.void }
        let olculen = sayi(t["olculen"])
        let boyu = sayi(t["boyu"])
        let turRozeti = olculen.flatMap { o in boyu.map { tam(o, dil) + "/" + tam($0, dil) } } ?? "—"
        let oran = sayi(d["isabetOrani"])
        let isabetSayisi = sayi(d["isabet"])
        let tahminSayisi = sayi(d["tahminSayisi"])
        return Kare4(
            tablo: tablo,
            tabloBos: tablo.isEmpty ? soz.t("sk.train.p10.tablo.bos", "Empty until your first locked guess.") : nil,
            turRozeti: turRozeti,
            defter: defter,
            defterBos: defter.isEmpty ? soz.t("sk.train.p10.defter.bos", "No guesses yet.") : nil,
            voidNotu: voidVar ? soz.t("sk.train.p10.voidAciklama", "VOID: a coin's daily candle series never came, so there was no measure. No score.") : nil,
            // Pilot `pc0`: oran (0…1) yüzde birimine çevrilir (biçim, hesap değil). K10: önünde sunucunun iki sayısı
            // `isabet/tahminSayisi` (Server `ders.isabet`, cb093f5e); biri yoksa yalnız yüzde (istemci orandan sayı türetmez).
            isabetOrani: hucre(oran, .metin) { o in
                let yuzde = SKSayi.yuzdeIsaretsiz(o * 100, dil: dil, hane: 0)
                guard let isabetSayisi, let tahminSayisi else { return yuzde }
                return tam(isabetSayisi, dil) + "/" + tam(tahminSayisi, dil) + " · " + yuzde
            },
            ortFark: hucre(sayi(d["ortFark"]), .metin) { ondalik($0, dil) },
            void: Hucre(metin: sayi(d["void"]).map { tam($0, dil) } ?? "—", rol: .soluk))
    }

    /// Kare 5. Sayılar yalnız tur bitince (pilot `done`); bitmeden «—» + boş hâl satırı.
    static func kare5(_ k: [String: SKHamJSON], soz: Sozluk) -> Kare5 {
        let dil = soz.dil
        let t = nesne(k["tur"])
        let olculen = sayi(t["olculen"])
        let boyu = sayi(t["boyu"])
        let bitti: Bool
        if let olculen, let boyu, boyu > 0 { bitti = olculen >= boyu } else { bitti = false }
        let sure = metin(t["rozet"]) == "SURESI_DOLDU"
        func say(_ ad: String, _ rol: Rol) -> Hucre {
            guard bitti, let x = sayi(t[ad]) else { return bos }
            return Hucre(metin: tam(x, dil), rol: rol)
        }
        let isabet = sayi(t["isabet"])
        let kazandi: Hucre?
        switch (bitti, t["kazandi"]) {
        case (true, .mantik(true)?): kazandi = Hucre(metin: soz.t("sk.train.p10.karne.evet", "YES · beat the lazy pick"), rol: .kazanc)
        case (true, .mantik(false)?): kazandi = Hucre(metin: soz.t("sk.train.p10.karne.hayir", "NO · not above the lazy pick"), rol: .zarar)
        default: kazandi = nil
        }
        let satir: String?
        if sure {
            satir = sureSatiri(nesne(t["sureSatiri"]), soz: soz)
        } else if bitti {
            satir = nil
        } else {
            // K10/K18: Server `p10.karne.bos_one/_other` (Onay 221) → stringsdict; boyu yoksa sayısız «—» çoğul.
            let n = boyu.map { tam($0, dil) } ?? "—"
            satir = soz.cogul("sk.train.p10.karne.bos", n, Int(boyu ?? 0))
        }
        return Kare5(
            bitti: bitti,
            puanlanan: say("olculen", .metin),
            // Renk = doğruluk (P09 AÇIK-2): isabet yoksa kazanç rengi yok.
            isabet: say("isabet", (isabet ?? 0) > 0 ? .kazanc : .metin),
            tembel: say("tembel", .vurgu),
            ortFark: bitti ? hucre(sayi(t["ortFark"]), .metin) { ondalik($0, dil) } : bos,
            kisaUzaklik: bitti ? hucre(sayi(t["kisaUzaklik"]), .metin) { ondalik($0, dil) } : bos,
            kazandi: kazandi,
            rozet: sure ? Hucre(metin: katalogdan(soz, "sk.train.durum.suresiDoldu") ?? "—", rol: .soluk) : nil,
            satir: satir)
    }

    /// Z1 (orkestra 11-05, DENETIM-INIS-IP10b): aynı ekranda iki «Your guesses» defteri olmaz. Sefer sürerken defterin
    /// sahibi oyun yüzeyi (`SKKalipIkili`, bekleme/deneme ayrıntısıyla); karnenin defteri YALNIZ biten seferde (pilot kare 4
    /// tek defter). HIT RATE · AVERAGE GAP · VOID dersin sayılarıdır, iki hâlde de karnede kalır.
    static func defterGorunur(seferAcik: Bool) -> Bool { !seferAcik }

    /// Sefer sürerken karne yalnız seferde en az bir tahmin varken (P09 Z1 emsali: kilit ekranının altında boş karne
    /// yok). Sunucunun `tur.tahminler` dizisi; bekleyen tahmin de sayılır (defterde görünür).
    static func tahminVar(_ k: [String: SKHamJSON]?) -> Bool {
        guard let k, let a = dizi(nesne(k["tur"])["tahminler"]) else { return false }
        return !a.isEmpty
    }

    /// Süresi dolan turun sebep satırı (`{anahtar: train:p10.sure.kapandi, degerler: {p1 ölçülen, p2 gün}}`); iki sayı
    /// sunucunun, söz katalogdan. Anahtar, şablon ya da sayı yoksa `nil`.
    static func sureSatiri(_ c: [String: SKHamJSON], soz: Sozluk) -> String? {
        guard metin(c["anahtar"]) == "train:p10.sure.kapandi", let sablon = katalogdan(soz, "sk.train.p10.sure.kapandi") else { return nil }
        let d = nesne(c["degerler"])
        func deger(_ ad: String) -> String? {
            let v = nesne(d[ad])
            guard let x = sayi(v["deger"]) else { return nil }
            return SKSayi.sayi(x, hane: Int(sayi(v["ondalik"]) ?? 0), dil: soz.dil)
        }
        guard let p1 = deger("p1"), let p2 = deger("p2") else { return nil }
        return String(format: sablon, p1, p2)
    }

    /// Katalogda (aynada) olan söz; yoksa `nil` (anahtar adı ya da boş metin basılmaz).
    static func katalogdan(_ soz: Sozluk, _ anahtar: String) -> String? {
        let m = soz.t(anahtar, "")
        return m.isEmpty || m == anahtar ? nil : m
    }

    /// Pilot `isabet` rozeti: HIT kazanç · MISS zarar · ölçülmemiş «—» soluk (renk = doğruluk).
    static func isaret(_ v: SKHamJSON?, _ soz: Sozluk) -> Hucre {
        switch v {
        case .mantik(true)?: return Hucre(metin: soz.t("sk.train.p10.isabet", "HIT"), rol: .kazanc)
        case .mantik(false)?: return Hucre(metin: soz.t("sk.train.p10.iska", "MISS"), rol: .zarar)
        default: return bos
        }
    }

    /// Boş değer: «—» her yerde soluk rol (K10 rol kuralı; değer yoksa metin/veri rengi yok).
    static let bos = Hucre(metin: "—", rol: .soluk)

    /// Sunucunun sayısı varsa `rol` ile biçimli hücre; yoksa `bos`.
    static func hucre(_ x: Double?, _ rol: Rol, _ bicim: (Double) -> String) -> Hucre {
        x.map { Hucre(metin: bicim($0), rol: rol) } ?? bos
    }

    /// Pilot `pairL`: `BTC · PAXG` (coin kodu sunucunun).
    static func cift(_ a: String, _ b: String) -> String { a + " · " + b }

    /// Pilot `rS`: işaretli 2 hane, sıfıra yuvarlanan işaretsiz (EN `+0.94` · TR `+0,94`).
    static func r(_ x: Double?, _ dil: SKParaDili) -> String {
        x.map { SKSayi.sayi($0, hane: 2...2, dil: dil, isaretli: true) } ?? "—"
    }

    /// Pilot `dec`: 2 hane (EN `0.21` · TR `0,21`).
    static func ondalik(_ x: Double?, _ dil: SKParaDili) -> String {
        x.map { SKSayi.sayi($0, hane: 2, dil: dil) } ?? "—"
    }

    static func tam(_ x: Double, _ dil: SKParaDili) -> String { SKSayi.sayi(x, hane: 0, dil: dil) }

    /// Sunucu anı (ms) → `tz` saatinde: bugünse «HH:mm» (pilot `hhmm`); değilse gün + ay + saat (P10 KUYRUK K24 —
    /// «17:07» dünkü kilidi bugünkü gibi okutuyordu). Gün: yerelin `dMMM` şablonu (`SKTrainZaman.utcAn` ailesi) + boşluk +
    /// «HH:mm» → EN `Nov 5 17:07` · TR `5 Kas 17:07` (ICU'nun `dMMMHHmm` EN'de eklediği «at» sözü dar sütunda yok,
    /// OS sürümüne de bağlı değil); yeni söz yok. Yalnız gösterim.
    static func saatMetni(_ ms: Double, _ tz: TimeZone, dil: SKParaDili, simdi: Date) -> String {
        let an = Date(timeIntervalSince1970: ms / 1_000)
        var takvim = Calendar(identifier: .gregorian)
        takvim.timeZone = tz
        let f = DateFormatter()
        f.timeZone = tz
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "HH:mm"
        let saat = f.string(from: an)
        guard !takvim.isDate(an, inSameDayAs: simdi) else { return saat }
        let g = DateFormatter()
        g.timeZone = tz
        g.locale = Locale(identifier: dil == .tr ? "tr_TR" : "en_US")
        g.setLocalizedDateFormatFromTemplate("dMMM")
        return g.string(from: an) + " " + saat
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
// P10-SAF:SON

// MARK: - Görünüm

/// P10 karne bölümü (`SKKalipKarnesi` › `case "P10"`): kare 4 tablo + defter, kare 5 tur karnesi.
struct SKP10Karnesi: View {
    let karne: [String: SKHamJSON]
    /// Seferin gold ödülü (`SKTrainOdulDTO.gold`; KARAR 148: kazanılan ve kaybedilen turda aynı).
    var gold: Int? = nil
    /// Sefer sürüyor mu (`SKKarne`: `sefer.durum == .acik`); Z1: sürerken defter oyun yüzeyinde.
    var seferAcik = false

    var body: some View {
        let k4 = SKP10KarneSunum.kare4(karne, soz: .uygulama, tz: .current, simdi: SKTrainZaman.simdi(Date()))
        let k5 = SKP10KarneSunum.kare5(karne, soz: .uygulama)
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            SKP10Tablosu(satirlar: k4.tablo, bos: k4.tabloBos)
            Rectangle().fill(Color.rdlCizgi).frame(height: 1)
            defterBolumu(k4)
            Rectangle().fill(Color.rdlCizgi).frame(height: 1)
            karneBolumu(k5)
        }
    }

    private func defterBolumu(_ k: SKP10KarneSunum.Kare4) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            // Z1: sefer sürerken «Your guesses» oyun yüzeyinin (`SKKalipIkili`); burada yalnız biten seferde.
            if SKP10KarneSunum.defterGorunur(seferAcik: seferAcik) {
                HStack(spacing: normalizeWidth(6)) {
                    Text(verbatim: AppLocale.t("sk.train.p10.defter.baslik", value: "Your guesses"))
                        .rdlYazi(.satirMetni).foregroundStyle(Color.rdlMetin).skTekSatir()
                    Spacer(minLength: 0)
                    SKRozet(metin: k.turRozeti, renk: .rdlSoluk)
                }
                ForEach(Array(k.defter.enumerated()), id: \.offset) { _, s in
                    SKP10DefterSatiri(satir: s)
                }
                if let bos = k.defterBos {
                    Text(verbatim: bos).rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk)
                }
                if let not = k.voidNotu {
                    Text(verbatim: not).rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p10.isabetOrani", value: "HIT RATE"), deger: k.isabetOrani.metin,
                             degerRengi: Self.renk(k.isabetOrani.rol))
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p10.ortalamaFark", value: "AVERAGE GAP"), deger: k.ortFark.metin,
                             degerRengi: Self.renk(k.ortFark.rol))
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p10.void", value: "VOID · NO DATA"), deger: k.void.metin,
                             degerRengi: Self.renk(k.void.rol))
        }
    }

    private func karneBolumu(_ k: SKP10KarneSunum.Kare5) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            HStack(spacing: normalizeWidth(6)) {
                Text(verbatim: AppLocale.t("sk.train.p10.karne.baslik", value: "Round card"))
                    .rdlYazi(.satirMetni).foregroundStyle(Color.rdlMetin).skTekSatir()
                Spacer(minLength: 0)
                if let rozet = k.rozet {
                    SKRozet(metin: rozet.metin.buyukHarf(.dil), renk: Self.renk(rozet.rol))
                }
            }
            // Pilot kare 5 `.uc`: üç büyük değer, etiket üstte.
            HStack(alignment: .top, spacing: normalizeWidth(6)) {
                Self.buyuk(AppLocale.t("sk.train.p10.karne.puanlanan", value: "SCORED"), k.puanlanan)
                Self.buyuk(AppLocale.t("sk.train.p10.karne.isabetin", value: "YOUR HITS"), k.isabet)
                Self.buyuk(AppLocale.t("sk.train.p10.karne.tembel", value: "LAZY HITS"), k.tembel)
            }
            .padding(.bottom, normalizeHeight(4))
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p10.ortalamaFark", value: "AVERAGE GAP"), deger: k.ortFark.metin,
                             degerRengi: Self.renk(k.ortFark.rol))
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p10.karne.kisaUzaklik", value: "15 DAYS VS AVERAGE"), deger: k.kisaUzaklik.metin,
                             degerRengi: Self.renk(k.kisaUzaklik.rol))
            // Pilot d1 `.genis`: ROUND WON değeri etiketin altında tam satır (TR «HAYIR · tembel seçimin üstünde değil»).
            VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                Text(verbatim: AppLocale.t("sk.train.p10.karne.kazandi", value: "ROUND WON"))
                    .rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk).skTekSatir()
                Text(verbatim: k.kazandi?.metin ?? "—")
                    .rdlYazi(.satirMetni).foregroundStyle(Self.renk(k.kazandi?.rol ?? .soluk))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityElement(children: .combine)
            // KARAR 148: ödül kazanılan ve kaybedilen turda aynı — yalnız sunucunun gerçek gold'u.
            if let gold {
                HStack {
                    Spacer(minLength: 0)
                    SKParaCipi(deger: "+\(gold)", birim: .gold)
                }
            }
            // Pilot kare 5 `p.satir.soluk` (:236 «No round finished yet…»): düz soluk satır, `.karakter` değil.
            if let satir = k.satir {
                Text(verbatim: satir).rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private static func buyuk(_ etiket: String, _ h: SKP10KarneSunum.Hucre) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(2)) {
            Text(verbatim: etiket).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
            Text(verbatim: h.metin).rdlYazi(.buyukDeger).monospacedDigit().foregroundStyle(renk(h.rol)).skTekSatir()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    /// Rol → renk (tek tablo; P06–P09 karnesiyle aynı roller).
    static func renk(_ r: SKP10KarneSunum.Rol) -> Color {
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

/// Kare 4 «Your correlation table» (pilot `.tablo`: `minmax(0,1fr) repeat(5,44px)`, 375 px'te sığar — NOT-6).
struct SKP10Tablosu: View {
    let satirlar: [SKP10KarneSunum.TabloSatiri]
    let bos: String?

    /// Ölçüm sütunlarının başlığı: pencere günleri (Server alan adları `r15…r120`) + AVG.
    private static var basliklar: [String] { ["15", "30", "90", "120", AppLocale.t("sk.train.p10.ort", value: "AVG")] }

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            Text(verbatim: AppLocale.t("sk.train.p10.tablo.baslik", value: "Your correlation table"))
                .rdlYazi(.satirMetni).foregroundStyle(Color.rdlMetin).skTekSatir()
            satir(AppLocale.t("sk.train.p10.tablo.cift", value: "PAIR"),
                  Self.basliklar.map { SKP10KarneSunum.Hucre(metin: $0, rol: .soluk) }, baslik: true)
            ForEach(Array(satirlar.enumerated()), id: \.offset) { _, s in
                satir(s.cift, s.degerler, baslik: false)
            }
            if let bos {
                Text(verbatim: bos).rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk)
            }
        }
    }

    private func satir(_ cift: String, _ hucreler: [SKP10KarneSunum.Hucre], baslik: Bool) -> some View {
        HStack(spacing: normalizeWidth(6)) {
            Text(verbatim: cift)
                .rdlYazi(baslik ? .etiket : .satirMetni)
                .foregroundStyle(baslik ? Color.rdlSoluk : Color.rdlMetin)
                .skTekSatir()
                .frame(maxWidth: .infinity, alignment: .leading)
            ForEach(Array(hucreler.enumerated()), id: \.offset) { _, h in
                Text(verbatim: h.metin)
                    .rdlYazi(baslik ? .etiket : .satirMetni)
                    .fontWeight(!baslik && h.rol == .veri ? .semibold : nil)
                    .monospacedDigit()
                    .foregroundStyle(SKP10Karnesi.renk(h.rol))
                    .skTekSatir()
                    .frame(width: normalizeWidth(44), alignment: .trailing)
            }
        }
        // Satır tek VoiceOver öğesi (P09 Z5 emsali).
        .accessibilityElement(children: .combine)
    }
}

/// Tahmin defterinin satırı (pilot `.olay`: `auto minmax(0,1fr) auto auto`).
private struct SKP10DefterSatiri: View {
    let satir: SKP10KarneSunum.DefterSatiri

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(8)) {
            Text(verbatim: satir.saat).rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlSoluk).skTekSatir()
            Text(verbatim: satir.cift).rdlYazi(.satirMetni).foregroundStyle(Color.rdlMetin).skTekSatir()
                .frame(maxWidth: .infinity, alignment: .leading)
            Text(verbatim: satir.deger.metin).rdlYazi(.satirMetni).monospacedDigit()
                .foregroundStyle(SKP10Karnesi.renk(satir.deger.rol)).skTekSatir()
            if satir.sonuc.metin == "—" {
                Text(verbatim: "—").rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk)
            } else {
                SKRozet(metin: satir.sonuc.metin.buyukHarf(.dil), renk: SKP10Karnesi.renk(satir.sonuc.rol))
            }
        }
        .padding(.vertical, normalizeHeight(2))
        .accessibilityElement(children: .combine)
    }
}

extension SKP10KarneSunum.Sozluk {
    /// Uygulama dili (`AppLocale`).
    static var uygulama: Self {
        .init(dil: AppLocale.paraDili, t: { AppLocale.t($0, value: $1) }, cogul: { AppLocale.plural($0, $1, $2) })
    }
}
