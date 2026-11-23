//
//  SKIkiKatman.swift
//  CryptoHighway · Satoshi's Keyboard · iki katman kuralı (M1-B3)
//
//  ═══ KURAL (plan §0.3 · CryptoTerminal yerleşim B) ════════════════════════
//  *"Yüzey: değer, etiket, aksiyon, tek satır durum. Açıklama: ait olduğu
//   öğenin ⓘ sheet'inde. ⓘ cümlenin yerinde kalır."*
//
//  ═══ NİYE BİLEŞEN, NİYE ÜSLUP DEĞİL ═══════════════════════════════════════
//  Bir üslup kuralı her ekranda yeniden hatırlanmak zorundadır ve bir gün
//  hatırlanmaz. Bir BİLEŞEN kuralı yapısal yapar: `SKYuzeyEtiketi`nin
//  açıklama yazacak bir yuvası YOKTUR — açıklamayı ekrana koymanın yolu
//  kapalıdır, unutulacak bir şey kalmaz.
//
//  ═══ TEK SATIR SÖZLEŞMESİ ════════════════════════════════════════════════
//  `lineLimit(1)` + `minimumScaleFactor(0.76)`. İki sayı da karardır:
//   · Bir etiket KIRILMAZ — iki satıra düşen bir etiket yanındaki değerin
//     hizasını bozar ve kart yüksekliğini oynatır (M0'da ölçüldü).
//   · 0,76 tabanı TR için: TR dizeleri EN'in ~1,3 katına çıkabiliyor
//     (`kisa_yuva_tasma_guard`ın kendi ölçümü) ve 1/1,3 ≈ 0,77. Altına
//     inen bir taban okunaksızlığı gizlemek olurdu; üstü kırpardı.
//
//  ⚠ BU DOSYA `Text`E DEĞİL, ROLE BAĞLIDIR. Rol tablosu §0.3'tedir ve
//    `RDLYaziRolu` onu taşır; buradaki bileşenler yalnız o rolleri ÇAĞIRIR.
//    Punto burada yazılı olsaydı rol tablosunun ikinci bir kopyası doğardı.
//

import SwiftUI

// MARK: - Tek satır sözleşmesi

extension View {
    /// Tek satır sözleşmesi. Kırılmaması KARAR olan her yazı bundan geçer:
    /// etiket · değer · başlık · rozet · satır durumu.
    @ViewBuilder
    func skTekSatir() -> some View {
        #if DEBUG
        // K4 375 pt ölçümü (`SKP10GenislikOlcumu`): yalnız ölçüm çizimi süresince açık, oyuncu yolu bu dalı görmez.
        if SKTekSatirOlcumu.acik {
            SKTekSatirOlcer(icerik: self.lineLimit(1).minimumScaleFactor(SKMetinSozlesmesi.asgariOlcek), ham: self)
        } else {
            self.lineLimit(1).minimumScaleFactor(SKMetinSozlesmesi.asgariOlcek)
        }
        #else
        self.lineLimit(1).minimumScaleFactor(SKMetinSozlesmesi.asgariOlcek)
        #endif
    }

