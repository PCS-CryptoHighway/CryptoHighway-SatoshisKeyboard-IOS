//
//  SKP07Karnesi.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · P07 tur defteri + cümle izi + karne (kalıp `likidite`)
//
//  ═══ NE (P07-PLAN §2 kare 3/4 · §3 I-P07b) ══════════════════════════════════
//  Kapanan likidite turunun defteri, pilot P07-A017 kare 3 (`ciz3` :431-454) sırasıyla:
//    · başlık `Round n · fill` + `FILLED hh:mm:ss` (sunucunun `dolumMs`i)
//    · parite kartı (gösterim sırası = turun `sembol`ü, S-P07 (a); grup sırası değil): sembol · SPREAD (dolum anı
//      makası) · puan rozeti (≥ 85 veri · ≥ 50 vurgu · altı zarar) ║ GUESS → FILL · OFF BY · LEVELS EATEN (+ BOOK OUT) ·
//      SLIP · FEE · TOTAL · GROSS → NET · BREAK-EVEN MOVE
//    · özet: ROUND SCORE `281/300` · ORDER right/wrong (pilot ✓/✗ ham glifi RDL'de yaşamaz, `rdl_glif_guard`; söz + rol rengi) · CAMPAIGN (seferin kapanan turlarının puanları; pilot «THIS SESSION»
//      sayfa oturumuydu — bizde turlar seferindir, sözü `sk.train.etiket.sefer`) · `Guesses hh:mm:ss · fill from the book 3 s later`
//  Pilot özet kartının `FEE · 0.1%` satırı turun genel ücret satırıdır (`SKTurSonucu`, aynı `ucretP1x`) — ikinci kez
//  yazılmaz (P01 NET emsali). Kare 4: `Guess vs book` izi (parite başına tahmin ▮ ve gerçek ▮, log ölçek dersin
//  `MERDIVEN` uçları, pilot `iz` :478) + `ROUND n/3 DONE` rozeti; öğretmen cümlesi `SKKarne` › `SKOgretmenCumlesi`
//  yolundan (karnenin `cumle`si = son kapanan turun cümlesi, S-P07 (c); 0 sn, dolumdan hemen sonra). Kaydırıcı
//  (`MOVE THE EXIT YOURSELF`, kare 5) Dalga 3 (§4 S4); pilot ödül rozeti sunucuda yok → çizilmez (§4 S6).
//
//  ═══ HESAP YOK (§3.11 · KARAR 61 · `sk_train_guard` T1) ════════════════════
//  Her sayı turun `sonuc`undan (Server `LikiditeTurSonucu` · `ParitSonucu`) ve karneden: SLIP · FEE · TOTAL defterin
//  cent'i (`kaymaP1x` · `ucretP1x` · `toplamP1x`), brüt/net/başa baş sunucunun $'ı. Burada yalnız birim çevirisi
//  (P1X → $) ve pilotun biçimi; tek türetme OFF BY yönü: sunucunun `kat`ı (= kayma ÷ tahmin) < 1 ise pilot `kat()`
//  gibi tersi «N× less» yazılır (gösterim; sayı aynı ilişki). Alan yoksa «—».
//
//  ═══ SAF KATMAN ═════════════════════════════════════════════════════════════
//  `P07-SAF:BAS … P07-SAF:SON` yalnız Foundation: `sk_p07_karne_guard` bloğu keser, swiftc'de probe ile derler ve
//  Server S-P07 kalıbının kendi çıktısıyla (gerçek Binance vektör defterleri) pilotun ekran metnine karşı EN + TR sınar.
//

import SwiftUI

// P07-SAF:BAS
/// P07 tur defterinin sunumu — girdi sunucunun tur `sonuc`u, çıktı hazır dize + rol.
enum SKP07KarneSunum {
    enum Rol: String, Equatable {
        case metin, soluk, veri, zarar, vurgu
    }

    struct Parca: Equatable {
        let metin: String
        let rol: Rol
    }

    struct Satir: Equatable {
        let etiket: String
        let deger: [Parca]
    }

