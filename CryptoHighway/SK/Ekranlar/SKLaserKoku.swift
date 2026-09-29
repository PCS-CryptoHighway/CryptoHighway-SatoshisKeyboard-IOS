//
//  SKLaserKoku.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · LASER kökü (I5-0)
//
//  Bugün boş kök (Keyboard › Workshop rayı; refleks oyunu): başlık + ⓘ + dürüst OFFLINE
//  (`SKM3KokIskeleti` — M3'ün boş kök iskeleti, ikinci iskelet doğmadı).
//

import SwiftUI

struct SKLaserKoku: View {
    var body: some View {
        ScrollView {
            SKM3KokIskeleti(dilAnahtari: "sk.cip.laser", baslik: "LASER",
                            bilgi: "lfa.reflex")
        }
        .skM3KokZemini()
    }
}