    // SK-SATIR-SARAR:BAS
    /// CÜMLE sözleşmesi (#443, TF 2017 son tarama 7 · 409c11ef AX1): uzunluğu sunucudan gelen CÜMLE (ders başlığı,
    /// vaat, kural listesi satırı) tek satır sözleşmesinden GEÇMEZ. `skTekSatir` sığmayan cümleyi 0,76'ya küçültüp
    /// «…» ile kesiyordu ve aynı listede kısa satırlar tam boyda, uzunlar küçük çiziliyordu (iki görünür punto, tek rol).
    /// Burada cümle SARAR (sözcük arasından), hiç küçülmez: listedeki her satır rolünün tam puntosunda. L'de sığan
    /// cümle tek satırda kalır (görünüm aynı). Satır sınırı ve ölçek tabanı YOK — `x443_ax1_train_guard` bekler.
    func skSatirSarar() -> some View {
        self.multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// #453: iki hâlli yazı (defter satırı, `SKDefterIkiYan`): `dogalEn` → tek satır DOĞAL eninde (yatay da sabit; yan
    /// yana dizilişin ölçüsü), değilse sarar. İki hâlde de satır sınırı / ölçek tabanı / kesme YOK; tek zincir, dal yok
    /// (hâl dönünce alt ağaç kimliği korunur, `kabuk_kimlik_guard` Y1).
    func skSatirSarar(dogalEn: Bool) -> some View {
        self.multilineTextAlignment(.leading)
            .fixedSize(horizontal: dogalEn, vertical: true)
    }
    // SK-SATIR-SARAR:SON
}

// SK-OKUMA-BIRIMI:BAS
/// #445 / #446 (TF 2017 son tarama 8, cbad2db5 AX1): tek OKUMA BİRİMİ olan söz («PENCERE 18:00 · ETH», «BTC · 15DK»,
/// «TUR 1 / 5») sözcük arasından bölünmez — coin zamanından, aralık coininden ayrılırsa okuyan «· ETH»yi hükmün devamı
/// sanır. Boşluklar bölünmez boşluk (U+00A0) olur; satır yalnız birimlerin ARASINDAN sarar. Kesme / küçültme yok.
enum SKOkumaBirimi {
    static let bolunmez: Character = "\u{00A0}"
    static func bir(_ s: String) -> String { s.replacingOccurrences(of: " ", with: String(bolunmez)) }
}
// SK-OKUMA-BIRIMI:SON

#if DEBUG
// SK-TEK-SATIR-OLCUM:BAS
/// K4 375 pt ölçümü (orkestra KARAR 2026-11-06: XCTest + ImageRenderer, canlı hesap yok). Ölçüm kipinde her
/// `skTekSatir` yazısı üç genişlik bırakır: YUVA (yerleşimin ona verdiği), DOĞAL (`fixedSize`, kısıtsız) ve HARFSİZ
/// (doğal, harf aralığı 0). Gereken ölçek `SKTekSatirOlcegi.gereken`: ≥ 1 TAM · ≥ `asgariOlcek` ÖLÇEKLİ (sözleşme
/// küçültür, kesmez) · altı KESİK (… ile kesilir). Sarılan cümleler (`skTekSatir` taşımayan) bu ölçüme girmez.
///
/// HÜKMÜ ÇİZİM VERİR: hesap iOS'ta ~%1 kötümser (sim, 11-06: 0,76 tabanında çizim 327,4 pt'de keserken hesap 330,6
/// der — glifler fiilen ~0,749'a iner). `cizimAdayi` altındaki her yazı `bitir()`de kendi yuvasında YENİDEN çizilir
/// (`SKTekSatirKalibrasyonu.cizimKesik`: sondan ve baştan kesme kipi aynı çizimi veriyorsa kesilmemiştir); KESİK/ÖLÇEKLİ
/// ayrımı o çizimden gelir, hesap yalnız adayı seçer ve sayıyı açıklar.
@MainActor
enum SKTekSatirOlcumu {
    static var acik = false
    private(set) static var kayitlar: [Kayit] = []
    /// Hesabı bunun altında kalan yazı çizimle sınanır: SIĞMAK İÇİN KÜÇÜLMESİ GEREKEN HER YAZI (1,0). Hesap iOS'ta ~%1
    /// kötümser, rolü yazının dışında duran yazıda (harf aralığı ataya ait, harfsiz ölçülemez) iyimser olabilir;
    /// hükmü her ikisinde de çizim verir (iniş denetimi N2). Tam sığan yazı (yuva ≥ doğal − son aralık) çizilmez.
    static let cizimAdayi = 1.0
    /// Her kaydın yazısı (aynı `hassas` → aynı yazı aynı yuvada), `bitir()`de yeniden çizmek için.
    private static var ornekler: [[Int]: (Text.TruncationMode) -> AnyView] = [:]

    /// Gösterim genişlikleri YARIM PUNTO tamsayı; hesap 0,01 pt'lik `hassas` değerlerle (yarım punto yuvarlaması
    /// eşikteki yazıda ±0,75 pt oynatıyordu: P10 kilitKapali mini EN 0,757 «kesik», kare tam sığıyor).
    struct Kayit: Hashable {
        let dogal: Int
        let yuva: Int
        /// Harf aralığı 0 iken doğal genişlik (`dogal - harfsiz` = toplam harf aralığı).
        let harfsiz: Int
        /// Harf BAŞINA aralık (`rdlYazi` bildirir): son harften sonraki aralık sığmak zorunda değil.
        let harfAraligi: Int
        /// (doğal, yuva, harfsiz, harf başı aralık) — santipunto tamsayı.
        let hassas: [Int]
        /// Çizimin hükmü (`nil` = aday değildi, çizilmedi): `true` kesik · `false` sığdı.
        var cizim: Bool? = nil
        /// Aday çizilemedi (ImageRenderer resim vermedi): hüküm yok → KESİK sayılır, yeşil sayılmaz (iniş denetimi N1).
        var olculemedi = false
        /// Hesabın gereken ölçeği, 1'de tavan.
        var hesap: Double {
            let h = hassas.map { Double($0) }
            return SKTekSatirOlcegi.gereken(dogal: h[0], yuva: h[1], harfsiz: h[2], sonAralik: h[3])
        }
        /// Sınıflanan ölçek: çizim varsa KESİK/ÖLÇEKLİ ayrımını o verir (hesap eşiğin yanlış yanındaysa eşiğe çekilir).
        var olcek: Double {
            let taban = Double(SKMetinSozlesmesi.asgariOlcek)
            switch cizim {
            case .some(true): return min(hesap, taban - 0.001)
            case .some(false): return max(hesap, taban)
            case .none: return hesap
            }
        }
        /// Makine satırı parçası: `doğal/yuva/harfsiz/harfAralığı` (yarım punto); çizilemeyen yazıda `/olculemedi`.
        var ayrinti: String { "\(dogal)/\(yuva)/\(harfsiz)/\(harfAraligi)" + (olculemedi ? "/olculemedi" : "") }
    }

