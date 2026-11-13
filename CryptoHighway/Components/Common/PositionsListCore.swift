//
//  PositionsListCore.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 5.12.2025.
//

import SwiftUI

struct PositionsListCore: View {
    let items: [Position]
    let isLoading: Bool
    let isLoadingMore: Bool
    var isButtonVisible: Bool
    // FIX (audit MEDIUM): 'mode' param body'de hiç kullanılmıyordu (ölü). loadMore davranışı
    // çağıran tarafın onLoadMore closure'ında zaten yönetiliyor.
    var onTapPosition: (() -> Void)?
    var onLoadMore: (() -> Void)?
    var onClosePosition: ((Position) -> Void)?
    var onTpSl: ((Position) -> Void)?

    var body: some View {
        VStack {
            ForEach(Array(zip(items.indices, items)), id: \.1.id) {
                index,
                position in

                PositionsCard(
                    coinName: position.symbol,
                    leverage: position.leverage ?? 1,
                    // Yön additive `direction` alanından okunur; eski backend
                    // onu göndermezse donmuş `side`den türetilir (SideFormatter).
                    side: formatSide(direction: position.direction, side: position.side),
                    sideColor: resolveDirection(
                        direction: position.direction,
                        side: position.side
                    ).isShort ? Color.brandRed : Color.brandGreen,
                    // 2026-05-11 — Backend snapshot. Null ise legacy pozisyon
                    // (migration öncesi açılmış); PositionsCard "Nx side"
                    // fallback'ine düşer (sahte tier üretmez).
                    keyboardLevel: position.keyboardLevel,
                    sizeUsd: position.sizeUsd,
                    marginUsd: position.marginUsd,
                    pnlUsd: position.pnlUsd,
                    pnlAsOf: position.pnlAsOf,
                    entryPrice: position.entryPrice,
                    liquidationPrice: position.liquidationPrice ?? "",
                    isButtonVisible: isButtonVisible,
                    isActioned: position.actioned,
                    tpSl: {
                        onTpSl?(position)
                    },
                    closePosition: {
                        onClosePosition?(position)
                    }
                )
                .contentShape(Rectangle())
                .onTapGesture {
                    // Para yüzeyi: pozisyon detayına giriş sessizdi.
                    hapticFeedback()
                    onTapPosition?()
                }
                .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun
                .onAppear {
                    if index >= items.count - 3 {
                        onLoadMore?()
                    }
                }
            }

            if isLoadingMore {
                ProgressView()
                    .padding(.top, normalizeHeight(8))
            }
        }
        .overlay {
            if isLoading {
                ProgressView()
                    .padding(.top, normalizeHeight(20))
            }
        }
        // 2026-05-11 — Eski defansif fetch'ler (badgeSlots, cryptoEquippedItems)
        // kaldırıldı. PositionsCard keyboard label'ı artık position.leverage'dan
        // kendi içinde derive ediyor (snapshot), lfaVM bağımlılığı yok.
    }
}
