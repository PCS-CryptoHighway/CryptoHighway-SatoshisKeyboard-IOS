//
//  SKLfkGlyph.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · LFK eşya işareti (I5-a)
//
//  Prototip `components/lfa/LfaGlyph.tsx` portu: eşya türü başına bir işaret,
//  nadirlik rengiyle (rol — `SKLfkBicim.nadirlikRengi`, hex yok). 48×48
//  viewBox; Relic'te soluk hale. Tek `Canvas`, yeniden çizim yalnız girdi
//  değişince.
//

import SwiftUI

struct SKLfkGlyph: View, Equatable {
    let baseId: String
    let rarity: String
    var boy: CGFloat = 28

    var body: some View {
        let c = SKLfkBicim.nadirlikRengi(rarity)
        Canvas { ctx, size in
            let s = size.width / 48
            ctx.scaleBy(x: s, y: s)
            let cizgi = StrokeStyle(lineWidth: 2.5)
            if rarity == "relic" {
                ctx.fill(Path(ellipseIn: CGRect(x: 2, y: 2, width: 44, height: 44)), with: .color(c.opacity(0.16)))
            }
            switch baseId {
            case "lens":
                ctx.stroke(Path(ellipseIn: CGRect(x: 10, y: 10, width: 28, height: 28)), with: .color(c), style: cizgi)
                ctx.stroke(Path(ellipseIn: CGRect(x: 18, y: 18, width: 12, height: 12)), with: .color(c), style: cizgi)
                ctx.stroke(Self.cizgiler([(24, 4, 24, 10), (24, 38, 24, 44), (4, 24, 10, 24), (38, 24, 44, 24)]),
                           with: .color(c), style: cizgi)
            case "diode":
                ctx.stroke(Self.cizgiler([(8, 24, 20, 24), (30, 24, 40, 24), (30, 13, 30, 35), (36, 10, 42, 6), (38, 16, 44, 14)]),
                           with: .color(c), style: cizgi)
                var u = Path()
                u.move(to: CGPoint(x: 20, y: 14)); u.addLine(to: CGPoint(x: 20, y: 34)); u.addLine(to: CGPoint(x: 30, y: 24)); u.closeSubpath()
                ctx.fill(u, with: .color(c))
            case "sigil":
                ctx.stroke(Path(roundedRect: CGRect(x: 9, y: 9, width: 30, height: 30), cornerRadius: Self.sigilKosesi), with: .color(c), style: cizgi)
                ctx.fill(Self.yildiz, with: .color(c))
            case "heatsink":
                ctx.stroke(Path(roundedRect: CGRect(x: 8, y: 31, width: 32, height: 8), cornerRadius: Self.tabanKosesi), with: .color(c), style: cizgi)
                ctx.stroke(Self.cizgiler([(13, 31, 13, 13), (19, 31, 19, 8), (25, 31, 25, 13), (31, 31, 31, 8), (37, 31, 37, 14)]),
                           with: .color(c), style: cizgi)
            default: // scope
                ctx.stroke(Path(ellipseIn: CGRect(x: 9, y: 9, width: 30, height: 30)), with: .color(c), style: cizgi)
                ctx.stroke(Self.cizgiler([(24, 5, 24, 17), (24, 31, 24, 43), (5, 24, 17, 24), (31, 24, 43, 24)]),
                           with: .color(c), style: cizgi)
                ctx.fill(Path(ellipseIn: CGRect(x: 22, y: 22, width: 4, height: 4)), with: .color(c))
            }
        }
        .frame(width: boy, height: boy)
        .accessibilityHidden(true)
    }

    /// SVG `rx` değerleri — 48 birimlik viewBox'ın ÇİZİM koordinatı (ölçek
    /// `scaleBy` ile), arayüz köşesi değil; kap dilinin alfabesine girmez.
    private static let sigilKosesi: CGFloat = 5
    private static let tabanKosesi: CGFloat = 2

    private static func cizgiler(_ l: [(CGFloat, CGFloat, CGFloat, CGFloat)]) -> Path {
        var p = Path()
        for (x1, y1, x2, y2) in l {
            p.move(to: CGPoint(x: x1, y: y1))
            p.addLine(to: CGPoint(x: x2, y: y2))
        }
        return p
    }

    /// `M24 15l3 6 6.5 1-4.7 4.4 1.1 6.4L24 29.8l-5.9 3 1.1-6.4-4.7-4.4 6.5-1z`
    private static let yildiz: Path = {
        var p = Path()
        let n: [(CGFloat, CGFloat)] = [(24, 15), (27, 21), (33.5, 22), (28.8, 26.4), (29.9, 32.8), (24, 29.8),
                                       (18.1, 32.8), (19.2, 26.4), (14.5, 22), (21, 21)]
        p.move(to: CGPoint(x: n[0].0, y: n[0].1))
        for (x, y) in n.dropFirst() { p.addLine(to: CGPoint(x: x, y: y)) }
        p.closeSubpath()
        return p
    }()
}
