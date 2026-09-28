//
//  SKArcadeKoku.swift
//  CryptoHighway · Satoshi's Keyboard · M3 · ARCADE kökü (I4-K)
//
//  Bugün boş kök: başlık + ⓘ + dürüst OFFLINE (`SKM3KokIskeleti`).
//

import SwiftUI

struct SKArcadeKoku: View {
    var body: some View {
        ScrollView {
            SKM3KokIskeleti(dilAnahtari: "sk.cip.arcade", baslik: "ARCADE",
                            bilgi: "arcade.page")
        }
        .skM3KokZemini()
    }
}
