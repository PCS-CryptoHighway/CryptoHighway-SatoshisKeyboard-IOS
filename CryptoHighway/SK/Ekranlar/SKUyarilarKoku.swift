//
//  SKUyarilarKoku.swift
//  CryptoHighway · Satoshi's Keyboard · Signal › ALERTS kökü (I4-K2)
//
//  M0 `sig-alerts`: "three moments only" anahtarı + SK·AI koşulları + CH
//  bildirim özeti. Bugün dürüst iskelet (`SKM3KokIskeleti`); içini SK·AI
//  uyarıları dilimi doldurur. CH bildirimleri Pro › NOTIFICATIONS'ta aynen.
//

import SwiftUI

struct SKUyarilarKoku: View {
    @State private var yoklama = SKM3KokYoklamasi(.uyarilar)

    var body: some View {
        ScrollView {
            SKM3KokIskeleti(dilAnahtari: "sk.cip.alerts", baslik: "ALERTS",
                            bilgi: "notify.page", durum: yoklama.durum, yol: .skUyarilar)
        }
        .skM3KokZemini()
        .task { await yoklama.yokla() }
    }
}
