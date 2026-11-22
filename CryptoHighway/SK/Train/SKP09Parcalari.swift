//
//  SKP09Parcalari.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · P09 «Trend or Range» parçaları (kalıp `rejim`)
//
//  P09-PLAN §3 I-P09a · pilot `P09-T012-trend-yatay.html` kare 1 sayaç + kare 2 (canlı tur) + kare 3 (okuman ve
//  pencere). Saf kurallar (`SKP09Saf`) SwiftUI'siz: bant · kilit gövdesi · kilit sebebi · liste sırası · olay farkı ·
//  ses. Her sayı sunucunun (KARAR 61 · T1): kutu, ATR, konum, eşikler, ölçüler, `k`, sonuç ve doğru/yanlış
//  (`olay.anahtar`) `gorunurDurum`/`onizleme`den gelir; istemci yalnız seçer ve biçimler. Yeni renk rolü yok: kutu
//  dolgusu P03/P04 bant rolü (veri), sonuç rozeti doğru = kazanç · yanlış = zarar · KARARSIZ/VOID = soluk.
//

import SwiftUI

// P09-SAF:BAS
enum SKP09Saf {
    /// Kilitten önceki kutunun ve kilitli okumaların bant kimliği.
    static let taslakBandi = "train.p09.taslak"

    /// Süren okuma (pilot `isAct`): yalnız `run`.
    static func suruyor(_ o: SKTrainRejimGorunurDurumu.Okuma) -> Bool { o.st == .run }

    /// Okuma doğru mu — SUNUCUNUN olay cümlesinden (`train:p09.olay.<st>.dogru|yanlis`); süren, KARARSIZ, VOID `nil`.
    static func dogru(_ o: SKTrainRejimGorunurDurumu.Okuma) -> Bool? {
        guard let a = o.olay?.anahtar else { return nil }
        if a.hasSuffix(".dogru") { return true }
        if a.hasSuffix(".yanlis") { return false }
        return nil
    }

    /// Liste (pilot `listCalls`): süren okumalar `n` sırasıyla, sonra sonuçlananlar en yeni sonuçtan; en çok 3.
    static func liste(_ zs: [SKTrainRejimGorunurDurumu.Okuma]) -> [SKTrainRejimGorunurDurumu.Okuma] {
        let suren = zs.filter(suruyor).sorted { $0.n < $1.n }
        let biten = zs.filter { !suruyor($0) }.sorted { ($0.resT ?? 0) > ($1.resT ?? 0) }
        return Array((suren + biten).prefix(3))
    }

    /// Kare 3'ün okuması (pilot `focusCall`): en son kilitlenen süren okuma; yoksa en son sonuçlanan.
    static func odak(_ zs: [SKTrainRejimGorunurDurumu.Okuma]) -> SKTrainRejimGorunurDurumu.Okuma? {
        zs.filter(suruyor).max { $0.lockT < $1.lockT } ?? zs.filter { !suruyor($0) }.max { ($0.resT ?? 0) < ($1.resT ?? 0) }
    }

    /// Kilit kapalıysa sebebi (ara hâl 2); açıksa `nil`. Önizleme yoksa (henüz gelmedi / okunamadı) kilit kapalı,
    /// sebep OFFLINE ancak önizleme isteği düştüyse — ilk yüklemede sebep yok, tuş bekler.
    enum Sebep: Equatable {
        case kapi(SKTrainRejimKilitNedeni, kalanMum: Int?, sonrakiKilitMs: Double?)
        case bekliyor
    }

    /// d1 Z3: önizlemeye sunucu cevap verdi ama okunamadı — 429 `sinirli` · öteki 4xx `istekReddi` · 5xx `sunucu`
    /// (OFFLINE değil). P10 KUYRUK K8: 4xx «internal server error» değil (sunucu çalışıyor, isteği kabul etmedi; KARAR 97).
    enum SunucuHatasi: Equatable { case sinirli, istekReddi, sunucu }

    /// Önizleme cevabının HTTP durumu → satır sınıfı (P09 + P10 önizlemesi tek kaynak; `sk_4xx_satiri` emsali).
    static func sunucuHatasi(durum: Int) -> SunucuHatasi {
        if durum == 429 { return .sinirli }
        if (400...499).contains(durum) { return .istekReddi }
        return .sunucu
    }

