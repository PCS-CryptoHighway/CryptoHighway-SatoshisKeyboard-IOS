//
//  PnlAnalysisView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 26.02.2026.
//

import SwiftUI

struct PnlAnalysisView: View {
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var pnlStatsVM: PnlStatsViewModel
    @EnvironmentObject var authVM: AuthViewModel
    let columns = [GridItem(.flexible()), GridItem(.flexible())]
    var body: some View {
        ZStack(alignment: .top) {
            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))

            VStack(alignment: .leading, spacing: 0) {
                HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")

                // Authenticity D1 (yasa 1,4) — dekoratif periyot picker'ı
                // kaldırıldı: seçim API'ye hiç gitmiyordu, '24H' seçen kullanıcı
                // all-time sayıları 24 saatlik sanıyordu. Backend period
                // parametresi bağlanana kadar tek dürüst pencere: ALL TIME.
                Text("ALL TIME")
                    .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                    .foregroundStyle(.colorTextDark.opacity(0.45))
                    .tracking(2.5)
                    .padding(.top, normalizeHeight(20))
                    .padding(.bottom, normalizeHeight(22))

                if let analysis = pnlStatsVM.pnlAnalysis {
                    LazyVGrid(columns: columns, spacing: normalizeHeight(12)) {
                        // SAYI POLİTİKASI §7b.2 (FACT-1 bakiye, FACT-3 PnL) +
                        // §7b.3 R2: burası PERFORMANS SONRASI analiz ekranıdır —
                        // "ledger" register'ı. Eski hâl her dördünü de
                        // `formatToShortNumber` ile kısaltıyordu (12.340,50 →
                        // "12.3K"): bakiyeden ve zarardan rakam siliniyordu.
                        // Artık tam, gruplu, 2 hane.
                        // PARA İŞARETİ (P1XSymbol.swift) — dört kahraman datum
                        // da BİRİMSİZ basıyordu; yanlarındaki GOLD alt satırı
                        // birimliyken oyuncu hangi kabı okuduğunu bilmiyordu.
                        // İşaret ± önekinin ardına girer (markSigned).
                        PnlInfoCard(
                            title: "Balance",
                            value: P1XSymbol.markSigned(TrueScale.exact(analysis.data.balance.value)),
                            description:
                                "\(TrueScale.exact(analysis.data.balance.goldValue)) GOLD"
                        )
                        PnlInfoCard(
                            title: "Total PnL",
                            value: P1XSymbol.markSigned(TrueScale.exactMoney(analysis.data.totalPnl.value)),
                            description: "\(analysisFormatPnl(analysis.data.totalPnl.percentage))"
                        )
                        PnlInfoCard(
                            title: "Unrealized PnL",
                            value: P1XSymbol.markSigned(TrueScale.exactMoney(analysis.data.unrealizedPnl.value)),
                            description:
                                "\(analysisFormatPnl(analysis.data.unrealizedPnl.percentage))"
                        )
                        PnlInfoCard(
                            title: "Realized PnL",
                            value: P1XSymbol.markSigned(TrueScale.exactMoney(analysis.data.realizedPnl.value)),
                            description:
                                "\(analysisFormatPnl(analysis.data.realizedPnl.percentage))"
                        )
                    }
                } else if pnlStatsVM.isLoadingPnlAnalysis {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, normalizeHeight(24))
                }

                // Authenticity D1 (yasa 1) — yorumlu PositionInfoCard bloğu
                // silindi: açılırsa hardcoded sahte pozisyon listesi canlıya
                // sızacaktı (latent sahte-veri).

                Spacer()
            }
            // Authenticity D1 (yasa 3,4) — ölü 'Share' CTA'sı tamamen kaldırıldı:
            // action'ı boştu, ekranın en belirgin butonu ölü pikseldi
            // (erteleme-yok disiplini: ya çalışır ya yoktur).
            .padding(.horizontal, normalizeWidth(16))
            .onAppear {
                pnlStatsVM.getPnlAnalysis()
            }

            // Plan §60 PASS 6 — Apple-safe inline disclaimer footer
            TradingDisclaimerFooter()
        }
        .preference(key: TabBarHiddenKey.self, value: true)
        // Plan §60 — Pro tab post-launch açıldığında otomatik çalışır
        .pageTitle("PnL Analysis")
    }
}

#Preview {
    PnlAnalysisView()
        .environmentObject(PnlStatsViewModel())
}
