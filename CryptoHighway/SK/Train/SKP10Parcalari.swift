//
//  SKP10Parcalari.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · P10 «Correlation: moving together» (kalıp `ikili`) parçaları
//
//  P10-PLAN §2 kare 1 sayaç + kare 2 (çift seçici · iki çizgi · tahmin sürgüsü · kilit) + kare 3 (ölçüm alanı ·
//  `SKKorelasyonOlcegi` · pencere tarihi · açıldı/kilitlendi saati) + §2.1 ara hâller 1–7. Kare 4–5 karnesi I-P10b'de.
//  Her sayı sunucunun (KARAR 61): iki çizgi `onizleme.seri` (ilk = 100, Server böler), ölçüler `gorunurDurum`, saatler
//  `okunduMs` / `kilitMs`. İstemcinin tek sayısı oyuncunun kendi girdisi: tahmin = adım × STEP (gösterim).
//  Metinlerin hepsi Server `train:p10.*` kataloğundan (A4); gömülü söz yok (`sk_p10_tahmin_guard`).
//

import SwiftUI

// P10-SAF:BAS
/// Saf katman (Foundation; `sk_p10_tahmin_guard` swiftc ile koşar). Ekran yok, saat yok (saat parametre).
enum SKP10Saf {
    /// Kilit kapalı sebebi (ara hâl 1–3 · 6; ilk tutan döner). `nil` = kilit açık.
    enum Sebep: Equatable {
        /// Ara hâl 1: çift seçilmedi.
        case ciftYok
        /// Ara hâl 2: seri yükleniyor (önizleme yok ya da başka çiftin).
        case yukleniyor
        /// Ara hâl 3: sunucunun kilit nedeni (AYNI_COIN · BEKLEYEN_VAR · TUR_DOLU · OFFLINE).
        case kapi(SKTrainIkiliKilitNedeni)
        /// Ara hâl 3: sürgüye dokunulmadı (istemcinin; pilot `dokunuldu`).
        case surguyeDokunulmadi
    }

    /// Ders sabiti dizesi «BTC,ETH,SOL» → coin kodları (sıra korunur, boş düşer). `USDT` eki kesilir (tek kapı).
    static func liste(_ dize: String?) -> [String] {
        (dize ?? "").split(separator: ",").map { SKTrainIkiliIstek.coin($0.trimmingCharacters(in: .whitespaces)) }.filter { !$0.isEmpty }
    }

    /// «15,30,90,120» → [15, 30, 90, 120] (sıralı, tekrar yok).
    static func pencereler(_ dize: String?) -> [Int] {
        Array(Set((dize ?? "").split(separator: ",").compactMap { Int($0.trimmingCharacters(in: .whitespaces)) }.filter { $0 > 0 })).sorted()
    }

    /// Ara hâller sırası (pilot kare 2): çift → aynı coin → okunamadı → bekleyen tahmin → önizleme bu çiftin mi →
    /// sunucu nedeni → sürgü. `bekleyenVar` görünür durumdan (sunucunun `bekliyor` tahmini).
    static func sebep(a: String?, b: String?, onizleme o: SKTrainIkiliOnizlemeDTO?, okunamadi: Bool,
                      bekleyenVar: Bool, dokunuldu: Bool) -> Sebep? {
        guard let a, let b else { return .ciftYok }
        if a == b { return .kapi(.AYNI_COIN) }
        if okunamadi { return .kapi(.OFFLINE) }
        if bekleyenVar { return .kapi(.BEKLEYEN_VAR) }
        guard let o, o.a == a, o.b == b else { return .yukleniyor }
        if let n = o.neden, n != .bilinmeyen { return .kapi(n) }
        if !o.kilitAcik { return .yukleniyor }
        return dokunuldu ? nil : .surguyeDokunulmadi
    }