    static func sebep(_ o: SKTrainRejimOnizlemeDTO?, okunamadi: Bool) -> Sebep? {
        guard let o else { return okunamadi ? .kapi(.OFFLINE, kalanMum: nil, sonrakiKilitMs: nil) : .bekliyor }
        if o.kilitAcik, o.kutu != nil, o.atr != nil { return nil }
        return .kapi(o.neden ?? .HAZIR_DEGIL, kalanMum: o.kalanMum, sonrakiKilitMs: o.sonrakiKilitMs)
    }

    /// `POST /sefer/:id/tur` kararı: `{rejim, kutuSonMumMs}` — ekranda görülen kutunun son mumu (S7: görülen = kilitlenen).
    static func kilitGovdesi(_ r: SKTrainRejimKarari, _ o: SKTrainRejimOnizlemeDTO?) -> [String: SKHamJSON]? {
        guard let k = o?.kutu, o?.kilitAcik == true else { return nil }
        return ["rejim": .metin(r.rawValue), "kutuSonMumMs": .sayi(k.sonMumMs)]
    }

    /// Grafik bantları: kilitten önce taslak kutu (etiket «LAST 4H», ekranda sunucunun kutusu) + süren okumaların
    /// kutuları. Başlangıç sunucunun bar zamanından (`baslangic[aralık]`, O6); istemci bölmez.
    struct Bant: Equatable {
        let id: String
        let ust: Double
        let alt: Double
        let baslangicSn: Double?
        let taslak: Bool
    }

    static func bantlar(onizleme o: SKTrainRejimOnizlemeDTO?, okumalar zs: [SKTrainRejimGorunurDurumu.Okuma],
                        aralik: String, cevrimdisi: Bool) -> [Bant] {
        var b = zs.filter(suruyor).sorted { $0.n < $1.n }.map {
            Bant(id: "train.p09.okuma." + $0.id, ust: $0.ust, alt: $0.alt, baslangicSn: $0.baslangic.bar(aralik).map { $0 / 1_000 },
                 taslak: false)
        }
        if !cevrimdisi, let k = o?.kutu {
            b.append(Bant(id: taslakBandi, ust: k.ust, alt: k.alt, baslangicSn: k.baslangic.bar(aralik).map { $0 / 1_000 }, taslak: true))
        }
        return b
    }

    /// Olay farkının izi: okuma kimliği → durum. Açılışta `nil` (eski olay çalmaz, KARAR 143 «yalnız taze olay»).
    static func iz(_ zs: [SKTrainRejimGorunurDurumu.Okuma]) -> [String: SKTrainRejimDurumu] {
        Dictionary(zs.map { ($0.id, $0.st) }, uniquingKeysWith: { a, _ in a })
    }

    /// Süren → sonuç geçişleri (sunucunun `rejimGecisleri` aynası): önceki izde `run` olup şimdi sonuçlanan okumalar.
    static func yeniSonuclar(eski: [String: SKTrainRejimDurumu]?, yeni: [SKTrainRejimGorunurDurumu.Okuma]) -> [SKTrainRejimGorunurDurumu.Okuma] {
        guard let eski else { return [] }
        return yeni.filter { !suruyor($0) && eski[$0.id] == .run }
    }

    /// Olay sesi (KARAR 143 · P04 tablosu): doğru `win` · yanlış `loss` · KARARSIZ / VOID `dismiss`.
    enum Ses: Equatable { case kazanc, kayip, soluk }

    static func ses(_ o: SKTrainRejimGorunurDurumu.Okuma) -> Ses {
        switch dogru(o) {
        case true?: return .kazanc
        case false?: return .kayip
        case nil: return .soluk
        }
    }

    /// Önizleme bir sonraki 15m kapanışında bir kez tazelenir (`sonrakiKapanisMs`, sunucunun anı); bekleme ≥ 1 sn.
    /// DEBUG `-sk_p09_onizleme_gecikme <sn>` bekleyişe eklenir (canlı pencere C (1): KAPANIS deterministik).
    static func tazelemeBeklemesi(sonrakiKapanisMs: Double, simdiMs: Double, gecikmeSn: Double) -> TimeInterval {
        max(1, (sonrakiKapanisMs - simdiMs) / 1_000) + max(0, gecikmeSn)
    }
}
// P09-SAF:SON

