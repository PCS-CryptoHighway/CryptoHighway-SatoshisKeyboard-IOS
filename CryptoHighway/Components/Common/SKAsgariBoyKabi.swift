//
//  SKAsgariBoyKabi.swift
//  CryptoHighway
//
//  X416 (TF 2017 son tarama 3 ✗5) — «en az şu boy, içerik uzunsa içeriğin boyu» kabı. `.frame(height:)` sabit boyu
//  içeriği SIKIŞTIRIR (büyük metinde küçültülebilir yazı küçülür); `.frame(minHeight:)` ise ideal öneride (kaydırma
//  kabının içi) çocuğu ideal boyuyla yerleştirir, içteki `Spacer` dolmaz → L'de yerleşim oynar. Bu kap iki dertten
//  de kaçar: boy = max(asgari, çocuğun o enindeki ideal boyu) ve çocuk o boyun TAMAMIYLA önerilir (Spacer doldurur).
//  L'de içerik asgariye sığar → `.frame(height: asgari)` ile piksel aynı. Layout emsali `SKEmirKutuDuzeni.SKOlcekliIdeal`.
//

import SwiftUI

struct SKAsgariBoyKabi: Layout {
    let boy: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard let s = subviews.first else { return CGSize(width: proposal.width ?? 0, height: boy) }
        let ideal = s.sizeThatFits(ProposedViewSize(width: proposal.width, height: nil))
        return CGSize(width: proposal.width ?? ideal.width, height: max(boy, ideal.height))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        subviews.first?.place(at: CGPoint(x: bounds.minX, y: bounds.minY), anchor: .topLeading,
                              proposal: ProposedViewSize(width: bounds.width, height: bounds.height))
    }
}

/// `SKAsgariBoyKabi` sarmalayıcısı: `.modifier(SKAsgariBoy(boy: …))`.
struct SKAsgariBoy: ViewModifier {
    let boy: CGFloat
    func body(content: Content) -> some View {
        SKAsgariBoyKabi(boy: boy) { content }
    }
}
