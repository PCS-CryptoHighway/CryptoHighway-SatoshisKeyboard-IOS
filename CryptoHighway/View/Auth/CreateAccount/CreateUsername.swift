//
//  CreateUsername.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 12.09.2025.
//

import SwiftUI

struct CreateUsername: View {
    @EnvironmentObject var router: AuthFlowRouter
    @StateObject private var authVM = AuthViewModel()
    @State private var username: String = ""

    var isButtonDisabled: Bool {
        username.isEmpty || authVM.isCheckUsernameLoading
    }

    var body: some View {
        ZStack(alignment: .top) {
            Color.colorTabBar
                .ignoresSafeArea()

            VStack(spacing: 0) {

                Arrow_Header(title: "Choose your username") {
                    router.pop()
                }

                CustomTextInput(
                    input: $username,
                    placeholder: "@username",
                    iconName: "password",
                    error: false
                )
                .onChange(of: username) { _, newValue in
                    let trimmed = String(newValue.prefix(20))
                    // "@" filtrele: placeholder "@username" yüzünden kullanıcı "@"
                    // yazınca username "@öz" oluyor, display "@\(username)" → "@@öz".
                    // Username asla "@" içermemeli (prefix UI'da ekleniyor).
                    let filtered = trimmed.filter { !$0.isWhitespace && $0 != "@" }
                    if username != filtered {
                        username = filtered
                    }
                    // 2026-06-12 — User yeni karakter yazdığında eski check
                    // feedback'ini (Available yeşil / Taken kırmızı) reset et;
                    // yoksa "decided" taken çıkınca "decided2" yazmasına rağmen
                    // kırmızı bant durur, kafa karıştırır.
                    if authVM.isUsernameAvailable != nil || authVM.isCheckUsernameError != nil {
                        authVM.isUsernameAvailable = nil
                        authVM.isCheckUsernameError = nil
                    }
                }
                .padding(.top, normalizeHeight(32))

                if authVM.isUsernameAvailable == true {
                    Label {
                        Text("Available")
                            .font(.inter(normalize(13), weight: .medium))
                            .foregroundStyle(.brandTunes500)
                    } icon: {
                        Image("checkGreen")
                            .resizable()
                            .frame(
                                width: normalizeWidth(16),
                                height: normalizeWidth(16)
                            )
                    }
                    .padding(.top, normalizeHeight(16))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    // Onay statik belirmesin — minik pop (value-based animation).
                    .transition(.opacity.combined(with: .scale(scale: 0.9)))
                } else if authVM.isCheckUsernameError != nil {
                    Label {
                        Text("Username already taken")
                            .font(.inter(normalize(13), weight: .medium))
                            .foregroundStyle(.colorError)
                    } icon: {
                        Image("danger")
                            .resizable()
                            .frame(
                                width: normalizeWidth(16),
                                height: normalizeWidth(16)
                            )
                    }
                    .padding(.top, normalizeHeight(16))
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                Spacer()

            }
            .safeAreaInset(
                edge: .bottom,
                content: {
                    CustomButton(
                        title: authVM.isCheckUsernameLoading
                            ? "Checking..." : "Continue",
                        bgColor: isButtonDisabled
                            ? .brand.opacity(0.1)
                            : .brandTunes500,
                        textColor: isButtonDisabled
                            ? .colorTextDark.opacity(0.4)
                        : .brandTunes950
                    ) {
                        guard !isButtonDisabled else { return }
                        authVM.isCheckUsernameError = nil

                        authVM.checkUsername(username: username) {
                            if authVM.isUsernameAvailable == true {
                                SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
                                router.createUsername = username
                                if router.isOAuthFlow {
                                    router.pushAvatarSelection()
                                } else {
                                    router.pushCreatePassword()
                                }
                            } else {
                                // Username taken
                            }
                        }
                    }
                    .disabled(isButtonDisabled)
                    .padding(.bottom, normalizeHeight(16))
                }
            )
            .padding(.horizontal, normalizeWidth(16))
        }
    }
}

#Preview {
    CreateUsername()
}
