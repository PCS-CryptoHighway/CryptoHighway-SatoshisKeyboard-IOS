//
//  SKHallOfChampionsKoku.swift
//  CryptoHighway · Satoshi's Keyboard · M3 · HALL OF CHAMPIONS kökü (I4-K)
//
//  Bugün boş kök: başlık + ⓘ + modül ucundan GERÇEK durum (`SKM3KokIskeleti`
//  + `SKM3KokYoklamasi`, TF 2009 K1).
//

import SwiftUI

struct SKHallOfChampionsKoku: View {
    @State private var yoklama = SKM3KokYoklamasi(.hall)

    var body: some View {
        ScrollView {
            SKM3KokIskeleti(dilAnahtari: "sk.cip.hall.of.champions", baslik: "HALL OF CHAMPIONS",
                            bilgi: "hall.page", durum: yoklama.durum, yol: .hallOfChampions)
        }
        .skM3KokZemini()
        .task { await yoklama.yokla() }
    }
}
