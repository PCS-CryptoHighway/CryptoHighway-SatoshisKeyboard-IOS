//
//  SKParcacikKatmani.swift
//  CryptoHighway · Satoshi's Keyboard (M1-C4)
//
//  PARÇACIK HOST'U — her kutlamanın tek tam ekran tuvali
//  ====================================================
//
//  Prototipin `fx/particles.tsx`i: köz, kıvılcım, tuş konfetisi, buhar. Fizik
//  çekirdekte (`SKParcacikFizigi`), boya çekirdekte (`SKParcacikBoyasi`);
//  ikisi de `sk_cekirdek_guard`da prototiple alan alan eşli. Bu dosya yalnız
//  (1) havuzu, (2) çizimi, (3) kare saatini taşır.
//
//  ═══ KARE KAPISI (`surekli_kare_guard` S1) ════════════════════════════════
//  Prototip `requestAnimationFrame`i yalnız parçacık varken döndürür ve son
//  parçacık ölünce durur. Burada da `TimelineView(.animation(paused:))`
//  havuz BOŞKEN duraklar: uyanışın sakin anlarında 120 Hz vergisi yok.
//
//  ═══ KOORDİNAT ════════════════════════════════════════════════════════════
//  `yay(... nokta:)` KÜRESEL (`.global`) noktayı alır — prototipin
//  `getBoundingClientRect()` merkezi. Katman `ignoresSafeArea` ile tam ekran
//  ve kendi küresel orijinini çizimde çıkarır; yani çağıran katmanın nerede
//  durduğunu bilmek zorunda değil.
//
//  ═══ AZALTILMIŞ HAREKET ═══════════════════════════════════════════════════
//  Prototip sayıyı dörtte bire indirir; karar çekirdekte, burada
//  `UIAccessibility.isReduceMotionEnabled` ile uygulanır.
//
//  ⚠ Dokunmayı ASLA yutmaz (`allowsHitTesting(false)`): tuvalin altındaki
//    klavye ve tuşlar aynı karede basılabilir kalır.
//

import SwiftUI
import UIKit

/// Tek havuz. `@Observable` yalnız `akiyor` bayrağı içindir — kare saatini
/// açıp kapatan tek alan. Parçacık dizisi GÖZLENMEZ (her kare değişir; gözlense
/// her kare gövde yeniden değerlendirilirdi); tuval onu kare saatinde okur.
@MainActor
@Observable
final class SKParcacikHavuzu {
    static let ortak = SKParcacikHavuzu()

    private(set) var akiyor = false
    @ObservationIgnored private(set) var parcaciklar: [SKParcacik] = []
    @ObservationIgnored private var sonAn: Date?
    @ObservationIgnored private var gurultu = SKSistemGurultusu()

    /// Prototipin `emit(kind, x, y, count, power)`i. `nokta` küresel.
    func yay(_ tur: SKParcacikTuru, nokta: CGPoint, sayi: Int, guc: Double) {
        let yeni = SKParcacikFizigi.uret(
            tur: tur, x: Double(nokta.x), y: Double(nokta.y), sayi: sayi, guc: guc,
            azaltilmisHareket: UIAccessibility.isReduceMotionEnabled,
            mevcut: parcaciklar.count, gurultu: &gurultu)
        guard !yeni.isEmpty else { return }
        parcaciklar += yeni
        if !akiyor {
            sonAn = nil
            akiyor = true
        }
    }

    /// Kare saatinin tek adımı: fizik ilerler, boşalınca saat durur.
    func ilerle(_ an: Date) {
        let dt = sonAn.map { an.timeIntervalSince($0) } ?? 0
        sonAn = an
        guard dt > 0 else { return }
        parcaciklar = SKParcacikFizigi.adim(parcaciklar, dt: dt, gurultu: &gurultu)
        if parcaciklar.isEmpty {
            // Çizim sırasında gözlenen alanı yazmamak için bir sonraki tura.
            Task { @MainActor in if self.parcaciklar.isEmpty { self.akiyor = false } }
        }
    }