    static func basla() { kayitlar = []; ornekler = [:]; acik = true }
    static func bitir() -> [Kayit] {
        acik = false
        var k = Array(Set(kayitlar))
        for i in k.indices where k[i].hesap < cizimAdayi {
            if let v = ornekler[k[i].hassas] {
                switch SKTekSatirKalibrasyonu.cizimKesik(genislik: CGFloat(k[i].hassas[1]) / 100, v) {
                case .some(let kesik): k[i].cizim = kesik
                case .none: k[i].cizim = true; k[i].olculemedi = true
                }
            } else {
                k[i].cizim = true; k[i].olculemedi = true
            }
        }
        ornekler = [:]
        return k
    }
    /// Yarım punto yuvarlama: aynı yazının yinelenen yerleşim geçişleri tek kayıt olur.
    static func kaydet(dogal: CGFloat, yuva: CGFloat, harfsiz: CGFloat, harfAraligi: CGFloat,
                       ornek: @escaping (Text.TruncationMode) -> AnyView) {
        let k = Kayit(dogal: Int((dogal * 2).rounded()), yuva: Int((yuva * 2).rounded()),
                      harfsiz: Int((harfsiz * 2).rounded()), harfAraligi: Int((harfAraligi * 2).rounded()),
                      hassas: [dogal, yuva, harfsiz, harfAraligi].map { Int(($0 * 100).rounded()) })
        kayitlar.append(k)
        if ornekler[k.hassas] == nil { ornekler[k.hassas] = ornek }
    }
}

struct SKTekSatirOlcer<Icerik: View, Ham: View>: View {
    let icerik: Icerik
    let ham: Ham
    /// Atadan gelen ortamın TAMAMI (font · harf aralığı · `skYaziOlcegi` · yerel): yeniden çizim ImageRenderer kökünde
    /// yapılır, ortamsız çizim rolü dışarıda duran yazıyı başka fontla çizerdi (iniş denetimi N2).
    @Environment(\.self) private var ortam

    var body: some View {
        icerik.background(GeometryReader { yuva in
            ham.fixedSize().hidden().background(GeometryReader { dogal in
                ham.environment(\.skOlcumAraliksiz, true).fixedSize().skOlcumDisAraliksiz().hidden()
                    .backgroundPreferenceValue(SKOlcumHarfAraligiKey.self) { harfAraligi in
                        GeometryReader { harfsiz in
                            let _ = SKTekSatirOlcumu.kaydet(dogal: dogal.size.width, yuva: yuva.size.width,
                                                           harfsiz: harfsiz.size.width, harfAraligi: harfAraligi,
                                                           ornek: { kip in
                                // Ata ortamı EN DIŞTA; sözleşme + kesme kipi yazıya yakın (içteki yazar, dıştaki ezmez).
                                AnyView(ham.lineLimit(1).minimumScaleFactor(SKMetinSozlesmesi.asgariOlcek)
                                    .truncationMode(kip).environment(\.self, ortam))
                            })
                            Color.clear
                        }
                    }
            })
        })
    }
}

// HARF-ARALIGI-OLCUM-SAF:BAS
/// Ölçüm kipinde `rdlYazi` ve `skHarfAraligi` harf aralığını 0'la çarpar ve gerçek harf başı aralığı
/// `SKOlcumHarfAraligiKey` ile bildirir (yalnız `SKTekSatirOlcer`in HARFSİZ kopyası).
struct SKOlcumHarfAraligiKey: PreferenceKey {
    static let defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = max(value, nextValue()) }
}
private struct SKOlcumAraliksizKey: EnvironmentKey { static let defaultValue = false }
extension EnvironmentValues {
    var skOlcumAraliksiz: Bool {
        get { self[SKOlcumAraliksizKey.self] }
        set { self[SKOlcumAraliksizKey.self] = newValue }
    }
}
extension View {
    /// HARFSİZ kopyanın ikinci yarısı (X25, 11-07): ATADAN gelen `View` harf aralığını sıfırlar — rolü kapsayıcıda
    /// duran yazı (`VStack { Text … }.rdlYazi(.etiket)`) ve kabın üstündeki `.tracking`. İçteki `.tracking(0)` atanın
    /// aralığını ezer (macOS deneyi: dış 5 pt → 99 pt, ölçer kopyası 99 pt = aralıksız). `Text`e YAPIŞIK `.tracking`/
    /// `.kerning` buradan ezilemez (Text'in kendi değeri kazanır) → tek satır yazıda yasak, yerine `skHarfAraligi`
    /// (`x25_olcer_aralik_guard`). Atanın harf BAŞI aralığı bilinmez: son aralık 0 sayılır (hesap kötümser, hükmü çizim verir).
    func skOlcumDisAraliksiz() -> some View { tracking(0) }
}
// HARF-ARALIGI-OLCUM-SAF:SON

