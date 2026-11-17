//
//  SKPiyasaParcalari.swift
//  CryptoHighway · Satoshi's Keyboard · M3 · Manipulation + Token Launch ortak parçaları (I4-B)
//
//  İki ekranın paylaştığı küçük yüzey öğeleri: ekran hâli ve tek satırı,
//  seçim çipi, birincil/ikincil tuş, durum rozeti, token glifi, etiket–değer
//  satırı, dürüst hata satırı. Kart = `SKYuzeyKarti`, metin rolleri `RDLYazi`;
//  burada yeni rol, yeni malzeme doğmaz.
//

import SwiftUI

/// M3 piyasa ekranlarının dil kısayolu — `sk.m3.piyasa.*` (EN + TR).
enum SKPiyasaMetin {
    static func t(_ anahtar: String, _ varsayilan: String) -> String {
        AppLocale.t(anahtar, value: varsayilan)
    }
}

// MARK: - Ekran hâli

/// Sunucunun söylediği hâl. Üçüncü hâl (veri var) bir satır değil ekranın kendisidir.
enum SKPiyasaDurumu: Equatable {
    case yukleniyor
    /// Adres · ağ yok. Yerel oturum yoksa `.hesap` (KARAR 93, Blok 240).
    case offline
    /// 404: bayrak kapalı.
    case kapali
    /// 401 · 409 `ACCOUNT_REQUIRED` · 403 `ACCOUNT_LINK_REQUIRED`: sunucu cevap
    /// verdi, önce hesap bağlanmalı (Blok 210) — OFFLINE de kapalı da değil.
    case hesap
    /// Tanınmayan 4xx: sunucu cevap verdi, isteği kabul etmedi (KARAR 97) — satır `SKM3KokDurumu.istekReddi`.
    case istekReddi
    /// 429: sunucu sınırladı, istek işlenmedi — satır `SKM3KokDurumu.sinirli` (kapılı).
    case sinirli
    /// 200, kayıt yok.
    case bos
    case hazir

    var satir: String? {
        switch self {
        case .yukleniyor: return SKPiyasaMetin.t("sk.m3.piyasa.durum.yukleniyor", "READING THE SERVER…")
        case .offline: return AppLocale.t("sk.m3.durum.offline", value: "OFFLINE · NOT CONNECTED")
        case .kapali: return AppLocale.t("sk.m3.durum.kapali", value: "NOT OPEN ON THIS SERVER")
        case .hesap: return SKM3KokDurumu.hesap.metin
        case .istekReddi: return SKM3KokDurumu.istekReddi.metin
        case .sinirli: return SKM3KokDurumu.sinirli.metin
        case .bos: return AppLocale.t("sk.m3.durum.bos", value: "EMPTY · NO ENTRIES YET")
        case .hazir: return nil
        }
    }

    static func hatadan(_ e: Error) -> SKPiyasaDurumu {
        switch SKPiyasaHatasi.sinifla(e) {
        case .modulKapali: return .kapali
        case .hesapGerekli: return .hesap
        case .istekReddi: return .istekReddi
        case .sinirli: return .sinirli
        default: return .offline
        }
    }
}

// MARK: - Seçim çipi

/// Teminat · alım tutarı · dev buy · vesting çipleri. Seçili = vurgu zemini + kenar. `siradaki` (X200, P18): seçili olmayan
/// çip vurgu kenarı + üst kenarın üstünde ortalı rozet (NEXT / SIRADAKİ) taşır — yerleşim değişmez, çipler hizalı kalır;
/// rozetin yeri çağıranın üst boşluğundadır (P18 çip sırası `padding(.top)`).
struct SKSecimCipi: View {
    let metin: String
    let secili: Bool
    var siradaki: String? = nil
    /// X224 (P18, pilot `:115-117`): çipin altında ikinci satır (coinin oluşan pencere farkı ya da CALL); yoksa tek satır.
    var altSatir: String? = nil
    let sec: () -> Void

