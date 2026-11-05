//
//  SKTrainGrafigi+IkiCizgi.swift
//  CryptoHighway · Satoshi's Keyboard · Train grafiği — İKİ ÇİZGİ kipi (P10 «Correlation», plan §2 kare 2 · §4 S6)
//
//  ═══ NE ═══════════════════════════════════════════════════════════════════
//  İki coinin normalleştirilmiş kapanış çizgisi (ilk = 100, SUNUCU böler; KARAR 61) + 15 · 30 · 90 gün pencerelerinin
//  başında kesik dikey çizgi ve altta gün etiketi (pilot `drawChart` :529; konum = sunucunun bar zamanı `seri.t[n − w]`,
//  P10-PLAN K3 bağlayıcı). Veri YALNIZ parametreden: kendi `klines`'ı yok, canlı tik yok, WKWebView yok (tek
//  WKWebView kuralı, §3 ders 13). LWC mum yolu (`SKTrainGrafigi`) dokunulmadı — beş dersin varsayılanları birebir.
//
//  ═══ ROL ══════════════════════════════════════════════════════════════════
//  A serisi veri rolü · B serisi ikinci veri tonu (KARAR 142'nin ikinci yazılı istisnası, §4 S6) · dikey çizgi soluk
//  kesik (çizgi rolü) · gün etiketi ölçek etiketi rolü. Yeni renk rolü yok.
//

import SwiftUI

extension SKTrainGrafigi {
    /// İki çizgi verisi (önizlemenin `seri`si) + pencere başları.
    struct IkiCizgiVerisi: Equatable {
        let t: [Double]
        let a: [Double]
        let b: [Double]
        /// (gün, bar zamanı ms) — `SKP10Saf.dikeyler`.
        let dikeyler: [Dikey]

        struct Dikey: Equatable {
            let gun: Int
            let zamanMs: Double
        }

        var gecerli: Bool { t.count >= 2 && a.count == t.count && b.count == t.count }
    }

    /// İki çizgi kipi: Canvas (kendi kaynağı yok). `cevrimdisi` = soluk çizim (OFFLINE; veri yine sunucunun son okuması).
    struct IkiCizgi: View {
        let veri: IkiCizgiVerisi
        let baslikA: String
        let baslikB: String
        var cevrimdisi = false

        var body: some View {
            VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                HStack(spacing: normalizeWidth(12)) {
                    lejant(baslikA, Self.renkA)
                    lejant(baslikB, Self.renkB)
                }
                GeometryReader { geo in
                    let alan = CGRect(x: 0, y: 0, width: geo.size.width, height: geo.size.height - normalizeHeight(16))
                    ZStack(alignment: .topLeading) {
                        Canvas { c, _ in
                            guard veri.gecerli, let olc = Self.olcek(veri, alan: alan) else { return }
                            for d in veri.dikeyler {
                                let x = olc.x(d.zamanMs)
                                var p = Path()
                                p.move(to: CGPoint(x: x, y: alan.minY))
                                p.addLine(to: CGPoint(x: x, y: alan.maxY))
                                c.stroke(p, with: .color(Color.rdlSoluk), style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
                            }
                            c.stroke(Self.yol(veri.t, veri.a, olc), with: .color(Self.renkA), lineWidth: 1.5)
                            c.stroke(Self.yol(veri.t, veri.b, olc), with: .color(Self.renkB), lineWidth: 1.5)
                        }
                        if veri.gecerli, let olc = Self.olcek(veri, alan: alan) {
                            ForEach(veri.dikeyler, id: \.gun) { d in
                                Text(verbatim: SKSayi.sayi(Double(d.gun), hane: 0, dil: AppLocale.paraDili))
                                    .rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
                                    .position(x: olc.x(d.zamanMs), y: alan.maxY + normalizeHeight(8))
                            }
                        }
                    }
                }
                .opacity(cevrimdisi ? 0.45 : 1)
            }
            .frame(height: normalize(240))
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(verbatim: baslikA + " · " + baslikB))
        }

        static var renkA: Color { .rdlVeri }
        static var renkB: Color { Color.rdlVeri.opacity(0.5) }

        private func lejant(_ ad: String, _ renk: Color) -> some View {
            HStack(spacing: normalizeWidth(4)) {
                Capsule().fill(renk).frame(width: normalize(14), height: normalizeHeight(3))
                Text(verbatim: ad).rdlYazi(.etiket).foregroundStyle(Color.rdlSoluk).skTekSatir()
            }
        }

        /// Zaman → x (ilk..son bar), değer → y (iki serinin ortak min..max, %4 pay). Biçim dönüşümü, hesap değil.
        struct Olcek {
            let t0: Double
            let t1: Double
            let v0: Double
            let v1: Double
            let alan: CGRect

            func x(_ t: Double) -> CGFloat { alan.minX + alan.width * CGFloat((t - t0) / (t1 - t0)) }
            func y(_ v: Double) -> CGFloat { alan.maxY - alan.height * CGFloat((v - v0) / (v1 - v0)) }
        }

        static func olcek(_ v: IkiCizgiVerisi, alan: CGRect) -> Olcek? {
            guard let t0 = v.t.first, let t1 = v.t.last, t1 > t0, alan.width > 0, alan.height > 0 else { return nil }
            let hepsi = v.a + v.b
            guard let mn = hepsi.min(), let mx = hepsi.max() else { return nil }
            let pay = Swift.max((mx - mn) * 0.04, 0.5)
            return Olcek(t0: t0, t1: t1, v0: mn - pay, v1: mx + pay, alan: alan)
        }

        static func yol(_ t: [Double], _ s: [Double], _ o: Olcek) -> Path {
            var p = Path()
            for (i, v) in s.enumerated() where i < t.count {
                let n = CGPoint(x: o.x(t[i]), y: o.y(v))
                if i == 0 { p.move(to: n) } else { p.addLine(to: n) }
            }
            return p
        }
    }
}