extension SKP09Saf.SunucuHatasi {
    /// Satır katalogdan: 429 `errors.backend.rateLimited` · 4xx `errors.http.badRequest` (`SKIstekReddiSatiri`, tek kaynak) ·
    /// 5xx `errors.backend.internal`.
    var metin: String {
        switch self {
        case .sinirli: return SKIstekReddiSatiri.sinirliMetin
        case .istekReddi: return SKIstekReddiSatiri.metin
        case .sunucu: return AppLocale.t("errors.backend.internal", value: "An internal server error occurred")
        }
    }
}

// MARK: - Sunum (biçim)

enum SKP09Sunum {
    /// Kutunun kenarları «$lo – hi» (pilot `$f0(lo) – f0(hi)`).
    static func kutu(ust: Double, alt: Double, dil: SKParaDili) -> String {
        SKSayi.fiyat(alt, dil: dil, hane: 0) + " – " + SKSayi.sayi(ust, hane: 0, dil: dil)
    }

    static func fiyat(_ f: Double?, dil: SKParaDili) -> String {
        f.map { SKSayi.fiyat($0, dil: dil, hane: 0) } ?? "—"
    }

    static func atr(_ a: Double, dil: SKParaDili) -> String {
        SKSayi.sayi(a, hane: 2, dil: dil) + " ATR"
    }

    /// Konum satırı (pilot `posTxt`): İÇERİDE · «+x ATR» · «-x ATR»; yoksa «—» (OFFLINE / kayıt bekleniyor).
    static func konum(_ k: SKTrainRejimGorunurDurumu.Konum?, dil: SKParaDili) -> String {
        guard let k else { return "—" }
        let x = SKSayi.sayi(k.atr, hane: 2, dil: dil)
        switch k.yer {
        case .ICERIDE: return AppLocale.t("sk.train.p09.konum.ICERIDE", value: "INSIDE")
        case .UST: return String(format: AppLocale.t("sk.train.p09.konum.UST", value: "+%@ ATR"), x)
        case .ALT: return String(format: AppLocale.t("sk.train.p09.konum.ALT", value: "-%@ ATR"), x)
        }
    }

    /// Okuma kararı (TREND · YATAY/RANGE).
    static func karar(_ r: SKTrainRejimKarari) -> String {
        switch r {
        case .TREND: return AppLocale.t("sk.train.p09.karar.TREND", value: "TREND")
        case .YATAY: return AppLocale.t("sk.train.p09.karar.YATAY", value: "RANGE")
        }
    }

    static func durum(_ s: SKTrainRejimDurumu) -> String {
        AppLocale.t(s.metinAnahtari, value: s.rawValue)
    }

    /// Sunucu anı (ms) → cihazın saatinde «HH:mm» (pilot `hm`); yalnız gösterim.
    static func saat(_ ms: Double) -> String {
        saatBicimi.string(from: Date(timeIntervalSince1970: ms / 1_000))
    }

    /// d1 Z7: `TimelineView` tikinde yeni biçimleyici kurulmaz (tek örnek).
    private static let saatBicimi: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "HH:mm"
        return f
    }()

    /// Kilit sebebi satırı (ara hâl 2). SPACE çoğul, sunucunun kalan mumuyla; sayı yoksa HAZIR_DEGIL değil — sebep
    /// satırı yazılmaz (sahte sayı yok), geri sayım yine sunucunun anından.
    static func sebep(_ s: SKP09Saf.Sebep) -> String? {
        switch s {
        case .bekliyor: return nil
        case .kapi(.MAXO, _, _): return AppLocale.t("sk.train.p09.kilit.MAXO", value: "3 reads are open. A slot frees when one is scored.")
        case .kapi(.SPACE, let n?, _):
            return AppLocale.plural("sk.train.p09.kilit.SPACE", SKSayi.sayi(Double(n), hane: 0, dil: AppLocale.paraDili), n)
        case .kapi(.SPACE, nil, _): return nil
        case .kapi(.HAZIR_DEGIL, _, _): return AppLocale.t("sk.train.p09.kilit.HAZIR_DEGIL", value: "Waiting for 16 closed candles and ATR.")
        case .kapi(.TUR_DOLU, _, _):
            return AppLocale.t("sk.train.p09.kilit.TUR_DOLU", value: "All 3 reads of this round are locked. Results come as each window closes.")
        case .kapi(.OFFLINE, _, _): return AppLocale.t("sk.train.p09.kilit.OFFLINE", value: "OFFLINE. Reads are locked until live data returns.")
        // I-P09c: bu build'in tanımadığı kilit nedeni — sebep satırı yazılmaz (uydurma söz yok), kilit yine kapalı.
        case .kapi(.bilinmeyen, _, _): return nil
        }
    }

    /// Geri sayım (sunucunun anına, `TimelineView` tiki; istek yok) — kadansın çözünürlüğünde, tek kapıdan
    /// (`TimeWindow.sayac`, X341 · X347): takvim saniyelikken (kalan ≤ 5 dk) «mm:ss», öncesinde `TimeWindow.uzak`.
    static func kalan(_ hedefMs: Double, simdi: Date) -> String {
        TimeWindow.sayac(kalanSaniye(hedefMs, simdi: simdi)) { String(format: "%02d:%02d", $0 / 60, $0 % 60) }
    }

    /// `kalan`ın VoiceOver karşılığı (X347): aynı saniye, kısaltmasız.
    static func kalanSesli(_ hedefMs: Double, simdi: Date) -> String {
        TimeWindow.sesli(kalanSaniye(hedefMs, simdi: simdi))
    }

    private static func kalanSaniye(_ hedefMs: Double, simdi: Date) -> Int {
        max(0, Int(((hedefMs / 1_000) - simdi.timeIntervalSince1970).rounded(.up)))
    }
}

