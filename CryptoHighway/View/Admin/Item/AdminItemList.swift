import SwiftUI

struct AdminItemList: View {
    @EnvironmentObject private var adminRouter: AdminFlowRouter
    @EnvironmentObject private var vm: AdminItemsViewModel

    var body: some View {
        ZStack(alignment: .top) {
            Color.colorTabBar.ignoresSafeArea()
            VStack(spacing: 0) {
                HStack {
                    Arrow_Header(title: "Items") { adminRouter.pop() }
                    Spacer()
                    Button { adminRouter.push(.categoryList) } label: {
                        Image(systemName: "folder.fill").font(.system(size: normalize(18))).foregroundStyle(.brandTunes500)
                    }
                    Button { adminRouter.push(.itemForm(id: nil)) } label: {
                        Image(systemName: "plus.circle.fill").font(.system(size: normalize(22))).foregroundStyle(.brandTunes500)
                    }
                }
                .padding(.horizontal, normalizeWidth(16)).padding(.vertical, normalizeHeight(16))

                if vm.isLoading { Spacer(); ProgressView().tint(.white); Spacer() }
                else if vm.items.isEmpty {
                    AdminEmptyState(icon: "cube", title: "No Items", subtitle: "No items found.")
                } else {
                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: normalizeHeight(8)) {
                            ForEach(vm.items) { item in
                                AdminListRow(
                                    title: item.name,
                                    subtitle: "Code: \(item.itemCode ?? "N/A")",
                                    status: item.status ?? "ACTIVE",
                                    onTap: { adminRouter.push(.itemForm(id: item.id)) },
                                    onDelete: { vm.deleteItem(id: item.id) { vm.loadItems() } }
                                )
                            }
                        }
                        .padding(.horizontal, normalizeWidth(16)).padding(.top, normalizeHeight(8))
                    }
                }
            }
        }
        .onAppear { vm.loadItems() }
    }
}