    var body: some View {
        let kose = RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi))
        Button {
            SFXManager.shared.haptic(.light)
            sec()
        } label: {
            VStack(spacing: normalizeHeight(2)) {
                Text(verbatim: metin)
                    .rdlYazi(.dugme)
                    .monospacedDigit()
                    .skTekSatir()
                    .foregroundStyle(secili ? Color.rdlVurgu : Color.rdlMetin)
                if let altSatir {
                    Text(verbatim: altSatir)
                        .rdlYazi(.satirMetni)
                        .monospacedDigit()
                        .skTekSatir()
                        .foregroundStyle(altSatir == "—" ? Color.rdlSoluk : Color.rdlMetin)
                }
            }
                .rdlTusIcBoslugu(.dugme, 8)
                .frame(maxWidth: .infinity, minHeight: 44)
                .background(secili ? Color.rdlVurgu.opacity(0.15) : Color.rdlGirdi, in: kose)
                .overlay(kose.stroke(secili || siradaki != nil ? Color.rdlVurgu : Color.rdlCizgi, lineWidth: secili ? 2 : siradaki != nil ? 1.5 : 1))
                .overlay(alignment: .top) {
                    if let siradaki {
                        SKRozet(metin: siradaki, renk: .rdlVurgu, bicim: .dolgu)
                            // Rozet çipin üst kenarına oturur, çoğu çipin DIŞINDA: coin adını örtmez (X200 kare 1–2; alignmentGuide
                            // overlay'de uygulanmadı, kare 2 ölçüsü → offset).
                            .offset(y: -normalizeHeight(12))
                    }
                }
                .contentShape(kose)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(secili ? .isSelected : [])
        .accessibilityValue([siradaki, altSatir].compactMap { $0 }.joined(separator: ", "))
    }
}

// MARK: - Tuşlar

// TUS-HALI-SAF:BAS
/// Birincil ve ikincil tuşun ÜÇ hâli — tek tablo (K4 bulgu 1, 2026-11-06, rol kuralı: aynı roldeki her tuş).
/// Bulgu: meşgul tuş kapalı tuşla aynı %45 soluklukta çiziliyordu; P10 «KİLİTLENİYOR…» koyu yazı soluk zeminde
/// okunmuyordu (kare `karne/p10-k4/*-kilitleniyor.png`). Meşgul artık soluk DEĞİL: tam opaklık, KESİK çerçeve
/// (birincilde dolu zemin bırakılır, yazı vurgu rengine geçer) → okunur ve basılabilir tuştan ayrılır. Çark yok
/// (`tek_yukleme_dili_guard`: belirsiz spinner sayısı artamaz). Sebep satırı yalnız KAPALI hâlde (meşgulken sebep yok).
/// Meşgul tuş `.disabled` DEĞİLDİR: dokunma `allowsHitTesting` ile, VoiceOver etkinleştirmesi basış içindeki hâl
/// denetimiyle kesilir.
/// K29 (2026-11-06, aynı tablo): KAPALI tuşun adı da okunmuyordu — %45 soluk + plain stilin devre dışı etiketi ayrıca
/// karartması (vitrin 2. sıra, birincilde koyu yazı koyu zeminde). Kapalı artık soluklaştırılmaz: dolgu yok, yazı ve düz
/// çerçeve SOLUK rolünde (`rdlSoluk`, her palette ≥ 4,5:1, `sk_p10_375_guard` C) → okunur, açık tuştan (dolu/renkli) ve
/// meşgulden (kesik vurgu) ayrılır. Stil `SKTusStili`: etiketi olduğu gibi çizer, devre dışıyken kendiliğinden karartmaz.
enum SKTusHali: Equatable {
    case acik, kapali, mesgul

    init(acik: Bool, yukleniyor: Bool) {
        self = yukleniyor ? .mesgul : (acik ? .acik : .kapali)
    }

    static let mesgulCizgisi = StrokeStyle(lineWidth: 1, dash: [4, 3])
    static let kapaliCizgisi = StrokeStyle(lineWidth: 1)
}

/// Tuş stili: etiketi olduğu gibi çizer (plain ile aynı kare), basılıyken %75. Plain'den tek farkı: `.disabled`
/// etiketi kendiliğinden KARARTMAZ — kapalı/meşgul görünüşü yalnız `SKTusHali` tablosundan gelir (K29).
struct SKTusStili: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.opacity(configuration.isPressed ? 0.75 : 1)
    }
}
// TUS-HALI-SAF:SON

