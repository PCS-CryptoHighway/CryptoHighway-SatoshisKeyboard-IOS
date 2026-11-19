//
//  SKCouncilKoku.swift
//  CryptoHighway · Satoshi's Keyboard · M3 · COUNCIL kökü (I4-K)
//
//  Bugün boş kök: başlık + ⓘ + modül ucundan GERÇEK durum (`SKM3KokIskeleti`
//  + `SKM3KokYoklamasi`, TF 2009 K1).
//

import SwiftUI

struct SKCouncilKoku: View {
    @State private var yoklama = SKM3KokYoklamasi(.council)

    var body: some View {
        ScrollView {
            SKM3KokIskeleti(dilAnahtari: "sk.cip.council", baslik: "COUNCIL",
                            bilgi: "council.page", durum: yoklama.durum, yol: .council)
        }
        .skM3KokZemini()
        .task { await yoklama.yokla() }
    }
}
