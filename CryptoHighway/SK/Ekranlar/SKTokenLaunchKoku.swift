//
//  SKTokenLaunchKoku.swift
//  CryptoHighway · Satoshi's Keyboard · M3 · TOKEN LAUNCH kökü (I4-K)
//
//  Bugün boş kök: başlık + ⓘ + dürüst OFFLINE (`SKM3KokIskeleti`).
//

import SwiftUI

struct SKTokenLaunchKoku: View {
    var body: some View {
        ScrollView {
            SKM3KokIskeleti(dilAnahtari: "sk.cekmece.token.launch", baslik: "TOKEN LAUNCH",
                            bilgi: "launch.page")
        }
        .skM3KokZemini()
    }
}
