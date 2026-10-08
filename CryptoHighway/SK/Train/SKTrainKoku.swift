//
//  SKTrainKoku.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · Lessons kökü (TI-0 iskelet → TI-1 ekran)
//
//  Train dünyasının LESSONS pil tarafının KÖKÜ (`SKDunyaKoku` `(.train,
//  "lessons")`; rayın ilk çipi TRAIN `.kok`). TI-1 bölümleri M0 sırasıyla
//  çizer (TODAY'S LESSON · PATHS · üçlü satır · TRUE MIND · PRACTICE ·
//  MASTERCLASS · TUTORIALS · HELP — plan §1 E1). Bugün: `GET /home` sorulur,
//  tek satır gerçek durum. Bayrak kapalıyken 404 → "NOT OPEN ON THIS SERVER".
//

import SwiftUI

struct SKTrainKoku: View {
    static let dilAnahtari = "sk.cip.train"
    @State private var yoklama = SKTrainYoklamasi {
        let h = try await SKTrainServisi.ortak.home()
        return h.bugununDersi != nil || !h.yollar.isEmpty
    }

    var body: some View {
        ScrollView {
            SKTrainKokIskeleti(dilAnahtari: Self.dilAnahtari, baslik: "TRAIN", bilgi: "train.page", durum: yoklama.durum)
        }
        .skM3KokZemini()
        .task { await yoklama.yokla() }
    }
}