/// Ekranın TEK birincil eylemi: dolu vurgu, tam genişlik (`birincil_eylem_guard`).
/// Kapalıysa NEDEN kapalı olduğu altında tek satır yazar (`olu_tap_guard`).
struct SKPiyasaBirincilTus: View {
    let metin: String
    var acik: Bool = true
    /// `acik == false` iken oyuncuya söylenen sebep; kapı sessiz kalmaz.
    var sebep: String? = nil
    var yukleniyor: Bool = false
    let bas: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
        Button {
            // Meşgul tuş `disabled` DEĞİL (plain stil devre dışı yazıyı karartır); basış burada ve dokunmada kesilir.
            guard SKTusHali(acik: acik, yukleniyor: yukleniyor) == .acik else { return }
            SFXManager.shared.haptic(.medium)
            SKSesCalar.ortak.cal(.click)
            bas()
        } label: {
            let hal = SKTusHali(acik: acik, yukleniyor: yukleniyor)
            let kose = RoundedRectangle(cornerRadius: normalize(RDLOlcu.dugmeKosesi))
            Text(verbatim: metin)
                .rdlYazi(.dugme)
                .skTekSatir()
                .foregroundStyle(hal == .acik ? Color.rdlVurguUstu : (hal == .mesgul ? Color.rdlVurgu : Color.rdlSoluk))
                .rdlTusIcBoslugu(.dugme, 16)
                .frame(maxWidth: .infinity, minHeight: 44)
                .background(hal == .acik ? Color.rdlVurgu : Color.clear, in: kose)
                .overlay {
                    if hal == .mesgul { kose.stroke(Color.rdlVurgu, style: SKTusHali.mesgulCizgisi) }
                    if hal == .kapali { kose.stroke(Color.rdlSoluk, style: SKTusHali.kapaliCizgisi) }
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(SKTusStili())
        .disabled(SKTusHali(acik: acik, yukleniyor: yukleniyor) == .kapali)
        .allowsHitTesting(SKTusHali(acik: acik, yukleniyor: yukleniyor) == .acik)
        if SKTusHali(acik: acik, yukleniyor: yukleniyor) == .kapali, let sebep {
            // Rol kuralı (orkestra KARAR 2026-11-06, I-P14a): kilit sebebi bir CÜMLEDİR, etiket değil — pilotun `msg`
            // satırı gibi `.satirMetni` (sarılan rol, `metin_sigma` §0.3 kapsam dışı) ve en çok 2 satır; metin pilot baytı
            // kalır (KARAR 10 kısaltmaz). `.etiket` + tek satır + harf aralığı uzun sebebi «…» ile kesiyordu (P14 EN).
            Text(verbatim: sebep)
                .rdlYazi(.satirMetni)
                .foregroundStyle(Color.rdlSoluk)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
        }
        }
    }
}

/// İkincil eylem: kenarlık, saydam zemin. `renk` rolü (kapatma/satış zarar rengi).
struct SKPiyasaIkincilTus: View {
    let metin: String
    var renk: Color = .rdlVurgu
    var acik: Bool = true
    /// `acik == false` iken oyuncuya söylenen sebep.
    var sebep: String? = nil
    var yukleniyor: Bool = false
    let bas: () -> Void

    var body: some View {
        let kose = RoundedRectangle(cornerRadius: normalize(RDLOlcu.dugmeKosesi))
        VStack(alignment: .leading, spacing: normalizeHeight(4)) {
        Button {
            guard SKTusHali(acik: acik, yukleniyor: yukleniyor) == .acik else { return }
            SFXManager.shared.haptic(.light)
            bas()
        } label: {
            let hal = SKTusHali(acik: acik, yukleniyor: yukleniyor)
            Text(verbatim: metin)
                .rdlYazi(.dugme)
                .skTekSatir()
                .foregroundStyle(hal == .kapali ? Color.rdlSoluk : renk)
                .rdlTusIcBoslugu(.dugme, 12)
                .frame(maxWidth: .infinity, minHeight: 44)
                .overlay(kose.stroke(hal == .kapali ? Color.rdlSoluk : renk.opacity(0.8),
                                     style: hal == .mesgul ? SKTusHali.mesgulCizgisi : SKTusHali.kapaliCizgisi))
                .contentShape(kose)
        }
        .buttonStyle(SKTusStili())
        .disabled(SKTusHali(acik: acik, yukleniyor: yukleniyor) == .kapali)
        .allowsHitTesting(SKTusHali(acik: acik, yukleniyor: yukleniyor) == .acik)
        if SKTusHali(acik: acik, yukleniyor: yukleniyor) == .kapali, let sebep {
            // Rol kuralı (orkestra KARAR 2026-11-06, I-P14a): kilit sebebi bir CÜMLEDİR, etiket değil — pilotun `msg`
            // satırı gibi `.satirMetni` (sarılan rol, `metin_sigma` §0.3 kapsam dışı) ve en çok 2 satır; metin pilot baytı
            // kalır (KARAR 10 kısaltmaz). `.etiket` + tek satır + harf aralığı uzun sebebi «…» ile kesiyordu (P14 EN).
            Text(verbatim: sebep)
                .rdlYazi(.satirMetni)
                .foregroundStyle(Color.rdlSoluk)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
        }
        }
    }
}

