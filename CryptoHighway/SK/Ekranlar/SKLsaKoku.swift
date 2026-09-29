//
//  SKLsaKoku.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · LSA kökü (I5-0)
//
//  Bugün boş kök (Terminal › Ranked rayı; odak seansı): başlık + ⓘ + dürüst OFFLINE
//  (`SKM3KokIskeleti` — M3'ün boş kök iskeleti, ikinci iskelet doğmadı).
//

import SwiftUI

struct SKLsaKoku: View {
    var body: some View {
        ScrollView {
            SKM3KokIskeleti(dilAnahtari: "sk.cip.lsa", baslik: "LSA",
                            bilgi: "lfa.focus")
        }
        .skM3KokZemini()
    }
}
