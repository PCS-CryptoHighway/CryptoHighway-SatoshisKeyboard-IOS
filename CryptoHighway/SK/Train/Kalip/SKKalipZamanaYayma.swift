//
//  SKKalipZamanaYayma.swift
//  CryptoHighway · Satoshi's Keyboard · TRAIN · kalıp `zamana-yayma` (P06)
//
//  TI-0 iskeleti; dosyanın sahibi TI-3e dilimi. Dilim yalnız bu gövdeyi doldurur;
//  kayıt (`SKKalipKaydi`) bu tipi adıyla zaten çağırıyor.
//

import SwiftUI

struct SKKalipZamanaYayma: SKKalipGorunumu {
    static let kalip: SKTrainKalip = .zamanaYayma
    let baglam: SKKalipBaglami

    var body: some View {
        SKKalipIskeleti()
    }
}
