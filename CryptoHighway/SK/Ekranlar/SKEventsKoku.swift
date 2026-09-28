//
//  SKEventsKoku.swift
//  CryptoHighway · Satoshi's Keyboard · M3 · EVENTS kökü (I4-K)
//
//  Bugün boş kök: başlık + ⓘ + dürüst OFFLINE (`SKM3KokIskeleti`).
//

import SwiftUI

struct SKEventsKoku: View {
    var body: some View {
        ScrollView {
            SKM3KokIskeleti(dilAnahtari: "sk.cip.events", baslik: "EVENTS",
                            bilgi: "events.page")
        }
        .skM3KokZemini()
    }
}
