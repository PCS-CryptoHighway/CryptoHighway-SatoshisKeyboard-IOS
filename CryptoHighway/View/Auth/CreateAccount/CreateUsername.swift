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
        // D-11 — SessionManager `username.count < 6` → `.incomplete` → phase
        // `.signingUp`'ta kalıyor → HATASIZ SONSUZ SIGNUP. Kapı UI'da,
        // SessionManager'a DOKUNMADAN kapanır (eşdeğer sayı, katı değil).
        username.count < 6 || authVM.isCheckUsernameLoading
    }

    var body: some View {
        ZStack(alignment: .top) {
            ThresholdBackdrop()

            VStack(spacing: 0) {

                Arrow_Header(title: AppLocale.t("auth.username.title")) {
                    router.pop()
                }

                ThresholdEyebrow(.handle)
                    .padding(.top, normalizeHeight(16))
                    .frame(maxWidth: .infinity, alignment: .leading)

                Text(LocalizedStringKey("This is the name the leaderboard will carry."))
                    .font(.inter(normalize(13), weight: .medium))
                    .foregroundStyle(Color.rdlMetin.opacity(0.6))
                    .padding(.top, normalizeHeight(6))
                    .frame(maxWidth: .infinity, alignment: .leading)

                CustomTextInput(
                    input: $username,
                    placeholder: "@username",
                    iconName: "password",
                    error: false,
                    keyboard: .asciiCapable,
                    contentType: .username,
                    submit: .continue
                )
                .onChange(of: username) { _, newValue in
                    // KALICI KİLİT (denetim bulgusu 2026-08-05): burada yalnız
                    // boşluk ve "@" süzülüyordu. Sunucu ise POST /users'ta
                    // `/^[a-zA-Z][a-zA-Z0-9_.]*$/` dayatıyor ve check-username
                    // ucunda bu regex YOK — yani "1234567" ya da "ömer.k"
                    // ekranda YEŞİL "Available" alıyor, kullanıcı tüm huniyi
                    // bitiriyor, Firebase hesabı AÇILIYOR, sonra POST /users
                    // 400 veriyor. StartView'da geri butonu olmadığı için
                    // username düzeltilemiyor; tekrar denemek "email already
                    // in use" veriyor. E-posta yanıyor, hesap kalıcı kilitli.
                    //
                    // Çözüm kuralı sunucudan KOPYALAMAK değil, ONA UYMAK:
                    // izin verilmeyen karakter zaten yazılamaz, o yüzden
                    // geçersiz bir isim hiç doğmaz.
                    let allowed = String(
                        newValue.filter { ch in
                            ch.isASCII && (ch.isLetter || ch.isNumber || ch == "_" || ch == ".")
                        }
                    )
                    // İlk karakter HARF olmak zorunda — baştaki rakam/nokta/alt
                    // çizgi düşer (kullanıcı yazmaya harfle başlar).
                    var normalized = allowed
                    while let first = normalized.first, !first.isLetter {
                        normalized.removeFirst()
                    }
                    let filtered = String(normalized.prefix(20))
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
                } else if authVM.isUsernameAvailable == false {
                    // D-10 — GERÇEKTEN alınmış isim.
                    AuthGuardLine(.fault, "Username already taken")
                        .padding(.top, normalizeHeight(16))
                } else if authVM.isCheckUsernameError != nil {
                    // D-10 — ağ hatası "bu isim alınmış" YALANI basıyordu
                    // (checkUsername failure'da isUsernameAvailable nil kalır,
                    // yalnız isCheckUsernameError dolar).
                    AuthGuardLine(.guidance, "Couldn't reach the registry. Try again.")
                        .padding(.top, normalizeHeight(16))
                } else if !username.isEmpty && username.count < 6 {
                    // Sayaç değil cümle — "0/6" tipi efor sayacı ZERO LAW ile çakışır.
                    AuthGuardLine(.guidance, "Six characters or more.")
                        .padding(.top, normalizeHeight(16))
                }

                Spacer()

            }
            // Mevcut .transition'ı sürecek animasyon yoktu → hiç görünmüyordu.
            .animation(.spring(response: 0.32, dampingFraction: 0.7), value: authVM.isUsernameAvailable)
            .safeAreaInset(
                edge: .bottom,
                content: {
                    CustomButton(
                        title: authVM.isCheckUsernameLoading
                            ? "Checking..." : "Continue",
                        bgColor: isButtonDisabled
                            ? Color.rdlVurgu.opacity(0.1)
                            : .brandTunes500,
                        textColor: isButtonDisabled
                            ? Color.rdlMetin.opacity(0.4)
                        : .brandTunes950
                    ) {
                        guard !isButtonDisabled else { return }
                        authVM.isCheckUsernameError = nil
                        // DENETİM FIX 6 — checkUsername girişte
                        // isUsernameAvailable'ı NİL'LEMİYOR: aynı username'e
                        // ikinci basışta ağ hatası gelirse stale `false`
                        // yüzünden yine "Username already taken" yalanı basılır.
                        // §4 AuthViewModel'e dokunmayı yasakladığı için reset
                        // burada, çağrı yerinde.
                        authVM.isUsernameAvailable = nil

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
        // Bu ekranda klavye-dismiss HİÇ yoktu.
        .contentShape(Rectangle())
        // KLAVYE KAPATMA — bir EYLEM değil bir JEST: oyuncu karar vermiyor,
        // yalnız alanı bırakıyor. Klavyenin inişi geri bildirimin KENDİSİ;
        // üstüne his koymak AN-0'da (21 dokunuşluk kayıt duvarı) gürültü üretir.
        // his:[YOK] — emsal: `CurrencyPrimerSheet` sheet-kapatma muafiyeti.
        .onTapGesture {
            hideKeyboard()
        }
    }
}

#Preview {
    CreateUsername()
}
