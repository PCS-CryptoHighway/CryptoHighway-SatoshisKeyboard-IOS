//
//  FloatingPlusButton.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 8.10.2025.
//
//  FIX (audit MEDIUM): ölü `FireButton` (referanssız; hardcoded "+$1"/"10X" para-çağrışımı +
//  repeatForever animasyonu onDisappear cleanup'sız → Animation Lifecycle kuralı ihlali) ve
//  yalnız onun kullandığı `Wave` shape kaldırıldı. Kullanılan tek bileşen FloatingPlusButton.
//

import SwiftUI

struct FloatingPlusButton: View {
    var color: Color = .colorPrimary1
    var action: () -> Void = {}

    var body: some View {
        Button {
            hapticFeedback()   // sessiz dokunuştu (indeks:12.0)
            action()
        } label: {
            Image("PlusIcon")
                .resizable()
                .renderingMode(.template)
                .frame(width: normalizeWidth(24), height: normalizeWidth(24))
                .foregroundStyle(.colorBackgroundDark)
                .background(
                    Circle()
                        .frame(
                            width: normalizeWidth(40),
                            height: normalizeWidth(40)
                        )
                        .foregroundStyle(color)
                )
        }
        .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven
    }
}
