//
//  SKAkisSayfasi.swift
//  CryptoHighway · Satoshi's Keyboard · kabuk 2 sayfası (I4-K2)
//
//  Signal › SK·AI › LIVE FLOW (M0 `sig-flow`) — `SKAkisPaneli` kendi sayfasında.
//  Ortak parçalar `SKKabukSayfasi.swift`; kaydırma bağlamı burada.
//

import SwiftUI

struct SKAkisSayfasi: View {
    var body: some View {
        ScrollViewReader { okuyucu in
            ScrollView {
                SKKabukSayfaIcerigi(dilAnahtari: "sk.cip.live.flow", baslik: "LIVE FLOW",
                                    aciklama: SKKabukMetin.t("kabuk.sayfa.akis")) {
                    SKAkisPaneli()
                }
            }
            .skKabukSayfasi(okuyucu: okuyucu, dilAnahtari: "sk.cip.live.flow", baslik: "LIVE FLOW")
        }
    }
}