    /// Köz titremesi gibi çizim anı rastgeleliği (prototip `Math.random()`).
    func rastgele() -> Double { gurultu.sonraki() }
}

/// Tam ekran tuval. Uyanış kökünün ZStack'inde en üstte durur.
struct SKParcacikKatmani: View {
    let havuz: SKParcacikHavuzu

    private static let boya = SKParcacikBoyasi.prototip
    private static let kozSicak = Color(hex: boya.kozSicak)
    private static let kozSoguk = Color(hex: boya.kozSoguk)
    private static let kozGolge = Color(hex: boya.kozGolge)
    private static let kivilcim = Color(hex: boya.kivilcim)
    private static let kivilcimGolge = Color(hex: boya.kivilcimGolge)
    private static let tusZemin = Color(hex: boya.tusZemin)
    private static let tusKenar = Color(hex: boya.tusKenar)
    private static let tusHarf = Color(hex: boya.tusHarf)
    private static let buhar = Color(hex: boya.buhar)

    var body: some View {
        GeometryReader { geo in
            let orijin = geo.frame(in: .global).origin
            TimelineView(.animation(paused: !havuz.akiyor)) { baglam in
                Canvas { ctx, _ in
                    havuz.ilerle(baglam.date)
                    ctx.translateBy(x: -orijin.x, y: -orijin.y)
                    for p in havuz.parcaciklar { ciz(p, &ctx) }
                }
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func ciz(_ p: SKParcacik, _ ctx: inout GraphicsContext) {
        let b = Self.boya
        let k = SKParcacikFizigi.kalanOran(p)
        let x = CGFloat(p.x), y = CGFloat(p.y), s = CGFloat(p.boy)
        switch p.tur {
        case .ember:
            var c = ctx
            c.opacity = k * (b.kozOpaklikTaban + havuz.rastgele() * b.kozOpaklikOynak)
            c.addFilter(.shadow(color: Self.kozGolge, radius: CGFloat(b.kozBulanik) / 2))
            c.fill(Path(ellipseIn: CGRect(x: x - s, y: y - s, width: s * 2, height: s * 2)),
                   with: .color(k > b.kozEsik ? Self.kozSicak : Self.kozSoguk))
        case .spark:
            var c = ctx
            c.opacity = k
            c.addFilter(.shadow(color: Self.kivilcimGolge, radius: CGFloat(b.kivilcimBulanik) / 2))
            var yol = Path()
            yol.move(to: CGPoint(x: x, y: y))
            yol.addLine(to: CGPoint(x: x - CGFloat(p.vx * b.kivilcimIz), y: y - CGFloat(p.vy * b.kivilcimIz)))
            c.stroke(yol, with: .color(Self.kivilcim), lineWidth: s)
        case .keycap:
            var c = ctx
            c.opacity = min(1, k * b.tusOpaklikCarpani)
            c.translateBy(x: x, y: y)
            c.rotate(by: .radians(p.aci))
            let kare = Path(roundedRect: CGRect(x: -s / 2, y: -s / 2, width: s, height: s),
                            cornerRadius: CGFloat(b.tusKose))
            c.fill(kare, with: .color(Self.tusZemin))
            c.stroke(kare, with: .color(Self.tusKenar), lineWidth: CGFloat(b.tusKenarKalinlik))
            // Konfeti harfi oyuncuya okunan METİN değil, kapağın içine sığması
            // gereken bir glif (`₿`, `#`, `S`…) — klavye kapağıyla aynı yardımcı
            // (mono 700, Dynamic Type ile değil kapakla ölçeklenir).
            let harf = Text(verbatim: p.karakter)
                .font(SKKlavyeRenk.harfYazisi((s * CGFloat(b.tusHarfOrani)).rounded()))
                .foregroundColor(Self.tusHarf)
            c.draw(harf, at: CGPoint(x: 0, y: 1), anchor: .center)
        case .steam:
            var c = ctx
            c.opacity = k * b.buharOpaklik
            let r = s * CGFloat(b.buharTaban - k * b.buharCarpan)
            c.fill(Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)),
                   with: .color(Self.buhar))
        }
    }
}