    /// Kilit gövdesi: yalnız kapı açıkken; pencere önizlemenin penceresi (aynen geri gider). Tek kurucu `SKTrainIkiliIstek`.
    /// Sürgünün uç adımı (P10 KUYRUK K7): Server `adimSiniri = Math.round(1 / STEP)` aynası — tahmin −1…+1 → adım
    /// ±1/STEP. Sabit gömülü değil: ders STEP'i değişirse sürgü sunucunun kapısıyla (`ADIM`) aynı sınırda kalır.
    static func adimSiniri(step: Double) -> Int {
        guard step > 0, step.isFinite else { return 0 }
        return Int((1 / step).rounded())
    }

    static func kilitGovdesi(a: String?, b: String?, onizleme o: SKTrainIkiliOnizlemeDTO?, adim: Int?, sebep: Sebep?) -> [String: SKHamJSON]? {
        guard sebep == nil, let a, let b, let o, let adim else { return nil }
        return SKTrainIkiliIstek.kilitKarari(a: a, b: b, pencereMs: o.pencereMs, tahminAdim: adim)
    }

    /// Pilot `drawChart` :529 (`WINS.slice(0,-1)` → `X(n − w)`): 15 · 30 · 90 gün pencerelerinin başı = sunucunun bar
    /// zamanı `seri.t[n − w]` (istemci bölmez). En uzun pencere (grafiğin sol kenarı) çizilmez.
    static func dikeyler(t: [Double], pencereler: [Int]) -> [(gun: Int, zamanMs: Double)] {
        let n = t.count
        guard let uzun = pencereler.max() else { return [] }
        return pencereler.filter { $0 < uzun && $0 < n }.map { ($0, t[n - $0]) }
    }

    /// Pilot :592 `ymd(end − NMAX×DAY) → ymd(end − DAY)` (UTC tarih); sayılar sunucunun `pencereMs`i ve ders sabitleri.
    static func pencereAraligi(pencereMs: Double, nmax: Int, ivms: Double) -> (basMs: Double, sonMs: Double) {
        (pencereMs - Double(nmax) * ivms, pencereMs - ivms)
    }

    /// UTC «YYYY-MM-DD».
    static func tarih(_ ms: Double) -> String {
        let g = Date(timeIntervalSince1970: ms / 1_000)
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC") ?? .gmt
        let d = c.dateComponents([.year, .month, .day], from: g)
        return String(format: "%04d-%02d-%02d", d.year ?? 0, d.month ?? 0, d.day ?? 0)
    }

    /// Pilot `hhmm` (yerel saat) — an sunucunun (`okunduMs` / `kilitMs`), dilim cihazın.
    static func saat(_ ms: Double, dilim: TimeZone) -> String {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = dilim
        let d = c.dateComponents([.hour, .minute], from: Date(timeIntervalSince1970: ms / 1_000))
        return String(format: "%02d:%02d", d.hour ?? 0, d.minute ?? 0)
    }

    /// Ölçekte konum (0…1): −1 → 0, +1 → 1 (pilot `pos`, sınırlı).
    static func olcekKonumu(_ v: Double) -> Double { (Swift.max(-1, Swift.min(1, v)) + 1) / 2 }

    /// Odak tahmin: en son kilitlenen (n en büyük).
    static func odak(_ ts: [SKTrainIkiliGorunurDurumu.Tahmin]) -> SKTrainIkiliGorunurDurumu.Tahmin? { ts.max { $0.n < $1.n } }

    /// P10 KUYRUK K2: oynatıcı şeridinin (`SKTurDurumu`) ikili turdaki etiketi — turun yer tutucu sembolü («BTCUSDT · —»)
    /// değil, oynanan çift: odak tahminin çifti → yoksa sunucunun `sayac.sonCift`i → yoksa `nil` (etiket çizilmez; çift uydurulmaz).
    static func seritCifti(_ g: SKTrainIkiliGorunurDurumu?) -> (a: String, b: String)? {
        guard let g else { return nil }
        if let t = odak(g.tahminler) { return (t.a, t.b) }
        return g.sayac.sonCift.map { ($0.a, $0.b) }
    }