// MARK: - Kare 1 sayaç

/// Pilot kare 1 `OPEN READS n/3 · SCORED · READ RIGHT r/n` — `gorunurDurum.sayac`tan; sefer/tur yoksa «—».
struct SKP09Sayac: View {
    let sayac: SKTrainRejimGorunurDurumu.Sayac?
    let maxo: Int?
    let dil: SKParaDili

    var body: some View {
        HStack(spacing: normalizeWidth(8)) {
            hucre(AppLocale.t("sk.train.p09.sayac.acik", value: "OPEN READS"),
                  sayac.flatMap { s in maxo.map { "\(SKSayi.sayi(Double(s.acik), hane: 0, dil: dil)) / \(SKSayi.sayi(Double($0), hane: 0, dil: dil))" } } ?? "—")
            hucre(AppLocale.t("sk.train.p09.puanlanan", value: "SCORED"),
                  sayac.map { SKSayi.sayi(Double($0.puanlanan), hane: 0, dil: dil) } ?? "—")
            hucre(AppLocale.t("sk.train.p09.dogruOkuma", value: "READ RIGHT"),
                  sayac.flatMap { s in s.puanlanan > 0
                      ? "\(SKSayi.sayi(Double(s.dogru), hane: 0, dil: dil)) / \(SKSayi.sayi(Double(s.puanlanan), hane: 0, dil: dil))" : nil } ?? "—")
        }
    }

    private func hucre(_ e: String, _ d: String) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(2)) {
            Text(verbatim: e).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
            Text(verbatim: d).rdlYazi(.satirMetni).foregroundStyle(Color.rdlMetin).skTekSatir()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Kare 2 · kural anahtarı

/// Pilot `.kural`: İÇERİDE = YATAY · 1 ATR DIŞARI = TREND · ARASI = KARARSIZ + «puan yok» açıklaması (§4 S3 (b)).
struct SKP09KuralAnahtari: View {
    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            HStack(alignment: .top, spacing: normalizeWidth(6)) {
                sutun(AppLocale.t("sk.train.p09.kural.iceride", value: "INSIDE"), SKP09Sunum.karar(.YATAY))
                sutun(AppLocale.t("sk.train.p09.kural.disari", value: "1 ATR OUT"), SKP09Sunum.karar(.TREND))
                sutun(AppLocale.t("sk.train.p09.kural.arasi", value: "BETWEEN"), SKP09Sunum.durum(.mixed))
            }
            Text(verbatim: AppLocale.t("sk.train.p09.kural.puanYok", value: "UNDECIDED is not wrong. It gives no score."))
                .rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk)
        }
    }

    private func sutun(_ a: String, _ b: String) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(2)) {
            Text(verbatim: a + " =").rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
            Text(verbatim: b).rdlYazi(.satirMetni).foregroundStyle(Color.rdlMetin).skTekSatir()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Okuma rozeti · satırı · ayrıntısı

/// Sonuç rozeti: doğru = kazanç · yanlış = zarar · KARARSIZ / VOID / süren = soluk (yeni rol yok).
struct SKP09Rozet: View {
    let okuma: SKTrainRejimGorunurDurumu.Okuma

    var body: some View {
        Text(verbatim: SKP09Sunum.durum(okuma.st))
            .rdlYazi(.rozet)
            .foregroundStyle(Self.renk(okuma))
            .skSatirSarar(dogalEn: true)
    }

    /// Sonuç rolü TEK tablo (rozet + PENCERE sayısı, d1 D2): renk yalnız doğruluktan (sunucunun olay anahtarı); TREND/YATAY
    /// sonucun adıdır, doğru/yanlış değil.
    static func renk(_ okuma: SKTrainRejimGorunurDurumu.Okuma) -> Color {
        switch SKP09Saf.dogru(okuma) {
        case true?: return .rdlKazanc
        case false?: return .rdlZarar
        case nil: return SKP09Saf.suruyor(okuma) ? .rdlVeri : .rdlSoluk
        }
    }
}

/// Pencere ilerlemesi «k / pencereMum» + çubuk (iki sayı da sunucunun; genişlik yalnız çizim).
struct SKP09Ilerleme: View {
    let k: Int
    let pencereMum: Int

    var body: some View {
        GeometryReader { g in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.rdlCizgi)
                Capsule().fill(Color.rdlVeri)
                    .frame(width: g.size.width * CGFloat(min(k, pencereMum)) / CGFloat(max(1, pencereMum)))
            }
        }
        .frame(height: normalizeHeight(4))
        // d1 Z2 (P08 emsali): çubuk tek öğe — etiket PENCERE, değer «k / 16».
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(AppLocale.t("sk.train.p09.pencere", value: "WINDOW"))
        .accessibilityValue("\(min(k, pencereMum)) / \(pencereMum)")
    }
}

