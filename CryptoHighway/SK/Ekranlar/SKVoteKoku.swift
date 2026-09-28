//
//  SKVoteKoku.swift
//  CryptoHighway · Satoshi's Keyboard · M3 · VOTE kökü (I4-K)
//
//  Bugün boş kök: başlık + ⓘ + dürüst OFFLINE (`SKM3KokIskeleti`).
//

import SwiftUI

struct SKVoteKoku: View {
    var body: some View {
        ScrollView {
            SKM3KokIskeleti(dilAnahtari: "sk.cip.vote", baslik: "VOTE",
                            bilgi: "vote.page")
        }
        .skM3KokZemini()
    }
}