/// Ölçerin kendi sınaması (544 bulgusu, 11-06): ekranda «…START IS LO…» diye KESİLEN gerçek kapalı birincil tuşun
/// sebep satırı (EN, `.etiket` rolü: 0,22 em harf aralığı) her ölçüm cihazının oynatıcı genişliğinde çizilir; ölçer
/// her birinde KESİK demelidir. Harf aralığını ölçek sanan ölçer burada «ölçekli %77–83» der — `|kalibre=n/m|`.
/// `sinir` hesabın çizime göre hatasını basar (kanıt satırı, karar değil).
@MainActor
enum SKTekSatirKalibrasyonu {
    /// P14 `sk.train.p14.gostergeYok` EN (Server `i18n/en/train.json`) — ölçer sınaması fikstürü, oyuncu yolu değil.
    static let sebep = "No gauge yet: daily closes have not arrived. START is locked."

    /// ÇİZİMİN KENDİ HÜKMÜ: aynı yazı aynı yuvada sondan (`.tail`) ve baştan (`.head`) kesme kipiyle çizilir; iki çizim
    /// aynıysa yazı kesilmemiştir (kesilen yazıda «…» iki ayrı yerde durur). Ölçerin hesabından bağımsız gerçek. Zemin
    /// saydam: yazının rengi ne olursa olsun (zemin rengindeki tuş yazısı dahil) pikseller alfada ayrışır.
    /// `sarmali`: görünüm kendi satır sınırını taşır (ör. 2 satırlık kilit sebebi) — tek satır sözleşmesi eklenmez.
    /// `nil` = iki çizimden biri alınamadı (hüküm yok; çağıran «ölçülemedi» der, «sığdı» demez).
    static func cizimKesik(_ yazi: AnyView, genislik w: CGFloat, sarmali: Bool = false) -> Bool? {
        cizimKesik(genislik: w) { kip in
            sarmali ? AnyView(yazi.truncationMode(kip))
                : AnyView(yazi.lineLimit(1).minimumScaleFactor(SKMetinSozlesmesi.asgariOlcek).truncationMode(kip))
        }
    }

    /// Asıl çizim: `yazi(kip)` o kesme kipinde hazır görünümü verir (ölçer kaydı ata ortamını kendisi sarar).
    static func cizimKesik(genislik w: CGFloat, _ yazi: (Text.TruncationMode) -> AnyView) -> Bool? {
        func ciz(_ kip: Text.TruncationMode) -> Data? {
            let r = ImageRenderer(content: yazi(kip)
                .frame(width: w, alignment: .leading).environment(\.colorScheme, .dark))
            r.proposedSize = ProposedViewSize(width: w, height: nil)
            r.scale = 3
            return r.uiImage?.pngData()
        }
        guard let kuyruk = ciz(.tail), let bas = ciz(.head) else { return nil }
        return kuyruk != bas
    }

    /// Çizimin kesmeye başladığı genişlik (0,05 pt) ve ölçerin aynı yazı için verdiği sınır: `0,76 × harfsiz + aralık
    /// − son aralık`. `|sinir=<cizim>/<olcer>|` — ölçer çizimden geniş derse kötümser (sahte kesik), dar derse iyimser.
    static func sinir(_ metin: String) -> (cizim: CGFloat, olcer: CGFloat) {
        var lo: CGFloat = 1, hi: CGFloat = 1200
        let yazi = AnyView(Text(verbatim: metin).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir())
        for _ in 0..<15 { let m = (lo + hi) / 2; if cizimKesik(yazi, genislik: m) ?? true { lo = m } else { hi = m } }
        SKTekSatirOlcumu.basla()
        let r = ImageRenderer(content: Text(verbatim: metin).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
            .frame(width: 10))
        _ = r.uiImage
        let k = SKTekSatirOlcumu.bitir().first
        let h = (k?.hassas ?? [0, 0, 0, 0]).map { CGFloat($0) / 100 }
        let olcer = SKMetinSozlesmesi.asgariOlcek * h[2] + max(0, h[0] - max(0, h[3]) - h[2])
        return (hi, olcer)
    }

