//
//  ForgotPasswordVerify.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 5.09.2025.
//

import SwiftUI

struct ForgotPasswordVerify: View {
    @EnvironmentObject private var router: AuthFlowRouter
    @Environment(\.dismiss) private var dismiss

    @StateObject private var vm = AuthViewModel()

    @State private var remainingSec: Int = 60
    @State private var canResend: Bool = false
    @State private var code: String = ""
    @State private var otpStatus: OTPStatus = .none
    @State private var faultText: String? = nil

    // X419 (#183) — `@State`: düz `let` iken struct her yeniden kurulumda yeni yayıncı doğurur,
    // `.onReceive` yeniden abone olur ve tik dolmayabilir (TopNavigatorBar'da 100 sn'de 0 tik ölçüldü).
    @State private var ticker = Timer.publish(every: 1, on: .main, in: .common)
        .autoconnect()

    var body: some View {
        ZStack(alignment: .top) {
            // VİTRİN-6 (2026-08-17) — düz `colorTabBar` zemin, zincirin tek
            // gökyüzüne bağlandı (kalemin doğru tespit ettiği tek ekran buydu).
            ThresholdBackdrop()

            VStack {
                buttonContent

                checkEmailContent

                otpInputSection

                // YARI-SESSİZ EKRAN (2026-08-05): hata gelince yalnız kutular
                // kırmızıya dönüyordu, SEBEP `{ _ in }` ile atılıyordu.
                // VerifyEmail'de düzeltilen "sessiz kırmızı kutu" deseninin
                // aynısı burada duruyordu.
                Group {
                    if vm.isLoading {
                        AuthGuardLine(.guidance, AppLocale.t("auth.verify.checking"))
                    } else if let faultText {
                        AuthGuardLine(.fault, faultText)
                    }
                }
                .padding(.top, normalizeHeight(12))
                .animation(.easeOut(duration: 0.18), value: faultText)

                Spacer()

            }
            .safeAreaInset(edge: .bottom, content: {
                continueButtonContent
                    .padding(.bottom, normalizeHeight(16))
            })
            .padding(.horizontal, normalizeWidth(16))
        }
        .onReceive(ticker) { _ in
            guard !canResend, otpStatus != .success else { return }  // success'ta sayacı durdur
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
            }
        }
        .onReceive(vm.$errorMessage.compactMap { $0 }) { msg in
            withAnimation(RDLMotion.honest(.easeIn(duration: 0.2))) {
                otpStatus = .error
                faultText = msg
            }
            HapticManager.fire(.warning)
        }
    }

    private func timeString(_ sec: Int) -> String {
        String(format: "%02d:%02d", sec / 60, sec % 60)
    }

    private func resendCode() {
        guard canResend, otpStatus != .success else { return }
        vm.sendVerificationCode(email: router.forgotEmail)
        withAnimation {
            canResend = false
            remainingSec = 60
            code = ""
            otpStatus = .none
        }
    }

}

extension ForgotPasswordVerify {
    @ViewBuilder
    private var buttonContent: some View {
        HStack {
            // his:[YOK] — GERİ / KAPATMA. Kapanış animasyonunun kendisi geri bildirimdir
            // (`CurrencyPrimerSheet` kanonu). Ve AN-0'da geri dönmek bir kazanım değil;
            // ona his vermek ilerlemeyle geri gitmeyi aynı ağırlığa koyar.
            Button {
                dismiss()
            } label: {
                Image("ArrowLeft")
                    .resizable()
                    .renderingMode(.template)
                    .frame(
                        width: normalizeWidth(24),
                        height: normalizeWidth(24)
                    )
                    .foregroundStyle(Color.rdlMetin)
            }
            Spacer()
        }
    }

    @ViewBuilder
    private var checkEmailContent: some View {
        HStack {
            // VİTRİN-6 — zincirin eyebrow grameri (VerifyEmail emsali).
            // Mevcut yapı korunur: ek bir HStack, sarmalayıcı YOK.
            ThresholdEyebrow(.again)
            Spacer()
        }
        .padding(.top, normalizeHeight(32))

        HStack {
            Text(AppLocale.t("auth.verify.checkEmail"))
                .font(.inter(normalize(24), weight: .bold))
                .foregroundColor(Color.rdlMetin)
            Spacer()
        }
        .padding(.top, normalizeHeight(6))

        HStack {
            Text(String(format: AppLocale.t("auth.verify.sentTo"), $router.forgotEmail.wrappedValue))
                .font(.inter(normalize(14), weight: .regular))
                .foregroundStyle(Color.rdlMetin)
            Spacer()
        }
        .padding(.top, normalizeHeight(20))
    }

