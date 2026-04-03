import SwiftUI

struct AdminVariantForm: View {
    @EnvironmentObject private var adminRouter: AdminFlowRouter
    @EnvironmentObject private var vm: AdminNotificationsViewModel
    let templateId: String

    @State private var locale = ""
    @State private var title = ""
    @State private var bodyText = ""
    @State private var deepLink = ""
    @State private var showSuccess = false

    var body: some View {
        ZStack(alignment: .top) {
            Color.colorTabBar.ignoresSafeArea()
            VStack(spacing: 0) {
                Arrow_Header(title: "Add Variant") { adminRouter.pop() }
                    .padding(.horizontal, normalizeWidth(16)).padding(.vertical, normalizeHeight(16))

                ScrollView(showsIndicators: false) {
                    VStack(spacing: normalizeHeight(20)) {
                        AdminFormSection(title: "Variant Info") {
                            AdminFormField(label: "Locale", text: $locale, placeholder: "e.g. tr-TR, en-US")
                            AdminFormField(label: "Title", text: $title, placeholder: "Localized title")
                            AdminFormField(label: "Body", text: $bodyText, placeholder: "Localized body")
                            AdminFormField(label: "Deep Link", text: $deepLink, placeholder: "Optional")
                        }

                        if let error = vm.errorMessage { Text(error).font(.inter(normalize(13), weight: .medium)).foregroundStyle(.red) }
                        if vm.isSaving { ProgressView().tint(.white) }
                        else {
                            CustomButton(title: "Create Variant", bgColor: .brandTunes500) {
                                vm.createVariant(templateId: templateId, CreateVariantRequest(
                                    locale: locale, title: title, body: bodyText,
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