// MARK: - Rozet · glif

/// Token durumu → rozet (prototip `STATUS`): NEW · PUMPING · DUMPING ·
/// ON THE CURVE · GRADUATED · RUGGED · EXPIRED.
enum SKTokenDurum {
    /// Token durumu → rozet (prototip `STATUS`): NEW · PUMPING · DUMPING ·
    /// ON THE CURVE · GRADUATED · RUGGED · EXPIRED. Kart başlığına da girer.
    static func rozet(_ durum: String) -> SKRozet {
        switch durum {
        case "new": return SKRozet(metin: SKPiyasaMetin.t("sk.m3.piyasa.durum.new", "NEW"), renk: .rdlAmber)
        case "pumping": return SKRozet(metin: SKPiyasaMetin.t("sk.m3.piyasa.durum.pumping", "PUMPING"), renk: .rdlAmber, bicim: .dolgu, murekkep: .rdlZemin)
        case "dumping": return SKRozet(metin: SKPiyasaMetin.t("sk.m3.piyasa.durum.dumping", "DUMPING"), renk: .rdlZarar)
        case "graduated": return SKRozet(metin: SKPiyasaMetin.t("sk.m3.piyasa.durum.graduated", "GRADUATED"), renk: .rdlVeri, bicim: .dolgu, murekkep: .rdlZemin)
        case "rugged": return SKRozet(metin: SKPiyasaMetin.t("sk.m3.piyasa.durum.rugged", "RUGGED"), renk: .rdlZarar, bicim: .dolgu, murekkep: .rdlZemin)
        case "expired": return SKRozet(metin: SKPiyasaMetin.t("sk.m3.piyasa.durum.expired", "EXPIRED"), renk: .rdlSoluk)
        default: return SKRozet(metin: SKPiyasaMetin.t("sk.m3.piyasa.durum.bonding", "ON THE CURVE"), renk: .rdlSoluk)
        }
    }
}

struct SKTokenDurumRozeti: View {
    let durum: String
    var body: some View { SKTokenDurum.rozet(durum) }
}

/// Prototip `TokenGlyph`: ticker'ın ilk iki harfi, üç renkten biri (`glyph % 3`).
struct SKTokenGlifi: View {
    let ticker: String
    let glyph: Int
    var buyuk: Bool = false

    private var renk: Color {
        switch ((glyph % 3) + 3) % 3 {
        case 0: return .rdlAmber
        case 1: return .rdlVeri
        default: return .rdlZarar
        }
    }

    var body: some View {
        let boy = normalize(buyuk ? 48 : 36)
        let kose = RoundedRectangle(cornerRadius: normalize(RDLOlcu.cipKosesi))
        Text(verbatim: String(ticker.prefix(2)))
            .rdlYazi(buyuk ? .kartBasligi : .rozet)
            .foregroundStyle(renk)
            .frame(width: boy, height: boy)
            .background(Color.rdlGirdi, in: kose)
            .overlay(kose.stroke(renk, lineWidth: 2))
            .accessibilityHidden(true)
    }
}

// MARK: - Satırlar

/// Etiket solda soluk, değer sağda — prototipin `<dl>` çifti.
struct SKPiyasaSatiri: View {
    let etiket: String
    let deger: String
    var renk: Color = .rdlMetin
    var bilgi: String? = nil

