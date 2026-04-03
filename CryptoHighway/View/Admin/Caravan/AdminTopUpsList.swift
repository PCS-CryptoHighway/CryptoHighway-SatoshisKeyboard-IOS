import SwiftUI

struct AdminTopUpsList: View {
    @EnvironmentObject private var adminRouter: AdminFlowRouter
    @EnvironmentObject private var vm: AdminCaravanViewModel

    var body: some View {
        ZStack(alignment: .top) {
            Color.colorTabBar.ignoresSafeArea()
            VStack(spacing: 0) {
                HStack {
                    Arrow_Header(title: "Top-Ups") { adminRouter.pop() }
                    Spacer()
                    Button { adminRouter.push(.topUpForm(id: nil)) } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: normalize(22)))
                            .foregroundStyle(.brandTunes500)
                    }
                }
                .padding(.horizontal, normalizeWidth(16))
                .padding(.vertical, normalizeHeight(16))

                if vm.isTopUpsLoading && vm.topUps.isEmpty {
                    Spacer(); ProgressView().tint(.white); Spacer()
                } else if vm.topUps.isEmpty {
                    AdminEmptyState(icon: "plus.circle", title: "No Top-Ups", subtitle: "No top-ups found.")
                } else {
                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: normalizeHeight(8)) {
                            ForEach(vm.topUps) { topUp in
                                AdminListRow(
                                    title: "\(topUp.currency ?? "N/A") \(topUp.amount ?? "0")",
                                    subtitle: "Store: \(topUp.storeProductId ?? "N/A")",
                                    status: "ACTIVE",
                                    onTap: { adminRouter.push(.topUpForm(id: topUp.id)) },
                                    onDelete: { vm.deleteTopUp(id: topUp.id) { vm.loadTopUps(refresh: true) } }
                                )
                            }
                            if vm.topUpsCursor != nil {
                                Button { vm.loadTopUps() } label: {
                                    Text("Load More").font(.inter(normalize(13), weight: .semibold)).foregroundStyle(.brandTunes500)
                                }
                                .padding(.vertical, normalizeHeight(12))
                            }
                        }
                        .padding(.horizontal, normalizeWidth(16))
                        .padding(.top, normalizeHeight(8))
                    }
                }
            }
        }
        .onAppear { vm.loadTopUps(refresh: true) }
    }
}
