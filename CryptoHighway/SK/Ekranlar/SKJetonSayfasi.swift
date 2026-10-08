//
//  SKJetonSayfasi.swift
//  CryptoHighway · Satoshi's Keyboard · kabuk 2 sayfası (I4-K2)
//
//  Signal › SK·AI › TOKEN REPORT (M0 `sig-token`) — `SKJetonKarti` kendi sayfasında (dürüst kapalı).
//  Ortak parçalar `SKKabukSayfasi.swift`; kaydırma bağlamı burada.
//

import SwiftUI

struct SKJetonSayfasi: View {
    var body: some View {
        ScrollViewReader { okuyucu in
            ScrollView {
                SKKabukSayfaIcerigi(dilAnahtari: "sk.cip.token.report", baslik: "TOKEN REPORT",
                                    aciklama: SKKabukMetin.t("kabuk.sayfa.jeton")) {
                    SKJetonKarti()
                }
            }
            .skKabukSayfasi(okuyucu: okuyucu, dilAnahtari: "sk.cip.token.report", baslik: "TOKEN REPORT")
        }
    }
}
