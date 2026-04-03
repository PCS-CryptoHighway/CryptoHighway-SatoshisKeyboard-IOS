import SwiftUI

struct AdminDeliveryLog: View {
    @EnvironmentObject private var adminRouter: AdminFlowRouter
    @EnvironmentObject private var vm: AdminNotificationsViewModel

    var body: some View {
        ZStack(alignment: .top) {
            Color.colorTabBar.ignoresSafeArea()
            VStack(spacing: 0) {
                Arrow_Header(title: "Delivery Log") { adminRouter.pop() }
                    .padding(.horizontal, normalizeWidth(16)).padding(.vertical, normalizeHeight(16))

                if vm.isLoading { Spacer(); ProgressView().tint(.white); Spacer() }
                else if vm.deliveries.isEmpty {
                    AdminEmptyState(icon: "tray", title: "No Deliveries", subtitle: "No delivery logs found.")
                } else {
                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: normalizeHeight(8)) {
                            ForEach(vm.deliveries) { delivery in
                                VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                                    HStack {
                                        Text(delivery.title ?? "N/A")
                                            .font(.inter(normalize(14), weight: .bold)).foregroundStyle(.colorTextDark)
                                        Spacer()
                                        AdminStatusBadge(status: delivery.status ?? "UNKNOWN")
                                    }
                                    Text(delivery.body ?? "")
                                        .font(.inter(normalize(12), weight: .medium)).foregroundStyle(.colorTextDark.opacity(0.6))
                                        .lineLimit(2)
                                    HStack {
                                        Text("User: \(delivery.userId ?? "N/A")")
                                        Spacer()
                                        Text(delivery.sentAt ?? delivery.queuedAt ?? "")
                                    }
                                    .font(.inter(normalize(10), weight: .regular)).foregroundStyle(.colorTextDark.opacity(0.4))

                                    if let error = delivery.errorMessage, !error.isEmpty {
                                        Text("Error: \(error)")
                                            .font(.inter(normalize(10), weight: .regular)).foregroundStyle(.red.opacity(0.8))
                                            .lineLimit(1)
                                    }
                                }
                                .padding(normalizeWidth(14))
                                .background(RoundedRectangle(cornerRadius: normalize(12)).fill(Color.colorTextDark.opacity(0.05)))
                            }
                        }
                        .padding(.horizontal, normalizeWidth(16)).padding(.top, normalizeHeight(8))
                    }
                }
            }
        }
        .onAppear { vm.loadDeliveries() }
    }
}