    /// Kare 4 izi: 0…1 konum (dersin `MERDIVEN` uçları arasında log ölçek).
    struct Iz: Equatable {
        let tahmin: Double
        let gercek: Double
    }

    struct Parite: Equatable {
        let sembol: String
        /// `SPREAD 0.059%`; alan yoksa `nil`.
        let makas: String?
        /// `95 PTS` + rol.
        let puan: Parca
        let satirlar: [Satir]
        let iz: Iz?
    }

    struct Tur: Equatable {
        /// `Round 1 · fill`.
        let baslik: String
        /// `FILLED 23:01:09`.
        let dolum: String
        let pariteler: [Parite]
        let ozet: [Satir]
        /// `Guesses 23:01:04 · fill from the book 3 s later`.
        let kilit: String
        /// `ROUND 1/3 DONE`.
        let tamam: String
        /// İz ölçeği etiketleri (kare 2 ekseniyle aynı: `.01` · `.1` · `1%`) ve konumları.
        let olcek: [Olcek]
    }

    struct Olcek: Equatable {
        let metin: String
        let konum: Double
    }

    /// Sözlük: uygulamada `AppLocale.t`, sınavda `Localizable.strings`.
    struct Sozluk {
        let dil: SKParaDili
        let t: (_ anahtar: String, _ varsayilan: String) -> String
        /// Çoğul (stringsdict, `%1$@` metin + `n`): uygulamada `AppLocale.plural`, sınavda stringsdict `one`/`other`.
        let cogul: (_ anahtar: String, _ metin: String, _ n: Int) -> String
    }

