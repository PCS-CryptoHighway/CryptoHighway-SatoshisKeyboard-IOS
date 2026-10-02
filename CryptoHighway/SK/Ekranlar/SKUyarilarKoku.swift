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
    var body: some View {
        ScrollView {
            SKM3KokIskeleti(dilAnahtari: "sk.cip.alerts", baslik: "ALERTS",
                            bilgi: "notify.page")
        }
        .skM3KokZemini()
    }
}
