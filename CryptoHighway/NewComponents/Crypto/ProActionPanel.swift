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
            zoneButton(label: "A", sub: "pro.zone.short", a11y: "pro.zone.short.a11y", action: onAttack)
                .coachmarkAnchor("pro.attack")
            zoneButton(label: "Action", sub: "pro.zone.realize", a11y: "pro.zone.realize.a11y", action: onAction)
                .coachmarkAnchor("pro.action")
            zoneButton(label: "R", sub: "pro.zone.long", a11y: "pro.zone.long.a11y", action: onReinforce)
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

    /// K3 (Adım 3) — KALICI MİKRO-ETİKET: "A" artık yalnız bir harf değil,
    /// "A / SHORT" — her oyuncuya, her ziyarette. Tek anlatım tek-seferlik
    /// coachmark'tı; tur atlanırsa harfler ömür boyu isimsiz kalıyordu.
    /// GEOMETRİ SÖZLEŞMESİ KORUNUR (dosya başlığı: Terminal NewActionButton
    /// paritesi): eski 16pt + 2×14pt padding = 44pt; yeni 14pt + 1 + 9pt alt
    /// satır + 2×10pt = 44pt. Tamamen statik — yeni state/gesture/animasyon
    /// YOK; hit bölgeleri ve coachmark anchor'ları aynen.
    @ViewBuilder
    private func zoneButton(
        label: String,
        sub: String,
        a11y: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: {
            hapticFeedback()
            action()
        }) {
            VStack(spacing: normalizeHeight(1)) {
                Text(label)
                    .font(.inter(14, weight: .semibold))
                    .foregroundStyle(Color(hex: "020E14"))
                Text(LocalizedStringKey(sub))
                    .font(.system(size: normalize(8), weight: .black, design: .monospaced))
                    .tracking(1.2)
                    .foregroundStyle(Color(hex: "020E14").opacity(0.62))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, normalizeHeight(10))
            .contentShape(Rectangle())
        }
        .buttonStyle(LFAPressStyle())
        .accessibilityLabel(Text(LocalizedStringKey(a11y)))
    }
}
