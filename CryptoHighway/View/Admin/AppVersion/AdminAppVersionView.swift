import SwiftUI
import Combine

struct AdminAppVersionView: View {
    @EnvironmentObject private var adminRouter: AdminFlowRouter

    @State private var platforms: [AppInfo] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var editingPlatform: String?
    @State private var minVersion = ""
    @State private var currentVersion = ""
    @State private var isSaving = false
    @State private var showSuccess = false

    private var cancellableHolder = CancellableHolder()

    var body: some View {
        ZStack(alignment: .top) {
            Color.colorTabBar.ignoresSafeArea()

            VStack(spacing: 0) {
                Arrow_Header(title: "App Versions") {
                    adminRouter.pop()
                }
                .padding(.horizontal, normalizeWidth(16))
                .padding(.vertical, normalizeHeight(16))

                if isLoading {
                    Spacer()
                    ProgressView().tint(.white)
                    Spacer()
                } else if let errorMessage {
                    Spacer()
                    Text(errorMessage)
                        .font(.inter(normalize(14), weight: .medium))
                        .foregroundStyle(.red)
                    Spacer()
                } else {
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: normalizeHeight(16)) {
                            ForEach(platforms, id: \.id) { info in
                                platformCard(info)
                            }
                        }
                        .padding(.horizontal, normalizeWidth(16))
                        .padding(.top, normalizeHeight(16))
                    }
                }
            }
        }
        .onAppear { loadData() }
        .alert("Success", isPresented: $showSuccess) {
            Button("OK") {}
        } message: {
            Text("App version updated successfully.")
        }
    }

    private func platformCard(_ info: AppInfo) -> some View {
        VStack(alignment: .leading, spacing: normalizeHeight(12)) {
            HStack {
                Image(systemName: info.platform == "IOS" ? "apple.logo" : "android")
                    .font(.system(size: normalize(18)))
                    .foregroundStyle(.brandTunes500)
                Text(info.platform)
                    .font(.inter(normalize(16), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                Spacer()
                Button {
                    editingPlatform = info.platform
                    minVersion = info.minVersion
                    currentVersion = info.currentVersion
                } label: {
                    Text("Edit")
                        .font(.inter(normalize(12), weight: .semibold))
                        .foregroundStyle(.brandTunes500)
                }
            }

            if editingPlatform == info.platform {
                AdminFormField(label: "Min Version", text: $minVersion, placeholder: "e.g. 1.0.0")
                AdminFormField(label: "Current Version", text: $currentVersion, placeholder: "e.g. 1.2.0")

                HStack(spacing: normalizeWidth(12)) {
                    Button {
                        editingPlatform = nil
                    } label: {
                        Text("Cancel")
                            .font(.inter(normalize(13), weight: .semibold))
                            .foregroundStyle(.colorTextDark.opacity(0.6))
                    }
                    Spacer()
                    if isSaving {
                        ProgressView().tint(.white)
                    } else {
                        CustomButton(title: "Save", bgColor: .brandTunes500) {
                            saveVersion(platform: info.platform)
                        }
                    }
                }
            } else {
                HStack {
                    VStack(alignment: .leading, spacing: normalizeHeight(4)) {
                        Text("Min: \(info.minVersion)")
                            .font(.inter(normalize(13), weight: .medium))
                            .foregroundStyle(.colorTextDark.opacity(0.6))
                        Text("Current: \(info.currentVersion)")
                            .font(.inter(normalize(13), weight: .medium))
                            .foregroundStyle(.colorTextDark.opacity(0.6))
                    }
                    Spacer()
                }
            }
        }
        .padding(normalizeWidth(16))
        .background(
            RoundedRectangle(cornerRadius: normalize(16))
                .fill(Color.colorTextDark.opacity(0.05))
        )
    }

    private func loadData() {
        isLoading = true
        errorMessage = nil
        SessionManager.shared.accessTokenPublisher
            .flatMap { token in
                AdminAppInfoService.shared.getAllAppInfo(bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { completion in
                isLoading = false
                if case .failure(let error) = completion {
                    errorMessage = ErrorMapper.toAppError(error).localizedMessage
                }
            } receiveValue: { response in
                platforms = response.data
            }
            .store(in: &cancellableHolder.cancellables)
    }

    private func saveVersion(platform: String) {
        isSaving = true
        let body = UpdateAppInfoRequest(minVersion: minVersion, currentVersion: currentVersion)
        SessionManager.shared.accessTokenPublisher
            .flatMap { token in
                AdminAppInfoService.shared.updateAppInfo(platform: platform, body: body, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { completion in
                isSaving = false
                if case .failure(let error) = completion {
                    errorMessage = ErrorMapper.toAppError(error).localizedMessage
                }
            } receiveValue: { _ in
                editingPlatform = nil
                showSuccess = true
                loadData()
            }
            .store(in: &cancellableHolder.cancellables)
    }
}

private class CancellableHolder {
    var cancellables = Set<AnyCancellable>()
}
