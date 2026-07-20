//
//  BalanceDeltaWatcher.swift
//  CryptoHighway
//
//  Invisible leaf — observes UserViewModel wallet balance changes and
//  fires a floating "+X P1X" toast when the balance INCREASES by a
//  non-trivial amount (e.g. after passive harvest claim, marketplace
//  sell, subscription bonus grant). Decreases (forge cost) intentionally
//  silent so the user doesn't see a "−1T" jarring popup mid-Forge UI.
//
//  Live experience polish — each P1X earn moment surfaces visually,
//  satisfying the "billionaire app feel" directive from the user.
//

import SwiftUI

struct BalanceDeltaWatcher: View {
    @EnvironmentObject var userVM: UserViewModel

    @State private var lastSeenP1x: Decimal? = nil
    @State private var lastSeenGold: Int? = nil

    /// Minimum delta before firing toast. Avoid spamming on micro-tick
    /// updates; LFA combo P1X drops are usually small but accumulated
    /// rewards (claim, sell, grant) cross this threshold easily.
    private let p1xMinDelta: Decimal = 1
    private let goldMinDelta: Int = 1

    var body: some View {
        Color.clear
            .frame(width: 0, height: 0)
            .allowsHitTesting(false)
            .onChange(of: userVM.wallet?.p1xBalance ?? "") { _, newValue in
                handleP1xChange(newValue)
            }
            .onChange(of: userVM.userItems.first(where: { $0.itemCode == "GOLD" })?.availableQuantity ?? 0) { _, newValue in
                handleGoldChange(newValue)
            }
    }

    private func handleP1xChange(_ raw: String) {
        guard let next = Decimal(string: raw) else { return }
        defer { lastSeenP1x = next }
        guard let last = lastSeenP1x else { return } // first observation
        let delta = next - last
        guard delta >= p1xMinDelta else { return }
        // Defer to next runloop tick — posting NotificationCenter
        // synchronously from inside `.onChange` was triggering SwiftUI
        // AttributeGraph cycle warnings (toast view re-render during
        // parent update). Async hop breaks the chain.
        let prettyDelta = formatToShortNumber(NSDecimalNumber(decimal: delta).stringValue)
        DispatchQueue.main.async {
            NotificationCenter.default.post(
                name: .showInAppToast,
                object: nil,
                userInfo: [
                    "title": "+\(prettyDelta) P1X",
                    "message": "Earned via gameplay.",
                    "icon": "bolt.heart.fill",
                    "color": "2DD4A8",
                ],
            )
        }
    }

    private func handleGoldChange(_ next: Int) {
        defer { lastSeenGold = next }
        guard let last = lastSeenGold else { return }
        let delta = next - last
        guard delta >= goldMinDelta else { return }
        let prettyDelta = formatToShortNumber("\(delta)")
        DispatchQueue.main.async {
            // GOLD kazanım feeling'i — yalnız GOLD yolu (P1X yolu sessiz:
            // LFA refresh'lerinde saniyede-çok geçer, spam olur).
            SFXManager.shared.playEnhanced(.success, haptic: .successPop)
            NotificationCenter.default.post(
                name: .showInAppToast,
                object: nil,
                userInfo: [
                    "title": "+\(prettyDelta) GOLD",
                    "message": "Added to your inventory.",
                    "icon": "circle.grid.cross.fill",
                    "color": "FFD700",
                ],
            )
        }
    }
}
