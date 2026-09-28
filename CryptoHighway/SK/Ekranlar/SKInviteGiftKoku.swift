//
//  SKInviteGiftKoku.swift
//  CryptoHighway · Satoshi's Keyboard · M3 · INVITE & GIFT kökü (I4-K)
//
//  Bugün boş kök: başlık + ⓘ + dürüst OFFLINE (`SKM3KokIskeleti`).
//

import SwiftUI

struct SKInviteGiftKoku: View {
    var body: some View {
        ScrollView {
            SKM3KokIskeleti(dilAnahtari: "sk.cekmece.invite.gift", baslik: "INVITE & GIFT",
                            bilgi: "invite.page")
        }
        .skM3KokZemini()
    }
}
