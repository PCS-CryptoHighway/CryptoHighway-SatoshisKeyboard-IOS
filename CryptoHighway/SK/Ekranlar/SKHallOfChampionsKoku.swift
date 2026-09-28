//
//  SKHallOfChampionsKoku.swift
//  CryptoHighway · Satoshi's Keyboard · M3 · HALL OF CHAMPIONS kökü (I4-K)
//
//  Bugün boş kök: başlık + ⓘ + dürüst OFFLINE (`SKM3KokIskeleti`).
//

import SwiftUI

struct SKHallOfChampionsKoku: View {
    var body: some View {
        ScrollView {
            SKM3KokIskeleti(dilAnahtari: "sk.cip.hall.of.champions", baslik: "HALL OF CHAMPIONS",
                            bilgi: "hall.page")
        }
        .skM3KokZemini()
    }
}
