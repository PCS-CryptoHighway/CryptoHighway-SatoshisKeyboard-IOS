//
//  SKTrainIlerleme.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · PROGRESS (TI-0 iskelet → TI-4 ekran)
//
//  Train › Lessons rayının PROGRESS çipi (`.yol(.trainIlerleme)`). TI-4 sefer
//  geçmişini (karne özetleri), ders başına en iyi karneyi ve P02 kişisel
//  süreyi (≥ 5 ölçüm) çizer. Bugün: `GET /ilerleme` sorulur, tek satır
//  gerçek durum. ⓘ: Server'da `train.progress` sayfası YOK (ölçüldü,
//  `train.icerik.json` 15 sayfa) — sayfa doğunca `bilgi` buraya yazılır.
//

import SwiftUI

struct SKTrainIlerleme: View {
    static let dilAnahtari = "sk.cip.progress"
    @State private var yoklama = SKTrainYoklamasi {
        !(try await SKTrainServisi.ortak.ilerleme()).seferler.isEmpty
    }

    var body: some View {
        ScrollView {
            SKTrainKokIskeleti(dilAnahtari: Self.dilAnahtari, baslik: "PROGRESS", bilgi: nil, durum: yoklama.durum)
        }
        .skM3KokZemini()
        .task { await yoklama.yokla() }
    }
}
