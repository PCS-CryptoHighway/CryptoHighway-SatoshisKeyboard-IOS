//
//  SKP16Parcalari.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · P16 «Impulse: four paths» parçaları (I-P16a · P16-PLAN §2 kare 2–3)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  P16 itki nöbetinin yüzeyi (pilot `P16-T106` :110-157 kare 2 · :329-351 çağrı kalıbı · :657-760 render):
//   · SEMBOL SEKMELERİ — BTC · ETH · SOL; sekme sözü «IMPULSE ↑» (karar bekleyen çağrı) · «CANDLE n/12» ya da
//     «RECORD n/12» (puanlanan) · «1.53x · 71%» (oluşan mumun ölçüsü) · «—».
//   · ÜÇLÜ — RANGE UNIT (veri) · PRICE · AVG VOLUME (veri), büyük değer.
//   · BU MUM KARTI — üç ölçü satırı (aralık birimi katı · hacim katı · gövde %) + not + SON İTKİLER (≤ 3).
//   · ÇAĞRI KARTI — «IMPULSE ↑ BTC» · geri sayım · sayaç çubuğu · «IMPULSE · 3 OF 3» + UP/DOWN · üç ölçü ·
//     dört yol alt alta (535-a) · alt satır (talimat / seçimin · puan / yol · İSABET-ISKA / VOID).
//
//  ═══ HESAP YOK (§3.11 · KARAR 61 · plan §3 kabul I-P16a «istemci itki/yol hesaplamaz», T1) ═══════════════
//  Aralık birimi, fiyat, ortalama hacim, «bu mum» ölçüsü, son itkiler ve yolları sunucunun `p16Izleme`sinden;
//  çağrının ölçüsü, son karar anı, mum sayısı, kayıt beklemesi `gorunurDurum`dan; yol, isabet, j `sonuc`tan.
//  İstemci yalnız biçimler, sıralar (üç sembolün son itkileri en yeni üstte, pilot :719) ve rolü seçer.
//  **HESAP İSTİSNASI (pilot :713-715 «✓»):** bu mum satırında ✓ işareti = sunucunun ölçüsü ≥ dersin eşik sabiti
//  (`RANGE_K` · `VOL_K` (kesin >) · `BODY_MIN`). Sunucu ✓ alanı vermiyor; kıyas yalnız gösterim, çağrı/puan
//  kararına girmez (çağrıyı sunucu kapanışta açar). Server alanı önerisi raporda.
//  Kural saf katmanda (`SKP16Sunum`, Foundation; `P16-SAF:BAS…SON`): nöbet `sk_p16_itki_guard` bu bloğu
//  kesip swiftc'de Server'ın kendi çıktısıyla sınar.
//
//  ═══ SES ══════════════════════════════════════════════════════════════════
//  Sekme ve ızgara sessiz (pilot). Dört yol karar tuşudur: basış oynatıcıda `action`·`.light`, kabul edilen
//  seçim tahmin kilidi `tradeOpen`·`.medium` bir kez (P16-PLAN §4 S8 · `SKDersOynatici.kararVer`).
//

import SwiftUI

// P16-SAF:BAS

enum SKP16Sunum {
    /// Sunucunun «bu mum» / çağrı ölçüsü (Foundation aynası; `SKTrainItkiOlcu`dan).
    struct Olcu: Equatable {
        let aralikBirim: Double
        let hacimKati: Double
        let govdeYuzdesi: Double
    }

    /// Sunucunun son itki satırı (`SKTrainItkiSatiri`): yol `nil` = 12 mumu dolmadı (pilot `path:null`).
    struct Itki: Equatable {
        let sembol: String
        let mumMs: Double
        let yon: Int
        let yol: String?
        let cagri: Bool
        /// S-P16-3: yolun karar mumu (sunucunun `j`'si; yol yok / KARARSIZ → `nil` «—»).
        var j: Int? = nil
    }