    /// Ölçer bu genişlikte KESİK dedi mi + kayıtlar (`doğal/yuva/harfsiz`, yarım punto) + çizim. Çağıran
    /// `Normalize.olcumBoyutu`nu cihaza kurar. Fikstür 544'ün DÜZELTME ÖNCESİ sebep satırıdır (`.etiket` + tek satır,
    /// ekranda «…START IS LO…»); ürün b3136139'dan beri sebebi `.satirMetni` ile 2 satıra sarar (`bugunKesik`).
    static func olc(genislik w: CGFloat) -> (kesik: Bool, ayrinti: String, resim: UIImage?) {
        SKTekSatirOlcumu.basla()
        let r = ImageRenderer(content: Text(verbatim: sebep).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
            .frame(width: w, alignment: .leading)
            .fixedSize(horizontal: false, vertical: true)
            .background(Color.rdlZemin)
            .environment(\.colorScheme, .dark))
        r.proposedSize = ProposedViewSize(width: w, height: nil)
        r.scale = 3
        let resim = r.uiImage
        let kayitlar = SKTekSatirOlcumu.bitir()
        return (kayitlar.contains { $0.olcek < Double(SKMetinSozlesmesi.asgariOlcek) },
                kayitlar.map(\.ayrinti).sorted().joined(separator: ","), resim)
    }

    /// Aynı satır, rolü KAPSAYICIDA (yazının dışında): harf aralığı ataya ait, harfsiz ölçülemez, hesap iyimser
    /// (yuva/doğal) kalır. Hüküm yine çizimden gelmeli — ancak yeniden çizim atadan gelen fontu taşırsa (N2) SE'de
    /// «sığdı» çıkar; ortamsız çizim varsayılan fontla SE'yi de KESİK sayar. (Kapsayıcı da sözleşmeden geçer: rol kuralı;
    /// onun kaydı kendi rolünü taşıdığı için her durumda doğru, ayırt edici olan içteki yazının kaydı.)
    static func olcDis(genislik w: CGFloat) -> Bool {
        SKTekSatirOlcumu.basla()
        let r = ImageRenderer(content: VStack(alignment: .leading) {
            Text(verbatim: sebep).foregroundStyle(Color.rdlSoluk).skTekSatir()
        }
        .rdlYazi(.etiket)
        .foregroundStyle(Color.rdlSoluk)
        .skTekSatir()
        .frame(width: w, alignment: .leading)
        .environment(\.colorScheme, .dark))
        r.proposedSize = ProposedViewSize(width: w, height: nil)
        _ = r.uiImage
        return SKTekSatirOlcumu.bitir().contains { $0.olcek < Double(SKMetinSozlesmesi.asgariOlcek) }
    }

    /// Bugünkü ürün: kapalı birincil tuş aynı cümleyi sebep satırında (2 satır, sarılan rol) kesiyor mu — çizimin hükmü.
    static func bugunKesik(genislik w: CGFloat) -> Bool {
        cizimKesik(AnyView(SKPiyasaBirincilTus(metin: "START", acik: false, sebep: sebep) {}), genislik: w, sarmali: true) ?? true
    }
}
// SK-TEK-SATIR-OLCUM:SON
#endif

#if DEBUG
// TEK-SATIR-OLCEK-SAF:BAS
/// Tek satır sözleşmesinde GEREKEN ölçek. `minimumScaleFactor` GLİFLERİ küçültür, harf aralığını (`tracking`)
/// KÜÇÜLTMEZ; son harften sonraki aralık da sığmak zorunda değildir. Ölçek `s`'de gereken genişlik =
/// `s × harfsiz + (dogal − harfsiz − sonAralik)`. Yazı yuvaya `s = (yuva − aralık) / harfsiz` ile sığar; `yuva / dogal`
/// (aralığı da küçülüyor sayan eski hesap) büyük harf etiketlerde kesiği «ölçekli» gösteriyordu (544: «…START IS
/// LO…» ekranda kesik, ölçer %77). Deney (macOS SwiftUI, kesme kipi karşılaştırması, 11-06): 0,76'da gerçek sınır
/// 310,7 / 357,9 pt — bu hesap 310,9 / 357,6, eski hesap 288,8 / 332,1. Sonuç [0, 1].
enum SKTekSatirOlcegi {
    static func gereken(dogal: Double, yuva: Double, harfsiz: Double, sonAralik: Double) -> Double {
        let gerek = dogal - max(0, sonAralik)
        if gerek <= 0 || yuva >= gerek { return 1 }
        let aralik = max(0, gerek - harfsiz)
        let glif = gerek - aralik
        if glif <= 0 { return 0 }
        return min(1, max(0, (yuva - aralik) / glif))
    }
}
// TEK-SATIR-OLCEK-SAF:SON
// Yalnız DEBUG: ölçer ve nöbetin swiftc probu kullanır; oyuncu yolunda çağıran yok (iniş denetimi N3).
#endif

