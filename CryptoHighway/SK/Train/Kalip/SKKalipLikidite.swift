//
//  SKKalipLikidite.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · kalıp `likidite` (P07)
//
//  TI-0 iskeleti; dosyanın sahibi TI-3f dilimi. Dilim yalnız bu gövdeyi doldurur;
//  kayıt (`SKKalipKaydi`) bu tipi adıyla zaten çağırıyor.
//

import SwiftUI

struct SKKalipLikidite: SKKalipGorunumu {
    static let kalip: SKTrainKalip = .likidite
    let baglam: SKKalipBaglami

    var body: some View {
        SKKalipIskeleti()
    }
}