    /// SON İTKİLER «CANDLE» hücresi (pilot :725): sunucunun `j`'si; yoksa «—» (istemci okunan/M türetmez).
    static func mumHucresi(_ i: Itki, dil: SKParaDili) -> String {
        i.j.map { SKSayi.sayi(Double($0), hane: 0, dil: dil) } ?? "—"
    }

    /// Seferin süren itki kartı (sekme sözü için).
    struct Kart: Equatable {
        let sembol: String
        let yon: Int
        /// `gorunurDurum.yol` (seçim; `YOK` = seçimsiz doldu); `nil` = karar bekleniyor.
        let secim: String?
        let mumSayisi: Int
        let kayitBekleniyor: Bool
    }

    enum Rol: String, Equatable { case soluk, amber, veri, metin, zarar }

    // MARK: Biçim

    /// «BTCUSDT» → «BTC» (pilot `base`).
    static func kisa(_ sembol: String) -> String {
        sembol.hasSuffix("USDT") && sembol.count > 4 ? String(sembol.dropLast(4)) : sembol
    }

    /// Yön oku (pilot `dirL`): pozitif ↑ · negatif ↓ · 0 "".
    static func ok(_ yon: Int) -> String {
        yon > 0 ? "↑" : (yon < 0 ? "↓" : "")
    }

    /// Kat (pilot `xK`, KARAR 62 c): iki hane + ASCII `x` — EN `1.53x` · TR `1,53x`.
    static func kat(_ x: Double, dil: SKParaDili) -> String {
        SKSayi.carpan(x, dil: dil, hane: 2...2)
    }

    /// Gövde yüzdesi (pilot `pc0`, sunucu 0–100 verir): EN `71%` · TR `%71`.
    static func govde(_ p: Double, dil: SKParaDili) -> String {
        guard p.isFinite else { return "—" }
        return SKSayi.yuzdeIsaretsiz(p, dil: dil, hane: 0)
    }

    /// «n/m» (pilot `after+'/'+M`).
    static func sayac(_ n: Int, _ m: Int, dil: SKParaDili) -> String {
        SKSayi.sayi(Double(n), hane: 0, dil: dil) + "/" + SKSayi.sayi(Double(m), hane: 0, dil: dil)
    }

    // MARK: Ekran kipi (pilot renderK2 :711)

    enum Kip: Equatable {
        /// Canlı mum yok / okuma düştü (ÇEVRİMDIŞI).
        case cevrimdisi
        /// Sembolün ölçüsü hazır değil (100 + 20 kapanmış mum gelmedi; sunucu satırı düşürür).
        case isinma
        /// İzleniyor, çağrı yok.
        case bekleme
        /// Karar bekleyen çağrı açık.
        case cagri
    }

    /// Okuma düştüyse ÇEVRİMDIŞI; açık çağrı varsa çağrı (sunucunun turu); izleme alanı null → ÇEVRİMDIŞI (Server N4:
    /// hepsi düşerse null); seçili sembolün satırı yoksa ısınma; yoksa bekleme.
    static func kip(okumaDustu: Bool, izlemeVar: Bool, seciliSatirVar: Bool, cagriVar: Bool) -> Kip {
        if okumaDustu { return .cevrimdisi }
        if cagriVar { return .cagri }
        if !izlemeVar { return .cevrimdisi }
        return seciliSatirVar ? .bekleme : .isinma
    }

    // MARK: Sekme (pilot :698-705)

    enum Sekme: Equatable {
        /// Karar bekleyen çağrı: «IMPULSE ↑».
        case itki(ok: String)
        /// Puanlanan kart: «CANDLE n/12».
        case mum(sayac: String)
        /// Kayıt bekleniyor: «RECORD n/12».
        case kayit(sayac: String)
        /// İzleniyor: «1.53x · 71%».
        case olcu(String)
        case yok
    }

