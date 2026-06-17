//
//  ProActionPanel.swift
//  CryptoHighway
//
//  Pro sayfası tek-pill aksiyon paneli — Terminal BUY butonu (NewActionButton)
//  ile aynı geometrik ebat (14pt vertical padding, 12pt corner radius), tek
//  fark: 3 zone'a bölünmüş tap area (LFAButton multi-zone pattern).
//
//  Sol  — A   (Attack / Short) → red bg
//  Mid  — Action (Harvest)     → cyan bg
//  Sağ  — R   (Reinforce / Long) → green bg
//

import SwiftUI

struct ProActionPanel: View {
    var onAttack: () -> Void
    var onAction: () -> Void
    var onReinforce: () -> Void

    // Maximinimalist semantic tokens (Color.swift):
    //   .brandRed   = Short / Sell / loss
    //   .brandCyan  = Brand accent / Harvest
    //   .brandGreen = Long / Buy / profit
    private let attackRed = Color.brandRed
    private let actionCyan = Color.brandCyan
    private let reinforceGreen = Color.brandGreen

    var body: some View {
        // 2026-05-04 — 3 solid block (red / cyan / green) yan yana keskin
        // renk kesişimi yaratıyordu. Tek LinearGradient (red → cyan → green)
        // arka plana koyulup butonlar transparent yapıldı → renkler akıcı
        // geçer, 3 zone tap area aynen çalışır.
        HStack(spacing: 0) {
            zoneButton(label: "A",      action: onAttack)
                .coachmarkAnchor("pro.attack")
            zoneButton(label: "Action", action: onAction)
                .coachmarkAnchor("pro.action")
            zoneButton(label: "R",      action: onReinforce)
                .coachmarkAnchor("pro.reinforce")
        }
        .background(
            LinearGradient(
                colors: [attackRed, actionCyan, reinforceGreen],
                startPoint: .leading,
                endPoint: .trailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    @ViewBuilder
    private func zoneButton(
        label: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: {
            hapticFeedback()
            action()
        }) {
            Text(label)
                .font(.inter(16, weight: .semibold))
                .foregroundStyle(Color(hex: "020E14"))
                .frame(maxWidth: .infinity)
                .padding(.vertical, normalizeHeight(14))
                .contentShape(Rectangle())
        }
        .buttonStyle(LFAPressStyle())
    }
}
