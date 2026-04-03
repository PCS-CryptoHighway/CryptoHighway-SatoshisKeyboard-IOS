import SwiftUI

struct AdminUserDetail: View {
    @EnvironmentObject private var adminRouter: AdminFlowRouter
    @StateObject private var vm = AdminUsersViewModel()
    let userId: String

    var body: some View {
        ZStack(alignment: .top) {
            Color.colorTabBar.ignoresSafeArea()
            VStack(spacing: 0) {
                Arrow_Header(title: "User Detail") { adminRouter.pop() }
                    .padding(.horizontal, normalizeWidth(16)).padding(.vertical, normalizeHeight(16))

                if vm.isLoading {
                    Spacer(); ProgressView().tint(.white); Spacer()
                } else if let user = vm.selectedUser {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: normalizeHeight(16)) {
                            // Avatar & basic info
                            VStack(spacing: normalizeHeight(8)) {
                                if let avatarUrl = user.avatarUrl, let url = URL(string: avatarUrl) {
                                    AsyncImage(url: url) { img in
                                        img.resizable().scaledToFill()
                                    } placeholder: {
                                        Circle().fill(Color.brandTunes500.opacity(0.2))
                                    }
                                    .frame(width: normalize(64), height: normalize(64))
                                    .clipShape(Circle())
                                }
                                Text(user.username ?? "Unknown")
                                    .font(.inter(normalize(18), weight: .bold)).foregroundStyle(.colorTextDark)
                                Text(user.email ?? "")
                                    .font(.inter(normalize(13), weight: .medium)).foregroundStyle(.colorTextDark.opacity(0.6))
                            }
                            .padding(.top, normalizeHeight(8))

                            AdminFormSection(title: "Account Info") {
                                infoRow("ID", user.id)
                                infoRow("Name", user.name ?? "N/A")
                                infoRow("Status", user.status ?? "N/A")
                                infoRow("Verified", user.isVerified == true ? "Yes" : "No")
                                infoRow("Provider", user.provider ?? "N/A")
                                infoRow("Platform", user.platform ?? "N/A")
                            }

                            AdminFormSection(title: "Dates") {
                                infoRow("Created", user.createdAt ?? "N/A")
                                infoRow("Updated", user.updatedAt ?? "N/A")
                                infoRow("Last Login", user.lastLoginAt ?? "N/A")
                            }

                            if let roles = user.roles, !roles.isEmpty {
                                AdminFormSection(title: "Roles") {
                                    ForEach(roles, id: \.self) { role in
                                        HStack {
                                            AdminStatusBadge(status: role)
                                            Spacer()
                                        }
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, normalizeWidth(16))
                    }
                } else if let error = vm.errorMessage {
                    Spacer()
                    Text(error).font(.inter(normalize(14), weight: .medium)).foregroundStyle(.red)
                    Spacer()
                }
            }
        }
        .onAppear { vm.loadUserDetail(id: userId) }
    }

    private func infoRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
                .font(.inter(normalize(13), weight: .medium)).foregroundStyle(.colorTextDark.opacity(0.5))
            Spacer()
            Text(value)
                .font(.inter(normalize(13), weight: .semibold)).foregroundStyle(.colorTextDark)
                .lineLimit(1)
        }
    }
}
