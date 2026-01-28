//
//  NewTerminalViewModel.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 28.01.2026.
//

import Combine
import SwiftUI

class NewTerminalViewModel: ObservableObject {
    @Published var showSelectPairSheet: Bool = false
    @Published var isBuyMode: Bool = true
    @Published var selectedPair: PairData?
    @Published var quoteUserItem: UserItem?
    @Published var baseUserItem: UserItem?
    @Published var numpadValue: String = "0"

    @Published var showSuccessSheet: Bool = false
    @Published var showErrorSheet: Bool = false
    @Published var errorText: String = ""

    private var cancellables = Set<AnyCancellable>()

    func calculateMaxNumpadValue(snapshot: PairSnapshotData?) -> Int {
        guard let snapshot = snapshot else { return 0 }

        if isBuyMode {
            return max(0, snapshot.availableForSale)
        } else {
            let userBase = baseUserItem?.availableQuantity ?? 0
            return max(0, min(userBase, snapshot.availableForBuy))
        }
    }

    func clampNumpad(snapshot: PairSnapshotData?) {
        let maxVal = calculateMaxNumpadValue(snapshot: snapshot)
        let current = Int(numpadValue) ?? 0
        let clamped = min(max(current, 0), maxVal)
        if clamped != current {
            numpadValue = String(clamped)
        }
    }

    func reset() {
        numpadValue = "0"
        baseUserItem = nil
        quoteUserItem = nil
    }
}
