//
//  StartView.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 19.02.2026.
//

import SwiftUI
import Kingfisher

struct StartView: View {
    @EnvironmentObject var router: AuthFlowRouter
    @StateObject private var authVM = AuthViewModel()
    @StateObject private var notificationsDevicesVM =
        NotificationsDevicesViewModel()
    @State private var isFailed: Bool = false
    @State private var showTermsOfUse: Bool = false
    @State private var showPrivacyPolicy: Bool = false
    @State private var isOldEnough: Bool = true
    @State private var errorMessage: String? = nil

    var body: some View {
        ZStack(alignment: .top){
            VStack(spacing: 0){
                Image("Logo")
                    .resizable()
                    .frame(width: normalizeWidth(32), height: normalizeWidth(32))
                    .padding(.top, normalizeHeight(16))
                
                Group{
                    if isFailed {
                        fallbackImage
                    }else{
                        KFImage(URL(string: router.selectedAvatarUrl))
                            .placeholder {
                                ProgressView()
                            }
                            .onFailure { _ in
                                withAnimation {
                                    isFailed = true
                                }
                            }
                            .cacheMemoryOnly()
                            .fade(duration: 0.25)
                            .resizable()
                            .scaledToFill()
                    }
                }
                .frame(width: normalizeWidth(128), height: normalizeWidth(128))
                .clipShape(Circle())
                .padding(.top, normalizeHeight(140))
               
                // Mono eyebrow hiyerarşisi — RDL karşılama dili (düz Inter yerine).
                Text("WELCOME TO CRYPTOHIGHWAY")
                    .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                    .foregroundStyle(Color.brandCyan.opacity(0.85))
                    .tracking(2.5)
                    .padding(.top, normalizeHeight(20))

                Text(welcomeText)
                    .font(.inter(normalize(26), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                    .padding(.top, normalizeHeight(6))
                    .multilineTextAlignment(.center)

                Text("start_description")
                    .font(.inter(normalize(14), weight: .regular))
                    .foregroundStyle(.colorTextDark.opacity(0.8))
                    .padding(.top, normalizeHeight(16))
                    .multilineTextAlignment(.center)

                // Age Gate — 17+ yaş doğrulaması
                VStack(spacing: normalizeHeight(6)) {
                    Text("Date of Birth")
                        .font(.dmSans(normalize(12), weight: .bold))
                        .foregroundStyle(.colorTextDark.opacity(0.6))

                    DatePicker(
                        "",
                        selection: $router.birthDate,
                        in: ...Date(),
                        displayedComponents: .date
                    )
                    .datePickerStyle(.compact)
                    .labelsHidden()
                    .colorScheme(.dark)
                    .onChange(of: router.birthDate) { _, newDate in
                        let age = Calendar.current.dateComponents([.year], from: newDate, to: Date()).year ?? 0
                        isOldEnough = age >= 17
                    }

                    if !isOldEnough {
                        Text("You must be at least 17 years old to use this app.")
                            .font(.dmSans(normalize(11), weight: .medium))
                            .foregroundStyle(.red.opacity(0.8))
                            .multilineTextAlignment(.center)
                    }
                }
                .padding(.top, normalizeHeight(16))

                CustomButton(title: "Start", bgColor: isOldEnough ? .brand : .gray, textColor: .brandTunes950) {
                    guard isOldEnough else { return }
                    if router.isOAuthFlow {
                        authVM.createAuthUser(
                            platform: "IOS",
                            avatarUrl: router.selectedAvatarUrl,
                            username: router.createUsername,
                            name: router.createName,
                            birthDate: router.birthDate
                        ) {
                            let email = router.createEmail.lowercased()
                            SessionManager.shared.markEmailAsVerified(
                                email: email
                            )
                            SessionManager.shared.completeSignupFlow()
                            requestNotificationPermissionThenRegisterDevice()
                        } onError: { msg in
                            self.errorMessage = msg
                        }
                    } else {
                        authVM.signUp(
                            email: router.createEmail,
                            password: router.password,
                            onSuccess: {
                                authVM.createAuthUser(
                                    platform: "IOS",
                                    avatarUrl: router.selectedAvatarUrl,
                                    username: router.createUsername,
                                    name: router.createName,
                                    birthDate: router.birthDate
                                ) {
                                    let email = router.createEmail.lowercased()
                                    SessionManager.shared.markEmailAsVerified(
                                        email: email
                                    )
                                    SessionManager.shared.completeSignupFlow()
                                    requestNotificationPermissionThenRegisterDevice()
                                } onError: { msg in
                                    self.errorMessage = msg
                                }
                            },
                            onError: { msg in
                                // 2026-06-12 — Firebase signUp fail (email zaten
                                // kayıtlı vb.) View'a açıkça raporlanır → alert
                                // tetiklenir, kullanıcı sebebini anlar.
                                self.errorMessage = msg
                            }
                        )
                    }
                }
                .padding(.top, normalizeHeight(40))
                
                Spacer()
            }
            .safeAreaInset(edge: .bottom) {
                Text(termsAndPrivacyText)
                    .font(.inter(normalize(12), weight: .medium))
                    .foregroundStyle(.colorTextDark)
                    .multilineTextAlignment(.center)
                    .padding(.bottom, normalizeHeight(16))
                    .tint(.colorTextDark)
                    .environment(\.openURL, OpenURLAction { url in
                        if url.absoluteString == "app://terms" {
                            showTermsOfUse = true
                        } else if url.absoluteString == "app://privacy" {
                            showPrivacyPolicy = true
                        }
                        return .handled
                    })
            }
            .padding(.horizontal, normalizeWidth(20))
        }
        .alert(isPresented: Binding<Bool>(
            get: { errorMessage != nil },
            set: { if !$0 { errorMessage = nil } }
        )) {
            Alert(
                title: Text("Error"),
                message: Text(errorMessage ?? "An unknown error occurred."),
                dismissButton: .default(Text("OK"))
            )
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(alignment: .top) {
            Image("startBG")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
                .overlay(alignment: .top) {
                    LinearGradient(colors: [Color(hex: "#031822"), .clear], startPoint: .bottom, endPoint: .top)
                        .ignoresSafeArea()
                }
                .overlay(alignment: .bottom) {
                    LinearGradient(colors: [Color(hex: "#031822").opacity(0.6), .clear], startPoint: .top, endPoint: .bottom)
                        .ignoresSafeArea()
                }
        }
        .fullScreenCover(isPresented: $showPrivacyPolicy) {
            PrivacyPolicySheet()
        }
        .fullScreenCover(isPresented: $showTermsOfUse) {
            TermsOfUseSheet()
        }
    }
    
    private var termsAndPrivacyText: AttributedString {
        let raw = NSLocalizedString("accept_terms_and_privacy", comment: "")
        let options = AttributedString.MarkdownParsingOptions(interpretedSyntax: .inlineOnlyPreservingWhitespace)
        guard var attributed = try? AttributedString(markdown: raw, options: options) else {
            return AttributedString(raw)
        }
        var isFirst = true
        for run in attributed.runs {
            guard let intent = run.inlinePresentationIntent,
                  intent.contains(.stronglyEmphasized) else { continue }
            if isFirst {
                attributed[run.range].link = URL(string: "app://terms")
                isFirst = false
            } else {
                attributed[run.range].link = URL(string: "app://privacy")
            }
        }
        return attributed
    }

    private var welcomeText: AttributedString {
        let raw = String(format: NSLocalizedString("welcome_user", comment: ""), router.createUsername)
        let options = AttributedString.MarkdownParsingOptions(interpretedSyntax: .inlineOnlyPreservingWhitespace)
        return (try? AttributedString(markdown: raw, options: options)) ?? AttributedString(raw)
    }

    private var fallbackImage: some View {
        Image("human_1")
            .resizable()
    }
    
    func requestNotificationPermissionThenRegisterDevice() {
        UNUserNotificationCenter.current()
            .requestAuthorization(options: [.alert, .badge, .sound]) {
                granted,
                error in
                if error != nil {
                    // Notification permission error
                }
                if granted {
                    DispatchQueue.main.async {
                        UIApplication.shared.registerForRemoteNotifications()
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                        notificationsDevicesVM.registerCurrentDevice()
                        // Hesabın DOĞUŞU rutin login değil — ağır imza
                        // (şiddet-ölçekli altın standart: büyük olay = tam şölen).
                        SFXManager.shared.play(.success, haptic: .heavy)
                        AnalyticsManager.shared.track("signup")
                        router.onSignedIn()
                    }
                } else {
                    // Kullanıcı izin vermedi → sadece flow'u tamamla
                    DispatchQueue.main.async {
                        // Hesabın DOĞUŞU rutin login değil — ağır imza
                        // (şiddet-ölçekli altın standart: büyük olay = tam şölen).
                        SFXManager.shared.play(.success, haptic: .heavy)
                        AnalyticsManager.shared.track("signup")
                        router.onSignedIn()
                    }
                }
            }
    }
}

#Preview {
    StartView()
        .environmentObject(AuthFlowRouter())
}
