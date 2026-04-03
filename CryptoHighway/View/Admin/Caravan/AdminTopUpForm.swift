import SwiftUI

struct AdminTopUpForm: View {
    @EnvironmentObject private var adminRouter: AdminFlowRouter
    @EnvironmentObject private var vm: AdminCaravanViewModel
    let editingId: String?

    @State private var storeProductId = ""
    @State private var currency = ""
    @State private var amount = ""
    @State private var showSuccess = false

    private var isEditing: Bool { editingId != nil }

    var body: some View {
        ZStack(alignment: .top) {
            Color.colorTabBar.ignoresSafeArea()
            VStack(spacing: 0) {
                Arrow_Header(title: isEditing ? "Edit Top-Up" : "New Top-Up") { adminRouter.pop() }
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.vertical, normalizeHeight(16))

                ScrollView(showsIndicators: false) {
                    VStack(spacing: normalizeHeight(20)) {
                        AdminFormSection(title: "Top-Up Info") {
                            if !isEditing {
                                AdminFormField(label: "Store Product ID", text: $storeProductId, placeholder: "Select store product")
                            }
                            AdminFormField(label: "Currency", text: $currency, placeholder: "e.g. USD")
                            AdminFormField(label: "Amount", text: $amount, placeholder: "e.g. 100", keyboardType: .decimalPad)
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
        .alert("Success", isPresented: $showSuccess) { Button("OK") { adminRouter.pop() } }
    }

    private func populateIfEditing() {
        guard let id = editingId, let t = vm.topUps.first(where: { $0.id == id }) else { return }
        storeProductId = t.storeProductId ?? ""
        currency = t.currency ?? ""
        amount = t.amount ?? ""
    }

    private func save() {
        if isEditing, let id = editingId {
            vm.updateTopUp(id: id, UpdateTopUpRequest(currency: currency, amount: amount)) { showSuccess = true }
        } else {
            vm.createTopUp(CreateTopUpRequest(storeProductId: storeProductId, currency: currency, amount: amount)) { showSuccess = true }
        }
    }
}
