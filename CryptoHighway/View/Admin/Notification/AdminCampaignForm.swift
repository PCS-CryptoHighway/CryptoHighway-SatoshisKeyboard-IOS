import SwiftUI

struct AdminCampaignForm: View {
    @EnvironmentObject private var adminRouter: AdminFlowRouter
    @EnvironmentObject private var vm: AdminNotificationsViewModel
    let editingId: String?

    @State private var name = ""
    @State private var type = "ONE_OFF"
    @State private var status = "DRAFT"
    @State private var titleOverride = ""
    @State private var bodyOverride = ""
    @State private var deepLink = ""
    @State private var showSuccess = false

    var body: some View {
        ZStack(alignment: .top) {
            Color.colorTabBar.ignoresSafeArea()
            VStack(spacing: 0) {
                Arrow_Header(title: editingId != nil ? "Edit Campaign" : "New Campaign") { adminRouter.pop() }
                    .padding(.horizontal, normalizeWidth(16)).padding(.vertical, normalizeHeight(16))

                ScrollView(showsIndicators: false) {
                    VStack(spacing: normalizeHeight(20)) {
                        AdminFormSection(title: "Campaign Info") {
                            AdminFormField(label: "Name", text: $name, placeholder: "Campaign name")
                            Picker("Type", selection: $type) {
                                Text("One-Off").tag("ONE_OFF"); Text("Recurring").tag("RECURRING")
                            }.pickerStyle(.segmented)
                            Picker("Status", selection: $status) {
                                Text("Draft").tag("DRAFT"); Text("Scheduled").tag("SCHEDULED")
                            }.pickerStyle(.segmented)
                        }

                        AdminFormSection(title: "Content Override") {
                            AdminFormField(label: "Title", text: $titleOverride, placeholder: "Optional title override")
                            AdminFormField(label: "Body", text: $bodyOverride, placeholder: "Optional body override")
                            AdminFormField(label: "Deep Link", text: $deepLink, placeholder: "Optional deep link")
                        }

                        if let error = vm.errorMessage { Text(error).font(.inter(normalize(13), weight: .medium)).foregroundStyle(.red) }
                        if vm.isSaving { ProgressView().tint(.white) }
                        else {
                            CustomButton(title: "Create Campaign", bgColor: .brandTunes500) {
                                vm.createCampaign(CreateCampaignRequest(
                                    name: name, type: type, status: status, scheduledAt: nil, templateId: nil,
                                    titleOverride: titleOverride.isEmpty ? nil : titleOverride,
                                    bodyOverride: bodyOverride.isEmpty ? nil : bodyOverride,
                                    deepLink: deepLink.isEmpty ? nil : deepLink, imageUrl: nil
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
