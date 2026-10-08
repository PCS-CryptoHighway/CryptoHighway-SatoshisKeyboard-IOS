//
//  SKDersOynatici.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · ders oynatıcısı (TI-0 iskelet → TI-2 kabuk)
//
//  Ders kartından itilir (`MainFlowRouter.Screen.skTrainDers(id:)`). TI-2
//  kabuğu çizer: durum şeridi · karar yuvası (`SKKalipKaydi.gorunum`) ·
//  defter · karne; sefer açılışı (`POST /dersler/:id/sefer`) oyuncunun
//  dokunuşuyla olur — iskelet YAZMAZ. Bugün: `GET /dersler/:id` sorulur, tek
//  satır gerçek durum (`LESSON_NOT_FOUND`/`LESSON_NOT_READY` → boş).
//

import SwiftUI

struct SKDersOynatici: View {
    static let dilAnahtari = "sk.cip.lessons"
    let dersId: String
    @State private var yoklama: SKTrainYoklamasi

    init(dersId: String) {
        self.dersId = dersId
        _yoklama = State(initialValue: SKTrainYoklamasi {
            _ = try await SKTrainServisi.ortak.ders(dersId)
            return true
        })
    }

    var body: some View {
        ScrollView {
            SKTrainKokIskeleti(dilAnahtari: Self.dilAnahtari, baslik: "LESSONS", bilgi: "train.lesson", durum: yoklama.durum)
        }
        .skM3KokZemini()
        .task { await yoklama.yokla() }
    }
}
