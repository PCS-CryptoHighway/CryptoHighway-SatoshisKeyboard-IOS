//
//  SKMergeFallKoku.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · MERGE FALL kökü (I5-0 → I5-c)
//
//  Çekmece satırı (SK Merge Fall) buraya iter. I5-0'da boş kökün iskeletiydi
//  (`SKM3KokIskeleti`); I5-c ekranı koydu: `SKMergeFallEkrani` (SK/MergeFall).
//  Kaydırma bağlamı kökte kalır (`kaydirma_baglami_guard`); başlık iskeletin
//  kuralıyla — itilen ekran kendi başlığını yazar, dünya içinde yazmaz.
//

import SwiftUI

struct SKMergeFallKoku: View {
    /// Çekmece satırının kendi anahtarı (EN + TR `Localizable`), ikinci ad doğmaz.
    static let dilAnahtari = "sk.cekmece.merge.fall"
    @Environment(\.skKabukIcinde) private var kabukIcinde

    var body: some View {
        if kabukIcinde {
            govde
        } else {
            govde.pageTitle(AppLocale.t(Self.dilAnahtari))
        }
    }

    private var govde: some View {
        ScrollViewReader { okuyucu in
            ScrollView {
                SKMergeFallEkrani { kimlik in
                    withAnimation(RDLMotion.honest(RDLMotion.panel)) { okuyucu.scrollTo(kimlik, anchor: .top) }
                }
            }
        }
        .skM3KokZemini()
    }
}
