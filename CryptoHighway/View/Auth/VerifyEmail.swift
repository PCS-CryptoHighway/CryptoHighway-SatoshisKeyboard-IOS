import SwiftUI

// 🔴 KAYIT HUNİSİ YARIM EKRANDI (2026-09-13).
//
// Bu ekranın YEDİ cümlesi Swift'in içinde İngilizce kuruluyordu; TR oyuncu
// başlıkları Türkçe, doğrulama adımını İngilizce okuyordu. Huni MONEY IN
// zincirinin ikinci terimidir (Kurulum × **Aktivasyon** × …): burada kaybedilen
// oyuncu bir daha geri gelmez.
//
// ⚠ Kapsam ölçüldü: depoda 53 dosyada 98 ham cümle var. Hepsi tek turda
//   çevrilmedi — her cümle iki dile yazılmayı ve EKRANDA doğrulanmayı ister.
//   Borç `ham_cumle_guard.py` mandalıyla DONDURULDU: yeni ham cümle GİREMEZ.
//
struct VerifyEmail: View {
    @EnvironmentObject private var router: AuthFlowRouter
    @Environment(\.dismiss) private var dismiss
    
    @StateObject private var vm = AuthViewModel()
    
    
    @State private var code: String = ""
    
    @State private var remainingSec: Int = 60
    @State private var canResend: Bool = false
    @State private var otpStatus: OTPStatus = .none
    // D-5 — kırmızı kutu artık NEDEN kırmızı olduğunu söyler.
    @State private var faultText: String? = nil
    // DENETİM FIX 3 — resend in-flight kilidi (aşağıda gerekçe).
    @State private var isResending: Bool = false
    