enum SKMetinSozlesmesi {
    /// Tek yer. Değişecekse burada değişir ve `metin_sigma_guard` bunu ölçer.
    static let asgariOlcek: CGFloat = 0.76
    /// Şerit merdiveninin basamakları: tam → taban. Dört basamak; arası
    /// göze görünmeyecek kadar sık, sayısı ölçüm maliyetini küçük tutacak
    /// kadar az (`ViewThatFits` sığanı bulana dek her basamağı ÖLÇER).
    static let seritBasamaklari: [CGFloat] = [1, 0.92, 0.84, asgariOlcek]

    // ORTAK-ORAN:BAS
    /// Yan yana eşit yuvalı kardeş etiketlerin ORTAK oranı (Onay 294 · 1.d kalıbı, `TerminalNumpad.eylemOlcegi`
    /// emsali; X412 alt sekme çubuğu): EN GENİŞ etiketin ölçek 1'deki doğal eni (`dogal`) yuvaya (`yuva`) sığan
    /// İLK basamak; hiçbiri sığmazsa taban (`asgariOlcek`) — gerisini etiketin tek satır sözleşmesi taşır
    /// (`SKYuvaMetni` emsali). Ölçü yoksa 1.
    static func ortakOran(dogal: CGFloat, yuva: CGFloat) -> CGFloat {
        guard dogal > 0, yuva > 0 else { return 1 }
        return seritBasamaklari.first { dogal * $0 <= yuva } ?? asgariOlcek
    }
    // ORTAK-ORAN:SON
}

// METIN-BOYU-SINIRI:BAS
extension SKMetinSozlesmesi {
    /// Onay 294 kalem 1 (HÜKÜM c): uygulamanın metin boyu üst sınırı — AX1. Tek sabit; dört
    /// pencerenin (`SceneDelegate` · uyanış perdesi × 2 · sunum paneli) `maximumContentSizeCategory`si
    /// ve `Font.monoOlcekli` / `sistemOlcekli` / `glifOlcekli` aynı sınırı buradan okur. AX2–AX5'te
    /// hiçbir yüzey ölçülmedi; sınırın yükselmesi ayrı dilim (AX2–AX3 kareleriyle). Not: AX1 sınırıyla
    /// App Store «Larger Text» beyan edilemez (ölçüt ≥ %200 = AX3).
    /// (Uzantıda: sözleşme enum'u UIKit'siz derlenen swiftc nöbet probuna da girer — `x384_signal_rol_guard` B3.)
    static let enBuyukMetinBoyu: UIContentSizeCategory = .accessibilityMedium
    /// Aynı sınırın SwiftUI karşılığı (aynı sabitten türer). Ölçüldü (X403, 2026-11-17, `SK-ork-2017`,
    /// kare `TF-2017-kanit/x403-metin-boyu/ara/tr-AX3-*`): pencerenin `maximumContentSizeCategory`si yalnız
    /// UIKit trait'ine iniyor; SwiftUI `.inter(` yazıları AX3'te AX1'den büyük çizildi. Bu yüzden her üretim
    /// `UIHostingController` kökü `skMetinBoyuSiniri()` taşır (sınır ikisinde de aynı sabit).
    static var enBuyukDinamikTip: DynamicTypeSize { DynamicTypeSize(enBuyukMetinBoyu) ?? .accessibility1 }

    /// Pencereye sınırı uygular — dört pencerenin TEK yolu. Ölçüldü (X403 ikinci pencere, AX3, kare
    /// `TF-2017-kanit/x403-metin-boyu/ara/tr-AX3-emir-sayfasi-SHEET-SINIRSIZ.png`): kök sınırı tuttu ama `.sheet`
    /// sunumu (emir sayfası) yeni bir barındırıcıda doğuyor ve ne `maximumContentSizeCategory`yi ne kökün
    /// `dynamicTypeSize`ını alıyor. Pencerenin trait'i geçersiz kılınır (sunulan bütün denetleyiciler bu trait'ten
    /// türer): `preferredContentSizeCategory = min(oyuncunun boyu, AX1)`; oyuncu boyu değiştirince yeniden yazılır.
    static func pencereSiniri(_ pencere: UIWindow) {
        _ = boyGozcusu
        pencere.maximumContentSizeCategory = enBuyukMetinBoyu
        sinirliTraitYaz(pencere)
    }

    private static func sinirliTraitYaz(_ pencere: UIWindow) {
        pencere.traitOverrides.preferredContentSizeCategory = min(UIApplication.shared.preferredContentSizeCategory, enBuyukMetinBoyu)
    }

    /// Tek gözcü (pencere başına gözcü sızmaz): boy değişince sınırlı her pencerenin trait'i yeniden yazılır.
    private static let boyGozcusu: NSObjectProtocol = NotificationCenter.default.addObserver(
        forName: UIContentSizeCategory.didChangeNotification, object: nil, queue: .main
    ) { _ in
        for sahne in UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }) {
            for pencere in sahne.windows where pencere.maximumContentSizeCategory == enBuyukMetinBoyu {
                sinirliTraitYaz(pencere)
            }
        }
    }
}

