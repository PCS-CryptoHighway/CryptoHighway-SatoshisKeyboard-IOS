//
//  SKArenaDuelKoku.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · PVP kökü (I5-0)
//
//  Bugün boş kök (Terminal › Ranked rayı; Arena düellosu): başlık + ⓘ + dürüst OFFLINE
//  (`SKM3KokIskeleti` — M3'ün boş kök iskeleti, ikinci iskelet doğmadı).
//

import SwiftUI

struct SKArenaDuelKoku: View {
    var body: some View {
        ScrollView {
            SKM3KokIskeleti(dilAnahtari: "sk.cip.pvp", baslik: "PVP",
                            bilgi: "arena.duel")
        }
        .skM3KokZemini()
    }
}
