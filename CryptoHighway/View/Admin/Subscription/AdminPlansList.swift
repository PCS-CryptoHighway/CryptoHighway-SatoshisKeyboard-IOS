import SwiftUI

struct AdminPlansList: View {
    @EnvironmentObject private var adminRouter: AdminFlowRouter
    @EnvironmentObject private var vm: AdminSubscriptionsViewModel

    var body: some View {
        ZStack(alignment: .top) {
            Color.colorTabBar.ignoresSafeArea()
            VStack(spacing: 0) {
                HStack {
                    Arrow_Header(title: "Plans") { adminRouter.pop() }
                    Spacer()
                    Button { adminRouter.push(.planForm) } label: {
                        Image(systemName: "plus.circle.fill").font(.system(size: normalize(22))).foregroundStyle(.brandTunes500)
                    }
                }
                .padding(.horizontal, normalizeWidth(16)).padding(.vertical, normalizeHeight(16))

                if vm.isLoading { Spacer(); ProgressView().tint(.white); Spacer() }
                else if vm.plans.isEmpty {
                    AdminEmptyState(icon: "list.bullet.rectangle", title: "No Plans", subtitle: "No subscription plans.")
                } else {
                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: normalizeHeight(8)) {
                            ForEach(vm.plans) { plan in
                                AdminListRow(
                                    title: plan.name ?? "Plan",
                                    subtitle: "Duration: \(plan.duration ?? "N/A") | Tier: \(plan.tierLevel.map { String($0) } ?? "N/A")",
                                    status: "ACTIVE",
                                    onTap: nil,
                                    onDelete: nil
                                )
                            }
                        }
                        .padding(.horizontal, normalizeWidth(16)).padding(.top, normalizeHeight(8))
                    }
                }
            }
        }
        .onAppear { vm.loadPlans() }
    }
}
