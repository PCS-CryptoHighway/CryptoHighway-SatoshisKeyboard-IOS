//
//  X60GenislikProbu.swift
//  CryptoHighway
//
//  X60 (Reader 2026-11-08) — Classic Pro'nun 375 pt karesi, YENİ HESAP AÇMADAN (orkestra 11-08: canlı Firebase'de uid
//  açmak canlı ortama yazmaktır). `-x60_375` (yalnız DEBUG): ölçek `Normalize.olcumBoyutu` ile iPhone SE'nin kullanılabilir
//  alanından (375 × 647) türetilir ve Pro kökü 375 pt genişlikte çizilir — aynı sim'in kendi oturumu, canlı veri.
//  Release'te gövde boştur; argüman yoksa dokunmaz.
//

import SwiftUI

struct X60GenislikProbu: ViewModifier {
    func body(content: Content) -> some View {
        #if DEBUG
        // Tek dal (kabuk kimliği, KARAR 119): argümansız `nil` çerçeve = dokunmaz.
        content
            .frame(width: Self.acik ? 375 : nil)
            .frame(maxWidth: Self.acik ? .infinity : nil)
        #else
        content
        #endif
    }

    #if DEBUG
    static let acik: Bool = {
        let a = ProcessInfo.processInfo.arguments.contains("-x60_375")
        if a { Normalize.olcumBoyutu = CGSize(width: 375, height: 647) }
        return a
    }()
    #endif
}

extension View {
    func x60GenislikProbu() -> some View { modifier(X60GenislikProbu()) }
}
