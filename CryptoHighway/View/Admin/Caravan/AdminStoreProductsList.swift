import SwiftUI

struct AdminStoreProductsList: View {
    @EnvironmentObject private var adminRouter: AdminFlowRouter
    @EnvironmentObject private var vm: AdminCaravanViewModel

    var body: some View {
        ZStack(alignment: .top) {
            Color.colorTabBar.ignoresSafeArea()

            VStack(spacing: 0) {
                HStack {
                    Arrow_Header(title: "Store Products") { adminRouter.pop() }
                    Spacer()
                    Button { adminRouter.push(.storeProductForm(id: nil)) } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: normalize(22)))
                            .foregroundStyle(.brandTunes500)
                    }
                }
                .padding(.horizontal, normalizeWidth(16))
                .padding(.vertical, normalizeHeight(16))

                if vm.isStoreProductsLoading {
                    Spacer()
                    ProgressView().tint(.white)
                    Spacer()
                } else if vm.storeProducts.isEmpty {
                    AdminEmptyState(icon: "bag.fill", title: "No Products", subtitle: "No store products found.")
                } else {
                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: normalizeHeight(8)) {
                            ForEach(vm.storeProducts) { product in
                                AdminListRow(
                                    title: product.managementName ?? product.id,
                                    subtitle: "\(product.productType ?? "N/A") | \(product.priceTier ?? "N/A")",
                                    status: product.status ?? "ACTIVE",
                                    onTap: { adminRouter.push(.storeProductForm(id: product.id)) },
                                    onDelete: {
                                        vm.deleteStoreProduct(id: product.id) { vm.loadStoreProducts() }
                                    }
                                )
                            }
                        }
                        .padding(.horizontal, normalizeWidth(16))
                        .padding(.top, normalizeHeight(8))
                    }
                }
            }
        }
        .onAppear { vm.loadStoreProducts() }
    }
}
