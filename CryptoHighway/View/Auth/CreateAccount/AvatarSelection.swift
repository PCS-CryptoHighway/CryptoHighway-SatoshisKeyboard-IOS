// AvatarSelection.swift
import SwiftUI

struct AvatarSelection: View {
    // ViewModel'i Environment'tan alıyoruz (StoryPages'de inject etmiştik)
    @EnvironmentObject var router: AuthFlowRouter

    @StateObject private var authVM = AuthViewModel()
    @StateObject private var avatarVM = AvatarViewModel()
    @StateObject private var notificationsDevicesVM =
        NotificationsDevicesViewModel()

    // Seçili resmin URL'sini tutuyoruz artık
    @State private var selectedAvatarUrl: String = ""
    @State private var avatarTypeSelection: Int = 0

    // UI Durumları
    @State private var animalSelected = true
    @State private var humanSelected = false
    @State private var aiSelected = false

    @FocusState private var isFocused: Bool

    var body: some View {
        //
        ZStack(alignment: .top) {
            Color.colorTabBar.ignoresSafeArea()
            VStack(spacing: 0) {
                HStack {
                    Arrow_Header(title: "Bir avatar seç") {
                        router.pop()
                    }
                    Spacer()

                    Button {
                        router.pop()
                    } label: {
                        Text("Atla")
                            .font(.inter(normalize(13), weight: .regular))
                            .foregroundStyle(.colorTextDark.opacity(0.6))
                    }

                }

                // Seçili Büyük Profil Resmi
                ZStack {
                    Circle()
                        .fill(Color.colorSurfaceDark)
                        .frame(
                            width: normalizeWidth(120),
                            height: normalizeWidth(120)
                        )

                    if !selectedAvatarUrl.isEmpty {
                        AsyncImage(url: URL(string: selectedAvatarUrl)) {
                            image in
                            image.resizable().scaledToFit()
                        } placeholder: {
                            ProgressView()
                        }
                        .frame(
                            width: normalizeWidth(120),
                            height: normalizeWidth(120)
                        )
                        .clipShape(Circle())
                    } else {
                        // Varsayılan boş ikon
                        Image(systemName: "person.circle.fill")
                            .resizable()
                            .foregroundStyle(.gray)
                            .frame(
                                width: normalizeWidth(120),
                                height: normalizeWidth(120)
                            )
                    }
                }
                .padding(.top, normalizeHeight(8))

                Text(router.createName)
                    .font(.inter(normalize(20), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                    .padding(.top, normalizeHeight(16))

                Text("@\(router.createUsername)")
                    .font(.inter(normalize(12), weight: .medium))
                    .foregroundStyle(.colorTextDark.opacity(0.6))

                // KATEGORİ SEÇİMİ
                HStack(spacing: normalizeWidth(12)) {
                    RoundedSegmentedPicker(
                        selection: $avatarTypeSelection,
                        items: ["Robotik", "İnsan", "Hayvan"]
                    )
                }
                .padding(.top, normalizeHeight(40))
                .onChange(of: avatarTypeSelection) { _, newValue in
                    switch newValue {
                    case 0:
                        selectCategory(kind: "ai")
                    case 1:
                        selectCategory(kind: "human")
                    case 2:
                        selectCategory(kind: "animal")
                    default:
                        break
                    }
                }

                // GRID VIEW (API Data ile)
                if avatarVM.isLoading {
                    ProgressView()
                        .padding(.top, normalizeHeight(50))
                } else {
                    ScrollView {
                        ImageGridView(
                            avatars: avatarVM.avatars,
                            selectedAvatarUrl: $selectedAvatarUrl
                        )
                        .padding(.top, normalizeHeight(22))
                    }
                }
                Spacer()
            }
            .padding(.horizontal, normalizeWidth(16))
            .safeAreaInset(
                edge: .bottom,
                content: {
                    VStack {
                        CustomButton(
                            title: "Choose Avatar",
                            bgColor: Color(hex: "20FFEA"),
                            textColor: Color(hex: "#002420")
                        ) {
                            authVM.signUp(
                                email: router.createEmail,
                                password: router.password
                            ) {
                                authVM.createAuthUser(
                                    platform: "IOS",
                                    avatarUrl: selectedAvatarUrl,
                                    username: router.createUsername,
                                    name: router.createName
                                ) {
                                    let email = router.createEmail.lowercased()
                                    SessionManager.shared.markEmailAsVerified(
                                        email: email
                                    )
                                    SessionManager.shared.completeSignupFlow()

                                    requestNotificationPermissionThenRegisterDevice()
                                } onError: { msg in
                                    print("createAuthUserFailed: ", msg)
                                }
                            }
                        }
                        .padding(.top, normalizeHeight(16))
                        .disabled(authVM.isLoading)

                        Text(
                            "Avatarınızı istediğiniz zaman değiştirebilirsiniz."
                        )
                        .font(.inter(normalize(12), weight: .regular))
                        .foregroundStyle(.colorTextDark.opacity(0.6))
                        .padding(.top, normalizeHeight(16))
                    }
                    .padding(.horizontal, normalizeWidth(16))
                    .overlay(alignment: .top) {
                        Rectangle()
                            .frame(height: 1)
                            .foregroundStyle(.colorTextDark.opacity(0.1))
                    }
                    .background(.colorTabBar)
                }
            )
            .onAppear {
                selectCategory(kind: "animal")
            }
        }
    }

    // Kategori Seçim Mantığı
    private func selectCategory(kind: String) {
        // UI Güncelleme
        animalSelected = (kind == "animal")
        aiSelected = (kind == "ai")
        humanSelected = (kind == "human")

        // Veriyi Çek
        avatarVM.loadAvatars(kind: kind)
    }

    func requestNotificationPermissionThenRegisterDevice() {
        UNUserNotificationCenter.current()
            .requestAuthorization(options: [.alert, .badge, .sound]) {
                granted,
                error in
                if let error = error {
                    print("Notification permission error: \(error)")
                }
                if granted {
                    DispatchQueue.main.async {
                        UIApplication.shared.registerForRemoteNotifications()
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                        notificationsDevicesVM.registerCurrentDevice()
                        router.onSignedIn()
                    }
                } else {
                    // Kullanıcı izin vermedi → sadece flow'u tamamla
                    DispatchQueue.main.async {
                        router.onSignedIn()
                    }
                }
            }
    }
}

#Preview {
    AvatarSelection()
        .environmentObject(AuthFlowRouter())
}
