import SwiftUI

struct AdminGameForm: View {
    @EnvironmentObject private var adminRouter: AdminFlowRouter
    @EnvironmentObject private var vm: AdminGamesViewModel
    let editingId: String?

    @State private var name = ""
    @State private var descriptionText = ""
    @State private var status = "ACTIVE"
    @State private var icon = ""
    @State private var gameCode = ""
    @State private var showSuccess = false

    private var isEditing: Bool { editingId != nil }

    var body: some View {
        ZStack(alignment: .top) {
            Color.colorTabBar.ignoresSafeArea()
            VStack(spacing: 0) {
                Arrow_Header(title: isEditing ? "Edit Game" : "New Game") { adminRouter.pop() }
                    .padding(.horizontal, normalizeWidth(16)).padding(.vertical, normalizeHeight(16))

                ScrollView(showsIndicators: false) {
                    VStack(spacing: normalizeHeight(20)) {
                        AdminFormSection(title: "Game Info") {
                            AdminFormField(label: "Name", text: $name, placeholder: "Game name")
                            AdminFormField(label: "Description", text: $descriptionText, placeholder: "Description")
                            AdminFormField(label: "Game Code", text: $gameCode, placeholder: "e.g. MINE_RIFT")
                            AdminFormField(label: "Icon URL", text: $icon, placeholder: "https://...")
                            Picker("Status", selection: $status) {
                                Text("Active").tag("ACTIVE"); Text("Inactive").tag("INACTIVE")
                            }.pickerStyle(.segmented)
                        }

                        if let error = vm.errorMessage { Text(error).font(.inter(normalize(13), weight: .medium)).foregroundStyle(.red) }

                        if vm.isSaving { ProgressView().tint(.white) }
                        else { CustomButton(title: isEditing ? "Update" : "Create", bgColor: .brandTunes500) { save() } }
                    }
                    .padding(.horizontal, normalizeWidth(16)).padding(.vertical, normalizeHeight(16))
                }.scrollDismissesKeyboard(.interactively)
            }
        }
        .onAppear { populateIfEditing() }
        .alert("Success", isPresented: $showSuccess) { Button("OK") { adminRouter.pop() } }
    }

    private func populateIfEditing() {
        guard let id = editingId, let g = vm.games.first(where: { $0.id == id }) else { return }
        name = g.name; descriptionText = g.description ?? ""; status = g.status ?? "ACTIVE"
        icon = g.icon ?? ""; gameCode = g.gameCode ?? ""
    }

    private func save() {
        if isEditing, let id = editingId {
            vm.updateGame(id: id, UpdateGameRequest(name: name, description: descriptionText, status: status, icon: icon, gameCode: gameCode)) { showSuccess = true }
        } else {
            vm.createGame(CreateGameRequest(name: name, description: descriptionText, status: status, icon: icon, gameCode: gameCode)) { showSuccess = true }
        }
    }
}
