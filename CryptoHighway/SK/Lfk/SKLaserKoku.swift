//
//  SKLaserKoku.swift
//  CryptoHighway · Satoshi's Keyboard · M4 · LASER kökü (I5-0 iskelet → I5-a ekran)
//
//  Keyboard › Workshop rayının LASER çipi DÜNYA İÇİNDE açılır (`SKRayKoku`).
//  Kök yalnız ekranı koyar: refleks koşusu `SKLaserEkrani`; servis yoksa
//  aynı kart dürüst OFFLINE satırını yazar. Koşu sürerken kaydırma kapalı
//  (parmak klavyede oyun içindir). FOCUS SESSION → Ranked'in LSA yolu.
//  İskeletten taşındı: `SK/Ekranlar` → `SK/Lfk` (I5-b LSA emsali).
//

import SwiftUI

struct SKLaserKoku: View {
    /// Ray çipinin kendi anahtarı, ikinci ad doğmaz.
    static let dilAnahtari = "sk.cip.laser"
    @EnvironmentObject private var router: MainFlowRouter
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
            SKLaserSayfasi(odagaGec: { SKYol.lsa.yurut(router) })
                .padding(normalize(12))
                .padding(.bottom, AltSeritAcikligi.pay)
        }
        .scrollDisabled(vm.canli)
        .skM3KokZemini()
        .overlay { SKParcacikKatmani(havuz: .ortak) }
    }
}
