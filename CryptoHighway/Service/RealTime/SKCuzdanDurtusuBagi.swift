//
//  SKCuzdanDurtusuBagi.swift
//  CryptoHighway · `sk:wallet` dürtüsü → bakiye REST'ten (M4 · I5-d eki)
//
//  Dürtü gelince uygulamanın bakiyeyi gösteren ÜÇ okuması tazelenir (RN
//  `cuzdanSorgulari` aynası): `$` (memory core P1X, `getUserWallet`) · GOLD
//  (tek satırlık uç, `fetchGoldItem`) · envanter (H2O ve öteki kalemler,
//  `getUserItems`). Peş peşe gelen dürtüler 300 ms'de tek okumaya iner.
//  Oturum yoksa okunmaz (dürtü zaten kişiye özeldir).
//

import Combine
import Foundation

extension SKCuzdanDurtusu {
    private static var abonelik: AnyCancellable?

    /// Tek abone, uygulama ömrü (`RealTimeCenter` kurulurken bir kez).
    static func bagla(_ durtuler: PassthroughSubject<String, Never>) {
        guard abonelik == nil else { return }
        abonelik = durtuler
            .debounce(for: .milliseconds(300), scheduler: DispatchQueue.main)
            .sink { sebep in
                #if DEBUG
                print("[skWallet] dürtü sebep=\(sebep) → bakiye REST'ten")
                #endif
                MainActor.assumeIsolated {
                    guard FirebaseAuthService.shared.currentUser?.uid != nil,
                          let userVM = UserViewModel.shared else { return }
                    userVM.getUserWallet(forceRefresh: true)
                    userVM.fetchGoldItem(forceRefresh: true)
                    userVM.getUserItems(forceRefresh: true)
                }
            }
    }
}
