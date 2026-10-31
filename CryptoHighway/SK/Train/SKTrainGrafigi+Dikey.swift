//
//  SKTrainGrafigi+Dikey.swift
//  CryptoHighway · Satoshi's Keyboard · Train grafiği dikey işaret katmanı (R3 I4 · Brif 546)
//
//  ═══ NE (R3-PLAN §1 5.3 · pilot P05-T030:483-498) ═══════════════════════════
//  Grafikte zaman çizgileri: işaret anı (amber kesik) · karar anı (veri kesik) +
//  karar noktası (veri, 3,5 pt). Zaman ve fiyat SUNUCUNUN (`gorunurDurum.iz`
//  flagT · decT · decP); konum grafik motorunun ölçeğinden (`SKGrafikCevirici`
//  `x(zamanSn:)` · `y(_:)`, LWC `timeToCoordinate` / `priceToCoordinate`).
//  Hesap yok: istemci yalnız yerleştirir. Mum dışında kalan an çizilmez.
//
//  ═══ SAHİPLİK ═════════════════════════════════════════════════════════════
//  `SKTrainGrafigi.swift` bu dalgada 545'in; orada yalnız iki kanca satırı var
//  (`dikeyler` parametresi + tek overlay çağrısı). Katman bu dosyada.
//

import SwiftUI

/// Grafikte bir zaman çizgisi (+ isteğe bağlı fiyat noktası). Renk temadan (`SKTemaHex` değil — SwiftUI katmanı).
struct SKTrainDikeyi: Equatable, Identifiable {
    let id: String
    /// UTC saniye (sunucunun ms anı / 1000).
    let zamanSn: TimeInterval
    /// Grafiğin mum aralığı (sn): LWC yalnız mum AÇILIŞINDA konum verir → an mum açılışına oturur, mum içi
    /// kesir komşu mumun konumuyla yerleşir (pilot `xAt`).
    let aralikSn: TimeInterval
    let rol: SKP05Sunum.Rol
    /// Karar noktası: bu anın fiyatı (sunucunun `decP`); `nil` = yalnız çizgi.
    var noktaFiyati: Double? = nil
}

/// Dikey çizgi katmanı: her `tetik` değişiminde (mum/ölçek) konumlar grafik motorundan yeniden okunur.
struct SKTrainDikeyKatmani: View {
    let dikeyler: [SKTrainDikeyi]
    let cevirici: SKGrafikCevirici
    /// Ölçek değişti sinyali (son mum · mum sayısı); değişince yeniden ölçülür.
    let tetik: Double

    @State private var konumlar: [String: (x: CGFloat, y: CGFloat?)] = [:]

    var body: some View {
        GeometryReader { geo in
            ForEach(dikeyler) { d in
                if let k = konumlar[d.id], k.x >= 0, k.x <= geo.size.width {
                    Path { p in
                        p.move(to: CGPoint(x: k.x, y: 0))
                        p.addLine(to: CGPoint(x: k.x, y: geo.size.height))
                    }
                    .stroke(d.rol.renk, style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
                    if let y = k.y, y >= 0, y <= geo.size.height {
                        Circle()
                            .fill(d.rol.renk)
                            .frame(width: 7, height: 7)
                            .position(x: k.x, y: y)
                    }
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .task(id: Anahtar(dikeyler: dikeyler, tetik: tetik)) { await olc() }
        // Denetim 546 K1 (544/545 K1 emsali): boyut değişince LWC yeniden yerleşir → bir runloop sonra yeniden ölç.
        .onGeometryChange(for: CGSize.self, of: { $0.size }) { _ in
            guard !dikeyler.isEmpty else { return }
            DispatchQueue.main.async { Task { await olc() } }
        }
    }

    @MainActor private func olc() async {
        var yeni: [String: (x: CGFloat, y: CGFloat?)] = [:]
        for d in dikeyler {
            guard d.aralikSn > 0 else { continue }
            let acilis = (d.zamanSn / d.aralikSn).rounded(.down) * d.aralikSn
            guard let x0 = await cevirici.x(zamanSn: acilis) else { continue }
            let kesir = (d.zamanSn - acilis) / d.aralikSn
            let x1 = await cevirici.x(zamanSn: acilis + d.aralikSn)
            let x = x1.map { x0 + ($0 - x0) * CGFloat(kesir) } ?? x0
            var y: CGFloat?
            if let f = d.noktaFiyati { y = await cevirici.y(f) }
            yeni[d.id] = (x, y)
        }
        konumlar = yeni
    }

    private struct Anahtar: Equatable {
        let dikeyler: [SKTrainDikeyi]
        let tetik: Double
    }
}