    static func sekme(sembol: String, kartlar: [Kart], buMum: Olcu?, m: Int, dil: SKParaDili) -> Sekme {
        let benim = kartlar.filter { $0.sembol == sembol }
        if let c = benim.first(where: { $0.secim == nil }) { return .itki(ok: ok(c.yon)) }
        if let p = benim.first {
            let s = sayac(min(p.mumSayisi, m), m, dil: dil)
            return p.kayitBekleniyor ? .kayit(sayac: s) : .mum(sayac: s)
        }
        if let o = buMum { return .olcu(kat(o.aralikBirim, dil: dil) + " · " + govde(o.govdeYuzdesi, dil: dil)) }
        return .yok
    }

    /// P03 sekme rolüyle aynı (rol kuralı): karar / puan / kayıt amber · ölçü veri · yok soluk.
    static func sekmeRolu(_ s: Sekme) -> Rol {
        switch s {
        case .olcu: return .veri
        case .yok: return .soluk
        case .itki, .mum, .kayit: return .amber
        }
    }

    // MARK: Bu mum satırları (pilot :713-715)

    struct OlcuSatirlari: Equatable {
        let aralik: String
        let hacim: String
        let govde: String
        /// ✓ (pilot :713-715) — çizimi SF Symbol `checkmark` (RDL glif kuralı); `false` = işaret yok.
        var aralikTik = false
        var hacimTik = false
        var govdeTik = false
    }

    /// Ölçü yoksa «—»; ✓ = sunucunun ölçüsü dersin eşiğini geçti (HESAP İSTİSNASI, başlıkta) — eşik sabiti yoksa ✓ yok.
    static func olcuSatirlari(_ o: Olcu?, rangeK: Double?, volK: Double?, bodyMin: Double?, dil: SKParaDili) -> OlcuSatirlari {
        guard let o else { return OlcuSatirlari(aralik: "—", hacim: "—", govde: "—") }
        return OlcuSatirlari(aralik: kat(o.aralikBirim, dil: dil), hacim: kat(o.hacimKati, dil: dil), govde: govde(o.govdeYuzdesi, dil: dil),
                             aralikTik: rangeK.map { o.aralikBirim >= $0 } ?? false,
                             hacimTik: volK.map { o.hacimKati > $0 } ?? false,
                             govdeTik: bodyMin.map { o.govdeYuzdesi >= $0 * 100 } ?? false)
    }

    /// Çağrı kartının üç ölçüsü (✓'siz, pilot :672).
    static func cagriOlculeri(_ o: Olcu, dil: SKParaDili) -> OlcuSatirlari {
        OlcuSatirlari(aralik: kat(o.aralikBirim, dil: dil), hacim: kat(o.hacimKati, dil: dil), govde: govde(o.govdeYuzdesi, dil: dil))
    }

    // MARK: Son itkiler (pilot :719-723)

    /// Üç sembolün son itkileri tek listede, en yeni üstte, en çok 3.
    static func sonItkiler(_ satirlar: [[Itki]]) -> [Itki] {
        Array(satirlar.flatMap { $0 }.sorted { $0.mumMs > $1.mumMs }.prefix(3))
    }

    /// Son itki satırının YOL sütun rolü: çağrısız itki soluk (defter «grey = no call»), yol bekleyen soluk.
    static func itkiRolu(_ i: Itki) -> Rol {
        i.cagri && i.yol != nil ? .metin : .soluk
    }

    // MARK: Sayaç (pilot :675-676)

    /// Kalan ÷ dersin `CALL_S`'i (pilot `sec/CALL_S`), saniye yukarı yuvarlı, 0…1; veri yoksa `nil`.
    static func sayacOrani(kalanSn: Double?, cagriSn: Double?) -> Double? {
        guard let k = kalanSn, let c = cagriSn, c > 0, k.isFinite else { return nil }
        return min(1, max(0, k.rounded(.up)) / c)
    }

    // MARK: Çağrı alt satırı (pilot :680-686)

