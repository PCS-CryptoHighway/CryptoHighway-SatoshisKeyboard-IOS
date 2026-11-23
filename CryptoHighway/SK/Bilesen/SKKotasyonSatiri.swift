//
//  SKKotasyonSatiri.swift
//  CryptoHighway · Satoshi's Keyboard · dt/dd satırı (M1-D I-b)
//
//  Taslağın `<dl>` satırı (mimari notu §5): etiket solda, değer sağda, tek
//  satır, 12 px (`.satirMetni`). İsteğe bağlı ⓘ (etiketin yanında) ve kaynak
//  izi kodu (değerin yanında — ücret satırı UCGHJ635 taşır). Açıklama yuvası
//  YOKTUR (iki katman kuralı).
//

import SwiftUI

struct SKKotasyonSatiri<Ek: View>: View {
    let etiket: String
    let deger: String
    var bilgi: String? = nil
    var degerRengi: Color = .rdlMetin
    /// #443: etiket bir dizi sözden oluşuyorsa (P03 «SOLUSDT · NO CHOICE · NOT COUNTED») ve AX1'de 0,76'da da sığmıyorsa
    /// «…» ile kesilmesin diye SARAR (küçülmez); değer doğal eninde tek satır. Varsayılan `false` → tek satır sözleşmesi
    /// (değeri tick'te değişen terminal satırları kart yüksekliğini oynatmasın).
    var etiketSarar: Bool = false
    /// #443 rol kuralı (alfa kararı 2026-11-20): Train dünyasının yığını bu ortamı `true` kurar (`SKDunyaSekmesi`) →
    /// P01–P18 canlı kart gövdeleri, karneler ve defterdeki HER kotasyon satırı tek tek işaretlenmeden sarar.
    @Environment(\.skKotasyonEtiketiSarar) private var ortamSarar
    /// Değerin solundaki yuva — kaynak izi kodu ÇAĞIRAN yerde yazılır
    /// (`kaynak_izi_guard` Y3: kod, çizildiği dosyada harf harf durur).
    @ViewBuilder var ek: () -> Ek

    init(etiket: String, deger: String, bilgi: String? = nil, degerRengi: Color = .rdlMetin, etiketSarar: Bool = false,
         @ViewBuilder ek: @escaping () -> Ek) {
        self.etiket = etiket
        self.deger = deger
        self.bilgi = bilgi
        self.degerRengi = degerRengi
        self.etiketSarar = etiketSarar
        self.ek = ek
    }

    var body: some View {
        if etiketSarar || ortamSarar {
            // #445 / #446 ek (AX1 EN P17 «ALL ROUNDS» harf harf ezildi): değer uzun bir sözse («6 called · 5 scored · 3 right»)
            // doğal eninde bütün satırı alıyor, etiket 0 ene ezilip harf harf kırılıyordu. Yan yana diziliş yalnız etiket en az
            // `etiketAsgari` alacaksa; sığmazsa ÜST ÜSTE: etiket üstte, değer altta sağda, ikisi de sarar. Kesme / küçültme yok.
            ViewThatFits(in: .horizontal) {
                yanYana
                ustUste
            }
        } else {
            tekSatir
        }
    }

    /// Etiketin yan yana dizilişte alacağı en dar en (altında üst üste dizilişe geçilir).
    static var etiketAsgari: CGFloat { 64 }

