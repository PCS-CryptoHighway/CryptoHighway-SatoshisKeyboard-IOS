//
//  PositionsList.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 31.10.2025.
//

import SwiftUI

struct PositionsList: View {
    @EnvironmentObject var positionsVM: PositionsViewModel
    @EnvironmentObject var userVM: UserViewModel

    var mode: String? = "MARKET"
    var isButtonVisible: Bool = true
    var onTapPosition: (() -> Void)? = nil

    @State private var selectedPosition: Position?
    @State private var takeProfit: String = ""
    @State private var stopLoss: String = ""

    var body: some View {
        PositionsListCore(
            items: positionsVM.openPositions,
            isLoading: positionsVM.isLoadingOpen,
            isLoadingMore: positionsVM.isLoadingMore,
            isButtonVisible: isButtonVisible,
            onTapPosition: onTapPosition,
            onLoadMore: {
                positionsVM.loadMorePositions(targetStatus: "OPEN", mode: mode)
            },
            onClosePosition: { position in
                let pnl = Double(position.pnlUsd) ?? 0
                let pct = pnlPercent(pnlUsd: position.pnlUsd, marginUsd: position.marginUsd)
                positionsVM.closePosition(id: position.id) {
                    userVM.getUserWallet(forceRefresh: true)
                    NotificationCenter.default.post(
                        name: .positionClosed,
                        object: PnLClosePayload(
                            pnlUsd: pnl,
                            pnlPercent: pct,
                            symbol: position.symbol,
                            side: position.side,
                            positionId: position.id   // WS detail ile çift pop dedup
                        )
                    )
                }
            },
            onTpSl: { position in
                selectedPosition = position
            }
        )
        .onChange(
            of: positionsVM.addPositionError,
            { _, err in
                if err != nil {
                    selectedPosition = nil
                }
            }
        )
        .trackRealTimePositions(positionsVM: positionsVM)
        .sheet(item: $selectedPosition) {
            takeProfit = ""
            stopLoss = ""
        } content: { order in
            TpSlPosition(
                selectedPosition: $selectedPosition,
                takeProfit: $takeProfit,
                stopLoss: $stopLoss,
                cancelAction: {
                    selectedPosition = nil
                    takeProfit = ""
                    stopLoss = ""
                }
            )
        }
        .sheet(
            isPresented: Binding<Bool>(
                get: { positionsVM.addPositionError != nil },
                set: { presented in
                    if !presented { positionsVM.addPositionError = nil }
                }
            ),
            onDismiss: {
                takeProfit = ""
                stopLoss = ""
                selectedPosition = nil
            }
        ) {
            Image_TextSheet(
                imageName: "error",
                text: (positionsVM.addPositionError ?? "Unknown Error")
            )
            .presentationDetents([.height(normalizeHeight(212))])
            .presentationDragIndicator(.visible)
        }
        // ZATEN GEÇİLMİŞ SEVİYE — kaydedildi ve bir sonraki tick'te kapanacak.
        // Reddetmek yerine SÖYLEMEK: "buradaysa çıkar" meşru bir niyettir,
        // ama pozisyonun sessizce kaybolması haber değildir. Mevcut
        // addPositionError sheet deseninin birebir ikizi (yeni tasarım dili yok).
        .sheet(
            isPresented: Binding<Bool>(
                get: { positionsVM.addPositionNotice != nil },
                set: { presented in
                    if !presented { positionsVM.addPositionNotice = nil }
                }
            )
        ) {
            Image_TextSheet(
                imageName: "error",
                text: (positionsVM.addPositionNotice ?? "")
            )
            .presentationDetents([.height(normalizeHeight(212))])
            .presentationDragIndicator(.visible)
        }
        // İŞLEV — closePositionError SIFIR observer'dı: optimistic rollback'te
        // kart sessizce geri beliriyordu ("hayalet kart" güven kırığı).
        // addPositionError sheet deseninin birebir ikizi; tek atış error SFX.
        .sheet(
            isPresented: Binding<Bool>(
                get: { positionsVM.closePositionError != nil },
                set: { presented in
                    if !presented { positionsVM.closePositionError = nil }
                }
            )
        ) {
            Image_TextSheet(
                imageName: "error",
                text: AppLocale.t("market.err.closeNotLedgered")
            )
            .presentationDetents([.height(normalizeHeight(212))])
            .presentationDragIndicator(.visible)
            .onAppear { SFXManager.shared.playEnhanced(ActionSound.error, haptic: .warning) }
        }
    }
}

#Preview {
    PositionsList()
        .environmentObject(PositionsViewModel())
        .environmentObject(UserViewModel())
}

struct RealTimeTrackingModifier: ViewModifier {
    @ObservedObject var positionsVM: PositionsViewModel
    @State private var isActive = false
    /// X359 (denetim tur 13 § 2) — bu listenin satır PnL aboneliğindeki adı. Çıkarken yalnız son yazan kendisiyse boşaltır
    /// (`RealTimeService.pnlAboneliginiBirak`): Piyasa → Pro geçişinde sıra ne olursa olsun Pro'nun aboneliği kalır.
    @State private var pnlSahibi = UUID().uuidString

    func body(content: Content) -> some View {
        content
            .onAppear {
                isActive = true
                Task { @MainActor in
                    RealTimeCenter.shared.connect()
                    if RealTimeCenter.shared.service.statePublisher.value == .connected {
                        let ids = positionsVM.openPositions.map(\.id)
                        RealTimeCenter.shared.subscribePnl(positionIds: ids, sahip: pnlSahibi)
                    }
                }
            }
            .onDisappear {
                isActive = false
                RealTimeCenter.shared.service.pnlAboneliginiBirak(sahip: pnlSahibi)
            }
            .onChange(
                of: positionsVM.openPositions.map(\.id),
                { _, ids in
                    guard isActive else { return }
                    RealTimeCenter.shared.service.updatePnlPositions(ids, sahip: pnlSahibi)
                }
            )
            .onReceive(
                RealTimeCenter.shared.service.statePublisher.receive(
                    on: DispatchQueue.main
                ),
                perform: { state in
                    guard isActive else { return }
                    if case .connected = state {
                        let ids = positionsVM.positions.map(\.id)
                        RealTimeCenter.shared.subscribePnl(positionIds: ids, sahip: pnlSahibi)
                    }
                }
            )
            .onReceive(
                RealTimeCenter.shared.service.pnlUpdates
                    .receive(on: DispatchQueue.main),
                perform: { upd in
                    guard isActive else { return }
                    positionsVM.applyPnL(update: upd)
                }
            )
    }
}

// Kullanımı kolaylaştırmak için extension
extension View {
    func trackRealTimePositions(
        positionsVM: PositionsViewModel
    ) -> some View {
        self.modifier(
            RealTimeTrackingModifier(
                positionsVM: positionsVM
            )
        )
    }
}
