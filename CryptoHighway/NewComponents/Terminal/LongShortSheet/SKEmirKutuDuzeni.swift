//
//  SKEmirKutuDuzeni.swift
//  CryptoHighway
//
//  X369 (denetim tur 16 şart 3) — emir sayfasında «$ ile Öde» ve «Limit Fiyat» kutuları AYNI ROL: iki sayı aynı boyda
//  çizilir ve hiçbir metin boyunda kesilmez. Kalıp `ViewThatFits` basamakları (emsal `SKPozisyonPaneli.swift:279`
//  «sığmazsa iki satır»; `Layout` emsali `SKIzKodu.swift:693` `SKAkisDuzeni`):
//    1. yan yana, iki kutu EŞİT yarım genişlikte, ortak punto 32 → 28 → 24 (iki sayı hep aynı boyda),
//    2. sığmazsa alt alta, tam genişlik, punto 32 (ölçek 1),
//    3. son çare alt alta + `minimumScaleFactor(0.5)` (yalnız en büyük erişilebilirlik boylarında 7+ haneli fiyat).
//  `ViewThatFits` adayın İDEAL genişliğini ölçer; bu iki düzen ideal genişliği kararın doğru sorusuna çevirir.
//

import SwiftUI

/// İki kutu eşit yarım genişlikte, yükseklik uzun olanın boyu. İdeal genişlik = 2 × (en geniş kutunun ideali) + aralık:
/// `ViewThatFits` yan yana dizilimi yalnız GENİŞ olan kutu yarıma sığıyorsa seçer (eşit yarım varsayımı ölçüme girer).
struct SKEsitIkiliDuzen: Layout {
    let aralik: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard !subviews.isEmpty else { return .zero }
        let n = CGFloat(subviews.count)
        guard let w = proposal.width else {
            let idealler = subviews.map { $0.sizeThatFits(.unspecified) }
            let enGenis = idealler.map(\.width).max() ?? 0
            return CGSize(width: enGenis * n + aralik * (n - 1), height: idealler.map(\.height).max() ?? 0)
        }
        let pay = max(0, (w - aralik * (n - 1)) / n)
        let boy = subviews.map { $0.sizeThatFits(ProposedViewSize(width: pay, height: nil)).height }.max() ?? 0
        return CGSize(width: w, height: boy)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let n = CGFloat(subviews.count)
        let pay = max(0, (bounds.width - aralik * (n - 1)) / n)
        var x = bounds.minX
        for s in subviews {
            s.place(at: CGPoint(x: x, y: bounds.minY), anchor: .topLeading,
                    proposal: ProposedViewSize(width: pay, height: bounds.height))
            x += pay + aralik
        }
    }
}

/// Tek çocuk: ideal genişliği `oran` kadar bildirir (somut öneride çocuğun kendi ölçüsü). Kutunun hapı
/// (`minimumScaleFactor(oran)` taşıyan tek satır) kararda «en az okunur boyuyla» sayılır: hap ancak eşiğin üstünde
/// sığıyorsa yan yana seçilir; sığmıyorsa dizilim alt alta düşer ve hap tam genişlikte kesilmez.
struct SKOlcekliIdeal: Layout {
    let oran: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard let s = subviews.first else { return .zero }
        if proposal.width == nil {
            let b = s.sizeThatFits(proposal)
            return CGSize(width: b.width * oran, height: b.height)
        }
        return s.sizeThatFits(proposal)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        subviews.first?.place(at: CGPoint(x: bounds.midX, y: bounds.midY), anchor: .center,
                              proposal: ProposedViewSize(width: bounds.width, height: bounds.height))
    }
}

/// Kutu hapının ideal genişliği eşik (0,7) ile: `SKOlcekliIdeal` sarmalayıcısı.
struct SKHapIdeali: ViewModifier {
    func body(content: Content) -> some View {
        SKOlcekliIdeal(oran: 0.7) { content }
    }
}
