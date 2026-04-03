import SwiftUI

struct AdminItemForm: View {
    @EnvironmentObject private var adminRouter: AdminFlowRouter
    @EnvironmentObject private var vm: AdminItemsViewModel
    let editingId: String?

    @State private var name = ""
    @State private var descriptionText = ""
    @State private var status = "ACTIVE"
    @State private var imageUrl = ""
    @State private var itemCode = ""
    @State private var gameId = ""
    @State private var categoryId = ""
    @State private var consumable = false
    @State private var showSuccess = false

    private var isEditing: Bool { editingId != nil }

    var body: some View {
        ZStack(alignment: .top) {
            Color.colorTabBar.ignoresSafeArea()
            VStack(spacing: 0) {
                Arrow_Header(title: isEditing ? "Edit Item" : "New Item") { adminRouter.pop() }
                    .padding(.horizontal, normalizeWidth(16)).padding(.vertical, normalizeHeight(16))

                ScrollView(showsIndicators: false) {
                    VStack(spacing: normalizeHeight(20)) {
                        AdminFormSection(title: "Item Info") {
                            AdminFormField(label: "Name", text: $name, placeholder: "Item name")
                            AdminFormField(label: "Description", text: $descriptionText, placeholder: "Description")
                            AdminFormField(label: "Item Code", text: $itemCode, placeholder: "e.g. GOLD")
                            AdminFormField(label: "Image URL", text: $imageUrl, placeholder: "https://...")
                            AdminFormField(label: "Game ID", text: $gameId, placeholder: "Optional")
                            AdminFormField(label: "Category ID", text: $categoryId, placeholder: "Optional")
                            Toggle("Consumable", isOn: $consumable).tint(.brandTunes500)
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
        guard let id = editingId, let item = vm.items.first(where: { $0.id == id }) else { return }
        name = item.name; descriptionText = item.description ?? ""; status = item.status ?? "ACTIVE"
        imageUrl = item.imageUrl ?? ""; itemCode = item.itemCode ?? ""; gameId = item.gameId ?? ""
        categoryId = item.categoryId ?? ""; consumable = item.consumable ?? false
    }

    private func save() {
        if isEditing, let id = editingId {
            vm.updateItem(id: id, UpdateAdminItemRequest(
                name: name, description: descriptionText, status: status, imageUrl: imageUrl,
                gameId: gameId.isEmpty ? nil : gameId, categoryId: categoryId.isEmpty ? nil : categoryId, consumable: consumable
            )) { showSuccess = true }
        } else {
            vm.createItem(CreateAdminItemRequest(
                name: name, description: descriptionText, status: status, imageUrl: imageUrl, itemCode: itemCode,
                gameId: gameId.isEmpty ? nil : gameId, categoryId: categoryId.isEmpty ? nil : categoryId, consumable: consumable
            )) { showSuccess = true }
        }
    }
}
