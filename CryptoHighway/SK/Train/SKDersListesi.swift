//
//  SKDersListesi.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · LESSONS listesi (TI-0 iskelet → TI-2 ekran)
//
//  Train › Lessons rayının LESSONS çipi (`.yol(.trainDersler)`) DÜNYA İÇİNDE
//  açılır (`SKRayKoku`). TI-2 kartları (`SKDersKarti`) ve `?yol=` süzgecini
//  çizer; karta dokunuş oynatıcıyı iter (`Screen.skTrainDers(id:)`). Bugün:
//  `GET /dersler` sorulur, tek satır gerçek durum (yayında ders 0 → boş).
//

import SwiftUI

struct SKDersListesi: View {
    static let dilAnahtari = "sk.cip.lessons"
    @State private var yoklama = SKTrainYoklamasi {
        !(try await SKTrainServisi.ortak.dersler()).isEmpty
    }

    var body: some View {
        ScrollView {
            SKTrainKokIskeleti(dilAnahtari: Self.dilAnahtari, baslik: "LESSONS", bilgi: "train.lessons", durum: yoklama.durum)
        }
        .skM3KokZemini()
        .task { await yoklama.yokla() }
    }
}
