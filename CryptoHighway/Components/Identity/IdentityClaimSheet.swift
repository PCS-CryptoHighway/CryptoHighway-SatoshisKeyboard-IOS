//
//  IdentityClaimSheet.swift
//  CryptoHighway
//
//  MİSAFİR S8 (§Adım 6) — İSİM TÖRENİ GİRİŞİ. Metin girişi ilan host'una
//  KONULAMAZ (payload kendini kapatır + tap-to-dismiss klavyeyle çarpışır);
//  doğru desen ayrı sheet. İçerik sıfırdan değil: canlı filtre +
//  Available/Taken/ağ-hatası üç durumu CreateUsername'den; ilk isim
//  BEDAVA AMA KAZANILMIŞ, sonrakiler Gold bedelli (sunucu söyler).
//
//  Töreni mühürleyen cümle The Reader'ın: "Bir tane yaptın. Şimdi kendine
//  bir isim ver."
//

import SwiftUI

struct IdentityClaimSheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var authVM: AuthViewModel

    @ObservedObject private var claimVM = IdentityClaimViewModel.shared
    @StateObject private var checkVM = AuthViewModel()
    @State private var username = ""
    @State private var isWorking = false
    @State private var errorMessage: String? = nil
    @FocusState private var fieldFocused: Bool

    private var isFirstNaming: Bool { claimVM.state?.hasNamed != true }
    private var renameCostText: String {
        guard let cost = claimVM.state?.renameCost, cost.amount > 0 else { return "" }
        return "\(cost.amount) \(cost.currency)"
    }

    var body: some View {
        VStack(spacing: 0) {
            Text(isFirstNaming ? "THE NAMING" : "RENAME")
                .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                .foregroundStyle(Color.brandCyan.opacity(0.85))
                .tracking(2.5)
                .padding(.top, normalizeHeight(26))

            Text(LocalizedStringKey(isFirstNaming ? "identity.claim.title" : "identity.rename.title"))
                .font(.inter(normalize(22), weight: .bold))
                .foregroundStyle(.colorTextDark)
                .multilineTextAlignment(.center)
                .padding(.top, normalizeHeight(6))
                .padding(.horizontal, normalizeWidth(24))

            if isFirstNaming {
                Text(LocalizedStringKey("identity.claim.doctrine"))
                    .font(.inter(normalize(13), weight: .medium))
                    .foregroundStyle(.colorTextDark.opacity(0.6))
                    .multilineTextAlignment(.center)
                    .padding(.top, normalizeHeight(8))
                    .padding(.horizontal, normalizeWidth(28))
            } else if !renameCostText.isEmpty {
                // Bedel SUNUCUDAN — istemci fiyat uydurmaz.
                Text("RENAME COST · \(renameCostText)")
                    .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                    .foregroundStyle(Color.brandAmber.opacity(0.9))
                    .tracking(1.2)
                    .padding(.top, normalizeHeight(8))
            }

            TextField("Username", text: $username)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .focused($fieldFocused)
                .multilineTextAlignment(.center)
                .font(.system(size: normalize(20), weight: .bold, design: .monospaced))
                .padding(normalize(14))
                .background(RoundedRectangle(cornerRadius: normalize(10)).fill(Color.colorBlack.opacity(0.25)))
                .foregroundStyle(.colorTextDark)
                .padding(.top, normalizeHeight(20))
                .padding(.horizontal, normalizeWidth(28))
                .onChange(of: username) { _, _ in
                    // Bayat karar taşınmasın (D-10 dersi): her düzenleme
                    // Available/Taken kararını sıfırlar.
                    checkVM.isUsernameAvailable = nil
                    checkVM.isCheckUsernameError = nil
                }

            // CreateUsername üç-durum sözleşmesi (D-10): Available / Taken /
            // ağ-hatası ayrı cümleler — ağ hatası "alınmış" YALANI basamaz.
            Group {
                if checkVM.isUsernameAvailable == true {
                    Label {
                        Text("Available")
                            .font(.inter(normalize(13), weight: .medium))
                            .foregroundStyle(.brandTunes500)
                    } icon: {
                        Image("checkGreen")
                            .resizable()
                            .frame(width: normalizeWidth(16), height: normalizeWidth(16))
                    }
                    .transition(.opacity.combined(with: .scale(scale: 0.9)))
                } else if checkVM.isUsernameAvailable == false {
                    AuthGuardLine(.fault, "Username already taken")
                } else if checkVM.isCheckUsernameError != nil {
                    AuthGuardLine(.guidance, "Couldn't reach the registry. Try again.")
                } else if !username.isEmpty && username.count < 6 {
                    AuthGuardLine(.guidance, "Six characters or more.")
                }
            }
            .padding(.top, normalizeHeight(12))
            .animation(.spring(response: 0.32, dampingFraction: 0.7), value: checkVM.isUsernameAvailable)

            CustomButton(
                title: buttonTitle,
                bgColor: canSubmit ? .brand : .gray,
                textColor: .brandTunes950
            ) {
                submit()
            }
            .padding(.top, normalizeHeight(18))
            .padding(.horizontal, normalizeWidth(20))
            .disabled(!canSubmit)

            if isFirstNaming {
                Text(LocalizedStringKey("identity.claim.freeNote"))
                    .font(.dmSans(normalize(11), weight: .medium))
                    .foregroundStyle(.colorTextDark.opacity(0.45))
                    .multilineTextAlignment(.center)
                    .padding(.top, normalizeHeight(10))
                    .padding(.horizontal, normalizeWidth(32))
            }

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.colorSurfaceDark)
        .contentShape(Rectangle())
        .onTapGesture { fieldFocused = false }
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
        .interactiveDismissDisabled(isWorking)
        .onAppear {
            // Focus zamanlaması CreateName deseni: sheet otururken klavye
            // yarışmasın.
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
                fieldFocused = true
            }
        }
        .alert("Error", isPresented: Binding(
            get: { errorMessage != nil },
            set: { if !$0 { errorMessage = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage ?? "")
        }
    }

    private var buttonTitle: String {
        if isWorking { return NSLocalizedString("identity.claim.working", comment: "") }
        if checkVM.isCheckUsernameLoading { return "Checking..." }
        return isFirstNaming
            ? NSLocalizedString("identity.claim.cta", comment: "")
            : NSLocalizedString("identity.rename.cta", comment: "")
    }

    private var canSubmit: Bool {
        username.count >= 6 && !isWorking && !checkVM.isCheckUsernameLoading
    }

    private func submit() {
        guard canSubmit else { return }
        // Önce kayıt defterine sor (Available sözleşmesi) — asıl kapı POST'ta,
        // yarışın savunması DB kısıtında (409 aşağıda ayrıca eşlenir).
        checkVM.isUsernameAvailable = nil
        checkVM.isCheckUsernameError = nil
        checkVM.checkUsername(username: username) {
            guard checkVM.isUsernameAvailable == true else { return }
            performClaim()
        }
    }

    private func performClaim() {
        isWorking = true
        Task { @MainActor in
            do {
                _ = try await IdentityClaimService.shared.claim(username: username)
                // Tören mührü — kimlik commit'i ağır imza taşır.
                SFXManager.shared.play(.success, haptic: .heavy)
                claimVM.fetchIfStale(force: true)
                authVM.getAuthUser(forceRefresh: true)
                isWorking = false
                dismiss()
            } catch {
                isWorking = false
                errorMessage = Self.friendlyClaimError(error)
            }
        }
    }

    private static func friendlyClaimError(_ error: Error) -> String {
        if let apiError = error as? APIError, case .server(_, let message) = apiError, let message {
            if message.contains("USERNAME_TAKEN") {
                return NSLocalizedString("identity.claim.err.taken", comment: "")
            }
            if message.contains("USERNAME_NOT_ALLOWED") || message.contains("USERNAME_RESERVED") {
                return NSLocalizedString("identity.claim.err.notAllowed", comment: "")
            }
            if message.contains("INSUFFICIENT_GOLD") {
                return NSLocalizedString("identity.claim.err.gold", comment: "")
            }
            if message.contains("NOT_ELIGIBLE") {
                return NSLocalizedString("identity.claim.err.notEarned", comment: "")
            }
            if message.contains("NOT_AVAILABLE") {
                return NSLocalizedString("identity.claim.err.sealed", comment: "")
            }
        }
        return error.localizedDescription
    }
}
