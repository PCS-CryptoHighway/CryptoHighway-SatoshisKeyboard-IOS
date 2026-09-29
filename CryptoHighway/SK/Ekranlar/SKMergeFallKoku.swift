//
//  SKMergeFallKoku.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · MERGE FALL kökü (I5-0)
//
//  Bugün boş kök (çekmece satırı; SK Merge Fall): başlık + ⓘ + dürüst OFFLINE
//  (`SKM3KokIskeleti` — M3'ün boş kök iskeleti, ikinci iskelet doğmadı).
//

import SwiftUI

struct SKMergeFallKoku: View {
    var body: some View {
        ScrollView {
            SKM3KokIskeleti(dilAnahtari: "sk.cekmece.merge.fall", baslik: "MERGE FALL",
                            bilgi: "mf.page")
        }
        .skM3KokZemini()
    }
}
