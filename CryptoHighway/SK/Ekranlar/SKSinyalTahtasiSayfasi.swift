//
//  SKSinyalTahtasiSayfasi.swift
//  CryptoHighway · Satoshi's Keyboard · kabuk 2 sayfası (I4-K2)
//
//  Signal › Signals › SIGNAL BOARD (M0 `sig-board`) — `SKTahtaPaneli` tam sayfa.
//  Ortak parçalar `SKKabukSayfasi.swift`; kaydırma bağlamı burada.
//

import SwiftUI

struct SKSinyalTahtasiSayfasi: View {
    var body: some View {
        ScrollViewReader { okuyucu in
            ScrollView {
                SKKabukSayfaIcerigi(dilAnahtari: "sk.cip.signal.board", baslik: "SIGNAL BOARD",
                                    aciklama: SKKabukMetin.t("kabuk.sayfa.tahta")) {
                    SKTahtaPaneli()
                }
            }
            .skKabukSayfasi(okuyucu: okuyucu, dilAnahtari: "sk.cip.signal.board", baslik: "SIGNAL BOARD")
        }
    }
}