    /// TF 2015 T1: oynatıcı şeridinin ikili sayacı — sayaç kartıyla («YOUR ROUND 2/5») TEK kaynak: sunucunun `sayac.olculen /
    /// sayac.boyu`. Eski şerit seferin tur sayacını («ROUND 1 / 1», P10 seferi tek tur) yazıyordu; aynı ekranda iki ayrı «ROUND».
    /// Tur yoksa (yeni sefer) 0 / ders `ROUND` sabiti; tur var ama görünür durum çözülemiyorsa `nil` (şerit «—», uydurma yok).
    static func seritSayaci(_ g: SKTrainIkiliGorunurDurumu?, turVar: Bool, turBoyu: Int?) -> (n: Int, boyu: Int)? {
        if let g { return (g.sayac.olculen, g.sayac.boyu) }
        guard !turVar, let turBoyu, turBoyu >= 1 else { return nil }
        return (0, turBoyu)
    }

    /// TF 2015 T3: çift seçicinin fiyatı — pilot `F(root,'fiyat',…)` (P10-Y014 :555) gibi TEK satır, yalnız seçili iki coin için:
    /// «BTC $76,099.67 · PAXG $4,057.59». Düğmelerin altında fiyat yok (pilot düğmesi yalnız ad); okunamayan coin «—». Çift yoksa `nil`.
    static func fiyatSatiri(a: String?, b: String?, fiyatlar: [String: Double], bicim: (Double) -> String) -> String? {
        guard let a, let b else { return nil }
        func f(_ c: String) -> String { fiyatlar[c].map(bicim) ?? "—" }
        return a + " " + f(a) + " · " + b + " " + f(b)
    }

    /// P10 KUYRUK K14: oynatıcının canlı rozetinin izlediği coin, ikili turda — şerit çiftinin (`seritCifti`, tek kaynak)
    /// İLK bacağı (a). `nil` = çift yok → oynatıcı bugünkü düşüşe döner (ders sabiti → BTC); turun yer tutucu sembolü okunmaz.
    static func rozetCoini(_ g: SKTrainIkiliGorunurDurumu?) -> String? { seritCifti(g)?.a }

    /// Gecikmeli olay: önceki izde `bekliyor` olup şimdi `olculdu` / `void` olanlar (açılışta `eski` nil → olay yok).
    static func yeniSonuclar(eski: [String: SKTrainIkiliDurumu]?, yeni: [SKTrainIkiliGorunurDurumu.Tahmin]) -> [SKTrainIkiliGorunurDurumu.Tahmin] {
        guard let eski else { return [] }
        return yeni.filter { eski[$0.id] == .bekliyor && $0.st != .bekliyor }
    }

    static func iz(_ ts: [SKTrainIkiliGorunurDurumu.Tahmin]) -> [String: SKTrainIkiliDurumu] {
        // Denetim Q6: yinelenen kimlik çökertmez (sunucu kimliği tekildir; olursa son satır kazanır).
        Dictionary(ts.map { ($0.id, $0.st) }, uniquingKeysWith: { _, son in son })
    }

    enum Ses: Equatable { case kazanc, kayip, soluk }

    /// Doğru `win` · ıska `loss` · VOID `dismiss` (KARAR 143 emsali).
    static func ses(_ t: SKTrainIkiliGorunurDurumu.Tahmin) -> Ses {
        t.st == .void ? .soluk : (t.isabet == true ? .kazanc : .kayip)
    }
}
// P10-SAF:SON

// MARK: - Sunum

enum SKP10Sunum {
    /// Korelasyon «+0.62» · «-0.41» (iki hane, işaretli; biçim yerel).
    static func r(_ v: Double?, dil: SKParaDili) -> String {
        guard let v else { return "—" }
        return (v > 0 ? "+" : "") + SKSayi.sayi(v, hane: 2...2, dil: dil)
    }

    static func cift(_ a: String, _ b: String) -> String { a + "/" + b }

    static func bolge(_ b: SKTrainIkiliBolgesi?) -> String {
        guard let b else { return "—" }
        return AppLocale.t(b.metinAnahtari)
    }