    /// Kapanan turun defteri. `sira` = karne tur numarası (X275: `SKTrainRolSunum.karneTurNo`, şeritle aynı kural;
    /// `tur.sira` değil — VOID sıra harcar). `sembol` = turun gösterim sırası (`BTCUSDT,QUICKUSDT,ATOMUSDT`); `seferPuanlari` seferin
    /// kapanan turlarının sunucu puanları (sırasıyla); `kaymaTaban` dersin `KAYMA_TABAN`ı, `kilitSn` `KILIT_SN`,
    /// `merdiven` `MERDIVEN` basamakları (iz ölçeği), `hedefTur` seferin turu. Sonuç parite taşımıyorsa `nil`.
    static func tur(_ s: [String: SKHamJSON], sira: Int, sembol: String, hedefTur: Int?, seferPuanlari: [Double],
                    kaymaTaban: Double?, kilitSn: Double?, merdiven: [Double], saatDilimi: TimeZone, soz: Sozluk) -> Tur? {
        let dil = soz.dil
        guard case .dizi(let ham)? = s["semboller"] else { return nil }
        var bySym: [String: [String: SKHamJSON]] = [:]
        var sunucuSirasi: [String] = []
        for case .nesne(let o) in ham {
            guard let sym = metin(o["sym"]) else { continue }
            bySym[sym] = o
            sunucuSirasi.append(sym)
        }
        guard !bySym.isEmpty else { return nil }
        // Gösterim sırası turun `sembol`ünden (S-P07 (a)); tutmazsa sunucunun sırası.
        let gosterim = sembol.split(separator: ",").map(String.init)
        let sirali = Set(gosterim) == Set(sunucuSirasi) ? gosterim : sunucuSirasi
        let taban = kaymaTaban ?? 0.001
        let olcekUc = merdiven.filter { $0 > 0 }
        let lx0 = olcekUc.min().map(log10), lx1 = olcekUc.max().map(log10)
        func konum(_ d: Double) -> Double? {
            guard let a = lx0, let b = lx1, b > a, d.isFinite else { return nil }
            return min(1, max(0, (log10(max(d, olcekUc.min()!)) - a) / (b - a)))
        }
        let pariteler: [Parite] = sirali.compactMap { sym in
            guard let x = bySym[sym] else { return nil }
            let g = sayi(x["g"]), slip = sayi(x["slip"]), out = mantik(x["out"]) ?? false
            let kat = sayi(x["kat"]), p = sayi(x["p"])
            let makas = sayi(x["spread"]).map { soz.t("sk.m3.piyasa.defter.makas", "SPREAD") + " " + ($0 < taban ? "<" + yuzde(taban, 3, dil) : yuzde($0, 3, dil)) }
            let puanRol: Rol = (p ?? 0) >= 85 ? .veri : (p ?? 0) >= 50 ? .vurgu : .zarar
            // E8 (`en_cogul`): «1 PTS» olmasın — EN one/other, TR tek biçim (stringsdict).
            let puan = p.flatMap { Int(exactly: $0) }.map { Parca(metin: soz.cogul("sk.train.p07.karne.puan", SKSayi.sayi(Double($0), hane: 0, dil: dil), $0), rol: puanRol) }
                ?? Parca(metin: "—", rol: .soluk)
            var satirlar: [Satir] = []
            satirlar.append(Satir(etiket: soz.t("sk.train.p07.karne.tahminGercek", "GUESS → FILL"), deger: [
                Parca(metin: g.map { tahminMetni($0, dil) } ?? "—", rol: .vurgu),
                Parca(metin: " → ", rol: .metin),
                Parca(metin: slip.map { kaymaMetni($0, out: out, taban: taban, dil) } ?? "—", rol: .zarar),
            ]))
            satirlar.append(Satir(etiket: soz.t("sk.train.p07.karne.sapma", "OFF BY"), deger: [
                Parca(metin: kat.map { sapmaMetni($0, slip: slip, taban: taban, soz) } ?? "—", rol: .metin),
            ]))
            let lv = sayi(x["lv"]).map { SKSayi.sayi($0, hane: 0, dil: dil) } ?? "—"
            satirlar.append(Satir(etiket: soz.t("sk.train.p07.karne.kademe", "LEVELS EATEN"), deger: [
                Parca(metin: out ? lv + " · " + soz.t("sk.train.p07.karne.defterBitti", "BOOK OUT") : lv, rol: out ? .zarar : .metin),
            ]))
            let ucretli = [x["kaymaP1x"], x["ucretP1x"], x["toplamP1x"]].map { p1x($0).map { ucMetni($0, dil) } ?? "—" }
            satirlar.append(Satir(etiket: soz.t("sk.train.p07.karne.kaymaUcretToplam", "SLIP · FEE · TOTAL"), deger: [
                Parca(metin: ucretli.joined(separator: " · "), rol: .vurgu),
            ]))
            satirlar.append(Satir(etiket: soz.t("sk.train.p03.brutNet", "GROSS → NET"), deger: [
                Parca(metin: sayi(x["got"]).map { SKSanalDolar.metin($0, dil: dil) + " → " } ?? "", rol: .metin),
                Parca(metin: sayi(x["net"]).map { SKSanalDolar.metin($0, dil: dil) } ?? "—", rol: .veri),
            ]))
            let be = nesne(x["basabas"])
            let beMetni: String
            if let bp = sayi(be["p"]), let bd = sayi(be["d"]) {
                beMetni = "+" + yuzde(bp, 2, dil) + " · +" + SKSayi.fiyat(bd, dil: dil, hane: fiyatHanesi(bd))
            } else {
                beMetni = "—"
            }
            satirlar.append(Satir(etiket: soz.t("sk.train.ikiplan.basaBasHareketi", "BREAK-EVEN MOVE"), deger: [Parca(metin: beMetni, rol: .metin)]))
            let iz: Iz? = g.flatMap { gg in slip.flatMap { ss in konum(gg).flatMap { a in konum(ss).map { Iz(tahmin: a, gercek: $0) } } } }
            return Parite(sembol: sym, makas: makas, puan: puan, satirlar: satirlar, iz: iz)
        }
        let puan = sayi(s["puan"]), tavan = sayi(s["puanTavani"])
        let siraDogru = mantik(s["sira"])
        var ozet: [Satir] = [
            Satir(etiket: soz.t("sk.train.p07.karne.turPuani", "ROUND SCORE"), deger: [
                Parca(metin: (puan.map { SKSayi.sayi($0, hane: 0, dil: dil) } ?? "—") + "/" + (tavan.map { SKSayi.sayi($0, hane: 0, dil: dil) } ?? "—"), rol: .metin),
            ]),
            Satir(etiket: soz.t("sk.train.p07.karne.sira", "ORDER"), deger: [
                siraDogru.map { $0 ? Parca(metin: soz.t("sk.train.p07.karne.dogru", "right"), rol: .veri)
                                   : Parca(metin: soz.t("sk.train.p07.karne.yanlis", "wrong"), rol: .zarar) }
                    ?? Parca(metin: "—", rol: .soluk),
            ]),
        ]
        if !seferPuanlari.isEmpty {
            ozet.append(Satir(etiket: soz.t("sk.train.etiket.sefer", "CAMPAIGN"), deger: [
                Parca(metin: seferPuanlari.map { SKSayi.sayi($0, hane: 0, dil: dil) }.joined(separator: " · "), rol: .metin),
            ]))
        }
        let turNo = SKSayi.sayi(Double(sira), hane: 0...0, dil: dil, gruplama: false)
        let hedef = hedefTur.map { SKSayi.sayi(Double($0), hane: 0...0, dil: dil, gruplama: false) } ?? "—"
        // W4 (P07 pencere 2): iz ekseni kare 2 merdiveninin ekseniyle TEK biçim (`SKP07Sunum.eksenEtiketi`, pilot `mini()`
        // :333): EN `.01 · .1 · 1%` · TR `%0,01 · %0,1 · %1` — `%` EN'de yalnız son etikette.
        let izBasamaklari = merdiven.filter { [0.01, 0.1, 1].contains($0) }
        let ticks = izBasamaklari.compactMap { d in
            konum(d).map { Olcek(metin: SKP07Sunum.eksenEtiketi(d, son: d == izBasamaklari.last, dil: dil), konum: $0) }
        }
        return Tur(
            baslik: String(format: soz.t("sk.train.p07.karne.baslik", "Round %@ · fill"), turNo),
            dolum: String(format: soz.t("sk.train.p07.karne.dolum", "FILLED %@"), saat(sayi(s["dolumMs"]), saatDilimi)),
            pariteler: pariteler,
            ozet: ozet,
            kilit: String(format: soz.t("sk.train.p07.karne.kilit", "Guesses %1$@ · fill from the book %2$@ s later"),
                          saat(sayi(s["kilitMs"]), saatDilimi), kilitSn.map { SKSayi.sayi($0, hane: 0, dil: dil) } ?? "—"),
            tamam: String(format: soz.t("sk.train.p07.karne.tamam", "ROUND %1$@/%2$@ DONE"), turNo, hedef),
            olcek: ticks)
    }