    private var ustUste: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(2)) {
            HStack(alignment: .firstTextBaseline, spacing: normalize(6)) {
                Text(verbatim: etiket)
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlSoluk)
                    .skSatirSarar()
                if let bilgi {
                    SKBilgiDugmesi(kimlik: bilgi)
                }
            }
            HStack(alignment: .firstTextBaseline, spacing: normalize(6)) {
                Spacer(minLength: normalize(8))
                ek().fixedSize()
                Text(verbatim: deger)
                    .rdlYazi(.satirMetni)
                    .monospacedDigit()
                    .foregroundStyle(Self.gorunenRenk(deger: deger, renk: degerRengi))
                    .multilineTextAlignment(.trailing)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var yanYana: some View {
        HStack(alignment: .firstTextBaseline, spacing: normalize(6)) {
            Text(verbatim: etiket)
                .rdlYazi(.satirMetni)
                .foregroundStyle(Color.rdlSoluk)
                .skSatirSarar()
                .frame(minWidth: 0, idealWidth: normalize(Self.etiketAsgari), maxWidth: .infinity, alignment: .leading)
                .layoutPriority(1)
            if let bilgi {
                SKBilgiDugmesi(kimlik: bilgi)
            }
            Spacer(minLength: normalize(8))
            ek().fixedSize()
            Text(verbatim: deger)
                .rdlYazi(.satirMetni)
                .monospacedDigit()
                .foregroundStyle(Self.gorunenRenk(deger: deger, renk: degerRengi))
                .lineLimit(1)
                .fixedSize()
        }
    }

    private var tekSatir: some View {
        HStack(spacing: normalize(6)) {
            Text(verbatim: etiket)
                .rdlYazi(.satirMetni)
                .foregroundStyle(Color.rdlSoluk)
                .skTekSatir()
            if let bilgi {
                SKBilgiDugmesi(kimlik: bilgi)
            }
            Spacer(minLength: normalize(8))
            ek()
            Text(verbatim: deger)
                .rdlYazi(.satirMetni)
                .monospacedDigit()
                .foregroundStyle(Self.gorunenRenk(deger: deger, renk: degerRengi))
                .skTekSatir()
        }
    }

    /// X261 (TF 2017 EN turu S-2): BOŞ DEĞER «—» anlamsal renk taşımaz. Kotasyon gelmeden
    /// «Liquidation —» kırmızı, öteki sekiz «—» beyazdı — rol kuralı: aynı rol (boş hücre)
    /// aynı görünüm. Kırmızı / yeşil / amber / vurgu DEĞERİN anlamıdır; değer yokken
    /// anlam da yok → gövde rengi. Soluk gibi anlamsız tonlar çağıranın kararıdır, kalır.
    static func gorunenRenk(deger: String, renk: Color) -> Color {
        guard deger == "—", [Color.rdlZarar, .rdlVeri, .rdlAmber, .rdlVurgu].contains(renk) else { return renk }
        return .rdlMetin
    }
}

extension SKKotasyonSatiri where Ek == EmptyView {
    init(etiket: String, deger: String, bilgi: String? = nil, degerRengi: Color = .rdlMetin, etiketSarar: Bool = false) {
        self.init(etiket: etiket, deger: deger, bilgi: bilgi, degerRengi: degerRengi, etiketSarar: etiketSarar) { EmptyView() }
    }
}

// SK-KOTASYON-CIFTLERI:BAS
/// #490 (TF 2017 son tarama 14, 4c6582cf AX1 402 pt açık pozisyon kartı: «Likida… ⓘ», «Ödenen… ⓘ», «Borçla… ⓘ»; EN
/// «Liquid…», «Costs…», «Borrow…»; «Giriş $61.648,21» yanındakinden küçük punto): kayıt ailesinin YAN YANA kotasyon
/// satırları (açık kart Entry|Mark · Size|Liquidation · Costs paid|Borrow so far, CH_13 Entry|Liquidation) iki
/// `SKKotasyonSatiri`yle elle `HStack` idi; tek satır sözleşmesinde (`skTekSatir`) yarım ene sığmayan etiket «…» ile
/// kesiliyor, değer 0,76'ya iniyordu. Karar BLOK başına (`SKBirimListesi` kalıbı): her hücrenin etiketi + ⓘ + değeri
/// DOĞAL eninde her sırada yan yana sığıyorsa L'deki iki yarım düzen (`SKIkiYariSira`); sığmıyorsa BÜTÜN hücreler tek sütunda alt alta, her biri
/// `SKKotasyonSatiri(etiketSarar: true)` (etiket sözcük arasından sarar ya da değer altta sağa dayalı). Kesme / küçültme
/// yok; tek rol `.satirMetni`.
struct SKKotasyonCiftleri: View {
    struct Hucre {
        let etiket: String
        let deger: String
        var bilgi: String? = nil
        var renk: Color = .rdlMetin
    }

