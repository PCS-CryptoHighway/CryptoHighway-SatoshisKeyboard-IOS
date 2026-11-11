//
//  TerminalActionPanel.swift
//  CryptoHighway
//
//  NewTerminalView'in safeAreaInset(.bottom)'una yerleşen Buy/Sell button +
//  TerminalNumpad bloğu. Tek-akış scroll yapısında scroll Item bölgesinden
//  Store bölgesine geçtiğinde fade-out olur (parent kontrol eder).
//

import SwiftUI

struct TerminalActionPanel: View {
    @ObservedObject var vm: NewTerminalViewModel
    @EnvironmentObject var marketplaceVM: MarketPlaceViewModel
    @EnvironmentObject var userVM: UserViewModel

    /// Buy/Sell başarılı olduğunda parent'in tetiklemek istediği akış
    /// (örn. requestMarketQuote ve handlePairSelection refresh).
    var onTradeSuccess: () -> Void

    var body: some View {
        // COMMIT AĞIRLIĞI (MLBB Dalga 3, teamfight-öncesi taahhüt tartısı) — girilen
        // miktar MAX'a yaklaştıkça Buy/Sell butonu görünür AĞIRLAŞIR: hafif şişme +
        // yüklü glow oranla artar. Girmeden önce "bu önemli" hissi — DÜRÜST (gecikme/
        // friction/dark-pattern YOK), ağırlık gerçek pozisyon büyüklüğüyle ORANTILI.
        let maxV = vm.calculateMaxNumpadValue(
            snapshot: marketplaceVM.pairSnapshot,
            wallet: userVM.wallet
        )
        let entered = Double(vm.numpadValue.filter { $0.isNumber || $0 == "." }) ?? 0
        let commitRatio = maxV > 0 ? min(1.0, entered / Double(maxV)) : 0
        let commitColor: Color = vm.isBuyMode ? .brandGreen : .brandRed
        return VStack(spacing: 0) {
            NewActionButton(
                name: vm.isBuyMode ? AppLocale.t("terminal.buy") : AppLocale.t("terminal.sell"),
                // Maximinimalist semantic trading renkleri (Color.swift token):
                //   BUY (bullish/long action)  → .brandGreen (#10B981)
                //   SELL (bearish/short action) → .brandRed   (#EF4444)
                // Main-Navigator Terminal tab tint'i de aynı renge senkron
                // (router.terminalIsBuyMode → MainTabView.currentTabTint).
                backgroundColor: vm.isBuyMode ? .brandGreen : .brandRed,
                isLoading: vm.isTrading,
                emitDefaultHaptic: false,
                action: {
                    SFXManager.shared.playEnhanced(vm.isBuyMode ? ActionSound.buy : ActionSound.sell)
                    // 🔴 `trade_submit` BURADAN SÖKÜLDÜ (2026-08-17). Dokunma
                    // anında ateşleniyordu — yani doğrulama daha KOŞMAMIŞTI ve
                    // miktar-0 / bayat-snapshot ile REDDEDİLEN her tap bir
                    // "gönderim" olarak sayılıyordu. Depo bunu kendi diliyle
                    // yasaklıyor: *"eksik-iddia da bir yanlış beyandır — FAZLA
                    // İDDİA KADAR"* (`subscription-grant.service` başlığı).
                    // Olay artık ViewModel'de, kapı GEÇTİKTEN sonra ateşleniyor;
                    // gerçeğin yaşadığı yer orası. Ses/haptik burada KALIR —
                    // onlar "dokundum" geri bildirimidir, "gönderdim" iddiası
                    // değil (ve red dalı kendi uyarı haptiğini basıyor).
                    HapticManager.fire(.heavy)
                    vm.validateAndExecuteTrade(
                        marketplaceVM: marketplaceVM,
                        userVM: userVM
                    ) {
                        SFXManager.shared.playEnhanced(ActionSound.win)
                        AnalyticsManager.shared.track("trade_filled", props: ["surface": "terminal"])
                        HapticManager.fire(.success)
                        // Doctrine Signature Strike — dolan trade kuşandığın doktrinin
                        // silahıyla mühürlenir (Bushidō katana / Tempest şimşek / Tetsu
                        // örs). Görsel-only (.win sesi zaten çaldı — çift ses yok).
                        NotificationCenter.default.post(name: .doctrineStrike, object: nil)
                        onTradeSuccess()
                    }
                }
            )
            // Ağırlık oranla biner (statik, gecikmesiz); MAX'a yakın alım görünür ağır.
            // GÜÇLENDİRİLDİ — 1.02 cihazda okunmuyordu: %3.5 şişme + daha yüklü
            // glow + butonun alt kenarında oranla DOLAN 2pt taahhüt çizgisi.
            // DÜRÜST: üçü de entered/max oranının doğrudan fonksiyonu; gecikme/
            // friction yok. ratio 0 → çizgi görünmez (nötr parite).
            .overlay(alignment: .bottom) {
                GeometryReader { geo in
                    Capsule()
                        .fill(Color.rdlMetin.opacity(0.85))
                        .frame(width: geo.size.width * commitRatio, height: normalizeHeight(2))
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
                }
                .padding(.horizontal, normalizeWidth(12))
                .padding(.bottom, normalizeHeight(4))
                .allowsHitTesting(false)
            }
            .scaleEffect(1 + 0.035 * commitRatio)
            .shadow(color: commitColor.opacity(0.55 * commitRatio), radius: normalize(4 + 14 * commitRatio))
            .animation(RDLMotion.honest(RDLMotion.reveal), value: commitRatio)
            .padding(.horizontal, normalizeWidth(16))
            .padding(.bottom, normalizeHeight(8))

            TerminalNumpad(
                input: $vm.numpadValue,
                maxValue: maxV
            )
            .padding(.horizontal, normalizeWidth(16))
        }
        // Doktrin atmosferi — Terminal alt panel (Buy/Sell + numpad) da kuşanılan
        // dünyaya döner; düz colorTabBar arkadaki temalı içerikle çakışıp "kırık"
        // görünüyordu. Yapısal butonlar cyan kalır, yalnız ZEMİN doktrini alır.
        .background { DoctrineAtmosphere() }
    }
}
