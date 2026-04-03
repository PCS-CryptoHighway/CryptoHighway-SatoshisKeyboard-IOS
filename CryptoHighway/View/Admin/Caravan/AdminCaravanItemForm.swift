import SwiftUI

struct AdminCaravanItemForm: View {
    @EnvironmentObject private var adminRouter: AdminFlowRouter
    @EnvironmentObject private var vm: AdminCaravanViewModel
    let editingId: String?

    @State private var storeProductId = ""
    @State private var itemId = ""
    @State private var startsAt = Date()
    @State private var endsAt = Date().addingTimeInterval(86400 * 7)
    @State private var status = "ACTIVE"
    @State private var showSuccess = false

    private var isEditing: Bool { editingId != nil }
    private let isoFormatter: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return f
    }()

    var body: some View {
        ZStack(alignment: .top) {
            Color.colorTabBar.ignoresSafeArea()
            VStack(spacing: 0) {
                Arrow_Header(title: isEditing ? "Edit Caravan Item" : "New Caravan Item") { adminRouter.pop() }
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.vertical, normalizeHeight(16))

                ScrollView(showsIndicators: false) {
                    VStack(spacing: normalizeHeight(20)) {
                        AdminFormSection(title: "Item Info") {
                            if !isEditing {
                                AdminFormField(label: "Store Product ID", text: $storeProductId, placeholder: "Store product ID")
                                AdminFormField(label: "Item ID", text: $itemId, placeholder: "Item ID")
                            }

                            if isEditing {
                                Picker("Status", selection: $status) {
                                    Text("Active").tag("ACTIVE")
                                    Text("Scheduled").tag("SCHEDULED")
                                    Text("Canceled").tag("CANCELED")
                                    Text("Ended").tag("ENDED")
                                }
                                .pickerStyle(.segmented)
                            }
                        }

                        AdminFormSection(title: "Schedule") {
                            DatePicker("Starts At", selection: $startsAt, displayedComponents: [.date, .hourAndMinute])
                                .foregroundStyle(.colorTextDark)
                                .tint(.brandTunes500)
                            DatePicker("Ends At", selection: $endsAt, displayedComponents: [.date, .hourAndMinute])
                                .foregroundStyle(.colorTextDark)
                                .tint(.brandTunes500)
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
        guard let id = editingId, let item = vm.caravanItems.first(where: { $0.id == id }) else { return }
        storeProductId = item.storeProductId ?? ""
        itemId = item.itemId ?? ""
        status = item.status ?? "ACTIVE"
        if let s = item.startsAt, let d = isoFormatter.date(from: s) { startsAt = d }
        if let e = item.endsAt, let d = isoFormatter.date(from: e) { endsAt = d }
    }

    private func save() {
        if isEditing, let id = editingId {
            vm.updateCaravanItem(id: id, UpdateCaravanItemRequest(
                status: status, startsAt: isoFormatter.string(from: startsAt), endsAt: isoFormatter.string(from: endsAt)
            )) { showSuccess = true }
        } else {
            vm.createCaravanItem(CreateCaravanItemRequest(
                storeProductId: storeProductId, itemId: itemId,
                startsAt: isoFormatter.string(from: startsAt), endsAt: isoFormatter.string(from: endsAt)
            )) { showSuccess = true }
        }
    }
}