    /// Karne bölümü (sefer bitince ya da sürerken): TOTAL SCORE `506/900` (sunucunun `puanToplam` · `puanTavani`).
    /// Karne puanı (%) ve NET seferin genel satırlarıdır (`SKKarne`), burada ikinci kez yazılmaz.
    static func karne(_ k: [String: SKHamJSON], soz: Sozluk) -> [Satir] {
        guard let t = sayi(k["puanToplam"]), let v = sayi(k["puanTavani"]) else { return [] }
        let dil = soz.dil
        return [Satir(etiket: soz.t("sk.train.p07.karne.toplamPuan", "TOTAL SCORE"), deger: [
            Parca(metin: SKSayi.sayi(t, hane: 0, dil: dil) + "/" + SKSayi.sayi(v, hane: 0, dil: dil), rol: .metin),
        ])]
    }

    // MARK: Pilotun biçimi

    /// Pilot `gstr(g)`: tahmin eksi işaretli, hane büyüklüğe göre.
    static func tahminMetni(_ g: Double, _ dil: SKParaDili) -> String {
        SKSayi.yuzde(-g, dil: dil, hane: g < 0.01 ? 3 : g < 0.1 ? 2 : g < 1 ? 1 : 0)
    }

    /// Pilot `kay(s, alt)`: taban altı «<0.001%»; defter bittiyse «≥»; eksi işaretli, hane büyüklüğe göre
    /// (Server `kaymaDegeri` ile aynı kural).
    static func kaymaMetni(_ slip: Double, out: Bool, taban: Double, _ dil: SKParaDili) -> String {
        if slip < taban { return "<" + yuzde(taban, 3, dil) }
        return (out ? "≥" : "") + SKSayi.yuzde(-slip, dil: dil, hane: slip < 0.01 ? 4 : slip < 0.1 ? 3 : 2)
    }