    static func bolgeRengi(_ b: SKTrainIkiliBolgesi?) -> Color {
        switch b {
        case .BIRLIKTE: return .rdlVeri
        case .TERS: return .rdlZarar
        case .GEVSEK, nil: return .rdlSoluk
        }
    }

    static func sebep(_ s: SKP10Saf.Sebep, coin: String?) -> String? {
        switch s {
        case .ciftYok: return AppLocale.t("sk.train.p10.ciftSec")
        case .yukleniyor: return AppLocale.t("sk.train.p10.yukleniyor")
        case .surguyeDokunulmadi: return AppLocale.t("sk.train.p10.surguyuKaydir")
        case .kapi(.OFFLINE): return AppLocale.t("sk.train.p10.offline")
        case .kapi(let n) where n != .bilinmeyen: return AppLocale.t("sk.train.p10.kilit." + n.rawValue)
        case .kapi: return nil
        }
    }
}

// MARK: - Kare 1 · sayaç

/// Pilot kare 1: SON ÇİFT · SON ÖLÇÜM · TURUN (`sayac` sunucunun; yoksa «—»).
struct SKP10Sayac: View {
    let sayac: SKTrainIkiliGorunurDurumu.Sayac?
    let dil: SKParaDili

    var body: some View {
        HStack(alignment: .top, spacing: normalizeWidth(8)) {
            hucre(AppLocale.t("sk.train.p10.sayac.sonCift"), sayac?.sonCift.map { SKP10Sunum.cift($0.a, $0.b) } ?? "—")
            hucre(AppLocale.t("sk.train.p10.sayac.sonOlcum"), SKP10Sunum.r(sayac?.sonOlcum, dil: dil))
            hucre(AppLocale.t("sk.train.p10.sayac.tur"), sayac.map {
                SKSayi.sayi(Double($0.olculen), hane: 0, dil: dil) + "/" + SKSayi.sayi(Double($0.boyu), hane: 0, dil: dil)
            } ?? "—")
        }
    }

    private func hucre(_ etiket: String, _ deger: String) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            Text(verbatim: etiket).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
            Text(verbatim: deger).rdlYazi(.buyukDeger).monospacedDigit().foregroundStyle(Color.rdlMetin).skTekSatir()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Kare 2 · çift seçici

/// Pilot kare 2 BİRİNCİ COIN (A listesi) · İKİNCİ COIN (B listesi; birinciyle aynı coin seçilemez). Coin altında sunucunun
/// son okuduğu canlı fiyat ya da «—» (önizleme `canli`, KARAR 97).
struct SKP10CiftSecici: View {
    let birinciler: [String]
    let ikinciler: [String]
    let a: String?
    let b: String?
    let fiyatlar: [String: Double]
    var acik = true
    let dil: SKParaDili
    let secA: (String) -> Void
    let secB: (String) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            Text(verbatim: AppLocale.t("sk.train.p10.birinciCoin")).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
            SKSegmentSecici(ogeler: birinciler.map { .init(deger: $0, ad: $0) }, secili: a, acik: acik, sec: secA)
            Text(verbatim: AppLocale.t("sk.train.p10.ikinciCoin")).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
            SKSegmentSecici(ogeler: ikinciler.map { .init(deger: $0, ad: $0) }, secili: b, acik: acik,
                            kapali: a.map { [$0] } ?? [], sec: secB)
            // TF 2015 T3: fiyat düğme altında değil, seçili çiftin tek satırında (pilot :555) — seçilmemiş coinin altında «—» yok.
            if let satir = SKP10Saf.fiyatSatiri(a: a, b: b, fiyatlar: fiyatlar, bicim: { SKSanalDolar.fiyat($0, dil: dil) }) {
                Text(verbatim: satir).rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlMetin).skTekSatir()
            }
        }
    }
}

// MARK: - Kare 2 · tahmin sürgüsü

