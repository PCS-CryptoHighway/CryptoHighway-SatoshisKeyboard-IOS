import SwiftUI

struct AdminTemplateForm: View {
    @EnvironmentObject private var adminRouter: AdminFlowRouter
    @EnvironmentObject private var vm: AdminNotificationsViewModel
    let editingId: String?

    @State private var key = ""
    @State private var title = ""
    @State private var bodyText = ""
    @State private var deepLink = ""
    @State private var imageUrl = ""
    @State private var showSuccess = false

    var body: some View {
        ZStack(alignment: .top) {
            Color.colorTabBar.ignoresSafeArea()
            VStack(spacing: 0) {
                Arrow_Header(title: "New Template") { adminRouter.pop() }
                    .padding(.horizontal, normalizeWidth(16)).padding(.vertical, normalizeHeight(16))

                ScrollView(showsIndicators: false) {
                    VStack(spacing: normalizeHeight(20)) {
                        AdminFormSection(title: "Template Info") {
                            AdminFormField(label: "Key", text: $key, placeholder: "e.g. welcome_push")
                            AdminFormField(label: "Title", text: $title, placeholder: "Notification title")
                            AdminFormField(label: "Body", text: $bodyText, placeholder: "Notification body")
                            AdminFormField(label: "Deep Link", text: $deepLink, placeholder: "Optional")
                            AdminFormField(label: "Image URL", text: $imageUrl, placeholder: "Optional")
                        }

                        if let error = vm.errorMessage { Text(error).font(.inter(normalize(13), weight: .medium)).foregroundStyle(.red) }
                        if vm.isSaving { ProgressView().tint(.white) }
                        else {
                            CustomButton(title: "Create Template", bgColor: .brandTunes500) {
                                vm.createTemplate(CreateTemplateRequest(
                                    key: key, title: title, body: bodyText,
                                    deepLink: deepLink.isEmpty ? nil : deepLink,
                                    imageUrl: imageUrl.isEmpty ? nil : imageUrl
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