    enum Alt: Equatable {
        /// Karar penceresi açık: «Pick one. Only closes decide; no positions, no fees.»
        case talimat
        /// Seçimsiz doldu: «No choice in time. Not counted.»
        case secimsiz
        /// VOID — sebep sunucunun `sonuc.void`u (`offline` · `nodata` · bilinmeyen → `nil`).
        case void(sebep: String?)
        /// Seçim yapıldı, puan bekleniyor: kayıt bekleniyor.
        case kayit(secim: String)
        /// Seçim yapıldı, puanlanıyor, mum n.
        case puan(secim: String, mum: Int)
        /// KARARSIZ (12 mumda karar yok).
        case kararsiz(secim: String)
        /// Yol yazıldı: seçim · yol · isabet.
        case yol(secim: String, yol: String, isabet: Bool?)
    }

    /// `secim` = `gorunurDurum.yol`; `sonucYol`/`isabet` = `sonuc`; `voidMu` = tur VOID; `voidSebep` = `sonuc.void`.
    static func alt(secim: String?, voidMu: Bool, voidSebep: String?, sonucYol: String?, isabet: Bool?,
                    mumSayisi: Int, kayitBekleniyor: Bool) -> Alt {
        if voidMu { return .void(sebep: voidSebep == "offline" || voidSebep == "nodata" ? voidSebep : nil) }
        guard let s = secim else { return .talimat }
        if s == "YOK" { return .secimsiz }
        if let y = sonucYol {
            return y == "KARARSIZ" ? .kararsiz(secim: s) : .yol(secim: s, yol: y, isabet: isabet)
        }
        return kayitBekleniyor ? .kayit(secim: s) : .puan(secim: s, mum: mumSayisi)
    }

    /// Alt satırın rolü: talimat soluk · İSABET veri · ISKA zarar · öteki soluk (KARARSIZ/VOID yargısız, KARAR 10).
    static func altRolu(_ a: Alt) -> Rol {
        if case .yol(_, _, let isabet) = a, let h = isabet { return h ? .veri : .zarar }
        return .soluk
    }

    // MARK: Dört yol (pilot :344-347, Server `ITKI_YOLLARI` sırası)

    static let yollar = ["DOGRUDAN", "GERI_TEST", "DINLENME", "BASARISIZ"]

    /// Kilitten sonra tuşun rolü (pilot :677-679): seçilen vurgulu · işleyen yol veri (yalnız puan yazılınca) ·
    /// öteki soluk; karar penceresinde hepsi `nil` (varsayılansız, tam renk).
    enum TusRolu: Equatable { case secilebilir, secildi, dogru, secildiVeDogru, soluk }

    static func tusRolu(yol: String, secim: String?, sonucYol: String?) -> TusRolu {
        guard let s = secim else { return .secilebilir }
        let secildi = s == yol, dogru = sonucYol == yol
        if secildi && dogru { return .secildiVeDogru }
        if secildi { return .secildi }
        if dogru { return .dogru }
        return .soluk
    }

    // MARK: Kapanış satırı (pilot `kapTxt` :645-651 · `c-kap` :341, ölçü bloğunun altında, tek satır)

    enum Kap: Equatable {
        /// Seçim yok (karar penceresi dahil): «Closes only · M candles or no score» — puansız hâl kilitten ÖNCE (P09 D7 b).
        case kapanis
        /// VOID — sebep `alt` ile aynı (`offline` · `nodata` · bilinmeyen → `nil`).
        case void(sebep: String?)
        /// Puan bekleniyor, kaçan mumun borsa kaydı yok.
        case kayit
        /// Puan bekleniyor: okunan mum `n` (pilot `after + 1`) / M.
        case okunuyor(mum: Int)
        /// KARARSIZ: «No decision in M candles · no score».
        case kararsiz
        /// Yol yazıldı: karar mumu `j` (sunucunun `sonuc.j`; yoksa «—»).
        case karar(j: Int?)
    }

