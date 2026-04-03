import SwiftUI

struct AdminPlanForm: View {
    @EnvironmentObject private var adminRouter: AdminFlowRouter
    @EnvironmentObject private var vm: AdminSubscriptionsViewModel

    @State private var name = ""
    @State private var storeProductId = ""
    @State private var duration = "MONTHLY"
    @State private var roleToAssignId = ""
    @State private var tierLevel = "1"
    @State private var showSuccess = false

    var body: some View {
        ZStack(alignment: .top) {
            Color.colorTabBar.ignoresSafeArea()
            VStack(spacing: 0) {
                Arrow_Header(title: "New Plan") { adminRouter.pop() }
                    .padding(.horizontal, normalizeWidth(16)).padding(.vertical, normalizeHeight(16))

                ScrollView(showsIndicators: false) {
                    VStack(spacing: normalizeHeight(20)) {
                        AdminFormSection(title: "Plan Info") {
                            AdminFormField(label: "Name", text: $name, placeholder: "e.g. Pro Monthly")
                            AdminFormField(label: "Store Product ID", text: $storeProductId, placeholder: "Store product ID")
                            AdminFormField(label: "Role to Assign ID", text: $roleToAssignId, placeholder: "Role ID")
                            AdminFormField(label: "Tier Level", text: $tierLevel, placeholder: "1", keyboardType: .numberPad)
                            Picker("Duration", selection: $duration) {
                                Text("Monthly").tag("MONTHLY")
                                Text("Lifetime").tag("LIFETIME")
                            }.pickerStyle(.segmented)
                        }

                        if let error = vm.errorMessage { Text(error).font(.inter(normalize(13), weight: .medium)).foregroundStyle(.red) }
                        if vm.isSaving { ProgressView().tint(.white) }
                        else {
                            CustomButton(title: "Create Plan", bgColor: .brandTunes500) {
                                vm.createPlan(CreateSubscriptionPlanRequest(
                                    name: name, storeProductId: storeProductId, duration: duration,
                                    roleToAssignId: roleToAssignId, tierLevel: Int(tierLevel) ?? 1
                                )) { showSuccess = true }
                            }
                        }
                    }
                    .padding(.horizontal, normalizeWidth(16)).padding(.vertical, normalizeHeight(16))
                }.scrollDismissesKeyboard(.interactively)
            }
        }
        .alert("Success", isPresented: $showSuccess) { Button("OK") { adminRouter.pop() } }
    }
}
