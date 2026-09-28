//
//  SKCouncilKoku.swift
//  CryptoHighway · Satoshi's Keyboard · M3 · COUNCIL kökü (I4-K)
//
//  Bugün boş kök: başlık + ⓘ + dürüst OFFLINE (`SKM3KokIskeleti`).
//

import SwiftUI

struct SKCouncilKoku: View {
    var body: some View {
        ScrollView {
            SKM3KokIskeleti(dilAnahtari: "sk.cip.council", baslik: "COUNCIL",
                            bilgi: "council.page")
        }
        .skM3KokZemini()
    }
}