    /// `secim` = görünür yol (ya da sonucun seçimi); `mumSayisi` = sunucunun okuduğu mum sayısı (pilot `after`).
    /// Okunan mum `mumSayisi + 1`, M ile sınırlı (sunucu M'den fazla okumaz; sınır yalnız çizim güvenliği).
    static func kap(secim: String?, voidMu: Bool, voidSebep: String?, sonucYol: String?, j: Int?,
                    mumSayisi: Int, kayitBekleniyor: Bool, m: Int) -> Kap {
        guard secim != nil else { return .kapanis }
        if voidMu { return .void(sebep: voidSebep == "offline" || voidSebep == "nodata" ? voidSebep : nil) }
        if let y = sonucYol { return y == "KARARSIZ" ? .kararsiz : .karar(j: j) }
        if kayitBekleniyor { return .kayit }
        return .okunuyor(mum: min(max(mumSayisi, 0) + 1, max(m, 1)))
    }

    // MARK: Çağrı satırı (pilot :668-669 · `c-satir`)

    /// Aralık sırası: yukarı itkide alt–üst, aşağı itkide üst–alt (pilot `e.dir>0 ? L–H : H–L`).
    static func aralikSirasi(yon: Int, alt: Double, ust: Double) -> (Double, Double) {
        yon > 0 ? (alt, ust) : (ust, alt)
    }
}

// P16-SAF:SON

extension SKP16Sunum {
    @MainActor
    static func renk(_ r: Rol) -> Color {
        switch r {
        case .soluk: return .rdlSoluk
        case .amber: return .rdlAmber
        case .veri: return .rdlVeri
        case .metin: return .rdlMetin
        case .zarar: return .rdlZarar
        }
    }

    static func olcu(_ o: SKTrainItkiOlcu?) -> Olcu? {
        o.map { Olcu(aralikBirim: $0.aralikBirim, hacimKati: $0.hacimKati, govdeYuzdesi: $0.govdeYuzdesi) }
    }

    static func itki(_ s: SKTrainItkiSatiri) -> Itki {
        Itki(sembol: SKTerminalBeslemeSaati.temizle(s.sembol), mumMs: Double(s.mumMs), yon: s.yon,
             yol: s.yol.flatMap { $0 == .bilinmeyen ? nil : $0.rawValue }, cagri: s.cagri, j: s.j)
    }

    /// Yol kodunun kısa sözü (Server `p16.yolKisa.<yol>`; bilinmeyen «—»). Pilot `PL` (:621) KARARSIZ «UNDECIDED»/«KARARSIZ»
    /// ve seçimsiz «NO CHOICE»/«SEÇİLMEDİ» baytı Server'da ortak rol sözü olarak var (`p09.durum.mixed` · `p03.secilmedi`;
    /// aynı rol aynı söz, I-P16b) — P16'ya ayrı anahtar açılmaz.
    static func yolKisa(_ kod: String?) -> String {
        guard let k = kod.flatMap(SKTrainItkiYolu.init(rawValue:)) else { return "—" }
        switch k {
        case .KARARSIZ: return AppLocale.t("sk.train.p09.durum.mixed", value: "UNDECIDED")
        case .YOK: return AppLocale.t("sk.train.p03.secilmedi", value: "NO CHOICE")
        default:
            guard let a = k.kisaAnahtar else { return "—" }
            return AppLocale.t(a, value: k.rawValue)
        }
    }

    /// Yol kodunun tam sözü (tuş metni, Server `p16.yol.<yol>`).
    static func yolTam(_ kod: String) -> String {
        guard let k = SKTrainItkiYolu(rawValue: kod), let a = k.tamAnahtar else { return "—" }
        return AppLocale.t(a, value: k.rawValue)
    }

    static func sekmeSozu(_ s: Sekme) -> String {
        switch s {
        case .itki(let ok): return AppLocale.t("sk.train.p16.itki", ok)
        case .mum(let sayac): return AppLocale.t("sk.train.p16.mum", sayac)
        case .kayit(let sayac): return AppLocale.t("sk.train.p15.sekme.kayit", sayac)
        case .olcu(let m): return m
        case .yok: return "—"
        }
    }