/// Pilot sürgü −1…+1: `SKKaldiracKaydirici` adım ±`1/STEP` (STEP 0,05 → ±20; Server `adimSiniri`), gösterilen değer
/// adım × STEP (oyuncunun kendi girdisi).
/// Dokunulmadan değer «—» (kilit kapalı, ara hâl 3).
struct SKP10TahminSurgusu: View {
    let adim: Int?
    let step: Double
    var acik = true
    let dil: SKParaDili
    let degisti: (Int) -> Void

    var body: some View {
        // K19: ekrandaki etiket + değer sürgünün VoiceOver adı/değeri (dokunulmadan «—», «0» değil).
        let etiket = AppLocale.t("sk.train.p10.tahminEtiketi")
        let deger = SKP10Sunum.r(adim.map { Double($0) * step }, dil: dil)
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            HStack {
                Text(verbatim: etiket).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                Spacer(minLength: 0)
                Text(verbatim: deger)
                    .rdlYazi(.buyukDeger).monospacedDigit().foregroundStyle(Color.rdlMetin).skTekSatir()
            }
            let sinir = SKP10Saf.adimSiniri(step: step)
            SKKaldiracKaydirici(deger: adim ?? 0, min: -sinir, max: sinir, adim: 1, acik: acik, erisimEtiketi: etiket, erisimDegeri: deger,
                                degisiyor: degisti, birakildi: degisti)
        }
    }
}

// MARK: - Kare 3 · ölçek

/// Pilot kare 3 ölçeği: −1…+1, 0 ve ±0,5 çentikli; iki işaret sunucu sayısıyla (ölçülen `ort` + tahmin). Bölge şeridi
/// ölçülen bölgenin rengiyle (yeni renk rolü yok).
struct SKKorelasyonOlcegi: View {
    let olculen: Double?
    let tahmin: Double?
    let bolge: SKTrainIkiliBolgesi?

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            ZStack(alignment: .topLeading) {
                Capsule().fill(Color.rdlCizgi).frame(height: normalizeHeight(4)).offset(y: normalizeHeight(10))
                if let b = bolge {
                    let (bas, gen) = Self.bolgeAraligi(b)
                    Rectangle().fill(SKP10Sunum.bolgeRengi(b).opacity(0.35))
                        .frame(width: w * gen, height: normalizeHeight(4)).offset(x: w * bas, y: normalizeHeight(10))
                }
                ForEach([-0.5, 0.0, 0.5], id: \.self) { c in
                    Rectangle().fill(Color.rdlSoluk).frame(width: 1, height: normalizeHeight(10))
                        .offset(x: w * SKP10Saf.olcekKonumu(c), y: normalizeHeight(7))
                }
                if let t = tahmin { isaret(Color.rdlMetin, x: w * SKP10Saf.olcekKonumu(t)) }
                if let o = olculen { isaret(SKP10Sunum.bolgeRengi(bolge), x: w * SKP10Saf.olcekKonumu(o)) }
            }
        }
        .frame(height: normalizeHeight(24))
        .accessibilityHidden(true)
    }

    private func isaret(_ renk: Color, x: CGFloat) -> some View {
        Circle().fill(renk).frame(width: normalize(10), height: normalize(10)).offset(x: x - normalize(5), y: normalizeHeight(7))
    }

    /// Pilot :595: TERS sol çeyrek · GEVŞEK orta yarı · BİRLİKTE sağ çeyrek.
    static func bolgeAraligi(_ b: SKTrainIkiliBolgesi) -> (Double, Double) {
        switch b {
        case .TERS: return (0, 0.25)
        case .GEVSEK: return (0.25, 0.5)
        case .BIRLIKTE: return (0.75, 0.25)
        }
    }
}

// MARK: - Kare 3 · ölçüm alanı