    var body: some View {
        HStack(spacing: normalizeWidth(6)) {
            Text(verbatim: etiket)
                .rdlYazi(.satirMetni)
                .foregroundStyle(Color.rdlSoluk)
                .skTekSatir()
            if let bilgi {
                SKBilgiDugmesi(kimlik: bilgi)
            }
            Spacer(minLength: normalizeWidth(8))
            Text(verbatim: deger)
                .rdlYazi(.satirMetni)
                .monospacedDigit()
                .foregroundStyle(renk)
                .skTekSatir()
        }
    }
}

/// Sunucunun tek satır dürüst hatası (409 sözlüğü). Kalıcı değil: sonraki
/// başarılı eylem siler.
struct SKPiyasaHataSatiri: View {
    let metin: String?

    var body: some View {
        if let metin {
            Text(verbatim: metin)
                .rdlYazi(.satirMetni)
                .foregroundStyle(Color.rdlKor)
                .skTekSatir()
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityLabel(metin)
        }
    }
}

/// Kâr/zarar rengi yuvarlanmış değerden okunur (`SKStrikeBicim` kuralı).
func skPiyasaRengi(_ n: Double) -> Color {
    let y = SKStrikeBicim.yuvarla(n, basamak: 2)
    return y > 0 ? .rdlVeri : (y < 0 ? .rdlZarar : .rdlSoluk)
}

/// İşaretli $ PnL rengi — metnin yuvarlanmış yönünden (`SKSanalDolar.yon`,
/// TF 2009 K3): kâr yeşil, zarar kırmızı, cent'e yuvarlanınca sıfır nötr.
func skParaYonRengi(_ usd: Double) -> Color {
    skYonRengi(SKSanalDolar.yon(usd))
}

/// Yüzde PnL rengi — `SKSanalDolar.yuzde`nin bastığı iki haneli değerin yönünden.
func skYuzdeYonRengi(_ pct: Double) -> Color {
    skYonRengi(SKSanalDolar.yuzdeYonu(pct))
}

/// X364 — kâr/zarar renginin TEK kuralı: yön ekranda basılan (yuvarlanmış) değerden gelir (`SKSanalDolar.yon` ·
/// `yuzdeYonu` · `P1XSymbol.yon`); +1 kâr, −1 zarar, 0 (yuvarlanınca sıfır, «$0,00» · «%0,00») NÖTR. Yüzeyin kendi
/// kâr / zarar belirteci korunur (eski kartlar `brandGreen` / `brandRed`); yalnız sıfır nötr belirtece düşer.
func skYonRengi(_ yon: Int, kar: Color = .rdlVeri, zarar: Color = .rdlZarar, notr: Color = .rdlSoluk) -> Color {
    yon > 0 ? kar : (yon < 0 ? zarar : notr)
}

/// X364 — hazır işaretli yüzde METNİNİN yönü (`SKSayi.yuzde` biçimi: «+%0,30» · «-%1,20» · sıfırda işaretsiz «%0,00»;
/// bilinmeyen «—»). Metni çağıranın elinden alan yüzeyler (24 sa değişim çipi) rengi aynı metinden okur.
func skMetinYonu(_ metin: String) -> Int {
    metin.hasPrefix("-") ? -1 : (metin.hasPrefix("+") ? 1 : 0)
}

/// X381 · Onay 292 Kalem 1 — yalnız eksiyi taşıyan basılan tutar METNİNİN yönü (`SKSayi.fark` · kısa tutar: «$0,50» ·
/// «-$1,2K» · «$0,00»): gövdede 1–9 rakamı yoksa 0 (sıfır görünen değer işaretsiz + nötr), «-» önde −1, yoksa +1.
func skGovdeYonu(_ metin: String) -> Int {
    guard metin.contains(where: { ("1"..."9").contains($0) }) else { return 0 }
    return metin.hasPrefix("-") ? -1 : 1
}

func skPiyasaOranRengi(_ oran: Double) -> Color {
    let y = SKStrikeBicim.yuvarla(oran * 100, basamak: 1)
    return y > 0 ? .rdlVeri : (y < 0 ? .rdlZarar : .rdlSoluk)
}