    /// «You chose X» (pilot `chose`; Server `p15.sectin` ortak söz).
    static func sectin(_ secim: String) -> String {
        AppLocale.t("sk.train.p15.sectin", yolKisa(secim))
    }

    /// `c-kap` sözü — Server `train:p16.kapanisNotu` · `okunuyor` · `kararYok` · `kararMumu` (S-P16-1n); VOID ve kayıt
    /// hâlinde alt satırla aynı söz (pilot `resL(e)[1]` · «Waiting for the exchange record»).
    static func kapSozu(_ k: Kap, m: Int) -> String {
        let dil = AppLocale.paraDili
        let mMetni = SKSayi.sayi(Double(m), hane: 0, dil: dil)
        switch k {
        case .kapanis: return AppLocale.t("sk.train.p16.kapanisNotu", mMetni)
        case .void(let sebep): return altSozu(.void(sebep: sebep), m: m)
        case .kayit: return AppLocale.t("sk.train.p16.kayitBorsa", value: "Waiting for the exchange record")
        case .okunuyor(let n): return AppLocale.t("sk.train.p16.okunuyor", SKSayi.sayi(Double(n), hane: 0, dil: dil), mMetni)
        case .kararsiz: return AppLocale.t("sk.train.p16.kararYok", mMetni)
        case .karar(let j):
            return AppLocale.t("sk.train.p16.kararMumu", j.map { SKSayi.sayi(Double($0), hane: 0, dil: dil) } ?? "—")
        }
    }

    /// `c-satir` — Server `train:p16.cagri.satir`: p1 itki mumunun saati (hh:mm), p2 kapanış, p3–p4 aralık
    /// (`aralikSirasi`; sunucunun `tur.karar.kapanis/alt/ust`ı). Fiyat eksikse «—».
    static func cagriSatiri(itkiMumMs: Int, yon: Int, kapanis: Double?, alt: Double?, ust: Double?) -> String {
        let dil = AppLocale.paraDili
        let px: (Double?) -> String = { $0.map { SKSanalDolar.fiyat($0, dil: dil) } ?? "—" }
        let (a, b): (Double?, Double?) = {
            guard let alt, let ust else { return (alt, ust) }
            let s = aralikSirasi(yon: yon, alt: alt, ust: ust)
            return (s.0, s.1)
        }()
        return AppLocale.t("sk.train.p16.cagri.satir", SKP09Sunum.saat(Double(itkiMumMs)), px(kapanis), px(a), px(b))
    }

    static func altSozu(_ a: Alt, m: Int) -> String {
        let dil = AppLocale.paraDili
        switch a {
        case .talimat: return AppLocale.t("sk.train.p16.secTalimat", value: "Pick one. Only closes decide; no positions, no fees.")
        case .secimsiz: return AppLocale.t("sk.train.p16.secimsiz", value: "No choice in time. Not counted.")
        case .void(let sebep):
            switch sebep {
            case "offline": return AppLocale.t("sk.train.p16.void.offline", value: "VOID")
            case "nodata": return AppLocale.t("sk.train.p16.void.nodata", value: "VOID")
            default: return "VOID"
            }
        case .kayit(let s): return sectin(s) + " · " + AppLocale.t("sk.train.p16.durum.kayit", value: "waiting for record")
        case .puan(let s, let n): return sectin(s) + " · " + AppLocale.t("sk.train.p16.durum.puan", sayac(n, m, dil: dil))
        case .kararsiz(let s): return sectin(s) + " · " + AppLocale.t("sk.train.p16.durum.kararsiz", value: "undecided, no score")
        case .yol(let s, let y, let isabet):
            let h = isabet.map { $0 ? AppLocale.t("sk.train.p10.isabet", value: "HIT") : AppLocale.t("sk.train.p10.iska", value: "MISS") }
            return ([sectin(s), AppLocale.t("sk.train.p16.durum.yol", yolKisa(y)), h].compactMap { $0 }).joined(separator: " · ")
        }
    }
}

// MARK: - Sembol sekmeleri