/// Pilot `.zr` satırı: «#n» · kutu · OKUMAN · durum (BAŞLAR hh:mm · k/16 · FİYAT·KUTU · çubuk ya da sonuç rozeti).
struct SKP09OkumaSatiri: View {
    let okuma: SKTrainRejimGorunurDurumu.Okuma
    /// Kaçan aralık dolarken süren okuma canlı fiyatla gösterilmez («—», ara hâl 6).
    let kayitBekleniyor: Bool
    let dil: SKParaDili

    var body: some View {
        HStack(alignment: .center, spacing: normalizeWidth(8)) {
            Text(verbatim: "#\(okuma.n)").rdlYazi(.rozet).foregroundStyle(SKP09Saf.suruyor(okuma) ? Color.rdlVeri : Color.rdlSoluk).skSatirSarar(dogalEn: true)
            VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                Text(verbatim: SKP09Sunum.kutu(ust: okuma.ust, alt: okuma.alt, dil: dil))
                    .rdlYazi(.satirMetni).foregroundStyle(Color.rdlMetin).skTekSatir()
                Text(verbatim: SKP09Sunum.karar(okuma.rejim)).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
            }
            Spacer(minLength: 0)
            durum
        }
        .padding(.vertical, normalizeHeight(6))
    }

    @ViewBuilder private var durum: some View {
        if SKP09Saf.suruyor(okuma) {
            VStack(alignment: .trailing, spacing: normalizeHeight(4)) {
                if kayitBekleniyor {
                    Text(verbatim: "—").rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                } else {
                    // X341: kurulumda donan `.periodic(by:)` yerine takvim — «STARTS» → «k/n» geçişi pencere açılırken
                    // (eşik kırpması) olur; pencere açıldıktan sonra saniyede bir uyanılmaz (süre dolunca kaba kadans).
                    SKSayacTakvimi(CountdownSchedule(deadline: Date(timeIntervalSince1970: okuma.winStart / 1_000))) { t in
                        Text(verbatim: okuma.k < 1 && t.date.timeIntervalSince1970 * 1_000 < okuma.winStart
                             ? String(format: AppLocale.t("sk.train.p09.basliyor", value: "STARTS %@"), SKP09Sunum.saat(okuma.winStart))
                             : "\(okuma.k)/\(okuma.pencereMum) · " + SKP09Sunum.konum(okuma.konum, dil: dil))
                            .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                    }
                }
                SKP09Ilerleme(k: okuma.k, pencereMum: okuma.pencereMum).frame(width: normalizeWidth(72))
            }
        } else {
            SKP09Rozet(okuma: okuma)
        }
    }
}

