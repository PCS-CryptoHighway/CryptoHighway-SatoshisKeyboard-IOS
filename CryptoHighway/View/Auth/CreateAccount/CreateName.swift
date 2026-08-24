//
//  CreateName.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 18.02.2026.
//

import SwiftUI

struct CreateName: View {
    @EnvironmentObject var router: AuthFlowRouter
    @State private var name: String = ""
    @FocusState private var isFocused: Bool

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func submit() {
        guard !trimmedName.isEmpty else { return }
        router.createName = trimmedName
        router.pushCreateUsername()
    }

    var body: some View {
        ZStack(alignment: .top) {
            ThresholdBackdrop()

            VStack(spacing: 0) {

                // D-8 — ok görünüyor, basılıyor, hiçbir şey yapmıyordu
                // (Arrow+Header.swift:13 → `var action: () -> Void = { }`).
                Arrow_Header(
                    title: router.isProfileRecovery
                        ? "Finish your profile" : "Create new account"
                ) {
                    if router.isProfileRecovery {
                        // Kurtarma yolunda "geri" AuthOptions demek değildir —
                        // orası tam da kullanıcının kilitlendiği yer. Buradaki
                        // tek anlamlı geri adım oturumu bırakmaktır; çıkış
                        // temiz olur ve tekrar giriş yapınca kurtarma yeniden
                        // açılır (kapan değil, kapı).
                        SessionManager.shared.signOut()
                    } else {
                        router.pop()
                    }
                }

                ThresholdEyebrow(.name)
                    .padding(.top, normalizeHeight(110))

                TextField(
                    "",
                    text: $name,
                    prompt: Text("Type your name").foregroundStyle(
                        .colorTextDark.opacity(0.2)
                    )
                )
                .font(.inter(normalize(28), weight: .bold))
                .foregroundStyle(.colorTextDark)
                .multilineTextAlignment(.center)
                .focused($isFocused)
                .submitLabel(.continue)
                .onSubmit { submit() }
                .padding(.top, normalizeHeight(24))

                if router.isProfileRecovery {
                    // Tek satır, dürüst, suçlayıcı değil: hesap duruyor, eksik
                    // olan profil. Didaktik duvar yok.
                    AuthGuardLine(
                        .guidance,
                        "Your account is here. The profile was left unfinished — let's finish it."
                    )
                    .padding(.top, normalizeHeight(16))
                }

                Spacer()

            }
            .safeAreaInset(edge: .bottom) {
                // D-9 — boş (ya da yalnız boşluk) isimle hesap doğmaz.
                CustomButton(
                    title: router.isProfileRecovery ? "Continue" : "Register",
                    bgColor: trimmedName.isEmpty ? .brand.opacity(0.1) : .brandTunes500,
                    textColor: trimmedName.isEmpty ? .colorTextDark.opacity(0.4) : .brandTunes950
                ) {
                    submit()
                }
                .disabled(trimmedName.isEmpty)
                .padding(.bottom, normalizeHeight(16))
            }
            .padding(.horizontal, normalizeWidth(16))
        }
        // Bu ekranda klavye-dismiss HİÇ yoktu.
        .contentShape(Rectangle())
        // KLAVYE KAPATMA — bir EYLEM değil bir JEST: oyuncu karar vermiyor,
        // yalnız alanı bırakıyor. Klavyenin inişi geri bildirimin KENDİSİ;
        // üstüne his koymak AN-0'da (21 dokunuşluk kayıt duvarı) gürültü üretir.
        // his:[YOK] — emsal: `CurrencyPrimerSheet` sheet-kapatma muafiyeti.
        .onTapGesture {
            hideKeyboard()
        }
        .onAppear {
            // Draft state'i ÖN DOLDUR: kurtarma yolunda Firebase displayName
            // (OAuth/Apple hesapları) buraya taşınır, kullanıcı kendi ismini
            // yeniden yazmak zorunda kalmaz. Normal signup'ta router.createName
            // boş olduğu için davranış değişmez.
            if name.isEmpty, !router.createName.isEmpty {
                name = router.createName
            }
            // 0.35s = AppCoordinator crossDissolve süresi; push animasyonuyla
            // klavye çakışmaz. isFocused tanımlıydı ama hiç açılmıyordu.
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                isFocused = true
            }
        }
    }
}

#Preview {
    CreateName()
}
