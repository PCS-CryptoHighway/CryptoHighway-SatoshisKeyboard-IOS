//
//  SKYollar.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · PATHS + MASTERCLASS (TI-0 iskelet → TI-4 ekran)
//
//  İki çip, tek ekran (plan §4 K-6, notu D10): PATHS (`.yol(.trainYollar)`)
//  merdiveni, MASTERCLASS (`.yol(.trainUstalik)`) aynı ekranın `ustalik`
//  çıpası. TI-4 merdiveni ve ustalık bölümünü çizer (`yayindakiDers == 0` →
//  bölüm çizilmez). Bugün: `GET /yollar` sorulur, tek satır gerçek durum.
//

import SwiftUI

struct SKYollar: View {
    /// MASTERCLASS çıpası — ustalık bölümü (TI-4 kaydırır).
    static let ustalikCipasi = "ustalik"
    let cipa: String?
    @State private var yoklama: SKTrainYoklamasi

    init(cipa: String? = nil) {
        self.cipa = cipa
        let ustalik = cipa == Self.ustalikCipasi
        _yoklama = State(initialValue: SKTrainYoklamasi {
            let y = try await SKTrainServisi.ortak.yollar()
            return ustalik ? y.ustalik.yayindakiDers > 0 : !y.yollar.isEmpty
        })
    }

    var body: some View {
        ScrollView {
            if cipa == Self.ustalikCipasi {
                SKTrainKokIskeleti(dilAnahtari: "sk.cip.masterclass", baslik: "MASTERCLASS", bilgi: "train.masterclass", durum: yoklama.durum)
            } else {
                SKTrainKokIskeleti(dilAnahtari: "sk.cip.paths", baslik: "PATHS", bilgi: "train.paths", durum: yoklama.durum)
            }
        }
        .skM3KokZemini()
        .task { await yoklama.yokla() }
    }
}
