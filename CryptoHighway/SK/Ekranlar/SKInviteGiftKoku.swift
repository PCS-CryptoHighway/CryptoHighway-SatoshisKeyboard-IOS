//
//  SKInviteGiftKoku.swift
//  CryptoHighway · Satoshi's Keyboard · M3 · INVITE & GIFT kökü (I4-K)
//
//  Bugün boş kök: başlık + ⓘ + modül ucundan GERÇEK durum (`SKM3KokIskeleti`
//  + `SKM3KokYoklamasi`, TF 2009 K1).
//

import SwiftUI

struct SKInviteGiftKoku: View {
    @State private var yoklama = SKM3KokYoklamasi(.davetHediye)

    var body: some View {
        ScrollView {
            SKM3KokIskeleti(dilAnahtari: "sk.cekmece.invite.gift", baslik: "INVITE & GIFT",
                            bilgi: "invite.page", durum: yoklama.durum, yol: .inviteGift)
        }
        .skM3KokZemini()
        .task { await yoklama.yokla() }
    }
}
