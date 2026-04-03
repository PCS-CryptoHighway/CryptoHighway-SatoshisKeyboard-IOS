import SwiftUI

struct AdminCaravanItemsList: View {
    @EnvironmentObject private var adminRouter: AdminFlowRouter
    @EnvironmentObject private var vm: AdminCaravanViewModel

    var body: some View {
        ZStack(alignment: .top) {
            Color.colorTabBar.ignoresSafeArea()
            VStack(spacing: 0) {
                HStack {
                    Arrow_Header(title: "Caravan Items") { adminRouter.pop() }
                    Spacer()
                    Button { adminRouter.push(.caravanItemForm(id: nil)) } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: normalize(22)))
                            .foregroundStyle(.brandTunes500)
                    }
                }
                .padding(.horizontal, normalizeWidth(16))
                .padding(.vertical, normalizeHeight(16))

                if vm.isCaravanItemsLoading && vm.caravanItems.isEmpty {
                    Spacer(); ProgressView().tint(.white); Spacer()
                } else if vm.caravanItems.isEmpty {
                    AdminEmptyState(icon: "cube", title: "No Items", subtitle: "No caravan items found.")
                } else {
                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: normalizeHeight(8)) {
                            ForEach(vm.caravanItems) { item in
                                AdminListRow(
                                    title: item.name ?? item.itemId ?? "Unknown",
                                    subtitle: "Price: \(item.defaultPrice ?? "N/A") \(item.defaultPriceCurrency ?? "")",
                                    status: item.status ?? "ACTIVE",
                                    onTap: { adminRouter.push(.caravanItemForm(id: item.id)) },
                                    onDelete: { vm.deleteCaravanItem(id: item.id) { vm.loadCaravanItems(refresh: true) } }
                                )
                            }
                            if vm.caravanItemsCursor != nil {
                                Button { vm.loadCaravanItems() } label: {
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
        .onAppear { vm.loadCaravanItems(refresh: true) }
    }
}