    /// Pilot `kat(x)`: sunucunun `kat`ı ≥ 1 «N× more», < 1 tersi «N× less»; ≥ 10 tam, altı 1 hane; kayma tabanın
    /// altındayken az yönünde alt sınır «>».
    static func sapmaMetni(_ kat: Double, slip: Double?, taban: Double, _ soz: Sozluk) -> String {
        let fazla = kat >= 1
        let k = fazla ? kat : 1 / kat
        guard k.isFinite else { return "—" }
        let alt = !fazla && (slip ?? 0) < taban ? ">" : ""
        return alt + SKSayi.carpan(k, dil: soz.dil, hane: k >= 10 ? 0...0 : 1...1) + " "
            + (fazla ? soz.t("sk.train.p07.karne.fazla", "more") : soz.t("sk.train.p07.karne.az", "less"))
    }

    /// Pilot `u3`: tek satır sözleşmesi — $100 ve üstü kuruşsuz.
    static func ucMetni(_ p1x: Int, _ dil: SKParaDili) -> String {
        let usd = SKTrainPara.dolar(p1x)
        return usd.magnitude >= 100 ? SKSayi.fiyat(usd, dil: dil, hane: 0) : SKSanalDolar.metin(usd, dil: dil)
    }

    /// Pilot `fp(p)`: ≥ 1000 → 2 · ≥ 1 → 4 · ≥ 0.01 → 5 · altı 7 hane.
    static func fiyatHanesi(_ f: Double) -> Int {
        f >= 1000 ? 2 : f >= 1 ? 4 : f >= 0.01 ? 5 : 7
    }

    /// İşaretsiz yüzde: EN `0.059%` · TR `%0,059`.
    static func yuzde(_ p: Double, _ hane: Int, _ dil: SKParaDili) -> String {
        SKSayi.yuzdeIsaretsiz(p, dil: dil, hane: hane)
    }

    /// Cihaz saati `hh:mm:ss` (pilot `toTimeString().slice(0,8)`); alan yoksa «—».
    static func saat(_ ms: Double?, _ tz: TimeZone) -> String {
        guard let ms, ms.isFinite else { return "—" }
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = tz
        f.dateFormat = "HH:mm:ss"
        return f.string(from: Date(timeIntervalSince1970: ms / 1000))
    }

    /// Dersin `MERDIVEN` sabiti (`"0.001,0.002,…,10"`) → basamaklar; çözülmezse boş (iz çizilmez).
    static func merdiven(_ v: SKHamJSON?) -> [Double] {
        guard case .metin(let s)? = v else { return [] }
        return s.split(separator: ",").compactMap { Double($0.trimmingCharacters(in: .whitespaces)) }
    }

    private static func nesne(_ v: SKHamJSON?) -> [String: SKHamJSON] {
        if case .nesne(let o)? = v { return o }
        return [:]
    }

    private static func metin(_ v: SKHamJSON?) -> String? {
        if case .metin(let s)? = v { return s }
        return nil
    }

    private static func mantik(_ v: SKHamJSON?) -> Bool? {
        if case .mantik(let b)? = v { return b }
        return nil
    }

    private static func sayi(_ v: SKHamJSON?) -> Double? {
        guard case .sayi(let n)? = v, n.isFinite else { return nil }
        return n
    }

    private static func p1x(_ v: SKHamJSON?) -> Int? {
        guard let n = sayi(v), n == n.rounded() else { return nil }
        return Int(exactly: n)
    }
}
// P07-SAF:SON

// MARK: - Görünüm

/// Kapanan P07 turunun defteri (pilot kare 3) + tahmin/defter izi (kare 4). Satırlar saf katmandan; burada yalnız çizim.
struct SKP07TurDefteri: View {
    let tur: SKTrainTurDTO
    let sefer: SKTrainSeferDTO
    let sabitler: [String: SKTrainDersSabitiDTO]

