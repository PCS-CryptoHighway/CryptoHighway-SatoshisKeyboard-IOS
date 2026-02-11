//
//  ActivityItemsView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 10.02.2026.
//

import SwiftUI

struct ActivityItemsView: View {
    var itemAction: () -> Void = {}
    var body: some View {
        HStack {
            ActivityItemButton(
                icon: "chips-circle",
                text: "Chips Circle"
            ) {
                itemAction()
            }

            ActivityItemButton(
                icon: "bodies-circle",
                text: "Bodies Circle"
            ) {
                itemAction()
            }

            ActivityItemButton(
                icon: "bodies-circle",
                text: "Bodies Circle"
            ) {
                itemAction()
            }

        }
    }
}

#Preview {
    ActivityItemsView()
}
