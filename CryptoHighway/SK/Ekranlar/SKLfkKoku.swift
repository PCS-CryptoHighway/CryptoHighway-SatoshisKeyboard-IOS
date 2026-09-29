//
//  SKLfkKoku.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · LFK kökü (I5-0)
//
//  Bugün boş kök (çekmece satırı; LASER + LSA + eşyalar, bütün sayfa): başlık + ⓘ + dürüst OFFLINE
//  (`SKM3KokIskeleti` — M3'ün boş kök iskeleti, ikinci iskelet doğmadı).
//

import SwiftUI

struct SKLfkKoku: View {
    var body: some View {
        ScrollView {
            SKM3KokIskeleti(dilAnahtari: "sk.cekmece.lfk", baslik: "LFK",
                            bilgi: "lfa.page")
        }
        .skM3KokZemini()
    }
}
