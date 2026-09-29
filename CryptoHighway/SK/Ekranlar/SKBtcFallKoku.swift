//
//  SKBtcFallKoku.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · BTC FALL kökü (I5-0)
//
//  Bugün boş kök (Pro rayı; CH BTC Fall (SpriteKit)): başlık + ⓘ + dürüst OFFLINE
//  (`SKM3KokIskeleti` — M3'ün boş kök iskeleti, ikinci iskelet doğmadı).
//

import SwiftUI

struct SKBtcFallKoku: View {
    var body: some View {
        ScrollView {
            SKM3KokIskeleti(dilAnahtari: "sk.cip.btc.fall", baslik: "BTC FALL",
                            bilgi: nil)
        }
        .skM3KokZemini()
    }
}