    /// Her sıra bir ya da iki hücre (yan yana dizilişte soldan sağa; alt alta dizilişte aynı sırayla).
    let siralar: [[Hucre]]

    private var ciftler: [[Hucre]] { siralar.filter { $0.count == 2 } }
    private var tekler: [Hucre] { siralar.filter { $0.count != 2 }.flatMap { $0 } }

    var body: some View {
        ViewThatFits(in: .horizontal) {
            VStack(spacing: normalize(4)) {
                // Yan yana: her sıra iki hücre (`SKIkiYariSira`) — ikisi de yarıma sığıyorsa eski eşit yarımlar, değilse
                // doğal en + artan eşit paylaşılır; taban çizgisi hizalı (ⓘ ayağı yazıyı aşağı itmez). İdeal en = doğal enler.
                ForEach(Array(ciftler.enumerated()), id: \.offset) { _, sira in
                    SKIkiYariSira(bosluk: normalize(16)) {
                        ForEach(Array(sira.enumerated()), id: \.offset) { _, h in
                            HStack(alignment: .firstTextBaseline, spacing: normalize(6)) {
                                Self.etiket(h)
                                Spacer(minLength: normalize(8))
                                Self.deger(h)
                            }
                        }
                    }
                }
                ForEach(Array(tekler.enumerated()), id: \.offset) { _, h in
                    HStack(alignment: .firstTextBaseline, spacing: normalize(8)) {
                        Self.etiket(h)
                        Spacer(minLength: normalize(8))
                        Self.deger(h)
                    }
                }
            }
            VStack(spacing: normalize(4)) {
                ForEach(Array(siralar.joined().enumerated()), id: \.offset) { _, h in
                    SKKotasyonSatiri(etiket: h.etiket, deger: h.deger, bilgi: h.bilgi, degerRengi: h.renk, etiketSarar: true)
                }
            }
        }
    }

    /// Etiket + ⓘ: doğal eninde (ölçek tabanı / kesme yok).
    private static func etiket(_ h: Hucre) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: normalize(6)) {
            Text(verbatim: h.etiket)
                .rdlYazi(.satirMetni)
                .foregroundStyle(Color.rdlSoluk)
                .skSatirSarar(dogalEn: true)
            if let bilgi = h.bilgi {
                SKBilgiDugmesi(kimlik: bilgi)
            }
        }
    }

    /// Değer: doğal eninde, sayısal kasa.
    private static func deger(_ h: Hucre) -> some View {
        Text(verbatim: h.deger)
            .rdlYazi(.satirMetni)
            .monospacedDigit()
            .foregroundStyle(SKKotasyonSatiri<EmptyView>.gorunenRenk(deger: h.deger, renk: h.renk))
            .skSatirSarar(dogalEn: true)
    }
}
/// #490: yan yana kotasyon sırasının iki hücresi. İdeal en = hücrelerin doğal enleri + ara (sığma ölçüsü `ViewThatFits`
/// için). Yerleşim: iki hücre de eşit yarıma sığıyorsa eşit yarımlar (eski `HStack` + iki esnek satır görünümü); değilse
/// her hücre doğal eni + artanın yarısı. Hücreler ilk yazı satırının taban çizgisinde hizalı. Kesme / küçültme yok.
struct SKIkiYariSira: Layout {
    var bosluk: CGFloat

