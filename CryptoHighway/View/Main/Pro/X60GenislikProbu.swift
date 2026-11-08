//
//  X60GenislikProbu.swift
//  CryptoHighway
//
//  X60 (Reader 2026-11-08) — Classic yüzeylerinin dar/orta genişlik karesi, YENİ HESAP AÇMADAN (orkestra 11-08: canlı
//  Firebase'de uid açmak canlı ortama yazmaktır). Yalnız DEBUG:
//    `-x60_375`             → 375 pt (iPhone SE)
//    `-x60_genislik <pt>`   → verilen genişlik (ör. 393 = 18 Pro, 402 = 17 Pro)
//  Ölçek `Normalize.olcumBoyutu` ile o cihazın kullanılabilir alanından türetilir ve sarılan yüzey o genişlikte çizilir —
//  aynı sim'in kendi oturumu, canlı veri. Sarılanlar: Pro kökü, Long sheet, `HeaderView` (her ekranın üst şeridi).
//  Release'te gövde boştur; argüman yoksa dokunmaz.
//

import SwiftUI

struct X60GenislikProbu: ViewModifier {
    func body(content: Content) -> some View {
        #if DEBUG
        // Tek dal (kabuk kimliği, KARAR 119): argümansız `nil` çerçeve = dokunmaz.
        content
            .frame(width: Self.genislik)
            .frame(maxWidth: Self.genislik == nil ? nil : .infinity)
        #else
        content
        #endif
    }

    #if DEBUG
    /// Ölçüm genişliği (pt) ya da `nil`. Yükseklik: güncel iPhone'ların kullanılabilir alanı (SE 647; çentikli ≈ genişlik × 1.93).
    static let genislik: CGFloat? = {
        let a = ProcessInfo.processInfo.arguments
        var g: CGFloat?
        if a.contains("-x60_375") { g = 375 }
        if let i = a.firstIndex(of: "-x60_genislik"), i + 1 < a.count, let d = Double(a[i + 1]) { g = CGFloat(d) }
        if let g { Normalize.olcumBoyutu = CGSize(width: g, height: g == 375 ? 647 : (g * 1.93).rounded()) }
        return g
    }()
    #endif
}

extension View {
    func x60GenislikProbu() -> some View { modifier(X60GenislikProbu()) }
}