/// Pilot `.sym-tabs` (P03 ile aynı rol, `SKP03SembolSekmeleri` biçimi): üç eşit sütun; grafiğin sembolü vurgu kenarı.
struct SKP16SembolSekmeleri: View {
    let semboller: [String]
    let kartlar: [SKP16Sunum.Kart]
    let olculer: [String: SKP16Sunum.Olcu]
    let m: Int
    let gosterilen: String?
    let sec: (String) -> Void

    var body: some View {
        let dil = AppLocale.paraDili
        HStack(spacing: normalizeWidth(6)) {
            ForEach(semboller, id: \.self) { s in
                let sekme = SKP16Sunum.sekme(sembol: s, kartlar: kartlar, buMum: olculer[s], m: m, dil: dil)
                let on = s == gosterilen
                // his:[YOK] — sekme yalnız grafiğin sembolünü değiştirir (pilot sessiz).
                Button { sec(s) } label: {
                    VStack(spacing: normalizeHeight(2)) {
                        Text(verbatim: SKP16Sunum.kisa(s))
                            .rdlYazi(.etiket)
                            .foregroundStyle(Color.rdlSoluk)
                            .skTekSatir()
                        Text(verbatim: SKP16Sunum.sekmeSozu(sekme))
                            .rdlYazi(.satir)
                            .monospacedDigit()
                            .foregroundStyle(SKP16Sunum.renk(SKP16Sunum.sekmeRolu(sekme)))
                            .skTekSatir()
                    }
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .padding(.horizontal, normalizeWidth(4))
                    .overlay(RoundedRectangle(cornerRadius: normalize(6)).stroke(on ? Color.rdlVurgu : Color.rdlCizgi, lineWidth: 1))
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
    }
}

// MARK: - Üçlü (pilot :124-128)

/// RANGE UNIT (veri) · PRICE · AVG VOLUME (veri), büyük değer — sunucunun `p16Izleme` satırından; yoksa «—».
struct SKP16Uclusu: View {
    let satir: SKTrainP16IzlemeSatiri?

    var body: some View {
        let dil = AppLocale.paraDili
        HStack(alignment: .top, spacing: normalizeWidth(6)) {
            kolon(AppLocale.t("sk.train.p16.aralikBirim", value: "RANGE UNIT"), satir.map { SKSayi.fark($0.aralikBirim, referans: $0.fiyat, dil: dil) }, .rdlVeri)
            kolon(AppLocale.t("sk.train.p15.fiyat", value: "PRICE"), satir.map { SKSanalDolar.fiyat($0.fiyat, dil: dil) }, .rdlMetin)
            kolon(AppLocale.t("sk.train.p16.ortHacim", value: "AVG VOLUME"), satir.map { SKSayi.sayi($0.ortHacim, hane: 0...2, dil: dil) }, .rdlVeri)
        }
    }

    private func kolon(_ etiket: String, _ deger: String?, _ renk: Color) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(2)) {
            Text(verbatim: etiket)
                .rdlYazi(.etiket)
                .foregroundStyle(Color.rdlSoluk)
                .skTekSatir()
            Text(verbatim: deger ?? "—")
                .rdlYazi(.buyukDeger)
                .monospacedDigit()
                .foregroundStyle(deger == nil ? Color.rdlSoluk : renk)
                .skTekSatir()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Bu mum kartının gövdesi (pilot :131-142)

struct SKP16BuMumGovdesi: View {
    let olcu: SKP16Sunum.Olcu?
    let sabitler: [String: SKTrainDersSabitiDTO]
    let sonItkiler: [SKP16Sunum.Itki]
    let m: Int

    var body: some View {
        let dil = AppLocale.paraDili
        let s = SKP16Sunum.olcuSatirlari(olcu, rangeK: sabitler["RANGE_K"]?.deger.sayi, volK: sabitler["VOL_K"]?.deger.sayi,
                                         bodyMin: sabitler["BODY_MIN"]?.deger.sayi, dil: dil)
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p16.sart.aralik", value: "RANGE · ≥ 1.5 UNITS"), deger: s.aralik) { tik(s.aralikTik) }
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p16.sart.hacim", value: "VOLUME · ABOVE AVG"), deger: s.hacim) { tik(s.hacimTik) }
            SKKotasyonSatiri(etiket: AppLocale.t("sk.train.p16.sart.govde", value: "BODY · ≥ 70%"), deger: s.govde) { tik(s.govdeTik) }
            Text(AppLocale.t("sk.train.p16.olcuNotu", value: "Measured on the forming candle; the call opens only if all three hold at the close."))
                .rdlYazi(.satirMetni)
                .foregroundStyle(Color.rdlSoluk)
                .fixedSize(horizontal: false, vertical: true)
            SKP16SonItkiler(itkiler: sonItkiler)
        }
    }

    /// Şart tuttu → veri `checkmark` (pilot «✓»; RDL glif kuralı SF Symbol ister).
    @ViewBuilder
    private func tik(_ tuttu: Bool) -> some View {
        if tuttu {
            Image(systemName: "checkmark")
                .font(.caption.weight(.bold))
                .foregroundStyle(Color.rdlVeri)
                .accessibilityHidden(true)
        }
    }
}

/// Pilot `.defter.d3` (:719-723): SON İTKİLER · YOL — «hh:mm BTC ↑» · yol kısa sözü. Sunucunun satırı yolu belirleyen
/// mumu (j) taşımaz → MUM sütunu çizilmez (uydurma sayı yok). Çağrısız ya da yolu bekleyen itki soluk.
struct SKP16SonItkiler: View {
    let itkiler: [SKP16Sunum.Itki]

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
            HStack(spacing: normalizeWidth(8)) {
                Text(AppLocale.t("sk.train.p16.sonItkiler", value: "LAST IMPULSES"))
                    .rdlYazi(.etiket)
                    .foregroundStyle(Color.rdlSoluk)
                    .skTekSatir()
                Spacer(minLength: 0)
                Text(AppLocale.t("sk.train.p16.tablo.yol", value: "PATH"))
                    .rdlYazi(.etiket)
                    .foregroundStyle(Color.rdlSoluk)
                    .skTekSatir()
                // S-P16-3 (pilot :725): karar mumu sütunu.
                Text(AppLocale.t("sk.train.p16.tablo.mum", value: "CANDLE"))
                    .rdlYazi(.etiket)
                    .foregroundStyle(Color.rdlSoluk)
                    .skTekSatir()
                    .frame(width: normalizeWidth(56), alignment: .trailing)
            }
            if itkiler.isEmpty {
                Text(AppLocale.t("sk.train.p16.itkiYok", value: "Three days, no qualifying candle."))
                    .rdlYazi(.etiket)
                    .foregroundStyle(Color.rdlSoluk)
                    .skTekSatir()
            }
            ForEach(itkiler, id: \.mumMs) { i in
                HStack(spacing: normalizeWidth(8)) {
                    Text(verbatim: SKP09Sunum.saat(i.mumMs) + " " + SKP16Sunum.kisa(i.sembol) + " " + SKP16Sunum.ok(i.yon))
                        .rdlYazi(.satir)
                        .monospacedDigit()
                        .foregroundStyle(Color.rdlMetin)
                        .skTekSatir()
                    Spacer(minLength: 0)
                    Text(verbatim: SKP16Sunum.yolKisa(i.yol))
                        .rdlYazi(.satir)
                        .foregroundStyle(SKP16Sunum.renk(SKP16Sunum.itkiRolu(i)))
                        .skTekSatir()
                    Text(verbatim: SKP16Sunum.mumHucresi(i, dil: AppLocale.paraDili))
                        .rdlYazi(.satir)
                        .monospacedDigit()
                        .foregroundStyle(Color.rdlSoluk)
                        .skTekSatir()
                        .frame(width: normalizeWidth(56), alignment: .trailing)
                }
            }
        }
    }
}
