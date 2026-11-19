//
//  SKVoteKoku.swift
//  CryptoHighway · Satoshi's Keyboard · M3 · VOTE kökü (I4-K)
//
//  Bugün boş kök: başlık + ⓘ + modül ucundan GERÇEK durum (`SKM3KokIskeleti`
//  + `SKM3KokYoklamasi`, TF 2009 K1).
//

import SwiftUI

struct SKVoteKoku: View {
    @State private var yoklama = SKM3KokYoklamasi(.vote)

    var body: some View {
        ScrollView {
            SKM3KokIskeleti(dilAnahtari: "sk.cip.vote", baslik: "VOTE",
                            bilgi: "vote.page", durum: yoklama.durum, yol: .vote)
        }
        .skM3KokZemini()
        .task { await yoklama.yokla() }
    }
}
