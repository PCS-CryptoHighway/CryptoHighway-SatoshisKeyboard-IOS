import SwiftUI

struct AdminUserList: View {
    @EnvironmentObject private var adminRouter: AdminFlowRouter
    @StateObject private var vm = AdminUsersViewModel()

    var body: some View {
        ZStack(alignment: .top) {
            Color.colorTabBar.ignoresSafeArea()
            VStack(spacing: 0) {
                Arrow_Header(title: "Users") { adminRouter.pop() }
                    .padding(.horizontal, normalizeWidth(16)).padding(.vertical, normalizeHeight(16))

                // Search bar
                AdminSearchBar(text: $vm.searchQuery, placeholder: "Search by username or email...")
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.bottom, normalizeHeight(8))

                if vm.isLoading && vm.users.isEmpty {
                    Spacer(); ProgressView().tint(.white); Spacer()
                } else if vm.users.isEmpty {
                    AdminEmptyState(icon: "person.2", title: "No Users", subtitle: "No users found.")
                } else {
                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: normalizeHeight(8)) {
                            ForEach(vm.users) { user in
                                AdminListRow(
                                    title: user.username ?? "Unknown",
                                    subtitle: "\(user.email ?? "N/A") | \(user.status ?? "N/A")",
                                    status: user.status ?? "ACTIVE",
                                    onTap: { adminRouter.push(.userDetail(id: user.id)) },
                                    onDelete: nil
                                )
                            }
                            if vm.cursor != nil {
                                Button { vm.loadUsers() } label: {
                                    Text("Load More").font(.inter(normalize(13), weight: .semibold)).foregroundStyle(.brandTunes500)
                                }
                                .padding(.vertical, normalizeHeight(12))
                            }
                        }
                        .padding(.horizontal, normalizeWidth(16)).padding(.top, normalizeHeight(8))
                    }
                }
            }
        }
        .onAppear {
            vm.setupSearch()
            vm.loadUsers(refresh: true)
        }
    }
}