    var body: some View {
        if let s = tur.sonuc, let d = SKP07KarneSunum.tur(
            s, sira: SKTrainRolSunum.karneTurNo(kapananSiralar: sefer.turlar.filter { $0.durum == .kapandi }.map(\.sira),
                                                sira: tur.sira, hedefTur: sefer.hedefTur),
            sembol: tur.sembol, hedefTur: sefer.hedefTur,
            seferPuanlari: sefer.turlar.filter { $0.durum == .kapandi }.sorted { $0.sira < $1.sira }.compactMap { $0.sonuc?["puan"]?.sayi },
            kaymaTaban: sabitler["KAYMA_TABAN"]?.deger.sayi, kilitSn: sabitler["KILIT_SN"]?.deger.sayi,
            merdiven: SKP07KarneSunum.merdiven(sabitler["MERDIVEN"]?.deger), saatDilimi: .current, soz: .uygulama) {
            VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(8)) {
                    Text(verbatim: d.baslik).rdlYazi(.satirMetni).foregroundStyle(Color.rdlMetin).skTekSatir()
                    Spacer(minLength: 0)
                    Text(verbatim: d.dolum).rdlYazi(.etiket).monospacedDigit().foregroundStyle(Color.rdlSoluk).skTekSatir()
                }
                ForEach(d.pariteler, id: \.sembol) { p in
                    pariteKarti(p)
                }
                VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                    ForEach(Array(d.ozet.enumerated()), id: \.offset) { _, s in satir(s) }
                }
                Text(verbatim: d.kilit).rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlSoluk)
                    .fixedSize(horizontal: false, vertical: true)
                izKarti(d)
                HStack(spacing: normalizeWidth(8)) {
                    SKRozet(metin: d.tamam, renk: .rdlVeri)
                    Spacer(minLength: 0)
                    if let puan = d.ozet.first?.deger.first {
                        Text(verbatim: puan.metin).rdlYazi(.buyukDeger).monospacedDigit().foregroundStyle(Color.rdlMetin).skTekSatir()
                    }
                }
            }
        }
    }

    private func pariteKarti(_ p: SKP07KarneSunum.Parite) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            HStack(spacing: normalizeWidth(6)) {
                Text(verbatim: SKDefterSunum.kisaAd(p.sembol)).rdlYazi(.satirMetni).foregroundStyle(Color.rdlMetin).skTekSatir()
                if let m = p.makas {
                    Text(verbatim: m).rdlYazi(.etiket).monospacedDigit().foregroundStyle(Color.rdlSoluk).skTekSatir()
                }
                Spacer(minLength: 0)
                SKRozet(metin: p.puan.metin, renk: Self.renk(p.puan.rol))
            }
            ForEach(Array(p.satirlar.enumerated()), id: \.offset) { _, s in satir(s) }
        }
        .padding(normalizeWidth(8))
        .background(RoundedRectangle(cornerRadius: normalize(8)).stroke(Color.rdlCizgi, lineWidth: 1))
    }

    private func satir(_ s: SKP07KarneSunum.Satir) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(8)) {
            Text(verbatim: s.etiket).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
            Spacer(minLength: 0)
            s.deger.reduce(Text(verbatim: "")) { $0 + Text(verbatim: $1.metin).foregroundColor(Self.renk($1.rol)) }
                .rdlYazi(.satirMetni).monospacedDigit().skTekSatir()
        }
    }

    /// Kare 4 «Guess vs book»: parite başına tahmin → gerçek ve log iz (tahmin vurgu ▮ · gerçek zarar ▮).
    private func izKarti(_ d: SKP07KarneSunum.Tur) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            Text(verbatim: AppLocale.t("sk.train.p07.karne.izBaslik", value: "Guess vs book"))
                .rdlYazi(.satirMetni).foregroundStyle(Color.rdlMetin).skTekSatir()
            ForEach(d.pariteler, id: \.sembol) { p in
                VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                    if let tg = p.satirlar.first {
                        HStack {
                            Text(verbatim: SKDefterSunum.kisaAd(p.sembol)).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                            Spacer(minLength: 0)
                            tg.deger.reduce(Text(verbatim: "")) { $0 + Text(verbatim: $1.metin).foregroundColor(Self.renk($1.rol)) }
                                .rdlYazi(.satirMetni).monospacedDigit().skTekSatir()
                        }
                    }
                    if let iz = p.iz { SKP07Iz(iz: iz, olcek: d.olcek) }
                }
            }
            (Text(verbatim: "▮ ").foregroundColor(Self.renk(.vurgu))
             + Text(verbatim: AppLocale.t("sk.train.p07.karne.izTahmin", value: "guess") + " · ").foregroundColor(.rdlSoluk)
             + Text(verbatim: "▮ ").foregroundColor(Self.renk(.zarar))
             + Text(verbatim: AppLocale.t("sk.train.p07.karne.izGercek", value: "fill")).foregroundColor(.rdlSoluk))
                .rdlYazi(.satirMetni).skTekSatir()
        }
        .padding(normalizeWidth(8))
        .background(RoundedRectangle(cornerRadius: normalize(8)).stroke(Color.rdlCizgi, lineWidth: 1))
    }

    /// Rol → renk (tek tablo; P06 `SKIkiPlanKarnesi.renk` ile aynı roller).
    static func renk(_ r: SKP07KarneSunum.Rol) -> Color {
        switch r {
        case .metin: return .rdlMetin
        case .soluk: return .rdlSoluk
        case .veri: return .rdlVeri
        case .zarar: return .rdlZarar
        case .vurgu: return .rdlVurgu
        }
    }
}

