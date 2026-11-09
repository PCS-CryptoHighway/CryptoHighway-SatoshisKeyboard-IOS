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
    /// X97 #11: rayda çipin adı başlıktır (KEYBOARD); çekmeceden itilince satırın adı (SK INVENTORY).
    @Environment(\.skKabukIcinde) private var kabukIcinde
    private static let rayAdi = "KEYBOARD"
    private static let cekmeceAdi = "SK INVENTORY"

    var body: some View {
        ScrollView {
            SKM3KokIskeleti(dilAnahtari: kabukIcinde ? "sk.cip.keyboard" : "sk.cekmece.sk.inventory",
                            baslik: kabukIcinde ? Self.rayAdi : Self.cekmeceAdi,
                            bilgi: "inventory.nft", durum: yoklama.durum)
        }
        .skM3KokZemini()
        .task { await yoklama.yokla() }
    }
}
