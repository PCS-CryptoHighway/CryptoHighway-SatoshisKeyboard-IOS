//
//  SKArenaRoyaleKoku.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · PVP ROYALE kökü (I5-0)
//
//  Bugün boş kök (çekmece satırı; Arena royale): başlık + ⓘ + dürüst OFFLINE
//  (`SKM3KokIskeleti` — M3'ün boş kök iskeleti, ikinci iskelet doğmadı).
//

import SwiftUI

struct SKArenaRoyaleKoku: View {
    var body: some View {
        ScrollView {
            SKM3KokIskeleti(dilAnahtari: "sk.cekmece.pvp.royale", baslik: "PVP ROYALE",
                            bilgi: "arena.royale")
        }
        .skM3KokZemini()
    }
}
