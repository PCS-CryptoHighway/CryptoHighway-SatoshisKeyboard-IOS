//
//  SKBaglanmaEgrisi.swift
//  CryptoHighway · Satoshi's Keyboard · M3 · bonding curve yolu (I4-B)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Token lansmanının eğrisi: yatay eksen toplanan sanal $ (0 → mezuniyet
//  eşiği), dikey eksen fiyat. Yol yalnız GERÇEK işlemlerden çizilir: sunucunun
//  şeridi (`tape`, son 60 işlem) ve eğrinin bugünkü noktası (`curve.raisedUsd`,
//  `curve.priceUsd`). Eğrinin formülü istemciye taşınmadı — istemcide para
//  matematiği yok (plan §0.3); geçmiş noktalar bugünkü noktadan GERİYE, her
//  işlemin kendi tutarıyla yürünerek bulunur (toplama/çıkarma, kural değil).
//
//  Veri değişince çizer; kare saati YOK. Mezuniyet çizgisi sağ kenar;
//  mezun/rug/expired hâllerinde eğri rengi rolünü giyer.
//

import SwiftUI

struct SKBaglanmaEgrisi: View {
    let egri: SKEgriDTO
    let serit: [SKLansmanIslemiDTO]
    /// `graduated · rugged · expired · …` — rengi seçer.
    let durum: String

    private var renk: Color {
        switch durum {
        case "graduated": return .rdlVeri
        case "rugged", "dumping": return .rdlZarar
        default: return .rdlVurgu
        }
    }

    /// (toplanan $, fiyat) noktaları, eskiden yeniye; sonuncusu eğrinin bugünü.
    private var noktalar: [CGPoint] {
        var toplanan = egri.raisedUsd
        var ters: [CGPoint] = [CGPoint(x: toplanan, y: egri.priceUsd)]
        for islem in serit.reversed() {
            toplanan -= islem.side == "buy" ? islem.quoteUsd : -islem.quoteUsd
            toplanan = max(0, toplanan)
            ters.append(CGPoint(x: toplanan, y: islem.price))
        }
        return ters.reversed()
    }

    var body: some View {
        Canvas(rendersAsynchronously: false) { ctx, boyut in
            guard boyut.width > 8, boyut.height > 8 else { return }
            let n = noktalar
            let hedef = max(egri.graduationUsd, egri.raisedUsd, 1e-9)
            let enY = min(n.map(\.y).min() ?? 0, egri.priceUsd)
            let ustY = max(n.map(\.y).max() ?? 1, egri.priceUsd)
            let aralik = max(ustY - enY, max(abs(ustY), 1e-9) * 0.2)
            let pay: CGFloat = 6
            func X(_ v: CGFloat) -> CGFloat { pay + CGFloat(v / hedef) * (boyut.width - pay * 2) }
            func Y(_ v: CGFloat) -> CGFloat { boyut.height - pay - CGFloat((v - enY) / aralik) * (boyut.height - pay * 2) }

            // Mezuniyet eşiği — sağ kenarda kesik dikey çizgi.
            var esik = Path()
            esik.move(to: CGPoint(x: X(hedef), y: pay))
            esik.addLine(to: CGPoint(x: X(hedef), y: boyut.height - pay))
            ctx.stroke(esik, with: .color(Color.rdlSoluk.opacity(0.5)), style: StrokeStyle(lineWidth: 1, dash: [3, 3]))

            // Dolan kısım — zemin bandı.
            let dolu = Path(CGRect(x: pay, y: pay, width: max(0, X(egri.raisedUsd) - pay), height: boyut.height - pay * 2))
            ctx.fill(dolu, with: .color(renk.opacity(0.08)))

            guard n.count >= 1 else { return }
            var yol = Path()
            for (i, p) in n.enumerated() {
                let q = CGPoint(x: X(p.x), y: Y(p.y))
                i == 0 ? yol.move(to: q) : yol.addLine(to: q)
            }
            if n.count >= 2 {
                ctx.stroke(yol, with: .color(renk), style: StrokeStyle(lineWidth: 2, lineJoin: .round))
            }
            // Bugünkü nokta.
            let son = CGPoint(x: X(CGFloat(egri.raisedUsd)), y: Y(CGFloat(egri.priceUsd)))
            ctx.fill(Path(ellipseIn: CGRect(x: son.x - 3.5, y: son.y - 3.5, width: 7, height: 7)), with: .color(renk))
        }
        .accessibilityHidden(true)
    }
}
