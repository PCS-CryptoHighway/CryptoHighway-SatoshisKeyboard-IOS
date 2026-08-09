//
//  LinkAccountSheet.swift
//  CryptoHighway
//
//  MİSAFİR S7 (MISAFIR_GIRIS_TASARIM §1 Adım 7) — misafiri kalıcı kimliğe
//  bağlar. SIRA SÖZLEŞMEDİR ve tasarımın taslağından BİLEREK farklıdır:
//
//    1. OTP gönder (intent 'signup' — kayıtlı e-posta İLK adımda söylenir)
//    2. Kod onayla (type 'pre-verify' → sunucuda posta-kutusu KANITI işareti)
//    3. linkWithCredential (anonim uid e-posta/parola kazanır, uid KORUNUR)
//    4. POST /users/me/link (kanıt=işaret; sunucu satırı yazar + Firebase
//       emailVerified bayrağını ÇEVİRİR)
//
//  Neden link ÖNCE değil: linkWithCredential SONRASI e-posta Firebase'de
//  var ama DB'de yoktur = 'orphan'. T0-8d yetim onarımı, kod onayı anında
//  orphan hesabı SİLER — yani taslak sıra misafirin yeni bağlanmış Firebase
//  hesabını yok ederdi. İşaret-önce sırası bu çakışmayı yapısal kapatır;
//  gerçek yetimlerin temizliği ise aynen doğru kalır.
//
//  Tüm akış SessionManager.beginLinking/endLinking kilidi altında: araya
//  giren evaluate `.needsEmailVerify` üretip oyuncuyu oyun ortasında
//  AuthOptions'a fırlatamaz (§1 Adım 7 pencere-takası riski).
//

import Combine
import FirebaseAuth
import SwiftUI

struct LinkAccountSheet: View {
    @Environment(\.dismiss) private var dismiss

    private enum Step { case credentials, code }
    @State private var step: Step = .credentials
    @State private var email = ""
    @State private var password = ""
    @State private var code = ""
    @State private var isWorking = false
    @State private var errorMessage: String? = nil
    @State private var registeredBridge = false
    // Yeniden-deneme köprüsü: kod onayı TEK seferliktir (sunucu başarılı
    // pre-verify'da kodu siler; tekrar onay 400 üretir) ama işaret TTL boyunca
    // geçerli — retry'da adım 2 atlanır, akış kaldığı adımdan sürer.
    @State private var didPreVerify = false
    // isLinking kilidi bu sheet'te mi? Yarım-bağlanmada kilit bilerek tutulur
    // (aşağıda catch); sheet kapanırsa sızmasın diye onDisappear çözer.
    @State private var holdsLinkLock = false

    @StateObject private var authVM = AuthViewModel()

