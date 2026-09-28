//
//  SKTransparencyKoku.swift
//  CryptoHighway · Satoshi's Keyboard · M3 · TRANSPARENCY kökü (I4-K)
//
//  Bugün boş kök: başlık + ⓘ + dürüst OFFLINE (`SKM3KokIskeleti`).
//

import SwiftUI

struct SKTransparencyKoku: View {
    var body: some View {
        ScrollView {
            SKM3KokIskeleti(dilAnahtari: "sk.cekmece.transparency", baslik: "TRANSPARENCY",
                            bilgi: "transparency.page")
        }
        .skM3KokZemini()
    }
}
