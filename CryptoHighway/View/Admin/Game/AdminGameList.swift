import SwiftUI

struct AdminGameList: View {
    @EnvironmentObject private var adminRouter: AdminFlowRouter
    @EnvironmentObject private var vm: AdminGamesViewModel

    var body: some View {
        ZStack(alignment: .top) {
            Color.colorTabBar.ignoresSafeArea()
            VStack(spacing: 0) {
                HStack {
                    Arrow_Header(title: "Games") { adminRouter.pop() }
                    Spacer()
                    Button { adminRouter.push(.gameForm(id: nil)) } label: {
                        Image(systemName: "plus.circle.fill").font(.system(size: normalize(22))).foregroundStyle(.brandTunes500)
                    }
                }
                .padding(.horizontal, normalizeWidth(16))
                .padding(.vertical, normalizeHeight(16))

                if vm.isLoading { Spacer(); ProgressView().tint(.white); Spacer() }
                else if vm.games.isEmpty {
                    AdminEmptyState(icon: "gamecontroller", title: "No Games", subtitle: "No games found.")
                } else {
                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: normalizeHeight(8)) {
                            ForEach(vm.games) { game in
                                AdminListRow(
                                    title: game.name,
                                    subtitle: "Code: \(game.gameCode ?? "N/A")",
                                    status: game.status ?? "ACTIVE",
                                    onTap: { adminRouter.push(.gameForm(id: game.id)) },
                                    onDelete: { vm.deleteGame(id: game.id) { vm.loadGames() } }
                                )
                            }
                        }
                        .padding(.horizontal, normalizeWidth(16)).padding(.top, normalizeHeight(8))
                    }
                }
            }
        }
        .onAppear { vm.loadGames() }
    }
}
