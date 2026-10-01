//
//  SKLfkKoku.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · LFK kökü (I5-0 iskelet → I5-a sayfa)
//
//  Çekmecenin LFK satırı: sayfa bütün olarak (`SKLfkSayfasi` — REFLEX |
//  FOCUS SESSION, kurul, eşyalar, koşular). Koşu sürerken kaydırma kapalı.
//  İskeletten taşındı: `SK/Ekranlar` → `SK/Lfk` (I5-b LSA emsali).
//

import SwiftUI

struct SKLfkKoku: View {
    /// Çekmece satırının kendi anahtarı, ikinci ad doğmaz.
    static let dilAnahtari = "sk.cekmece.lfk"
    @Environment(\.skKabukIcinde) private var kabukIcinde
    private var vm = SKLfkViewModel.ortak

    /// İtilen ekran kendi başlığını yazar; dünya içinde başlığı ray taşır (MF kökü emsali).
    var body: some View {
        if kabukIcinde {
            govde
        } else {
            govde.pageTitle(AppLocale.t(Self.dilAnahtari))
        }
    }

    private var govde: some View {
        ScrollView {
            SKLfkSayfasi()
                .padding(normalize(12))
                .padding(.bottom, AltSeritAcikligi.pay)
        }
        .scrollDisabled(vm.canli)
        .skM3KokZemini()
        .overlay { SKParcacikKatmani(havuz: .ortak) }
    }
}