/// Pilot kare 3 (okuman + pencere): KİLİT hh:mm · DOĞRU/YANLIŞ · OKUMAN · KUTU YÜKSEKLİĞİ · YÖN PAYI · SAHTE KIRILIM ·
/// PENCERE k/16 · FİYAT·KUTU ya da SON KAPANIŞ·KUTU · ÜSTTE / ALTTA TREND. Ölçüler kilitli okumada zaten sunucuda donmuş.
struct SKP09OkumaAyrintisi: View {
    let okuma: SKTrainRejimGorunurDurumu.Okuma
    let bekliyor: SKTrainRejimGorunurDurumu.Bekliyor?
    let dil: SKParaDili

    var body: some View {
        let suren = SKP09Saf.suruyor(okuma)
        let kayit = suren && bekliyor == .KAYIT_BEKLENIYOR
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            HStack {
                Text(verbatim: "#\(okuma.n) · " + AppLocale.t("sk.train.p09.kilitli") + " " + SKP09Sunum.saat(okuma.lockT))
                    .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                Spacer(minLength: 0)
                if let d = SKP09Saf.dogru(okuma) {
                    Text(verbatim: d ? AppLocale.t("sk.train.p09.dogru", value: "RIGHT") : AppLocale.t("sk.train.p09.yanlis", value: "WRONG"))
                        .rdlYazi(.rozet).foregroundStyle(d ? Color.rdlKazanc : Color.rdlZarar).skSatirSarar(dogalEn: true)
                }
                SKP09Rozet(okuma: okuma)
            }
            if okuma.st == .mixed {
                Text(verbatim: AppLocale.t("sk.train.p09.mixedAciklama",
                                           value: "Not wrong, no score: the last close was outside the box but less than 1 ATR out."))
                    .rdlYazi(.satirMetni).foregroundStyle(Color.rdlSoluk)
            }
            satir(AppLocale.t("sk.train.p09.okuman", value: "YOUR READ"), SKP09Sunum.karar(okuma.rejim))
            satir(AppLocale.t("sk.train.p09.kutu", value: "BOX"), SKP09Sunum.kutu(ust: okuma.ust, alt: okuma.alt, dil: dil))
            satir(AppLocale.t("sk.train.p09.kutuYuksekligi", value: "BOX HEIGHT"), SKP09Sunum.atr(okuma.yukseklikAtr, dil: dil))
            satir(AppLocale.t("sk.train.p09.yonPayi", value: "DIRECTION SHARE"), SKSayi.bps(okuma.yonPayi * 10_000, dil: dil, hane: 0...0))
            satir(AppLocale.t("sk.train.p09.sahteKirilim", value: "FAKE-OUTS IN WINDOW"), kayit ? "—" : SKSayi.sayi(Double(okuma.sahte), hane: 0, dil: dil))
            VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                Text(verbatim: AppLocale.t("sk.train.p09.pencere", value: "WINDOW")).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                Text(verbatim: kayit ? "—" : "\(min(okuma.k, okuma.pencereMum)) / \(okuma.pencereMum)")
                    .rdlYazi(.buyukDeger).monospacedDigit().foregroundStyle(SKP09Rozet.renk(okuma)).skTekSatir()
                SKP09Ilerleme(k: okuma.k, pencereMum: okuma.pencereMum)
            }
            satir(suren ? AppLocale.t("sk.train.p09.fiyatKutu", value: "PRICE VS BOX") : AppLocale.t("sk.train.p09.sonKapanisKutu", value: "LAST CLOSE VS BOX"),
                  SKP09Sunum.konum(suren ? okuma.konum : okuma.sonKonum, dil: dil))
            satir(AppLocale.t("sk.train.p09.trendUst", value: "TREND ABOVE"), SKP09Sunum.fiyat(okuma.trendUst, dil: dil))
            satir(AppLocale.t("sk.train.p09.trendAlt", value: "TREND BELOW"), SKP09Sunum.fiyat(okuma.trendAlt, dil: dil))
            if suren, bekliyor == .PUANLANIYOR, okuma.k >= okuma.pencereMum {
                Text(verbatim: AppLocale.t("sk.train.p09.puanlaniyor", value: "SCORING…")).rdlYazi(.satirMetni).foregroundStyle(Color.rdlAmber)
            }
        }
        .padding(normalize(12))
        .background(Color.rdlKart, in: RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi)))
    }

    private func satir(_ e: String, _ d: String) -> some View {
        HStack {
            Text(verbatim: e).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
            Spacer(minLength: normalizeWidth(8))
            Text(verbatim: d).rdlYazi(.satirMetni).foregroundStyle(Color.rdlMetin).skTekSatir()
        }
    }
}
