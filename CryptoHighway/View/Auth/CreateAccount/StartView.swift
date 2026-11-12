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
    // D-14 — çift tap 2× signUp yapıyordu; ikincisi "email already in use" ile
    // BAŞARILI kayıttan SONRA hata alert'i basıyordu.
    @State private var isSubmitting = false
    // D-15 watchdog tek-atış guard'ı.
    @State private var didSettle = false
    // T0-8c — yarış artığı: kapı (e-posta adımı) geçildikten SONRA aynı
    // e-postayla kayıt başka yerde tamamlanmış olabilir; Firebase burada
    // "email-already-in-use" der. Ölü uçlu alert yerine köprü: Giriş yap
    // (e-posta dolu) ya da vazgeç.
    @State private var emailInUseBridge = false
    // AKIŞ TUZAĞI FIX (2026-08-09) — OAuth dalında POST /users 409 (username
    // yarışta kapıldı): StartView'da geri yol YOKTU, her Start aynı 409'a
    // çarpıyordu. Köprü: alert primary → pop×2 ile CreateUsername'e dönüş.
    @State private var usernameConflictBridge = false

    var body: some View {
        ZStack(alignment: .top){
            VStack(spacing: 0){
                Image("Logo")
                    .resizable()
                    .frame(width: normalizeWidth(32), height: normalizeWidth(32))
                    .padding(.top, normalizeHeight(16))
                
                Group{
                    // DENETİM FIX 4 — "Later" yolunda selectedAvatarUrl boş
                    // geliyordu; URL(string:"") nil olduğu için Kingfisher
                    // .onFailure'ın ateşleyeceği GARANTİ değildi → doğuş
                    // ekranında KALICI ProgressView riski. Boş = human_1,
                    // koşulsuz (uygulamanın kanonik sentinel'i, Avatar.swift:21).
                    if isFailed || router.selectedAvatarUrl.isEmpty {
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
                .padding(.top, normalizeHeight(64))
               
                // Mono eyebrow hiyerarşisi — RDL karşılama dili (düz Inter yerine).
                Text(AppLocale.t("auth.start.welcome"))
                    .foregroundStyle(Color.brandCyan.opacity(0.85))
                    .rdlYazi(.bolum)
                    .padding(.top, normalizeHeight(20))

                Text(welcomeText)
                    .font(.inter(normalize(24), weight: .bold))
                    .foregroundStyle(Color.rdlMetin)
                    .padding(.top, normalizeHeight(6))
                    .multilineTextAlignment(.center)

                Text("start_description")
                    .font(.inter(normalize(14), weight: .regular))
                    .foregroundStyle(Color.rdlMetin.opacity(0.8))
                    .padding(.top, normalizeHeight(16))
                    .multilineTextAlignment(.center)

                // Age Gate — 17+ yaş doğrulaması (S5: blok AgeGateField'a
                // taşındı — misafir ekranıyla ORTAK tek eşik; davranış aynı).
                AgeGateField(birthDate: $router.birthDate, isOldEnough: $isOldEnough)
                    .padding(.top, normalizeHeight(16))

                CustomButton(
                    title: isSubmitting ? "Opening the gate…" : "Start",
                    bgColor: Color.rdlVurgu,
                    textColor: Color.rdlVurguUstuCH
                ) {
                    guard isOldEnough, !isSubmitting else { return }
                    isSubmitting = true
                    didSettle = false
                    armGateWatchdog()
                    if router.isOAuthFlow {
                        authVM.createAuthUser(
                            platform: "IOS",
                            avatarUrl: router.selectedAvatarUrl,
                            username: router.createUsername,
                            name: router.createName,
                            birthDate: router.birthDate
                        ) {
                            // DENETİM FIX 2 — watchdog'u BAŞARI dalında da
                            // silahsızlandır. Aşağıdaki izin diyaloğu SİSTEM
                            // diyaloğudur ve sınırsız süre bekler; 12sn'den
                            // uzun süren oyuncu SAHTE hata görüyordu.
                            // isSubmitting true KALIR → perde AppCoordinator
                            // pencere swap'ine kadar durur.
                            didSettle = true
                            let email = router.createEmail.lowercased()
                            SessionManager.shared.markEmailAsVerified(
                                email: email
                            )
                            SessionManager.shared.completeSignupFlow()
                            registerDeviceIfNotificationsAlreadyGranted()
                            armPostCreationWatchdog()
                        } onError: { msg in
                            didSettle = true
                            isSubmitting = false
                            self.errorMessage = msg
                        } onConflict: { _ in
                            // Kalıcı çakışma — jenerik alert değil, çıkışlı köprü.
                            didSettle = true
                            isSubmitting = false
                            usernameConflictBridge = true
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
                                    // DENETİM FIX 2 — bkz. yukarı.
                                    didSettle = true
                                    let email = router.createEmail.lowercased()
                                    SessionManager.shared.markEmailAsVerified(
                                        email: email
                                    )
                                    SessionManager.shared.completeSignupFlow()
                                    registerDeviceIfNotificationsAlreadyGranted()
                                    // AKIŞ AVI: OAuth dalıyla PARİTE — checkBackendUser
                                    // dönmezse perde sonsuzdu; watchdog e-posta yolunda
                                    // da kurulur (çoğunluk yolu korumasızdı).
                                    armPostCreationWatchdog()
                                } onError: { msg in
                                    didSettle = true
                                    isSubmitting = false
                                    self.errorMessage = msg
                                }
                            },
                            onError: { msg in
                                // 2026-06-12 — Firebase signUp fail (email zaten
                                // kayıtlı vb.) View'a açıkça raporlanır → alert
                                // tetiklenir, kullanıcı sebebini anlar.
                                didSettle = true
                                isSubmitting = false
                                self.errorMessage = msg
                            },
                            onEmailInUse: {
                                didSettle = true
                                isSubmitting = false
                                // AKIŞ AVI: faz .signingUp'ta kalırsa köprüden gelen
                                // BAŞARILI giriş ekranı asla değiştiremiyordu (evaluate
                                // erken dönüyor). OAuth iptal dallarıyla aynı desen.
                                SessionManager.shared.abortSignupFlow()
                                emailInUseBridge = true
                            }
                        )
                    }
                }
                .disabled(!isOldEnough || isSubmitting)   // 15.2 · GERÇEK devre dışı (VoiceOver "sönük" duyurur)
                .padding(.top, normalizeHeight(40))
                .disabled(!isOldEnough || isSubmitting)

                Spacer()
            }
            .safeAreaInset(edge: .bottom) {
                Text(termsAndPrivacyText)
                    .font(.inter(normalize(12), weight: .medium))
                    .foregroundStyle(Color.rdlMetin)
                    .multilineTextAlignment(.center)
                    .padding(.bottom, normalizeHeight(16))
                    .tint(Color.rdlMetin)
                    .environment(\.openURL, OpenURLAction { url in
                        if url.absoluteString == "app://terms" {
                            showTermsOfUse = true
                        } else if url.absoluteString == "app://privacy" {
                            showPrivacyPolicy = true
                        }
                        return .handled
                    })
            }
            // 🔴 SAYFA KENARI HİZAYA ÇEKİLDİ (20pt → 16pt · 2026-09-15 · hüküm 21.233)
            //    39 sayfanın 32'si 16pt; bu sayfaya girince bütün
            //    içerik 4pt içeri kayıyordu.
            .padding(.horizontal, normalizeWidth(16))

            // D-15 — başarı sonrası 0-9sn KÖR pencere kapanır: markanın imza
            // perdesi. Başarı dalında KAPATILMAZ; AppCoordinator phase
            // .signedIn'de pencereyi swap edince StartView zaten yıkılır.
            if isSubmitting {
                ReaderLoadingView(note: AppLocale.t("auth.loading.forgingRecord"))
                    .transition(.opacity)
                    .zIndex(999)
            }
        }
        .alert(isPresented: Binding<Bool>(
            get: { errorMessage != nil || emailInUseBridge || usernameConflictBridge },
            set: { if !$0 {
                errorMessage = nil
                emailInUseBridge = false
                usernameConflictBridge = false
            } }
        )) {
            // T0-8c — iki alert AYNI kanalda yaşar (iki ayrı .alert aynı
            // düğümde yarışır ve biri sessizce ölür). Köprü hâli önceliklidir:
            // "zaten kayıtlı" bir hata değil, yanlış kapı bilgisidir — çıkışı
            // olan sunum ister.
            if emailInUseBridge {
                Alert(
                    title: Text(LocalizedStringKey("auth.gate.registeredTitle")),
                    message: Text(LocalizedStringKey("auth.gate.registeredBody")),
                    primaryButton: .default(Text(LocalizedStringKey("auth.gate.signIn"))) {
                        router.prefillSignInEmail = router.createEmail
                        router.returnToSignIn()
                    },
                    secondaryButton: .cancel(Text(LocalizedStringKey("common.ok")))
                )
            } else if usernameConflictBridge {
                // 409 köprüsü — OAuth akış yığını deterministik:
                // [... createUsername, avatarSelection, start] → pop×2 tam
                // CreateUsername'e düşer (recovery yolu da aynı kuyruğu kurar).
                Alert(
                    title: Text(LocalizedStringKey("auth.gate.usernameTakenTitle")),
                    message: Text(LocalizedStringKey("auth.gate.usernameTakenBody")),
                    primaryButton: .default(Text(LocalizedStringKey("auth.gate.changeUsername"))) {
                        router.pop()  // start düşer
                        router.pop()  // avatarSelection düşer → CreateUsername
                    },
                    secondaryButton: .cancel(Text(LocalizedStringKey("common.ok")))
                )
            } else {
                // GENEL DAL — SINIR YAZILI (2026-08-12 doğrulama turu).
                //
                // İki YÜKSEK FREKANSLI vaka (e-posta kayıtlı · kullanıcı adı
                // çakışması) yukarıda köprülü; bu dal yalnız BEKLENMEDİK
                // hatalarda (ağ, sunucu) çıkar.
                //
                // Buraya "Tekrar dene" koymak, gönderim closure'ını (~90
                // satır, OAuth ve parola olmak üzere İKİ dal, watchdog +
                // didSettle durum makinesi) bir fonksiyona çıkarmayı
                // gerektiriyordu. Hunideki EN hassas ekranda, OAuth dalını
                // koşamadığım bir ortamda, yalnız nadir bir dal için yapılan
                // bu refactor'ün riski kazancından büyük — BİLEREK YAPILMADI.
                //
                // Yapılan: başlık artık olayı ADLANDIRIYOR ("Error" jenerikti)
                // ve gövde cümle-anahtar yerine `errors.unknown`a bağlı.
                // Gönderim bir fonksiyona çıkarıldığı gün ilerleten aksiyon
                // tek satırla eklenir.
                Alert(
                    title: Text(LocalizedStringKey("auth.signup.fault.title")),
                    message: Text(errorMessage ?? AppLocale.t("errors.unknown")),
                    dismissButton: .default(Text(LocalizedStringKey("common.ok")))
                )
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(alignment: .top) {
            // ZİNCİR ATMOSFERİ (2026-08-22, PK-görsel-18) — burada zincirin
            // gökyüzünün ÜÇÜNCÜ kopyası duruyordu ve `identityAmbienceLine`ı
            // HİÇ okumuyordu.
            //
            // KUSUR NASIL GÖRÜNÜYORDU: doktrin kuşanmış oyuncu için StartView
            // zincirin SON ekranıdır (hesabın doğduğu an) ama tek başına soğuk
            // startBG basıyordu; bir önceki CreateName/CreateUsername/
            // CreatePassword ve bir sonrası ThresholdBackdrop üzerinden
            // DoctrineAtmosphere gösteriyordu. Kuşanmamış oyuncuda üç dosya da
            // aynı görseli bastığı için kusur GÖRÜNMEZDİ.
            //
            // NEDEN BU ÇÖZÜM: "hangi gökyüzü" kararı tek yerde yaşar; kopyayı
            // burada `worn` okuyacak şekilde büyütmek kararı üçe bölerdi.
            //
            // ⚠ DEVREDİLEN SÖZLEŞME (D-16, silinmedi — TAŞINDI): DEMİR KURAL
            // `scaledToFill` DAİMA geo-frame + `clipped()` ile kafeslenir
            // (build 219→220 regresyonunun tek sebebi). Kafes artık
            // ThresholdBackdrop'ta, tek geçit olarak yazılı.
            // Nöbet: tools/numbers/zincir_atmosferi_guard.py
            ThresholdBackdrop()
        }
        .fullScreenCover(isPresented: $showPrivacyPolicy) {
            PrivacyPolicySheet()
        }
        .fullScreenCover(isPresented: $showTermsOfUse) {
            TermsOfUseSheet()
        }
    }
    
    private var termsAndPrivacyText: AttributedString {
        let raw = AppLocale.t("accept_terms_and_privacy")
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
        let raw = String(format: AppLocale.t("welcome_user"), router.createUsername)
        let options = AttributedString.MarkdownParsingOptions(interpretedSyntax: .inlineOnlyPreservingWhitespace)
        return (try? AttributedString(markdown: raw, options: options)) ?? AttributedString(raw)
    }

    private var fallbackImage: some View {
        Image("human_1")
            .resizable()
    }

    /// D-15 — sessiz takılmanın kırılması. SessionManager'ın kendi 8sn
    /// completeOnce deseninin aynısı; tek-atış guard. Mevcut `errorMessage`
    /// state'i + `.alert` bloğu kullanılır, yeni sunum yüzeyi icat edilmez.
    /// SessionManager'a DOKUNULMAZ: phase makinesi, reload/signOut kararları,
    /// checkBackendUser temassız.
    private func armGateWatchdog() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 12.0) {
            guard isSubmitting, !didSettle else { return }
            didSettle = true
            isSubmitting = false
            // DENETİM FIX 2 — başarı dalı artık didSettle yazdığı için bu
            // mesaj yalnız çağrı HİÇ dönmediğinde görünür; "hesabın açıldı"
            // iddiası (yanlış tavsiye) kaldırıldı.
            errorMessage = AppLocale.t("The gate didn't open. Check your connection and tap Start again.")
        }
    }

    /// SONSUZ PERDE (denetim bulgusu 2026-08-05) — başarı dalının son çaresi.
    ///
    /// `POST /users` BAŞARILI olsa bile hemen ardından çalışan
    /// `completeSignupFlow` → `checkBackendUser` 8 sn'de dönmezse
    /// (`.unreachable`) ya da 403/404 verirse faz `.signingUp`'ta kalır. O
    /// durumda AppCoordinator pencereyi hiç değiştirmez ve "FORGING YOUR
    /// RECORD" perdesi (zIndex 999) SONSUZA KADAR durur: buton yok, hata yok,
    /// çıkış yok. Hesap gerçekte AÇILMIŞTIR — kullanıcı bunu bilmelidir.
    ///
    /// Bu nöbetçi 12 sn'lik olanın yerine geçmez; yalnız başarı dalında ve
    /// daha uzun bir süreyle kurulur, çünkü burada beklenen şey sunucu
    /// çağrısı değil faz geçişidir.
    private func armPostCreationWatchdog() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 15.0) {
            guard isSubmitting else { return }
            if case .signedIn = SessionManager.shared.phase { return }
            isSubmitting = false
            AuthTelemetry.shared.report(
                .gateWatchdog, code: "client.phase_stuck_after_create")
            errorMessage = AppLocale.t("auth.fault.accountCreatedNotOpened")
        }
    }
    
    /// İZİN İSTEMEZ — yalnız ZATEN VERİLMİŞSE cihazı kaydeder.
    ///
    /// 🔴 ESKİ HÂLİ SİSTEM DİYALOĞUNU KAYIT AKIŞINDA PATLATIYORDU
    /// (PK-compliance-05, 2026-09-08). Çağrı `completeSignupFlow()`in hemen
    /// ardındaydı — iki dalda da (OAuth · e-posta) — yani oyuncu oyunu HİÇ
    /// görmeden, primer olmadan, bağlam olmadan.
    ///
    /// Doktrin bunu zaten yasaklıyordu ve cümlesi kardeş nöbetin başlığında
    /// yazılı: *"iOS bu diyaloğu kurulum başına BİR KEZ gösterir; bağlamsız
    /// patlayan istek reddedilirse kanal KALICI kapanır ve tek dönüş yolu iOS
    /// Ayarlar'dır. 'Sonra tekrar sorarız' diye bir şey yoktur."* Ama o nöbet
    /// yalnız `NotificationsSettingsView`e bakıyordu — yasa küreseldi, KAPSAM
    /// tek dosyaydı.
    ///
    /// ⚠ HİÇBİR ŞEY KAYBOLMADI: izin ZATEN verilmişse (yeniden kurulum, daha
    /// önce onaylamış oyuncu) akış birebir eskisi gibi işler — cihaz kaydı,
    /// ses, analytics, `router.onSignedIn()`. Değişen tek şey: `.notDetermined`
    /// durumunda SORMUYORUZ. Sorma yetkisi tek yerde — Ayarlar'daki toggle,
    /// primer'in arkasında, oyuncunun kendi eliyle.
    func registerDeviceIfNotificationsAlreadyGranted() {
        UNUserNotificationCenter.current().getNotificationSettings { ayar in
                let granted = ayar.authorizationStatus == .authorized
                    || ayar.authorizationStatus == .provisional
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
                    // İzin YOK ya da HENÜZ SORULMADI → SORMUYORUZ; akışı tamamla.
                    // Bildirim kanalı Ayarlar'daki toggle'dan, primer'in
                    // arkasından, oyuncunun kendi eliyle açılır.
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
