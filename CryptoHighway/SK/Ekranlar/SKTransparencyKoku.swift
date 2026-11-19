//
//  SKTransparencyKoku.swift
//  CryptoHighway · Satoshi's Keyboard · M3 · TRANSPARENCY kökü (I4-K)
//
//  Bugün boş kök: başlık + ⓘ + modül ucundan GERÇEK durum (`SKM3KokIskeleti`
//  + `SKM3KokYoklamasi`, TF 2009 K1).
//

import SwiftUI

struct SKTransparencyKoku: View {
    @State private var yoklama = SKM3KokYoklamasi(.seffaflik)

    var body: some View {
        ScrollView {
            SKM3KokIskeleti(dilAnahtari: "sk.cekmece.transparency", baslik: "TRANSPARENCY",
                            bilgi: "transparency.page", durum: yoklama.durum, yol: .transparency)
        }
        .skM3KokZemini()
        .task { await yoklama.yokla() }
    }
}
