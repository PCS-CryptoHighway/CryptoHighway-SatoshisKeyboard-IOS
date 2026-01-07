//
//  SilkroadViewModel.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 26.12.2025.
//

import SwiftUI

class TerminalViewModel: ObservableObject {
    //MARK: UI States
    @Published var caravanIndex: Int? = 0
    @Published var goldIndex: Int? = 1
    @Published var usdIndex: Int? = 1

    //Merchant Filter States
    @Published var selectedSearchIndex: Int = 0
    @Published var searchText: String = ""
    @Published var showSearch: Bool = false
    @Published var sort: String = ""

    //Sheet States
    @Published var activeSheet: ActiveSheet? = nil
    @Published var selectedItem: StoreItem? = nil

    //Form Inputs
    @Published var price: String = ""
    @Published var quantity: String = "1"
    @Published var total: String = ""
    @Published var note: String = ""
    @Published var bidAskText: String = ""

    //MARK: -Logic
    func gameIdForCurrentIndex() -> String? {
        switch selectedSearchIndex {
        case 1: return "game-1"
        case 2: return "game-2"
        case 3: return "game-3"
        default: return nil
        }
    }
    
    func resetForm() {
        price = ""
        quantity = "1"
        total = ""
        note = ""
        bidAskText = ""
    }
}
