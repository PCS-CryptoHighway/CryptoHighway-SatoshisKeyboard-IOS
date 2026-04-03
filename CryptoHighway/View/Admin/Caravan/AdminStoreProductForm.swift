import SwiftUI

struct AdminStoreProductForm: View {
    @EnvironmentObject private var adminRouter: AdminFlowRouter
    @EnvironmentObject private var vm: AdminCaravanViewModel
    let editingId: String?

    @State private var internalId = ""
    @State private var googleProductId = ""
    @State private var appleProductId = ""
    @State private var productType = "CONSUMABLE"
    @State private var managementName = ""
    @State private var status = "ACTIVE"
    @State private var priceTier = ""
    @State private var showSuccess = false

    private var isEditing: Bool { editingId != nil }

    var body: some View {
        ZStack(alignment: .top) {
            Color.colorTabBar.ignoresSafeArea()
            VStack(spacing: 0) {
                Arrow_Header(title: isEditing ? "Edit Product" : "New Product") { adminRouter.pop() }
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.vertical, normalizeHeight(16))

                ScrollView(showsIndicators: false) {
                    VStack(spacing: normalizeHeight(20)) {
                        AdminFormSection(title: "Product Info") {
                            if !isEditing {
                                AdminFormField(label: "Internal ID", text: $internalId, placeholder: "e.g. gold_100")
                            }
                            AdminFormField(label: "Management Name", text: $managementName, placeholder: "Display name")
                            AdminFormField(label: "Google Product ID", text: $googleProductId, placeholder: "com.app.product")
                            AdminFormField(label: "Apple Product ID", text: $appleProductId, placeholder: "com.app.product")
                            AdminFormField(label: "Price Tier", text: $priceTier, placeholder: "e.g. tier_1")
                        }

                        AdminFormSection(title: "Configuration") {
                            Picker("Type", selection: $productType) {
                                Text("Consumable").tag("CONSUMABLE")
                                Text("Non-Consumable").tag("NON_CONSUMABLE")
                                Text("Subscription").tag("SUBSCRIPTION")
                            }
                            .pickerStyle(.segmented)

                            Picker("Status", selection: $status) {
                                Text("Active").tag("ACTIVE")
                                Text("Inactive").tag("INACTIVE")
                            }
                            .pickerStyle(.segmented)
                        }

                        if let error = vm.errorMessage {
                            Text(error).font(.inter(normalize(13), weight: .medium)).foregroundStyle(.red)
                        }

                        if vm.isSaving {
                            ProgressView().tint(.white)
                        } else {
                            CustomButton(title: isEditing ? "Update" : "Create", bgColor: .brandTunes500) { save() }
                        }
                    }
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.vertical, normalizeHeight(16))
                }
                .scrollDismissesKeyboard(.interactively)
            }
        }
        .onAppear { populateIfEditing() }
        .alert("Success", isPresented: $showSuccess) {
            Button("OK") { adminRouter.pop() }
        }
    }

    private func populateIfEditing() {
        guard let id = editingId, let p = vm.storeProducts.first(where: { $0.id == id }) else { return }
        internalId = p.internalId ?? ""
        googleProductId = p.googleProductId ?? ""
        appleProductId = p.appleProductId ?? ""
        productType = p.productType ?? "CONSUMABLE"
        managementName = p.managementName ?? ""
        status = p.status ?? "ACTIVE"
        priceTier = p.priceTier ?? ""
    }

    private func save() {
        if isEditing, let id = editingId {
            let body = UpdateStoreProductRequest(
                googleProductId: googleProductId, appleProductId: appleProductId,
                productType: productType, managementName: managementName,
                status: status, priceTier: priceTier
            )
            vm.updateStoreProduct(id: id, body) { showSuccess = true }
        } else {
            let body = CreateStoreProductRequest(
                internalId: internalId, googleProductId: googleProductId,
                appleProductId: appleProductId, productType: productType,
                managementName: managementName, status: status, priceTier: priceTier
            )
            vm.createStoreProduct(body) { showSuccess = true }
        }
    }
}