extension View {
    /// Onay 294 · 1.a — SwiftUI kökünde metin boyu üst sınırı (AX1). Yalnız `UIHostingController` köklerinde.
    func skMetinBoyuSiniri() -> some View { dynamicTypeSize(...SKMetinSozlesmesi.enBuyukDinamikTip) }
}
// METIN-BOYU-SINIRI:SON

// MARK: - Şerit sığma merdiveni

/// Tek satır sözleşmesinin ÇOK ÇİPLİ hâli (sk-ustbar-sigma, 2026-10-08).
///
/// Bulgu (kare `karne/ustbar-h2o-entegre/01-ustbar-terminal-tr.png`, 402 pt):
/// üst çubuk şeridi `$ · gold · H2O · 🔥N` bir `ScrollView`de kayıyordu ve
/// kayan bir kapta öneri genişliği SONSUZDUR — çiplerin taşıdığı `skTekSatir`
/// hiç devreye girmez, son çip (seri) sağ solmanın altında kalır. Sözleşme
/// (lineLimit 1 + 0,76'ya kadar ölçek) satır için vardı ama satıra ulaşmıyordu.
///
/// Merdiven: `icerik` önce 1,0'da ölçülür; sığmazsa aynı içerik TEK ORANLA
/// küçültülür (`skYaziOlcegi` ortamı → `rdlYazi` puntoyu ve aralığı çarpar;
/// beş çip beş ayrı puntoda değil, hep aynı puntoda) — basamaklar
/// `SKMetinSozlesmesi.seritBasamaklari`, taban sözleşmenin tabanı. Tabanda da
/// sığmazsa `tasarsa` çizilir: M0'ın kendi davranışı (`chrome.js` topbar
/// `overflow-x-auto`), yani kayan şerit. Eksiltme yok: hiçbir çip gizlenmez,
/// sıralama ve anatomi aynen.
///
/// ⚠ Yan yana esnek kardeşi olan bir satırda (`Spacer`) `.layoutPriority(1)`
///   ile kullanılır; yoksa `HStack` kalan genişliği esnek çocuklar arasında
///   BÖLER ve merdiven yarım genişliğe göre "sığmadı" der (HeaderView'in
///   `ViewThatFits` + `layoutPriority` emsali, 21.144).
struct SKSigmaMerdiveni<Icerik: View, Tasma: View>: View {
    @ViewBuilder let icerik: () -> Icerik
    @ViewBuilder let tasarsa: () -> Tasma

    var body: some View {
        let b = SKMetinSozlesmesi.seritBasamaklari
        ViewThatFits(in: .horizontal) {
            icerik().environment(\.skYaziOlcegi, b[0])
            icerik().environment(\.skYaziOlcegi, b[1])
            icerik().environment(\.skYaziOlcegi, b[2])
            icerik().environment(\.skYaziOlcegi, b[3])
            tasarsa()
        }
    }
}

// MARK: - Yüzey öğeleri

/// Etiket (eyebrow) + isteğe bağlı ⓘ. Açıklama yuvası YOKTUR.
///
/// `bilgi` bir sayfa kimliğidir; katalogda karşılığı yoksa ⓘ çizilmez
/// (`SKBilgiDugmesi`in kendi kararı) — sarkan bir düğme doğmaz.
struct SKYuzeyEtiketi: View {
    let metin: String
    var dilAnahtari: String?
    var bilgi: String?
    var canli: [SKCanliDeger] = []
    /// #483 (TF 2017 son tarama 13, EN AX1 Terminal «SIGNED TRADE RECORD» sütun başlığı «TRADE · … · P…» kesik): `true` →
    /// etiket SARAR (aynı rol, aynı punto ve renk; sözcük arasından), hiç küçülmez. L'de sığan etiket tek satırda kalır.
    /// Varsayılan tek satır sözleşmesi (öteki yüzeyler değişmez).
    var sarar = false

    var body: some View {
        HStack(spacing: normalizeWidth(6)) {
            if sarar {
                Text(dilAnahtari.map { AppLocale.t($0, value: metin) } ?? metin)
                    .rdlYazi(.etiket)
                    .foregroundStyle(Color.rdlSoluk)
                    .skSatirSarar()
            } else {
                Text(dilAnahtari.map { AppLocale.t($0, value: metin) } ?? metin)
                    .rdlYazi(.etiket)
                    .foregroundStyle(Color.rdlSoluk)
                    .skTekSatir()
            }
            if let bilgi {
                SKBilgiDugmesi(kimlik: bilgi, canli: canli)
            }
        }
    }
}

