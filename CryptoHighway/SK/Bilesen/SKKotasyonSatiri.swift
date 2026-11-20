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
            HStack(alignment: .firstTextBaseline, spacing: normalize(6)) {
                Text(verbatim: etiket)
                    .rdlYazi(.satirMetni)
                    .foregroundStyle(Color.rdlSoluk)
                    .skSatirSarar()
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
        } else {
            tekSatir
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

// SK-DEFTER-IZGARASI:BAS
/// #446 ek (TF 2017 son tarama 8 AX1 EN P18 «N SHARE» bitişik): pilot `.defter` ızgarası (P15 / P16 karne, P18 piyasa
/// tablosu — tek rol). Önce sayı sütunları SABİT genişlikteydi (40 / 48 / 64 / 84 pt); AX1'de başlık sütundan taşıp
/// komşusuna yapışıyor ya da 0,76'ya küçülüyordu. Şimdi tek `Grid`: sayı sütunları DOĞAL eninde, sağa dayalı, sütun arası
/// 12 pt (P03 üçlüsü kalıbı); ilk sütun kalan eni alır ve SARAR. Başlık satırı da aynı sütunlarda. Kesme / küçültme yok.
struct SKDefterIzgarasi: View {
    struct Hucre {
        let metin: String
        let renk: Color
    }

    let basliklar: [String]
    let satirlar: [[Hucre]]
    /// Satır hücrelerinin rolü; `nil` → pilot `.defter` (ilk sütun `.etiket`, sayılar `.satirMetni`). P16 son itkiler `.satir`.
    var satirRolu: RDLYaziRolu? = nil

    var body: some View {
        Grid(alignment: .leadingFirstTextBaseline, horizontalSpacing: normalizeWidth(12), verticalSpacing: normalizeHeight(4)) {
            GridRow {
                ForEach(Array(basliklar.enumerated()), id: \.offset) { i, m in
                    hucre(m, .rdlSoluk, i: i, rol: .etiket)
                }
            }
            .accessibilityElement(children: .combine)
            ForEach(Array(satirlar.enumerated()), id: \.offset) { _, s in
                GridRow {
                    ForEach(Array(s.enumerated()), id: \.offset) { i, c in
                        hucre(c.metin, c.renk, i: i, rol: satirRolu ?? (i == 0 ? .etiket : .satirMetni))
                    }
                }
                .accessibilityElement(children: .combine)
            }
        }
    }

    @ViewBuilder
    private func hucre(_ m: String, _ renk: Color, i: Int, rol: RDLYaziRolu) -> some View {
        if i == 0 {
            Text(verbatim: m)
                .rdlYazi(rol)
                .monospacedDigit()
                .foregroundStyle(renk)
                .skSatirSarar()
                .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            Text(verbatim: m)
                .rdlYazi(rol)
                .monospacedDigit()
                .foregroundStyle(renk)
                .skTekSatir()
                .fixedSize()   // doğal en: ölçek tabanına hiç inmez, komşu sütuna yapışmaz
                .gridColumnAlignment(.trailing)
        }
    }
}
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
