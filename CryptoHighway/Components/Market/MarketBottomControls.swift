//
//  MarketBottomControls.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 12.12.2025.
//

import SwiftUI

struct MarketBottomControls: View {
    @EnvironmentObject var lfaVM: LFAViewModel

    let selectedSymbol: String
    let pnl: String
    let currentPrice: String

    @Binding var value: Double
    @Binding var limitInput: String
    @Binding var selection: Int
    @Binding var marginUsdInput: String
    @Binding var coinValue: Double

    // Action'lar
    let onCreateShort: () -> Void
    let onCreateLong: () -> Void
    let onHarvestAction: () -> Void

    // Loading State
    let isLoading: Bool

    var onLeverageInteraction: () -> Void = {}
    // Z-05 — equip rotası için (kökte enjekte, yeni kaynak değil).
    @EnvironmentObject var router: MainFlowRouter

    var body: some View {
        VStack(spacing: 0) {
            CoinAction(text: selectedSymbol, pnl: pnl)
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(12))

            ActionButton(
                shortAction: onCreateShort,
                action: onHarvestAction,
                longAction: onCreateLong
            )
            .disabled(isLoading || !lfaVM.isKeyboardEquipped)
            .opacity(!lfaVM.isKeyboardEquipped ? 0.4 : 1.0)
            .padding(.top, normalizeHeight(12))

            // Z-05 — sessiz `disabled + opacity 0.4` çıkmazdı: oyuncu NEDEN
            // basamadığını ve NEREDE düzelteceğini görmüyordu. Sebep + rota
            // (emsal: LongShortSheet.goToEquipScreen — aynı varış).
            if !lfaVM.isKeyboardEquipped {
                Button {
                    hapticFeedback()
                    router.pushCryptoEquipment()
                } label: {
                    HStack(spacing: normalizeWidth(6)) {
                        Image(systemName: "keyboard")
                            .font(.system(size: normalize(11), weight: .bold))
                        Text(AppLocale.t("trade.keyboard.equip"))
                            .rdlYazi(.bolum)
                    }
                    .foregroundStyle(Color.brandCyan)
                }
                .buttonStyle(LFAPressStyle())
                .padding(.top, normalizeHeight(8))
            }

            LeverageLimitMarket(
                value: $value,
                limitInput: $limitInput,
                selection: $selection,
                marginUsdInput: $marginUsdInput,
                coinValue: $coinValue,
                onSliderTouch: onLeverageInteraction
            )
            .padding(.top, normalizeHeight(12))
            .padding(.bottom, normalizeHeight(20))
        }
        .background(Color.rdlDerinlik)
        // X355 (TF 2017 doğrulama 0be0d890 · Y2) — klavye hâlinin kaynağı `lfaVM.badgeSlots` (crypto yuvası 3) ve onu
        // yalnız Pro'nun `MarketProvenanceLine`ı istiyordu: soğuk açılışta Pro'ya girmeden Fun › Piyasa «KLAVYE YOK»
        // diyor, Short · Long kilitli kalıyordu. Aynı emsal (`MarketProvenanceLine` · `LongShortSheet`): yaprakta, tek
        // atış, yalnız önbellek boşken; `.task` kuruluş turundan sonraki tura.
        .task {
            if lfaVM.badgeSlots.isEmpty { lfaVM.fetchAllBadgeSlots() }
        }
    }
}
