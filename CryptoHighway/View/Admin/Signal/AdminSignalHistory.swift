import SwiftUI

struct AdminSignalHistory: View {
    @EnvironmentObject private var adminRouter: AdminFlowRouter
    @StateObject private var vm = AdminSignalViewModel()

    var body: some View {
        ZStack(alignment: .top) {
            Color.colorTabBar.ignoresSafeArea()

            VStack(spacing: 0) {
                Arrow_Header(title: "Signal History") {
                    adminRouter.pop()
                }
                .padding(.horizontal, normalizeWidth(16))
                .padding(.vertical, normalizeHeight(16))

                if vm.isLoading && vm.signalHistory.isEmpty {
                    Spacer()
                    ProgressView().tint(.white)
                    Spacer()
                } else if vm.signalHistory.isEmpty {
                    AdminEmptyState(
                        icon: "bolt.slash",
                        title: "No History",
                        subtitle: "No past signals found."
                    )
                } else {
                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: normalizeHeight(8)) {
                            ForEach(vm.signalHistory) { signal in
                                VStack(alignment: .leading, spacing: normalizeHeight(6)) {
                                    HStack {
                                        Text(signal.truePositionLabel ?? "Signal")
                                            .font(.inter(normalize(14), weight: .bold))
                                            .foregroundStyle(.colorTextDark)
                                        Spacer()
                                        Text(signal.createdAt ?? "")
                                            .font(.inter(normalize(11), weight: .regular))
                                            .foregroundStyle(.colorTextDark.opacity(0.4))
                                    }
                                    Text("Market: \(signal.currentMarket ?? "N/A") | Trend: \(signal.marketTrend ?? "N/A")")
                                        .font(.inter(normalize(12), weight: .medium))
                                        .foregroundStyle(.colorTextDark.opacity(0.6))

                                    if let assets = signal.assets, !assets.isEmpty {
                                        HStack(spacing: normalizeWidth(6)) {
                                            ForEach(assets) { asset in
                                                Text("\(asset.symbol) \(String(format: "%.0f", asset.percentage))%")
                                                    .font(.inter(normalize(10), weight: .semibold))
                                                    .foregroundStyle(.brandTunes500)
                                                    .padding(.horizontal, normalizeWidth(6))
                                                    .padding(.vertical, normalizeHeight(2))
                                                    .background(
                                                        RoundedRectangle(cornerRadius: normalize(4))
                                                            .fill(Color.brand.opacity(0.15))
                                                    )
                                            }
                                        }
                                    }
                                }
                                .padding(normalizeWidth(14))
                                .background(
                                    RoundedRectangle(cornerRadius: normalize(12))
                                        .fill(Color.colorTextDark.opacity(0.05))
                                )
                            }

                            if vm.historyCursor != nil {
                                Button {
                                    vm.loadHistory()
                                } label: {
                                    Text("Load More")
                                        .font(.inter(normalize(13), weight: .semibold))
                                        .foregroundStyle(.brandTunes500)
                                        .padding(.vertical, normalizeHeight(12))
                                }
                            }
                        }
                        .padding(.horizontal, normalizeWidth(16))
                        .padding(.top, normalizeHeight(12))
                    }
                }
            }
        }
        .onAppear { vm.loadHistory() }
    }
}