/// Kart ya da ekran başındaki büyük değer. Sayı kırılmaz, küçülür.
///
/// MÜHÜR 2026-09-22 — `SKYuzeyDegeri`nin BUGÜN ÇAĞRISI YOK, ve bu bir
/// eksik değil bir SIRA.
/// Büyük değer yüzeyleri (kart değeri 18 / ekran başı 20) M1-D'nin
/// CryptoTerminal'inde doğuyor; rol tablosu §0.3'te zaten KARAR. Emsal
/// `RDLYazi.swift`in kendi başlığı: *"Yeni rollerin BUGÜN ÇAĞRISI YOK …
/// kural önce ölçülebilir hâle gelir, sonra yüzeyler ona göçer."*
/// Kardeşleri `SKYuzeyEtiketi` ve `SKYuzeyDurumu` `SKBilgiSayfasi`nin canlı
/// satırında çağrılıyor; bu üçlünün sonuncusu M1-D'de bağlanır.
struct SKYuzeyDegeri: View {
    let metin: String
    var renk: Color = .rdlMetin

    var body: some View {
        Text(metin)
            .rdlYazi(.buyukDeger)
            .foregroundStyle(renk)
            .skTekSatir()
    }
}

/// Tek satır durum — *"No open position"*, `OFFLINE`, `● LIVE DATA · VIRTUAL $`.
/// Yüzeyde kalan tek cümlelik hâl; gerisi ⓘ'dedir.
struct SKYuzeyDurumu: View {
    let metin: String
    var dilAnahtari: String?
    var renk: Color = .rdlSoluk
    /// `true` → cümle SARILIR (aynı rol, aynı punto ve renk). Sunucunun kilit koşulu gibi uzunluğu bilinmeyen
    /// cümleler için (X261, TF 2017 EN turu S-6: PATHS ipucu «… in Know the loss before y…» diye kesiliyordu —
    /// metin kısalmaz, yerleşim açılır). Kısa durum satırları tek satır sözleşmesinde kalır (varsayılan).
    var sarar = false
    /// #453 ek (TF 2017 son tarama 9, P11 tur bileti AX1 «Kilitlendi. Bu turu yalnız fiyat kapatır.…»): Train yığınında
    /// (`skKotasyonEtiketiSarar`, `SKDunyaSekmesi` `.train` + vitrin kökleri) durum cümlesi HER ZAMAN sarar — C0 cümle
    /// sözleşmesi; Terminal / LSA / LFK tek satır sözleşmesinde kalır.
    @Environment(\.skKotasyonEtiketiSarar) private var trainSarar
    /// #469 (denetci-3 AX1 TR Terminal «son görülen … ·… FK6JTC1W»): Terminal yığını (`SKTerminalKoku`) da durum cümlesini
    /// SARAR — kesme yok, küçültme yok; L'de sığan cümle tek satırda kalır (görünüm aynı).
    @Environment(\.skDurumSarar) private var yiginSarar

    var body: some View {
        let yazi = Text(dilAnahtari.map { AppLocale.t($0, value: metin) } ?? metin)
            .rdlYazi(.satirMetni)
            .foregroundStyle(renk)
        if sarar || trainSarar || yiginSarar {
            yazi.fixedSize(horizontal: false, vertical: true)
        } else {
            yazi.skTekSatir()
        }
    }
}

// SK-DURUM-SARAR:BAS
/// #469: durum cümlesinin (`SKYuzeyDurumu`) sarma ortamı. Varsayılan `false`; Terminal kökü (`SKTerminalKoku`) `true` kurar.
private struct SKDurumSararAnahtari: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    var skDurumSarar: Bool {
        get { self[SKDurumSararAnahtari.self] }
        set { self[SKDurumSararAnahtari.self] = newValue }
    }
}
// SK-DURUM-SARAR:SON

// SK-HARF-ARALIGI:BAS
extension View {
    /// ROLSÜZ tek satır yazının harf aralığı (X25, 11-07). `Text`e yapışık `.tracking(x)` ile AYNI çizim, ama ölçer
    /// görür: ölçüm kipinde 0'lanır ve harf başı aralığı bildirir (`rdlYazi`nin aynı kalıbı). `skTekSatir`
    /// zincirindeki her elle aralık bundan geçer; rolü olan yazı aralığını rolünden alır (`rdlYazi`).
    func skHarfAraligi(_ pt: CGFloat) -> some View { modifier(SKHarfAraligiUygulayici(pt: pt)) }
}

private struct SKHarfAraligiUygulayici: ViewModifier {
    let pt: CGFloat
    #if DEBUG
    @Environment(\.skOlcumAraliksiz) private var araliksiz
    #endif

    func body(content: Content) -> some View {
        #if DEBUG
        content
            .tracking(araliksiz ? 0 : pt)
            .preference(key: SKOlcumHarfAraligiKey.self, value: araliksiz ? pt : 0)
        #else
        content.tracking(pt)
        #endif
    }
}
// SK-HARF-ARALIGI:SON
