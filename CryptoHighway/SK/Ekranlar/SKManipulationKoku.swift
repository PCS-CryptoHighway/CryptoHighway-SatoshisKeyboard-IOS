//
//  SKManipulationKoku.swift
//  CryptoHighway · Satoshi's Keyboard · M3 · MANIPULATION kökü (I4-K)
//
//  Bugün boş kök: başlık + ⓘ + dürüst OFFLINE (`SKM3KokIskeleti`).
//

import SwiftUI

struct SKManipulationKoku: View {
    var body: some View {
        ScrollView {
            SKM3KokIskeleti(dilAnahtari: "sk.cip.manipulation", baslik: "MANIPULATION",
                            bilgi: "manip.page")
        }
        .skM3KokZemini()
    }
}
