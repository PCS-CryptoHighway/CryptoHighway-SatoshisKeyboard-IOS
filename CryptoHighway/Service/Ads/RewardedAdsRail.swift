import SwiftUI

/// FAZ-2 rewarded-ads mağaza rayı — opt-in "ücretsiz Gold" kartları
/// (yalnız currency placement'lar: DAILY SPIN / DOUBLE UP). OFFERS rayının
/// (CaravanSection) görsel dilini birebir izler (RDL). Hazır placement yoksa
/// HİÇBİR ŞEY render etmez → SDK bağlı değilken / flag kapalıyken tamamen
/// karanlık (sıfır iz). Baskı dili yok: geri sayım / sahte-kıtlık / sahte
/// değer yok; ödül miktarı sunucudan gelir (istemci sayı vaat etmez).
struct RewardedAdsRail: View {
    @EnvironmentObject var userVM: UserViewModel
    @ObservedObject private var manager = RewardedAdManager.shared

    var body: some View {
        Group {
            if !manager.readyShopPlacements.isEmpty {
                VStack(alignment: .leading, spacing: normalizeHeight(6)) {
                    Text(AppLocale.t("ads.rail.freeGold"))
                        .font(.system(size: normalize(9), weight: .black, design: .monospaced))
                        .foregroundStyle(.colorTextDark.opacity(0.45))
                        .tracking(2)
                        .padding(.horizontal, normalizeWidth(16))

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: normalizeWidth(10)) {
                            ForEach(manager.readyShopPlacements) { placement in
                                rewardCard(placement)
                            }
                        }
                        .padding(.horizontal, normalizeWidth(16))
                    }
                }
                .padding(.top, normalizeHeight(12))
            }
        }
        // BLOKER-0 — `.onAppear` BURADAN KALDIRILDI: bu `Group` placement
        // yokken `EmptyView`a çöküyor ve o modifier hiç ateşlenmiyordu
        // (kendi kendini kilitleyen döngü). Tazeleme artık her zaman görünen
        // ebeveynin yaşam döngüsünde: `CaravanSection.onAppear`.
    }

    private func rewardCard(_ placement: RewardedPlacement) -> some View {
        Button {
            SFXManager.shared.playEnhanced(ActionSound.select)
            AnalyticsManager.shared.track(
                "rewarded_ad_tap",
                props: ["placement": placement.rawValue]
            )
            manager.present(placement) { userVM.refreshAfterAction() }
        } label: {
            HStack(spacing: normalizeWidth(10)) {
                Image(systemName: placement.icon)
                    .font(.system(size: normalize(18), weight: .bold))
                    .foregroundStyle(placement.accent)

                VStack(alignment: .leading, spacing: 2) {
                    Text(placement.title)
                        .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                        .foregroundStyle(placement.accent)
                        .tracking(1)
                    Text(placement.line)
                        .font(.inter(normalize(10), weight: .medium))
                        .foregroundStyle(.colorTextMutedDark2)
                        .lineLimit(1)
                }

                BrandChip("WATCH", accent: placement.accent, size: .regular)
            }
            .padding(.horizontal, normalizeWidth(12))
            .padding(.vertical, normalizeHeight(10))
            .background(
                RoundedRectangle(cornerRadius: normalize(14))
                    .fill(Color.deepNavy.opacity(0.6))
                    .overlay(
                        RoundedRectangle(cornerRadius: normalize(14))
                            .strokeBorder(placement.accent.opacity(0.3), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(ScaleButtonStyle())
    }
}