    // X419 (#183) — `@State`: düz `let` iken struct her yeniden kurulumda yeni yayıncı doğurur,
    // `.onReceive` yeniden abone olur ve tik dolmayabilir (TopNavigatorBar'da 100 sn'de 0 tik ölçüldü).
    @State private var ticker = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        GeometryReader { _ in
            ZStack {
                // T8(a) — nötr kullanıcıda bu satır zaten düz colorTabBar'a
                // düşüyordu; zincirin tek gökyüzüne bağlanır.
                ThresholdBackdrop()

                VStack {
                    // Header
                    ZStack {
                        Text(AppLocale.t("auth.verify.title"))
                            .font(.inter(16, weight: .semibold))
                            .foregroundStyle(Color.rdlMetin)
                        
                        HStack {
                            // his:[YOK] — GERİ / KAPATMA. Kapanış animasyonunun kendisi geri bildirimdir
                            // (`CurrencyPrimerSheet` kanonu). Ve AN-0'da geri dönmek bir kazanım değil;
                            // ona his vermek ilerlemeyle geri gitmeyi aynı ağırlığa koyar.
                            Button {
                                dismiss()
                            } label: {   
                                Image("ArrowLeft")
                                    .renderingMode(.template)
                                    .resizable()
                                    .frame(width: normalizeWidth(24), height: normalizeHeight(24))
                                    .foregroundStyle(Color.rdlMetin)
                            }
                            Spacer()
                        }
                    }
                    .padding(.top, normalizeHeight(20))
                    
                    // Info texts
                    HStack {
                        VStack(alignment: .leading) {
                            ThresholdEyebrow(.proof)
                                .padding(.top, normalizeHeight(40))

                            Text(AppLocale.t("auth.verify.prompt"))
                                .font(.inter(20, weight: .bold))
                                .foregroundStyle(Color.rdlMetin)
                                .padding(.top, normalizeHeight(6))
                            
                            // FIX (audit MEDIUM): kod gönderme/doğrulama router.createEmail
                            // kullanıyor (confirm/markVerified/resend); görüntülenen e-posta da
                            // createEmail olmalı (önceden verifyEmail gösterilip tutarsızlık vardı).
                            //
                            // 🔴 `auth.verify.sentTo` BİR KALIPTIR ("…to %@") ve yer tutucusu
                            //    doldurulmadan basılırsa ekranda "%@" görünür. Ham cümleyi
                            //    anahtara bağlarken tam bu tuzağa düştüm; kalıp olduğunu
                            //    ikizinden gördüm.
                            // ⚠ İKİZ HİZASI: `ForgotPasswordVerify` AYNI anahtarı ZATEN tek
                            //   satırda ve argümanla kullanıyor. İki kardeş doğrulama ekranı
                            //   artık aynı cümleyi aynı biçimde kuruyor
                            //   ([[feedback_ikiz_ekran]]).
                            Text(String(format: AppLocale.t("auth.verify.sentTo"),
                                        router.createEmail))
                                .font(.inter(14))
                                .foregroundStyle(Color.rdlMetin)
                                .padding(.top, normalizeHeight(16))
                            
                            Text(AppLocale.t("auth.verify.checkInbox"))
                                .font(.inter(14))
                                .foregroundStyle(Color.rdlMetin)
                        }
                        Spacer()
                    }
                    
                    // OTP input
                    // T20 (2026-08-17) — açık BOŞ closure kaldırıldı.
                    // `OTPInput.onComplete`in ZATEN `= { _ in }` varsayılanı var
                    // (OTPInput.swift:9) ve kod-okuma `onChange(of: code)`a
                    // taşınmış (aşağıda). Boş gövde, "burada bir şey olmalı"
                    // izlenimi veren ölü bir çağrıydı. Davranış DEĞİŞMEZ.
                    OTPInput(code: $code, status: $otpStatus)
                    .padding(.top, normalizeHeight(64))
                    // D-7 — in-flight sırasında kutular ölü değil, susturulmuş.
                    .opacity(vm.isLoading ? 0.65 : 1)
                    .allowsHitTesting(!vm.isLoading)
                    .onChange(of: code) { _, newValue in
                        if newValue.count == 4 && otpStatus != .success {
                            otpStatus = .none
                            faultText = nil
                            vm.confirmVerificationCode(code: newValue, type: "pre-verify", email: router.createEmail)
                        }
                    }

                    // D-5 + D-7 — sessiz kırmızı kutu YOK: ya "bakılıyor" ya
                    // "sebep". Auth ağacında toast host'u olmadığı için
                    // satır-içi guard grameri (AuthGuardLine).
                    Group {
                        if vm.isLoading {
                            AuthGuardLine(
                                .guidance,
                                isResending ? "Sending a new code…" : "Checking the code…"
                            )
                            .padding(.top, normalizeHeight(12))
                        } else if let faultText {
                            AuthGuardLine(.fault, faultText)
                                .padding(.top, normalizeHeight(12))
                        }
                    }
                    .animation(.easeOut(duration: 0.18), value: faultText)


                    // Success → button, else → resend/timer
                    if otpStatus == .success {
                        CustomButton(title: AppLocale.t("auth.verify.createAccount"), bgColor: .brandTunes500, textColor: .brandTunes950) {
                            router.pushCreateName()
                        }
                        .padding(.top, normalizeHeight(64))
                    } else {
                        Group {
                            if canResend {
                                // Sayaç bitti → "Didn't get a code? Resend"
                                HStack(spacing: normalizeWidth(6)) {
                                    Text(AppLocale.t("auth.verify.noCode"))
                                        .font(.inter(14, weight: .regular))
                                        .foregroundStyle(Color.rdlMetin)
                                    
                                    Button(action: resendCode) {
                                        Text(AppLocale.t("auth.verify.resend"))
                                            .font(.inter(14, weight: .semibold))
                                            .foregroundStyle(Color.rdlKazancCH)
                                    }
                                    .buttonStyle(.plain)
                                    // DENETİM FIX 3 — in-flight iken buton ölü.
                                    .disabled(vm.isLoading || isResending)
                                    .opacity((vm.isLoading || isResending) ? 0.5 : 1)
                                }
                                .transition(.opacity)
                            } else {
                                // T8(f) — DENETİM FIX 5: eski HStack'in TAMAMI
                                // (başlık + sayaç) bu blokla değişir; sayaç
                                // Text'inin ikinci kopyası KALMAZ.
                                //
                                // DOKTRİN NOTU: resend cooldown çabasız bir
                                // bekleyiştir; TRUE_MIND_EDUCATION §5b duruş/
                                // pozisyon terimini AÇIKÇA efora bağlar
                                // ("çabasız bir bekleyiş yok"). O yüzden bu
                                // yüzeyde "position/duruş" sözcüğü KULLANILMAZ —
                                // olan şey dürüstçe isimlendirilir.
                                VStack(spacing: normalizeHeight(6)) {
                                    Text(AppLocale.t("auth.verify.codeOnWay"))
                                        .foregroundStyle(Color.brandCyan.opacity(0.85))
                                        .rdlYazi(.bolum)

                                    HStack(spacing: normalizeWidth(8)) {
                                        Text(AppLocale.t("auth.verify.sendAgain"))
                                            .font(.inter(14, weight: .semibold))
                                            .foregroundStyle(Color.rdlMetin)
                                            .opacity(0.6)

                                        // ZERO LAW — ticker remainingSec = 0 ile
                                        // canResend = true'yu AYNI tick'te yazıyor;
                                        // crossfade sırasında ekranda 00:00 yanabiliyordu.
                                        Text(timeString(max(1, remainingSec)))
                                            .font(.inter(14))
                                            .monospacedDigit()
                                            .foregroundStyle(Color.rdlMetin)
                                    }

                                    Text(LocalizedStringKey("This wait is free. The rest will not be."))
                                        .font(.inter(normalize(12), weight: .medium))
                                        .foregroundStyle(Color.rdlSoluk)
                                        .multilineTextAlignment(.center)
                                }
                                .transition(.opacity)
                            }
                        }
                        .padding(.top, normalizeHeight(64))
                        .animation(.easeInOut, value: canResend)
                    }
                    
                    Spacer()
                }
                .padding(.horizontal, normalizeWidth(20))
            }
        }
        .onReceive(ticker) { _ in
            guard !canResend, otpStatus != .success else { return } // success'ta sayacı durdur
            if remainingSec > 1 {
                remainingSec -= 1
            } else {
                remainingSec = 0
                withAnimation { canResend = true }
            }
        }
        .onChange(of: vm.verificationSucceeded) { _, ok in
            if ok {
                otpStatus = .success
                faultText = nil
                // Doğrulama başarısı sessiz kalmasın (imza).
                SFXManager.shared.play(.success, haptic: .successPop)
                SessionManager.shared.markEmailAsVerified(email: router.createEmail)
            }
        }
        .onReceive(vm.$errorMessage.compactMap{$0}){ msg in
            withAnimation(RDLMotion.honest(.easeIn(duration: 0.2))){
                otpStatus = .error
                faultText = msg
            }
            // Resend hatası da bu yoldan gelir → in-flight kilidi açılmalı,
            // yoksa Resend kalıcı ölür.
            isResending = false
            HapticManager.fire(.warning)   // azar değil, yol gösterme
        }
    }
    
    private func timeString(_ sec: Int) -> String {
        String(format: "%02d:%02d", sec / 60, sec % 60)
    }
    
    private func resendCode() {
        guard canResend, otpStatus != .success else { return }
        // DENETİM FIX 3 — sayaç kilidi artık BAŞARIYA bağlı olduğu için
        // dokunuş ile sunucu cevabı arasında `canResend` true kalıyor;
        // in-flight guard olmadan hızlı dokunuş N doğrulama e-postası gönderir
        // (D-4'ün aynı sınıfı, bir ekran sonrası).
        guard !vm.isLoading, !isResending else { return }
        isResending = true

        // D-6 — sayaç kilidi BAŞARIYA bağlandı. Hata yolunda sayaç kilitlenmez,
        // kullanıcı hemen tekrar deneyebilir; sebebi faultText bandı yazar.
        vm.sendVerificationCode(email: router.createEmail) {
            isResending = false
            withAnimation {
                canResend = false
                remainingSec = 60 // 1 dakika bekleme süresi
                code = "" // Mevcut kodu temizle
                otpStatus = .none // Status'u resetle
                faultText = nil
            }
        }
    }
}