/// Kilitten önce «The measure is closed» + kural; kilitten sonra 15/30/90/120/ORT · bölge · tahminin · fark · ölçek ·
/// pencere tarihi · «çift · kilitlendi hh:mm». Hepsi sunucunun; ölçülmemişse «—».
struct SKP10OlcumAlani: View {
    let tahmin: SKTrainIkiliGorunurDurumu.Tahmin?
    let pencereler: [Int]
    let nmax: Int
    let ivms: Double
    let denemeTavani: Int?
    let dil: SKParaDili

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            if let t = tahmin, let o = t.olcum {
                HStack(spacing: normalizeWidth(6)) {
                    ForEach(pencereler, id: \.self) { w in
                        hucre(String(format: AppLocale.t("sk.train.p10.gun"), SKSayi.sayi(Double(w), hane: 0, dil: dil)), SKP10Sunum.r(Self.r(o, w), dil: dil))
                    }
                    hucre(AppLocale.t("sk.train.p10.ort"), SKP10Sunum.r(o.ort, dil: dil))
                }
                satir(AppLocale.t("sk.train.p10.ortalama"), SKP10Sunum.r(o.ort, dil: dil))
                satir(AppLocale.t("sk.train.p10.bolgeEtiketi"), SKP10Sunum.bolge(t.bolge), renk: SKP10Sunum.bolgeRengi(t.bolge))
                satir(AppLocale.t("sk.train.p10.tahminin"), SKP10Sunum.r(t.tahmin, dil: dil) + " · " + SKP10Sunum.bolge(t.tahminBolge))
                satir(AppLocale.t("sk.train.p10.fark"), t.fark.map { SKSayi.sayi($0, hane: 2...2, dil: dil) } ?? "—")
                SKKorelasyonOlcegi(olculen: o.ort, tahmin: t.tahmin, bolge: t.bolge)
                Text(verbatim: AppLocale.t(t.isabet == true ? "sk.train.p10.isabet" : "sk.train.p10.iska"))
                    .rdlYazi(.rozet).foregroundStyle(t.isabet == true ? Color.rdlKazanc : Color.rdlZarar).skTekSatir()
                pencereSatiri(t.pencereMs)
                // K24 rol süpürmesi: odak tahmin bugün kilitlenmediyse gün + saat (karne defteriyle tek biçim).
                Text(verbatim: String(format: AppLocale.t("sk.train.p10.kilitlendi"), SKP10Sunum.cift(t.a, t.b),
                                      SKP10KarneSunum.saatMetni(t.kilitMs, .current, dil: dil, simdi: SKTrainZaman.simdi(Date()))))
                    .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
            } else {
                Text(verbatim: AppLocale.t("sk.train.p10.olcumKapali")).rdlYazi(.kartBasligi).foregroundStyle(Color.rdlMetin).skTekSatir()
                Text(verbatim: AppLocale.t("sk.train.p10.olcumKapaliAciklama")).rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk)
            }
            Text(verbatim: AppLocale.t("sk.train.p10.kural")).rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk)
        }
    }

    static func r(_ o: SKTrainIkiliOlcum, _ w: Int) -> Double? {
        switch w {
        case 15: return o.r15
        case 30: return o.r30
        case 90: return o.r90
        case 120: return o.r120
        default: return nil
        }
    }

    @ViewBuilder
    func pencereSatiri(_ pencereMs: Double) -> some View {
        let p = SKP10Saf.pencereAraligi(pencereMs: pencereMs, nmax: nmax, ivms: ivms)
        Text(verbatim: String(format: AppLocale.t("sk.train.p10.pencereTarihi"), SKP10Saf.tarih(p.basMs), SKP10Saf.tarih(p.sonMs),
                              SKSayi.sayi(Double(nmax), hane: 0, dil: dil)))
            .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
    }

    private func hucre(_ etiket: String, _ deger: String) -> some View {
        VStack(spacing: normalizeHeight(2)) {
            Text(verbatim: etiket).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
            Text(verbatim: deger).rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlMetin).skTekSatir()
        }
        .frame(maxWidth: .infinity)
    }

    private func satir(_ etiket: String, _ deger: String, renk: Color = .rdlMetin) -> some View {
        HStack {
            Text(verbatim: etiket).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
            Spacer(minLength: 0)
            Text(verbatim: deger).rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(renk).skTekSatir()
        }
    }
}

// MARK: - Tahmin defteri satırı

