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

    /// Duvarı açan yüzeyin adı — `guest_wall_shown` ile AYNI etiket
    /// (PK-surec-09). Üç huni olayı bu alan sayesinde ray bazında eşleşir.
    /// Varsayılanı var çünkü `#Preview` ve olası doğrudan sunumlar etiket
    /// taşımak zorunda değil; etiketsiz hâlde ölçü SUSMAZ, "unknown" der.
    var source: String = "unknown"

    /// ⚠ BU init AÇIKÇA YAZILMAK ZORUNDA — süs değil, DERLEME ŞARTI.
    ///
    /// Swift'in ÜRETTİĞİ memberwise init, struct'ta `private` saklı özellik
    /// varsa `private` olur. Bu view'da bir düzine `@State private var` var,
    /// dolayısıyla `LinkAccountSheet(source:)` YALNIZ bu dosyadan çağrılabilir
    /// olurdu — oysa tek gerçek çağıran `MainTabView.swift`teki
    /// `AccountLinkBridge`. Ölçüldü (`swiftc -typecheck`, iki dosyalık sentetik
    /// örnek): "argument passed to call that takes no arguments".
    ///
    /// Bugüne kadar sorun çıkmamasının sebebi, argümansız `LinkAccountSheet()`
    /// çağrısının memberwise init'e değil, Swift'in VARSAYILAN `init()`ine
    /// düşmesiydi — o internal'dır. Parametre eklenince o yol kapanır.
    init(source: String = "unknown") {
        self.source = source
    }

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
    /// `account_link_start` bu SUNUM için basıldı mı (PK-surec-09).
    /// `.onAppear` tek seferlik DEĞİLDİR (arka plandan dönüş onu yeniden
    /// tetikler) ve tekrar basılan bir "başladı", huninin payını duvarın
    /// payından büyük gösterirdi. Kalıcı/dedupe bir anahtar da YANLIŞ olurdu:
    /// vazgeçip ikinci kez deneyen oyuncunun GERÇEK ikinci denemesini yutardı.
    /// `@State` her sunumda taze doğar → tam olarak "sunum başına bir".
    @State private var startEmitted = false

    @StateObject private var authVM = AuthViewModel()

    private var normalizedEmail: String {
        email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    var body: some View {
        VStack(spacing: 0) {
            Text(AppLocale.t("auth.link.title"))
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
                        ? AppLocale.t("guest.link.sending")
                        : AppLocale.t("guest.link.sendCode"),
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
                        ? AppLocale.t("guest.link.linking")
                        : AppLocale.t("guest.link.confirm"),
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
        // Huninin ORTA adımı (PK-surec-09): duvar gösterildi ve oyuncu bağlama
        // yüzeyine FİİLEN ulaştı. `shown → start` düşüşü duvarın İKNA
        // kaybıdır; `start → done` düşüşü ise formun kendi sürtünmesi. İki
        // kayıp ayrı yerlerde onarılır, bu yüzden ayrı ölçülür.
        .onAppear {
            guard !startEmitted else { return }
            startEmitted = true
            FunnelTelemetry.shared.emit(.accountLinkStart, props: ["source": source])
        }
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
                //
                // 🔴 ÇIKMAZ KAPATILDI (2026-08-22): burada tek `OK` vardı.
                // Metin *"Farklı bir e-posta kullan"* diyordu ama oyuncuya
                // KULLANACAK bir yol vermiyordu — alert sözleşmesinin
                // ihlali (*"yalnız OK taşıyan alert bir çıkmazdır"*, T0-8'in
                // kök nedeni). Üstelik bu, misafir→kalıcı DÖNÜŞÜM yolunun
                // tam ortası: dönüşüm bugün %0.
                //
                // İlerleten aksiyon alanı BOŞALTIP ilk adıma döndürür; ikincil
                // düğme vazgeçmek isteyeni serbest bırakır. Misafir ilerlemesi
                // İKİ dalda da korunur — bu ekran hiçbir şeyi silmez.
                Alert(
                    title: Text(LocalizedStringKey("guest.link.takenTitle")),
                    message: Text(LocalizedStringKey("guest.link.takenBody")),
                    primaryButton: .default(Text(LocalizedStringKey("guest.link.tryAnother"))) {
                        email = ""
                        password = ""
                        code = ""
                        step = .credentials
                        registeredBridge = false
                    },
                    secondaryButton: .cancel(Text(LocalizedStringKey("common.notNow")))
                )
            } else {
                Alert(
                    title: Text(LocalizedStringKey("common.error")),
                    message: Text(errorMessage ?? AppLocale.t("errors.unknown")),
                    dismissButton: .default(Text(LocalizedStringKey("common.ok")))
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
                // 🔴 HUNİNİN SONU (PK-surec-09) — dönüşüm TAMAMLANDI.
                //
                // Konum SÖZLEŞMEDİR: bu satır `do` bloğunun BAŞARI dalında,
                // adım 4 (`linkAccount`) döndükten SONRA. `catch` dalında
                // KARŞILIĞI YOKTUR ve olmamalıdır — her akışta basan bir
                // "done", vazgeçen/başarısız olan koşuyu da dönüşüm sayar ve
                // metriği yapısal olarak %100 gösterirdi. Yarım-bağlanma
                // (adım 3 commit, adım 4 düştü) da BİLEREK sayılmaz: oyuncu
                // henüz kalıcı değildir, retry aynı sheet'te sürer.
                FunnelTelemetry.shared.emit(.accountLinkDone, props: ["source": source])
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

    /// 🔴 SHEET SUNUCUNUN HATA DİLİNİ KONUŞMUYORDU (2026-08-22).
    ///
    /// Burada YALNIZ Firebase `AuthErrorCode`ları eşleniyordu. Ama bağlama
    /// İKİ kapıdan geçiyor: önce Firebase `linkWithCredential`, sonra bizim
    /// `POST /users/me/link`. İkincisi `409 EMAIL_TAKEN` /
    /// `403 EMAIL_PROOF_REQUIRED` döndürüyor ve bunlar `AuthErrorCode`
    /// DEĞİL → `error.localizedDescription`e düşüyordu: oyuncu, dilinden
    /// bağımsız, ham sunucu cümlesi görüyordu.
    ///
    /// Dürüst karşılıklar ZATEN YAZILMIŞTI (`guest.link.takenBody`) — yalnız
    /// o dala ULAŞILAMIYORDU. Kod eşlemesi ikisini birleştirir.
    private static func friendlyLinkError(_ error: Error) -> String {
        // Sunucu kodu (varsa) ÖNCE — daha spesifik olan kazanır. Eşleme
        // KANONİK haritada yaşar (`ErrorMapper.backendErrorMap`), bu ekrana
        // özel değil: aynı kod başka bir yüzeyde de doğru cümleyi bulur.
        let esleme = ErrorMapper.toAppError(error)
        if esleme.code == .emailTaken || esleme.code == .emailProofRequired {
            return AppLocale.t(esleme.key)
        }
        let code = (error as NSError).code
        if code == AuthErrorCode.emailAlreadyInUse.rawValue
            || code == AuthErrorCode.credentialAlreadyInUse.rawValue {
            return AppLocale.t("guest.link.takenBody")
        }
        if code == AuthErrorCode.weakPassword.rawValue {
            return AppLocale.t("guest.link.weakPassword")
        }
        return error.localizedDescription
    }
}

#Preview {
    LinkAccountSheet()
}
