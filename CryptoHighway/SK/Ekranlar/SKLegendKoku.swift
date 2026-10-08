//
//  SKLegendKoku.swift
//  CryptoHighway · Satoshi's Keyboard · M3 · LEGEND kökü (I4-K)
//
//  Bugün boş kök: başlık + ⓘ + modül ucundan GERÇEK durum (`SKM3KokIskeleti`
//  + `SKM3KokYoklamasi`, TF 2009 K1).
//

import SwiftUI

struct SKLegendKoku: View {
    @State private var yoklama = SKM3KokYoklamasi(.legend)

    var body: some View {
        ScrollView {
            SKM3KokIskeleti(dilAnahtari: "sk.cip.legend", baslik: "LEGEND",
                            bilgi: "legend.page", durum: yoklama.durum, itilen: false)
        }
        .skM3KokZemini()
        .task { await yoklama.yokla() }
    }
}