/// Bir tahmin: «#n · A/B · tahmin» + durum (ölçüldüyse İSABET/ISKA · bekliyorsa «kaydı bekleniyor · deneme n / 10»
/// sunucunun `deneme`siyle · VOID ise «VOID · VERİ YOK» + eksik seri) + alt satırın sağında kilit anı (T2).
struct SKP10TahminSatiri: View {
    let tahmin: SKTrainIkiliGorunurDurumu.Tahmin
    let denemeTavani: Int?
    let dil: SKParaDili

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            HStack(spacing: normalizeWidth(8)) {
                Text(verbatim: "#" + SKSayi.sayi(Double(tahmin.n), hane: 0, dil: dil) + " · " + SKP10Sunum.cift(tahmin.a, tahmin.b))
                    .rdlYazi(.satirMetni).foregroundStyle(Color.rdlMetin).skTekSatir()
                Spacer(minLength: 0)
                Text(verbatim: SKP10Sunum.r(tahmin.tahmin, dil: dil)).rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlMetin).skTekSatir()
                rozet
            }
            // TF 2015 T2 (orkestra KARAR): pilotun tek defteri her satırda kilit anını taşır; Z1 sefer sürerken defteri
            // buraya taşıyınca saat düşmüştü. Karne defteriyle aynı yardımcı (K24): bugünse «14:56», değilse «5 Kas 14:56».
            HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(8)) {
                altSatir
                Spacer(minLength: 0)
                Text(verbatim: SKP10KarneSunum.saatMetni(tahmin.kilitMs, .current, dil: dil, simdi: SKTrainZaman.simdi(Date())))
                    .rdlYazi(.satirMetni).monospacedDigit().foregroundStyle(Color.rdlSoluk).skTekSatir()
            }
        }
        .padding(.vertical, normalizeHeight(8))
        .overlay(alignment: .bottom) { Rectangle().fill(Color.rdlCizgi).frame(height: 1) }
    }

    @ViewBuilder private var rozet: some View {
        switch tahmin.st {
        case .olculdu:
            Text(verbatim: AppLocale.t(tahmin.isabet == true ? "sk.train.p10.isabet" : "sk.train.p10.iska"))
                .rdlYazi(.rozet).foregroundStyle(tahmin.isabet == true ? Color.rdlKazanc : Color.rdlZarar).skTekSatir()
        case .void:
            Text(verbatim: AppLocale.t("sk.train.p10.void")).rdlYazi(.rozet).foregroundStyle(Color.rdlSoluk).skTekSatir()
        case .bekliyor:
            EmptyView()
        }
    }

    @ViewBuilder private var altSatir: some View {
        switch tahmin.st {
        case .bekliyor:
            Text(verbatim: String(format: AppLocale.t("sk.train.p10.bekliyor"), SKP10Sunum.cift(tahmin.a, tahmin.b),
                                  SKSayi.sayi(Double(tahmin.deneme), hane: 0, dil: dil),
                                  denemeTavani.map { SKSayi.sayi(Double($0), hane: 0, dil: dil) } ?? "—"))
                .rdlYazi(.satirMetni).foregroundStyle(Color.rdlAmber)
        case .void:
            Text(verbatim: String(format: AppLocale.t("sk.train.p10.voidSeri"), Self.eksik(tahmin)))
                .rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk).skTekSatir()
        case .olculdu:
            Text(verbatim: AppLocale.t("sk.train.p10.ort") + " " + SKP10Sunum.r(tahmin.olcum?.ort, dil: dil) + " · "
                 + SKP10Sunum.bolge(tahmin.bolge))
                .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
        }
    }

    /// Gelmeyen seri: birinci · ikinci · ikisi (sunucunun `eksikSeri`; yoksa çift).
    static func eksik(_ t: SKTrainIkiliGorunurDurumu.Tahmin) -> String {
        switch t.eksikSeri {
        case .a: return t.a
        case .b: return t.b
        case .ikisi, nil: return SKP10Sunum.cift(t.a, t.b)
        }
    }
}