    private func enler(_ s: Subviews, _ w: CGFloat?) -> [CGFloat] {
        let ideal = s.map { $0.sizeThatFits(.unspecified).width }
        guard let w, w.isFinite, !s.isEmpty else { return ideal }
        let ara = bosluk * CGFloat(s.count - 1)
        let yari = max(0, (w - ara) / CGFloat(s.count))
        if (ideal.max() ?? 0) <= yari { return ideal.map { _ in yari } }
        let artan = max(0, w - ara - ideal.reduce(0, +)) / CGFloat(s.count)
        return ideal.map { $0 + artan }
    }

    private func olcu(_ s: Subviews, _ w: CGFloat?) -> (enler: [CGFloat], taban: CGFloat, yukseklik: CGFloat) {
        let e = enler(s, w)
        let boyut = zip(s, e).map { $0.dimensions(in: ProposedViewSize(width: $1, height: nil)) }
        let taban = boyut.map { $0[VerticalAlignment.firstTextBaseline] }.max() ?? 0
        let alt = boyut.map { $0.height - $0[VerticalAlignment.firstTextBaseline] }.max() ?? 0
        return (e, taban, taban + alt)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let w = proposal.width.flatMap { $0.isFinite ? $0 : nil }
        let o = olcu(subviews, w)
        return CGSize(width: w ?? (o.enler.reduce(0, +) + bosluk * CGFloat(max(0, subviews.count - 1))), height: o.yukseklik)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let o = olcu(subviews, bounds.width)
        var x = bounds.minX
        for (s, e) in zip(subviews, o.enler) {
            let teklif = ProposedViewSize(width: e, height: nil)
            let b = s.dimensions(in: teklif)[VerticalAlignment.firstTextBaseline]
            s.place(at: CGPoint(x: x, y: bounds.minY + o.taban - b), anchor: .topLeading, proposal: teklif)
            x += e + bosluk
        }
    }

    func explicitAlignment(of guide: VerticalAlignment, in bounds: CGRect, proposal: ProposedViewSize,
                           subviews: Subviews, cache: inout ()) -> CGFloat? {
        guide == .firstTextBaseline ? bounds.minY + olcu(subviews, bounds.width).taban : nil
    }
}
// SK-KOTASYON-CIFTLERI:SON

// SK-BIRIM-LISTESI:BAS
/// #445 (TF 2017 son tarama 8, cbad2db5 AX1 P18 SON PENCERELER): etiketi tek OKUMA BİRİMİ olan kotasyon listesi.
/// Satır başına sarma «PENCERE 18:00 / · ETH» bölüyor ve aynı listede iki diziliş çıkıyordu. Burada etiket bölünmez
/// (`SKOkumaBirimi`); karar LİSTE başına verilir: her satır yan yana sığıyorsa hepsi tek satır, sığmıyorsa HEPSİ etiket
/// üstte, değer altında sağda. Kesme / küçültme yok; tek rol `.satirMetni`.
struct SKBirimListesi: View {
    struct Satir: Identifiable {
        let id: String
        let etiket: String
        let deger: String
        var renk: Color = .rdlMetin
    }

    let satirlar: [Satir]

    var body: some View {
        ViewThatFits(in: .horizontal) {
            VStack(alignment: .leading, spacing: normalizeHeight(6)) {
                ForEach(satirlar) { s in
                    HStack(alignment: .firstTextBaseline, spacing: normalize(6)) {
                        etiket(s).lineLimit(1).fixedSize()
                        Spacer(minLength: normalize(8))
                        deger(s).lineLimit(1).fixedSize()
                    }
                }
            }
            VStack(alignment: .leading, spacing: normalizeHeight(6)) {
                ForEach(satirlar) { s in
                    VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                        etiket(s).skSatirSarar()
                        deger(s)
                            .multilineTextAlignment(.trailing)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, alignment: .trailing)
                    }
                }
            }
        }
    }

    private func etiket(_ s: Satir) -> some View {
        Text(verbatim: SKOkumaBirimi.bir(s.etiket))
            .rdlYazi(.satirMetni)
            .foregroundStyle(Color.rdlSoluk)
    }

    private func deger(_ s: Satir) -> some View {
        Text(verbatim: s.deger)
            .rdlYazi(.satirMetni)
            .monospacedDigit()
            .foregroundStyle(SKKotasyonSatiri<EmptyView>.gorunenRenk(deger: s.deger, renk: s.renk))
    }
}
// SK-BIRIM-LISTESI:SON

