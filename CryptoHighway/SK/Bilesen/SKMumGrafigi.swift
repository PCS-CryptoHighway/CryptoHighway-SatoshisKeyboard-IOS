//
//  SKMumGrafigi.swift
//  CryptoHighway · Satoshi's Keyboard · M3 · yerli mum grafiği (I4-B)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  Prototipin `CandleChart`i (LightweightCharts, web). Yığında TEK WKWebView
//  kuralı (M3-MIMARI-NOTU §6): LightweightCharts M1-D terminalinindir, ikinci
//  web view YOK — burası `Canvas`. Veri değişince çizer; kare saati YOK
//  (`surekli_kare_guard`: TimelineView kurulmaz, sakin grafik sıfır vergi).
//
//  ═══ ROLLER ═══════════════════════════════════════════════════════════════
//  Yükselen mum `rdlVeri`, düşen `rdlZarar` (renk rolü: kâr/zarar tek dil).
//  Yatay çizgiler: giriş (`rdlVurgu`, düz) · likidasyon (`rdlZarar`, kesik) —
//  prototipin `ChartLine`ı. Eksen yazısı yok; son fiyat sağda tek etiket.
//  Boş veri → hiçbir şey çizilmez (dürüst boşluk, sahte mum yok).
//
//  ═══ SON FİYAT ETİKETİ (K6 · I-K6-3) ════════════════════════════════════════
//  Eksenle aynı rol (K6-a): `$` yok, ayraç UYGULAMANIN dilinden (`SKSayi.
//  fiyatSayisi`, hane `fiyatBasamagi`): EN `83,600.00` · TR `83.600,00`.
//  Sağ pay sabit 54 pt değil, etiketin ÖLÇÜLEN genişliği + 8 pt: 9 karakterlik
//  `83.600,00` (≈ 57 pt) ya da `0,00001234` 54 pt'ye sığmıyordu → kırpılırdı.
//

import SwiftUI

struct SKMumCizgisi: Equatable, Identifiable {
    let fiyat: Double
    let renk: Color
    let baslik: String
    var kesik: Bool = false
    var id: String { baslik + String(fiyat) }
}

struct SKMumGrafigi: View {
    let mumlar: [SKMumDTO]
    var cizgiler: [SKMumCizgisi] = []
    /// Ekrana sığan mum sayısı; prototip son 120'yi çizer.
    var enFazla: Int = 120

    var body: some View {
        let dil = AppLocale.paraDili
        return Canvas(rendersAsynchronously: false) { ctx, boyut in
            let m = Array(mumlar.suffix(enFazla))
            guard let son = m.last, boyut.width > 8, boyut.height > 8 else { return }
            var en = m.map(\.low).min() ?? 0
            var ust = m.map(\.high).max() ?? 1
            for c in cizgiler { en = min(en, c.fiyat); ust = max(ust, c.fiyat) }
            let aralik = max(ust - en, max(abs(ust), 1e-9) * 1e-6)
            let ustPay: CGFloat = 6, altPay: CGFloat = 6
            let h = boyut.height - ustPay - altPay
            // Sağda son fiyat etiketi için yer: etiketin kendi genişliği + 8 pt.
            let sonRenk: Color = son.close >= son.open ? .rdlVeri : .rdlZarar
            let sonEtiket = ctx.resolve(Text(verbatim: SKSayi.fiyatSayisi(son.close, dil: dil))
                .font(.caption2.monospacedDigit().weight(.bold)).foregroundColor(sonRenk))
            let sagPay = ceil(sonEtiket.measure(in: boyut).width) + 8
            let w = boyut.width - sagPay
            func y(_ v: Double) -> CGFloat { ustPay + h - CGFloat((v - en) / aralik) * h }
            let adim = w / CGFloat(max(m.count, 1))
            let govdeGen = max(1.5, adim * 0.62)

            for (i, mum) in m.enumerated() {
                let x = adim * (CGFloat(i) + 0.5)
                let yukselen = mum.close >= mum.open
                let renk: Color = yukselen ? .rdlVeri : .rdlZarar
                var fitil = Path()
                fitil.move(to: CGPoint(x: x, y: y(mum.high)))
                fitil.addLine(to: CGPoint(x: x, y: y(mum.low)))
                ctx.stroke(fitil, with: .color(renk), lineWidth: 1)
                let ustY = y(max(mum.open, mum.close))
                let altY = y(min(mum.open, mum.close))
                let govde = CGRect(x: x - govdeGen / 2, y: ustY, width: govdeGen, height: max(1, altY - ustY))
                ctx.fill(Path(govde), with: .color(renk))
            }

            for c in cizgiler {
                var p = Path()
                p.move(to: CGPoint(x: 0, y: y(c.fiyat)))
                p.addLine(to: CGPoint(x: w, y: y(c.fiyat)))
                ctx.stroke(p, with: .color(c.renk.opacity(0.85)),
                           style: StrokeStyle(lineWidth: 1, dash: c.kesik ? [4, 3] : []))
                let etiket = Text(verbatim: c.baslik).font(.caption2.weight(.bold)).foregroundColor(c.renk)
                ctx.draw(etiket, at: CGPoint(x: 4, y: y(c.fiyat) - 7), anchor: .leading)
            }

            ctx.draw(sonEtiket, at: CGPoint(x: w + 4, y: y(son.close)), anchor: .leading)
        }
        .accessibilityHidden(true)
    }
}
