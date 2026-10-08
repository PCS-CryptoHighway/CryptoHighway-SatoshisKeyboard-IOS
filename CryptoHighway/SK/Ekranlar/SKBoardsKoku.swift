//
//  SKBoardsKoku.swift
//  CryptoHighway · Satoshi's Keyboard · çekmece › BOARDS kökü (I4-K2)
//
//  M0 `CHIP2 'BOARDS':'boards'` — SK'nin kesim kulvarlı board'ları. Bugün
//  dürüst iskelet (`SKM3KokIskeleti`); içini M3-Boards doldurur. CH'nin
//  liderlik tablosu Pro › LEADERBOARDS çipinde aynen yaşar.
//

import SwiftUI

struct SKBoardsKoku: View {
    @State private var yoklama = SKM3KokYoklamasi(.boards)

    var body: some View {
        ScrollView {
            SKM3KokIskeleti(dilAnahtari: "sk.cekmece.boards", baslik: "BOARDS",
                            bilgi: "boards.periods", durum: yoklama.durum)
        }
        .skM3KokZemini()
        .task { await yoklama.yokla() }
    }
}