// SK-BUYUK-UCLU:BAS
/// #451 (AX1 TR P16 «TEMBEL İS…» kesik · EN «YOUR HITS LAZY HITS» bitişik): pilot `.uc` büyük değer üçlüsünün TEK bileşeni
/// (P03 aralık · fiyat, P03 tur sonu, P10 sayaç, P10 / P15 / P16 karne). x443 R8 kalıbı: üç sütun yalnız DOĞAL eninde
/// sığarsa yan yana (etiket + değer tam); sığmazsa ÜÇÜ BİRDEN «etiket … değer» satırlarına iner. Sütun arası 24 pt: AX1 EN
/// karesinde 12 pt'lik ara, aralıklı `.etiket` yazısının sözcük arasıyla aynı göründü («YOUR HITS LAZY HITS» tek söz gibi);
/// ara sözcük arasının en az iki katı olmalı.
/// Etiket sarar, değer doğal eninde; hiçbir yazı kesilmez, küçülmez (tek punto). Sütun / satır tek VoiceOver öğesi.
struct SKBuyukUclu: View {
    struct Kolon {
        let etiket: String
        let deger: String
        let renk: Color
    }

    let kolonlar: [Kolon]

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .top, spacing: normalizeWidth(24)) {
                ForEach(Array(kolonlar.enumerated()), id: \.offset) { _, k in
                    VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                        Self.etiket(k.etiket).fixedSize()
                        Self.deger(k.deger, k.renk)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityElement(children: .combine)
                }
            }
            VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                ForEach(Array(kolonlar.enumerated()), id: \.offset) { _, k in
                    HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(8)) {
                        Self.etiket(k.etiket).layoutPriority(1)
                        Spacer(minLength: normalizeWidth(8))
                        Self.deger(k.deger, k.renk)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
        }
    }

    private static func etiket(_ s: String) -> some View {
        Text(verbatim: s)
            .rdlYazi(.etiket)
            .foregroundStyle(Color.rdlSoluk)
            .skSatirSarar()   // yan yana dalda dıştan `fixedSize()` → doğal en, tek satır
    }

    private static func deger(_ s: String, _ renk: Color) -> some View {
        Text(verbatim: s)
            .rdlYazi(.buyukDeger)
            .monospacedDigit()
            .foregroundStyle(renk)
            .skTekSatir()
            .fixedSize()   // değer doğal eninde: ölçek tabanına hiç inmez, kesilmez
    }
}
// SK-BUYUK-UCLU:SON

// SK-DEFTER-IZGARASI:BAS
/// #446 ek (TF 2017 son tarama 8 AX1 EN P18 «N SHARE» bitişik): pilot `.defter` ızgarası (P04 bölge · P10 korelasyon ·
/// P15 / P16 / P17 karne, P16 son itkiler, P18 piyasa tablosu — tek rol). Önce sayı sütunları SABİT genişlikteydi (40 / 48 / 64 / 84 pt); AX1'de başlık sütundan taşıp
/// komşusuna yapışıyor ya da 0,76'ya küçülüyordu. Şimdi tek `Grid`: sayı sütunları DOĞAL eninde, sağa dayalı, sütun arası
/// 12 pt (P03 üçlüsü kalıbı); ilk sütun kalan eni alır ve SARAR. Başlık satırı da aynı sütunlarda. Kesme / küçültme yok.
/// #445 / #446 denetci-3 RET ek (AX1 EN P17 kare: beş doğal sütun ekrana sığmayınca esnek BÖLGE sütunu 0 ene ezildi):
/// ızgara yalnız esnek sütun en az `esnekAsgari` alacaksa çizilir (`ViewThatFits`, esnek sütunun ideal eni = asgari);
/// sığmazsa YIĞIN: her satır kendi bloğu — ilk hücre satır başı, öteki hücreler «BAŞLIK … değer» satırları. İki diziliş
/// aynı hücreler, aynı roller; kesme / küçültme / ezilme yok.
struct SKDefterIzgarasi: View {
    struct Hucre {
        let metin: String
        let renk: Color
        /// P10 korelasyon tablosu: sunucunun `veri` hücresi yarı kalın (pilot `.tablo b`).
        var kalin: Bool = false
        /// P04 bölge karnesi: hücre rozet olarak çizilir (bölge adı `.dolgu`, sonuç `.cerceve`); metin sözü aynı.
        var rozet: SKRozet.Bicim? = nil
    }

