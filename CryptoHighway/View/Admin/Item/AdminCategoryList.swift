import SwiftUI
import Combine

struct AdminCategoryList: View {
    @EnvironmentObject private var adminRouter: AdminFlowRouter
    @EnvironmentObject private var vm: AdminItemsViewModel

    @State private var newCategoryName = ""
    @State private var showSuccess = false

    var body: some View {
        ZStack(alignment: .top) {
            Color.colorTabBar.ignoresSafeArea()
            VStack(spacing: 0) {
                Arrow_Header(title: "Categories") { adminRouter.pop() }
                    .padding(.horizontal, normalizeWidth(16)).padding(.vertical, normalizeHeight(16))

                if vm.isLoading { Spacer(); ProgressView().tint(.white); Spacer() }
                else {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: normalizeHeight(12)) {
                            // Add new category
                            AdminFormSection(title: "Add Category") {
                                HStack(spacing: normalizeWidth(8)) {
                                    AdminFormField(label: "Name", text: $newCategoryName, placeholder: "Category name")
                                    Button {
                                        guard !newCategoryName.isEmpty else { return }
                                        vm.createCategory(CreateCategoryRequest(name: newCategoryName)) {
                                            newCategoryName = ""
                                            vm.loadCategories()
                                        }
                                    } label: {
                                        Image(systemName: "plus.circle.fill").font(.system(size: normalize(24))).foregroundStyle(.brandTunes500)
                                    }
                                    .padding(.top, normalizeHeight(18))
                                }
                            }

                            // Category list
                            if vm.categories.isEmpty {
                                AdminEmptyState(icon: "folder", title: "No Categories", subtitle: "Create your first category.")
                            } else {
                                ForEach(vm.categories) { cat in
                                    AdminListRow(
                                        title: cat.name,
                                        subtitle: cat.gameId != nil ? "Game: \(cat.gameId!)" : "No game",
                                        status: "ACTIVE",
                                        onTap: { adminRouter.push(.categoryForm(id: cat.id)) },
                                        onDelete: { vm.deleteCategory(id: cat.id) { vm.loadCategories() } }
                                    )
                                }
                            }
                        }
                        .padding(.horizontal, normalizeWidth(16)).padding(.top, normalizeHeight(8))
                    }
                }
            }
        }
        .onAppear { vm.loadCategories() }
    }
}

struct AdminCategoryForm: View {
    @EnvironmentObject private var adminRouter: AdminFlowRouter
    @EnvironmentObject private var vm: AdminItemsViewModel
    let editingId: String?

    @State private var name = ""
    @State private var showSuccess = false
    @State private var isSaving = false

    private let cancellableHolder = CategoryFormCancellableHolder()

    init(editingId: String?) {
        self.editingId = editingId
    }

    var body: some View {
        ZStack(alignment: .top) {
            Color.colorTabBar.ignoresSafeArea()
            VStack(spacing: 0) {
                Arrow_Header(title: "Edit Category") { adminRouter.pop() }
                    .padding(.horizontal, normalizeWidth(16)).padding(.vertical, normalizeHeight(16))

                VStack(spacing: normalizeHeight(20)) {
                    AdminFormSection(title: "Category") {
                        AdminFormField(label: "Name", text: $name, placeholder: "Category name")
                    }
                    if isSaving { ProgressView().tint(.white) }
                    else { CustomButton(title: "Update", bgColor: .brandTunes500) { save() } }
                }
                .padding(.horizontal, normalizeWidth(16)).padding(.vertical, normalizeHeight(16))
                Spacer()
            }
        }
        .onAppear {
            if let id = editingId, let cat = vm.categories.first(where: { $0.id == id }) { name = cat.name }
        }
        .alert("Success", isPresented: $showSuccess) { Button("OK") { adminRouter.pop() } }
    }

    private func save() {
        guard let id = editingId else { return }
        isSaving = true
        SessionManager.shared.accessTokenPublisher
            .flatMap { token in
                AdminCatalogService.shared.updateCategory(id: id, body: UpdateCategoryRequest(name: name), bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { _ in isSaving = false } receiveValue: { _ in showSuccess = true }
            .store(in: &cancellableHolder.cancellables)
    }
}

class CategoryFormCancellableHolder {
    var cancellables = Set<AnyCancellable>()
}
