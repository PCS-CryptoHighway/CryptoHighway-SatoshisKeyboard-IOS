//
//  SKEnvanterKoku.swift
//  CryptoHighway · Satoshi's Keyboard · Keyboard › Workshop KÖKÜ (I4-K2)
//
//  M0 `ROOT.kb = 'inventory'`: Keyboard dünyasının kökü SK Inventory'dir
//  (klavyeler · master · scroll'lar · kozmetikler). Bugün dürüst iskelet:
//  başlık + ⓘ + tek satır durum (`SKM3KokIskeleti`, M3/M4 kökleriyle aynı
//  rol). İçini I3-c doldurur; kök, yol ve ⓘ değişmez.
//

import SwiftUI

struct SKEnvanterKoku: View {
    @State private var yoklama = SKM3KokYoklamasi(.envanter)

    var body: some View {
        ScrollView {
            SKM3KokIskeleti(dilAnahtari: "sk.cekmece.sk.inventory", baslik: "SK INVENTORY",
                            bilgi: "inventory.nft", durum: yoklama.durum)
        }
        .skM3KokZemini()
        .task { await yoklama.yokla() }
    }
}
