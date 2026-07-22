//
//  CryptoOptions.swift
//  CryptoHighway
//
//  Pro — Positions / Open Orders / History segmented control.
//  Ortak premium dil: DoctrineSegmentedControl (cam container + kayan accent-glow
//  pill + doktrin rengi + ikonlar). Bkz. NewComponents/Common/DoctrineSegmentedControl.
//

import SwiftUI

struct CryptoOptions: View {
    @Binding var selectedOption: String

    var body: some View {
        HStack(spacing: 0) {
            DoctrineSegmentedControl(
                items: [
                    .init("Positions", icon: "chart.bar.fill"),
                    .init("Open Orders", icon: "list.bullet.rectangle.fill"),
                    .init("History", icon: "clock.arrow.circlepath"),
                ],
                selection: $selectedOption
            )
            Spacer(minLength: 0)
        }
    }
}
