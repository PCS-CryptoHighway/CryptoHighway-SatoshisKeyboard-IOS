import SwiftUI

struct AdminTemplatesList: View {
    @EnvironmentObject private var adminRouter: AdminFlowRouter
    @EnvironmentObject private var vm: AdminNotificationsViewModel

    var body: some View {
        ZStack(alignment: .top) {
            Color.colorTabBar.ignoresSafeArea()
            VStack(spacing: 0) {
                HStack {
                    Arrow_Header(title: "Templates") { adminRouter.pop() }
                    Spacer()
                    Button { adminRouter.push(.templateForm(id: nil)) } label: {
                        Image(systemName: "plus.circle.fill").font(.system(size: normalize(22))).foregroundStyle(.brandTunes500)
                    }
                }
                .padding(.horizontal, normalizeWidth(16)).padding(.vertical, normalizeHeight(16))

                if vm.isLoading { Spacer(); ProgressView().tint(.white); Spacer() }
                else if vm.templates.isEmpty {
                    AdminEmptyState(icon: "doc.text", title: "No Templates", subtitle: "No notification templates found.")
                } else {
                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: normalizeHeight(8)) {
                            ForEach(vm.templates) { template in
                                VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                                    HStack {
                                        Text(template.key ?? "N/A")
                                            .font(.inter(normalize(14), weight: .bold)).foregroundStyle(.colorTextDark)
                                        Spacer()
                                        Text("\(template.variants?.count ?? 0) variants")
                                            .font(.inter(normalize(11), weight: .medium)).foregroundStyle(.colorTextDark.opacity(0.4))
                                    }
                                    Text(template.title ?? "N/A")
                                        .font(.inter(normalize(12), weight: .medium)).foregroundStyle(.colorTextDark.opacity(0.6))
                                    Text(template.body ?? "")
                                        .font(.inter(normalize(11), weight: .regular)).foregroundStyle(.colorTextDark.opacity(0.4))
                                        .lineLimit(2)
                                }
                                .padding(normalizeWidth(14))
                                .background(RoundedRectangle(cornerRadius: normalize(12)).fill(Color.colorTextDark.opacity(0.05)))
                                .onTapGesture { adminRouter.push(.variantForm(templateId: template.id)) }
                            }
                        }
                        .padding(.horizontal, normalizeWidth(16)).padding(.top, normalizeHeight(8))
                    }
                }
            }
        }
        .onAppear { vm.loadTemplates() }
    }
}