    let basliklar: [String]
    let satirlar: [[Hucre]]
    /// Satır hücrelerinin rolü; `nil` → pilot `.defter` (ilk sütun `.etiket`, sayılar `.satirMetni`). P16 son itkiler `.satir`.
    var satirRolu: RDLYaziRolu? = nil
    /// Kalan eni alıp SARAN sütunlar (pilot `1fr`). Varsayılan ilk sütun; P11 / P12 defterinde `#` dar, BRÜT / NET esnek.
    var esnek: Set<Int> = [0]
    /// Sola dayalı sütunlar (pilot `.r` olmayanlar). Esnek ilk sütun her zaman solda; öteki sütunlar sağa dayalı.
    var solaDayali: Set<Int> = []
    /// #455: OKUMA BİRİMLİ sütunlar — hücre yalnız birimlerin ARASINDAN sarar (birim içi boşluk U+00A0,
    /// `SKOkumaBirimi.bir`); sütunun ideal ve en dar eni EN UZUN BİRİMİN eni (`SKBirimIdealDuzeni`). P10 tahmin defteri:
    /// saat «5 Kas 14:56» → «5 Kas» / «14:56» iki birim, çift «BTC · ETH» tek birim. Esnek birimli sütun bu enin altına
    /// ezilmez (eski `esnekAsgari` 64 değil, birimin doğal eni).
    var birimli: Set<Int> = []

    /// Esnek sütunun ızgarada alacağı en dar en (altında yığına geçilir).
    static let esnekAsgari: CGFloat = 64

    var body: some View {
        ViewThatFits(in: .horizontal) {
            izgara
            yigin
        }
    }