    @ViewBuilder
    private var otpInputSection: some View {
        OTPInput(code: $code, status: $otpStatus) { _ in

        }
        .padding(.top, normalizeHeight(24))
        .onChange(of: code) { _, newValue in
            if newValue.count == 4 && otpStatus != .success {
                otpStatus = .none
                vm.confirmVerificationCode(
                    code: newValue,
                    type: router.confirmType,
                    email: router.forgotEmail
                )
            }
        }
        
        Group {
            if canResend {
                // Sayaç bitti → "Didn't get a code? Resend"
                HStack(spacing: normalizeWidth(6)) {
                    Text(AppLocale.t("auth.verify.noCode"))
                        .font(.inter(normalize(13), weight: .medium))
                        .foregroundStyle(Color.rdlSolukIkincil)

                    Button(action: resendCode) {
                        Text(AppLocale.t("auth.verify.resend"))
                            .font(.inter(normalize(13), weight: .bold))
                            .foregroundStyle(Color.rdlMetin)
                    }
                    .buttonStyle(.plain)
                }
                .transition(.opacity)
            } else {
                // Sayaç çalışıyor → "Send code again" + timer + doktrin satırı.
                // VStack: doktrin satırı sayacın ALTINDA yaşar (ikizin
                // `VerifyEmail:176` yerleşimi birebir), yani iki kardeş
                // view'ın sarmalayıcısı ZORUNLU — `Group` dalına iki view
                // sarmasız konursa `expected declaration` alınır (ölçüldü).
                VStack(spacing: normalizeHeight(6)) {
                    HStack(spacing: normalizeWidth(8)) {
                        Text(AppLocale.t("auth.verify.sendAgain"))
                            .font(.inter(normalize(13), weight: .medium))
                            .foregroundStyle(Color.rdlSolukIkincil)
                            .opacity(0.6)

                        // 🔴 ZERO LAW (2026-08-17) — İKİZDEN AKTARILDI. `VerifyEmail`in
                        // aynı bloğu bu korumayı taşıyor ve sebebini de yazıyor:
                        // "ticker `remainingSec = 0` ile `canResend = true`'yu AYNI
                        // tick'te yazıyor; crossfade sırasında ekranda 00:00
                        // YANABİLİYORDU." Kurtarma ikizinde koruma YOKTU → aynı
                        // sıfır glifi burada da basılabiliyordu.
                        Text(timeString(max(1, remainingSec)))
                            .font(.inter(normalize(13), weight: .bold))
                            .foregroundStyle(Color.rdlMetin)
                    }

                    // ── DOKTRİN SATIRI (2026-08-17) — kurtarma bekleyişi SESSİZ
                    // geçiyordu. İkiz ekran (`VerifyEmail`) bu anı konuşuyor ve
                    // `referans/24` ADIM 3/E5 o cümleyi ÖZELLİKLE ÖVÜP "KALIR"
                    // demiş ("This wait is free. The rest will not be.").
                    //
                    // Kurtarma bekleyişi de bir BEKLEYİŞTİR — ama AN farklı: burada
                    // oyuncu KİLİTLİ ve gerçek korkusu "kazandıklarımı kaybettim
                    // mi?"dir. Cümle o korkuya DOĞRU cevabı verir: şifre sıfırlama
                    // ilerlemeye DOKUNMAZ, hesap ve kaydı yerinde kalır. Yani yeni
                    // bir tez uydurulmuyor — onaylı tezin gramerinde EKSİK KALAN an
                    // konuşuyor (§8: copy motorun alanı).
                    //
                    // Anahtar `nokta.anahtar` biçiminde: ikizin eski CÜMLE-anahtarı
                    // emsal alınmadı (F3.2 — yeni kalemde cümle-anahtar YASAK).
                    Text(AppLocale.t("auth.forgotVerify.waitLine"))
                        .font(.inter(normalize(12), weight: .medium))
                        .foregroundStyle(Color.rdlSoluk)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                }
                .transition(.opacity)
            }
        }
        .padding(.top, normalizeHeight(16))
        .animation(.easeInOut, value: canResend)
    }

    @ViewBuilder
    private var continueButtonContent: some View {
        let isSuccess = otpStatus == .success
        // 15.2 · devre dışı etiket DURUMU söyler: kod doğrulanmadan "Devam" değil
        // "Önce kodu doğrula" okunur (olu_tap_guard R1-b — etiket sebeptir).
        CustomButton(
            title: isSuccess ? AppLocale.t("auth.verify.cta") : AppLocale.t("auth.verify.cta.waiting"),
            bgColor: .brandTunes500,
            textColor: .brandTunes950
        ) {
            guard isSuccess else { return }
            if let token = vm.resetToken {
                router.resetToken = token
            }
            router.pushResetPassword()
        }
        .disabled(!isSuccess)   // 15.2 · GERÇEK devre dışı
    }
}