    private var normalizedEmail: String {
        email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    var body: some View {
        VStack(spacing: 0) {
            Text("LINK YOUR RECORD")
                .font(.system(size: normalize(10), weight: .black, design: .monospaced))
                .foregroundStyle(Color.brandCyan.opacity(0.85))
                .tracking(2.5)
                .padding(.top, normalizeHeight(28))

            Text(LocalizedStringKey("guest.link.title"))
                .font(.inter(normalize(22), weight: .bold))
                .foregroundStyle(.colorTextDark)
                .multilineTextAlignment(.center)
                .padding(.top, normalizeHeight(6))
                .padding(.horizontal, normalizeWidth(24))

            Text(LocalizedStringKey("guest.link.subtitle"))
                .font(.inter(normalize(12), weight: .medium))
                .foregroundStyle(.colorTextDark.opacity(0.55))
                .multilineTextAlignment(.center)
                .padding(.top, normalizeHeight(8))
                .padding(.horizontal, normalizeWidth(28))

            switch step {
            case .credentials:
                VStack(spacing: normalizeHeight(12)) {
                    TextField("Email", text: $email)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .padding(normalize(14))
                        .background(RoundedRectangle(cornerRadius: normalize(10)).fill(Color.colorBlack.opacity(0.25)))
                        .foregroundStyle(.colorTextDark)

                    SecureField("Password (min 8)", text: $password)
                        .padding(normalize(14))
                        .background(RoundedRectangle(cornerRadius: normalize(10)).fill(Color.colorBlack.opacity(0.25)))
                        .foregroundStyle(.colorTextDark)
                }
                .padding(.top, normalizeHeight(24))
                .padding(.horizontal, normalizeWidth(20))

                CustomButton(
                    title: isWorking
                        ? NSLocalizedString("guest.link.sending", comment: "")
                        : NSLocalizedString("guest.link.sendCode", comment: ""),
                    bgColor: canSendCode ? .brand : .gray,
                    textColor: .brandTunes950
                ) {
                    sendCode()
                }
                .padding(.top, normalizeHeight(20))
                .padding(.horizontal, normalizeWidth(20))
                .disabled(!canSendCode)

            case .code:
                Text(LocalizedStringKey("guest.link.codeHint"))
                    .font(.dmSans(normalize(12), weight: .medium))
                    .foregroundStyle(.colorTextDark.opacity(0.6))
                    .multilineTextAlignment(.center)
                    .padding(.top, normalizeHeight(20))
                    .padding(.horizontal, normalizeWidth(28))

                TextField("Code", text: $code)
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(.center)
                    .font(.system(size: normalize(22), weight: .bold, design: .monospaced))
                    .padding(normalize(14))
                    .background(RoundedRectangle(cornerRadius: normalize(10)).fill(Color.colorBlack.opacity(0.25)))
                    .foregroundStyle(.colorTextDark)
                    .padding(.top, normalizeHeight(12))
                    .padding(.horizontal, normalizeWidth(60))

                CustomButton(
                    title: isWorking
                        ? NSLocalizedString("guest.link.linking", comment: "")
                        : NSLocalizedString("guest.link.confirm", comment: ""),
                    bgColor: (!code.isEmpty && !isWorking) ? .brand : .gray,
                    textColor: .brandTunes950
                ) {
                    confirmAndLink()
                }
                .padding(.top, normalizeHeight(20))
                .padding(.horizontal, normalizeWidth(20))
                .disabled(code.isEmpty || isWorking)
            }

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.colorSurfaceDark)
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
        .interactiveDismissDisabled(isWorking)
        .onDisappear {
            // Yarım-bağlanma sonrası kapanış: kilit süresiz tutulamaz —
            // karar SessionManager'a döner (endLinking → refresh).
            if holdsLinkLock {
                holdsLinkLock = false
                SessionManager.shared.endLinking()
            }
        }
        .onReceive(authVM.$errorMessage) { msg in
            if let msg, !msg.isEmpty {
                errorMessage = msg
                isWorking = false
            }
        }
        .alert(isPresented: Binding<Bool>(
            get: { errorMessage != nil || registeredBridge },
            set: { if !$0 { errorMessage = nil; registeredBridge = false } }
        )) {
            if registeredBridge {
                // R12 — merge Faz 1'de yok: kayıtlı e-postaya bağlanılamaz.
                Alert(
                    title: Text(LocalizedStringKey("guest.link.takenTitle")),
                    message: Text(LocalizedStringKey("guest.link.takenBody")),
                    dismissButton: .default(Text("OK"))
                )
            } else {
                Alert(
                    title: Text("Error"),
                    message: Text(errorMessage ?? NSLocalizedString("An unknown error occurred.", comment: "")),
                    dismissButton: .default(Text("OK"))
                )
            }
        }
    }

    private var canSendCode: Bool {
        !normalizedEmail.isEmpty && password.count >= 8 && !isWorking
    }

    /// Publisher'dan İLK değeri async bekler (PurchaseService.firstValue deseni).
    private static func firstValue<P: Publisher>(_ publisher: P) async throws -> P.Output {
        for try await value in publisher.values {
            return value
        }
        throw URLError(.cannotParseResponse)
    }

    private func sendCode() {
        guard canSendCode else { return }
        isWorking = true
        // intent 'signup' — kayıtlı e-posta kod ALMAZ, ilk adımda söylenir
        // (T0-8 kapısıyla aynı sözleşme; SMTP kotası da boşa yanmaz).
        authVM.sendVerificationCode(
            email: normalizedEmail,
            intent: "signup",
            onSuccess: {
                isWorking = false
                step = .code
            },
            onRegistered: {
                isWorking = false
                registeredBridge = true
            }
        )
    }

    private func confirmAndLink() {
        guard !code.isEmpty, !isWorking else { return }
        isWorking = true
        SessionManager.shared.beginLinking()
        holdsLinkLock = true
        Task { @MainActor in
            do {
                // 2. Posta kutusu KANITI: kod onayı işareti yazar; gerçek bir
                //    yetim varsa temizliği de (doğru şekilde) burada olur —
                //    misafirin hesabı henüz e-posta taşımadığı için güvende.
                //    Yeniden denemede ATLANIR: kod tüketilmiştir, sunucudaki
                //    işaret TTL boyunca yeter (tekrar onay 400 üretirdi).
                if !didPreVerify {
                    _ = try await Self.firstValue(
                        AuthService.shared.confirmVerificationCode(
                            code: code, type: "pre-verify", email: normalizedEmail
                        )
                    )
                    didPreVerify = true
                }
                // 3. Kimlik bağlama — yeniden denemede (kısmi başarı) atlanır.
                if Auth.auth().currentUser?.isAnonymous == true {
                    try await Self.firstValue(
                        FirebaseAuthService.shared.linkEmailCredential(
                            email: normalizedEmail, password: password
                        )
                    )
                    // Öz-onarım işareti: bu andan adım 4 başarısına kadar hesap
                    // yarım-bağlıdır; sheet kapatılırsa açılışta onarılır.
                    GuestSession.markLinkPending()
                }
                // 4. Sunucu satırı: kanıt=işaret; Firebase bayrağını da sunucu
                //    çevirir. Kontenjan/kampanya yolları TAM BURADA açılır.
                _ = try await GuestSession.shared.linkAccount()
                // Yerel doğrulama yarısı — e-posta kapısının iki bacağı da dolu.
                SessionManager.shared.markEmailAsVerified(email: normalizedEmail)
                // Kimlik commit'i — ağır imza (hesabın doğuşuyla aynı sınıf).
                SFXManager.shared.play(.success, haptic: .heavy)
                holdsLinkLock = false
                SessionManager.shared.endLinking()
                dismiss()
            } catch {
                // Kilit YALNIZ durum tutarlıyken bırakılır (hâlâ anonim).
                // Yarım-bağlanmada (adım 3 commit, adım 4 düştü) endLinking()
                // refresh'i .needsEmailVerify üretir → root takası sheet'i ve
                // retry bağlamını yok ederdi. Kilit tutulur: Confirm aynı
                // sheet'te adım 4'ü yeniden dener (didPreVerify kodu atlar,
                // isAnonymous guard'ı bağlamayı atlar).
                if Auth.auth().currentUser?.isAnonymous == true {
                    holdsLinkLock = false
                    SessionManager.shared.endLinking()
                }
                isWorking = false
                errorMessage = Self.friendlyLinkError(error)
            }
        }
    }

    private static func friendlyLinkError(_ error: Error) -> String {
        let code = (error as NSError).code
        if code == AuthErrorCode.emailAlreadyInUse.rawValue
            || code == AuthErrorCode.credentialAlreadyInUse.rawValue {
            return NSLocalizedString("guest.link.takenBody", comment: "")
        }
        if code == AuthErrorCode.weakPassword.rawValue {
            return NSLocalizedString("guest.link.weakPassword", comment: "")
        }
        return error.localizedDescription
    }
}

#Preview {
    LinkAccountSheet()
}