    /// Yığın dizilişi (ızgara sığmadığında): satır başı + «BAŞLIK … değer» satırları; satırlar arası ince çizgi.
    private var yigin: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(6)) {
            ForEach(Array(satirlar.enumerated()), id: \.offset) { n, s in
                if n > 0 { Rectangle().fill(Color.rdlCizgi).frame(height: 1) }
                VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                    ForEach(Array(s.enumerated()), id: \.offset) { i, c in
                        if i == 0 {
                            yiginDegeri(c, rol: satirRolu ?? .etiket)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        } else if solaDayali.contains(i), i >= basliklar.count || basliklar[i].isEmpty {
                            // #455: başlıksız SOLA DAYALI hücre (P10 tahmin defterinin çifti) yığında da solda.
                            yiginDegeri(c, rol: satirRolu ?? .satirMetni)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        } else {
                            HStack(alignment: .firstTextBaseline, spacing: normalizeWidth(8)) {
                                if i < basliklar.count, !basliklar[i].isEmpty {
                                    Text(verbatim: basliklar[i])
                                        .rdlYazi(.etiket)
                                        .foregroundStyle(Color.rdlSoluk)
                                        .skSatirSarar()
                                }
                                Spacer(minLength: normalizeWidth(8))
                                yiginDegeri(c, rol: satirRolu ?? .satirMetni)
                            }
                        }
                    }
                }
                .accessibilityElement(children: .combine)
            }
        }
    }

    @ViewBuilder
    private func yiginDegeri(_ c: Hucre, rol: RDLYaziRolu) -> some View {
        if let b = c.rozet {
            SKRozet(metin: c.metin, renk: c.renk, bicim: b)
        } else {
            Text(verbatim: c.metin)
                .rdlYazi(rol)
                .fontWeight(c.kalin ? .semibold : nil)
                .monospacedDigit()
                .foregroundStyle(c.renk)
                .skSatirSarar()
        }
    }

    private var izgara: some View {
        Grid(alignment: .leadingFirstTextBaseline, horizontalSpacing: normalizeWidth(12), verticalSpacing: normalizeHeight(4)) {
            // Başlıksız defter (P10 tahmin defteri, pilot `.olay`): başlık satırı yok.
            if !basliklar.isEmpty {
                GridRow {
                    ForEach(Array(basliklar.enumerated()), id: \.offset) { i, m in
                        hucre(m, .rdlSoluk, i: i, rol: .etiket)
                    }
                }
                .accessibilityElement(children: .combine)
            }
            ForEach(Array(satirlar.enumerated()), id: \.offset) { _, s in
                GridRow {
                    ForEach(Array(s.enumerated()), id: \.offset) { i, c in
                        if let b = c.rozet {
                            SKRozet(metin: c.metin, renk: c.renk, bicim: b)
                                .frame(minWidth: esnek.contains(i) ? 0 : nil, idealWidth: esnek.contains(i) ? normalizeWidth(Self.esnekAsgari) : nil,
                                       maxWidth: esnek.contains(i) ? .infinity : nil, alignment: hiza(i) == .leading ? .leading : .trailing)
                                .gridColumnAlignment(hiza(i))
                        } else {
                            hucre(c.metin, c.renk, i: i, rol: satirRolu ?? (i == 0 ? .etiket : .satirMetni), kalin: c.kalin)
                        }
                    }
                }
                .accessibilityElement(children: .combine)
            }
        }
    }

    private func hiza(_ i: Int) -> HorizontalAlignment {
        (i == 0 && esnek.contains(0)) || solaDayali.contains(i) ? .leading : .trailing
    }

    @ViewBuilder
    private func hucre(_ m: String, _ renk: Color, i: Int, rol: RDLYaziRolu, kalin: Bool = false) -> some View {
        if birimli.contains(i) {
            SKBirimIdealDuzeni(esnek: esnek.contains(i)) {
                Text(verbatim: m)
                    .rdlYazi(rol)
                    .fontWeight(kalin ? .semibold : nil)
                    .monospacedDigit()
                    .foregroundStyle(renk)
                    .skSatirSarar()
                // Ölçü kopyası: her birim kendi satırında → ideal eni en uzun birimin eni.
                Text(verbatim: m.split(separator: " ").joined(separator: "\n"))
                    .rdlYazi(rol)
                    .fontWeight(kalin ? .semibold : nil)
                    .monospacedDigit()
                    .fixedSize()
                    .hidden()
            }
            .frame(maxWidth: esnek.contains(i) ? .infinity : nil, alignment: hiza(i) == .leading ? .leading : .trailing)
            .gridColumnAlignment(hiza(i))
        } else if esnek.contains(i) {
            Text(verbatim: m)
                .rdlYazi(rol)
                .fontWeight(kalin ? .semibold : nil)
                .monospacedDigit()
                .foregroundStyle(renk)
                .skSatirSarar()
                .frame(minWidth: 0, idealWidth: normalizeWidth(Self.esnekAsgari), maxWidth: .infinity, alignment: hiza(i) == .leading ? .leading : .trailing)
                .gridColumnAlignment(hiza(i))
        } else {
            Text(verbatim: m)
                .rdlYazi(rol)
                .fontWeight(kalin ? .semibold : nil)
                .monospacedDigit()
                .foregroundStyle(renk)
                .skTekSatir()
                .fixedSize()   // doğal en: ölçek tabanına hiç inmez, komşu sütuna yapışmaz
                .gridColumnAlignment(hiza(i))
        }
    }
}
// SK-BIRIM-IDEALI:BAS
/// #455: okuma birimli hücrenin ölçüsü. İlk alt görünüm çizilen yazı (sarar), ikincisi gizli ölçü kopyası (her birim ayrı
/// satır). İdeal (öneri yok) ve en dar en = en uzun birim (+1 pt pay: birim kendi içinden harf harf bölünmesin); esnek
/// olmayan sütun bu ende sabit (birimler alt alta), esnek sütun öneri kadar. Sütun bu enin altına ezilmez, yazı kesilmez / küçülmez.
struct SKBirimIdealDuzeni: Layout {
    let esnek: Bool

