//
//  AvatarSelection.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 10.09.2025.
//

import SwiftUI
import UserNotifications

struct StoryPages: View {
    @EnvironmentObject private var router: AuthFlowRouter

    @StateObject private var vm = AuthViewModel()
    @StateObject private var notificationsDevicesVM =
        NotificationsDevicesViewModel()
    @StateObject private var avatarVM = AvatarViewModel()

    @State private var selectedIndex = 0
    @State private var storyStep = 0
    @State private var username: String = ""
    @State private var selectedAvatarUrl: String = ""

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.colorBackgroundDark
                    .ignoresSafeArea()

                VStack(spacing: 0) {

                    ProgressView(
                        value: selectedIndex == 0
                            ? 1 : selectedIndex == 1 ? 3 : 6,
                        total: 6
                    )
                    .progressViewStyle(SpacedLinearProgressStyle())

                    if selectedIndex == 0 {
                        CreateUsername(username: $username)
                    } else if selectedIndex == 1 {
                        AvatarSelection(
                            selectedAvatarUrl: $selectedAvatarUrl,
                            username: $username,
                            firstUserName: $username
                        )
                        .environmentObject(avatarVM)
                    } else {
                        AnimatedStoryPages(storyStep: $storyStep)
                    }
                    
                    Spacer()

                    CustomButton(
                        title: "Continue",
                        bgColor: .colorPrimary1,
                        textColor: .colorBackgroundDark
                    ) {
                        //
                        if selectedIndex == 0 {
                            selectedIndex = 1
                        } else if selectedIndex == 1 {
                            selectedIndex = 2
                        } else if selectedIndex == 2 {
                            handleSignupCompleted()
                        }
                    }
                    .disabled(isContinueDisabled)
                    .opacity(isContinueDisabled ? 0.5 : 1)
                    .padding(.bottom, normalizeHeight(28))
                }
                .padding(.horizontal, normalizeWidth(16))
            }
            .onTapGesture {
                hideKeyboard()
            }
        }
    }

    private var isContinueDisabled: Bool {
        switch selectedIndex {
        case 0, 1:
            return !validateUsername()

        case 2:
            return storyStep < 4

        default:
            return true
        }
    }

    private func validateUsername() -> Bool {
        if username.isEmpty {
            return false
        }
        if username.count < 6 {
            return false
        }
        return true
    }

    private func handleSignupCompleted() {
        vm.createAuthUser(
            platform: "IOS",
            avatarUrl: selectedAvatarUrl,
            username: username,
            name: router.createName
        ) {
            let email = router.createEmail.lowercased()
            SessionManager.shared.markEmailAsVerified(email: email)
            SessionManager.shared.completeSignupFlow()

            requestNotificationPermissionThenRegisterDevice()
        } onError: { msg in
            print("createAuthUserFailed: ", msg)
        }

    }

    private func requestNotificationPermissionThenRegisterDevice() {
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
    StoryPages()
}
