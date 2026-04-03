import SwiftUI

struct AdminUserSubscriptionsList: View {
    @EnvironmentObject private var adminRouter: AdminFlowRouter
    @EnvironmentObject private var vm: AdminSubscriptionsViewModel
    @State private var searchText = ""

    var body: some View {
        ZStack(alignment: .top) {
            Color.colorTabBar.ignoresSafeArea()
            VStack(spacing: 0) {
                Arrow_Header(title: "User Subscriptions") { adminRouter.pop() }
                    .padding(.horizontal, normalizeWidth(16)).padding(.vertical, normalizeHeight(16))

                AdminSearchBar(text: $searchText, placeholder: "Search by user...")
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.bottom, normalizeHeight(8))
                    .onChange(of: searchText) { _, newValue in
                        vm.loadUserSubscriptions(search: newValue.isEmpty ? nil : newValue)
                    }

                if vm.isLoading { Spacer(); ProgressView().tint(.white); Spacer() }
                else if vm.userSubscriptions.isEmpty {
                    AdminEmptyState(icon: "person.crop.circle", title: "No Subscriptions", subtitle: "No user subscriptions found.")
                } else {
                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: normalizeHeight(8)) {
                            ForEach(vm.userSubscriptions) { sub in
                                VStack(alignment: .leading, spacing: normalizeHeight(6)) {
                                    HStack {
                                        Text(sub.user?.username ?? sub.userId ?? "Unknown")
                                            .font(.inter(normalize(14), weight: .bold)).foregroundStyle(.colorTextDark)
                                        Spacer()
                                        AdminStatusBadge(status: sub.status ?? "UNKNOWN")
                                    }
                                    Text("Plan: \(sub.subscriptionPlan?.name ?? sub.subscriptionPlanId ?? "N/A")")
                                        .font(.inter(normalize(12), weight: .medium)).foregroundStyle(.colorTextDark.opacity(0.6))
                                    Text("Platform: \(sub.platform ?? "N/A") | Auto-renew: \(sub.isAutoRenewing == true ? "Yes" : "No")")
                                        .font(.inter(normalize(11), weight: .regular)).foregroundStyle(.colorTextDark.opacity(0.4))
                                    if let expires = sub.expiresAt {
                                        Text("Expires: \(expires)")
                                            .font(.inter(normalize(11), weight: .regular)).foregroundStyle(.colorTextDark.opacity(0.4))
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
        .onAppear { vm.loadUserSubscriptions() }
    }
}

struct AdminUserSubscriptionForm: View {
    @EnvironmentObject private var adminRouter: AdminFlowRouter
    let editingId: String?
    var body: some View {
        ZStack(alignment: .top) {
            Color.colorTabBar.ignoresSafeArea()
            VStack {
                Arrow_Header(title: "Subscription Detail") { adminRouter.pop() }
                    .padding(.horizontal, normalizeWidth(16)).padding(.vertical, normalizeHeight(16))
                Text("Subscription detail for ID: \(editingId ?? "N/A")")
                    .foregroundStyle(.colorTextDark)
                Spacer()
            }
        }
    }
}