    private func olcu(_ proposal: ProposedViewSize, _ subviews: Subviews) -> (en: CGFloat, enDar: CGFloat) {
        guard let ana = subviews.first else { return (0, 0) }
        let enDar = ((subviews.dropFirst().first?.sizeThatFits(.unspecified).width ?? 0) + 1).rounded(.up)
        guard let w = proposal.width else { return (enDar, enDar) }
        // Esnek olmayan sütun HEP en uzun birimin eninde: Grid onu doğal satır enine büyütüp esnek komşuyu birimin altına
        // ezmesin (ölçüldü: büyüyebilen saat sütunu 402 pt L'de ızgarayı kartın iki yanından taşırıyordu). Esnek sütun
        // öneri kadar, birimin altına inmez.
        return (esnek ? max(w, enDar) : enDar, enDar)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard let ana = subviews.first else { return .zero }
        let en = olcu(proposal, subviews).en
        guard en.isFinite else { return ana.sizeThatFits(.unspecified) }
        return CGSize(width: en, height: ana.sizeThatFits(ProposedViewSize(width: en, height: nil)).height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        subviews.first?.place(at: bounds.origin, anchor: .topLeading,
                              proposal: ProposedViewSize(width: bounds.width, height: bounds.height))
        for s in subviews.dropFirst() {
            s.place(at: bounds.origin, anchor: .topLeading, proposal: .zero)
        }
    }

    /// Hücre ilk satırının taban çizgisi Grid'in `.leadingFirstTextBaseline` hizasına katılsın.
    func explicitAlignment(of guide: VerticalAlignment, in bounds: CGRect, proposal: ProposedViewSize,
                           subviews: Subviews, cache: inout ()) -> CGFloat? {
        guard let ana = subviews.first else { return nil }
        let boyut = ProposedViewSize(width: bounds.width, height: bounds.height)
        if guide == .firstTextBaseline {
            return ana.dimensions(in: boyut)[VerticalAlignment.firstTextBaseline] + bounds.minY
        }
        if guide == .lastTextBaseline {
            return ana.dimensions(in: boyut)[VerticalAlignment.lastTextBaseline] + bounds.minY
        }
        return nil
    }
}
// SK-BIRIM-IDEALI:SON
// SK-DEFTER-IZGARASI:SON

// SK-KOTASYON-SARAR:BAS
/// #443: kotasyon etiketinin sarma ortamı. Varsayılan `false` (Terminal / LSA / LFK satırları tek satır sözleşmesinde);
/// Train dünyası (`SKDunyaSekmesi`, `dunya == .train`) ve Train vitrin kökleri `true` kurar.
private struct SKKotasyonEtiketiSararAnahtari: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    var skKotasyonEtiketiSarar: Bool {
        get { self[SKKotasyonEtiketiSararAnahtari.self] }
        set { self[SKKotasyonEtiketiSararAnahtari.self] = newValue }
    }
}
// SK-KOTASYON-SARAR:SON