/// Pilot `iz` (:478): üst çizgi, tahmin ve gerçek işaretleri, altında ölçek etiketleri. Konumlar saf katmandan (0…1).
private struct SKP07Iz: View {
    let iz: SKP07KarneSunum.Iz
    let olcek: [SKP07KarneSunum.Olcek]

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            ZStack(alignment: .topLeading) {
                Rectangle().fill(Color.rdlCizgi).frame(width: w, height: 1)
                isaret(SKP07TurDefteri.renk(.vurgu)).offset(x: w * iz.tahmin - 1, y: -6)
                isaret(SKP07TurDefteri.renk(.zarar)).offset(x: w * iz.gercek - 1, y: -6)
                // d3 W1: kare 2 merdiveniyle aynı kural ve rol — dar alanda yalnız iki uç etiket (`eksenEtiketSecimi`), `.satir`.
                let secili = SKP07Saf.eksenEtiketSecimi(adet: olcek.count, genislik: w, esik: SKDefterMerdiveni.uclarEsigi)
                ForEach(secili, id: \.self) { i in
                    let o = olcek[i]
                    Text(verbatim: o.metin).rdlYazi(.satir).foregroundStyle(Color.rdlSoluk).skTekSatir().fixedSize()
                        .position(x: w * o.konum, y: normalizeHeight(10))
                }
            }
        }
        .frame(height: normalizeHeight(18))
        .accessibilityHidden(true)
    }

    private func isaret(_ c: Color) -> some View {
        Rectangle().fill(c).frame(width: 2, height: 9)
    }
}

/// P07 karne bölümü (`SKKalipKarnesi` › `case "P07"`).
struct SKP07Karnesi: View {
    let karne: [String: SKHamJSON]

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            ForEach(Array(SKP07KarneSunum.karne(karne, soz: .uygulama).enumerated()), id: \.offset) { _, s in
                HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(8)) {
                    Text(verbatim: s.etiket).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                    Spacer(minLength: 0)
                    Text(verbatim: s.deger.map(\.metin).joined()).rdlYazi(.satirMetni).monospacedDigit()
                        .foregroundStyle(Color.rdlMetin).skTekSatir()
                }
            }
        }
    }
}

extension SKP07KarneSunum.Sozluk {
    /// Uygulama dili (`AppLocale`).
    static var uygulama: Self {
        .init(dil: AppLocale.paraDili, t: { AppLocale.t($0, value: $1) }, cogul: { AppLocale.plural($0, $1, $2) })
    }
}
