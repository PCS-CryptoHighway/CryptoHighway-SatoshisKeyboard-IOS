//
//  SKLegendKoku.swift
//  CryptoHighway · Satoshi's Keyboard · M3 · LEGEND kökü (I4-K)
//
//  Bugün boş kök: başlık + ⓘ + dürüst OFFLINE (`SKM3KokIskeleti`).
//

import SwiftUI

struct SKLegendKoku: View {
    var body: some View {
        ScrollView {
            SKM3KokIskeleti(dilAnahtari: "sk.cip.legend", baslik: "LEGEND",
                            bilgi: "legend.page", itilen: false)
        }
        .skM3KokZemini()
    }
}
