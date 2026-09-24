//
//  GuestEntryView.swift
//  CryptoHighway
//
//  MİSAFİR S6 (MISAFIR_GIRIS_TASARIM §1 Adım 2-3) — hesapsız tek ekran:
//  doktrin cümlesi + AgeGateField (StartView ile ORTAK tek eşik) + "SET OUT"
//  + dürüst kırılganlık uyarısı (uygulama silinirse anonim kimlik yok olur —
//  AppDelegate ilk-açılış signOut'u kurtarma yolu bırakmaz, §6-R7).
//
//  Sunucu flag'i (GUEST_ENABLED) kapalıyken 403 GUEST_DISABLED gelir →
//  oyuncu kayıt hunisine yönlendirilir. Bu, iOS'un App Store'a sunucudan
//  ÖNCE gitmesini güvenli kılar (S6 sözleşmesi).
//

import SwiftUI

struct GuestEntryView: View {
    @EnvironmentObject private var router: AuthFlowRouter
    // Varsayılan tarih AuthFlowRouter.birthDate ile aynı mantık: 18 yıl geri —
    // oyuncu gerçek tarihini seçene kadar kapı kapalı tutulMAZ (kapı yalnız
    // 17 altına kapanır; sunucu bağımsız zorlar).
    @State private var birthDate: Date =
        Calendar.current.date(byAdding: .year, value: -18, to: Date()) ?? Date()
    @State private var isOldEnough: Bool = true
    @State private var isSubmitting = false
    @State private var errorMessage: String? = nil
    @State private var guestDisabledBridge = false

    var body: some View {
        ZStack {
            // PK-gorsel-18 (2026-09-10): misafir girişi de zincirin tek gökyüzünde.
            ThresholdBackdrop()

            VStack(spacing: 0) {
                Spacer()

                BrandGateMark(size: normalizeWidth(96))

                Text(AppLocale.t("auth.guest.passage"))
                    .foregroundStyle(Color.brandCyan.opacity(0.85))
                    .rdlYazi(.bolum)
                    .padding(.top, normalizeHeight(24))

                Text(LocalizedStringKey("guest.entry.title"))
                    .font(.inter(normalize(24), weight: .bold))
                    .foregroundStyle(.colorTextDark)
                    .multilineTextAlignment(.center)
                    .padding(.top, normalizeHeight(6))
                    .padding(.horizontal, normalizeWidth(24))

                // Doktrin cümlesi — AuthOptions ile aynı damar: bedel saklanmaz.
                Text(LocalizedStringKey("guest.entry.doctrine"))
                    .font(.inter(normalize(13), weight: .medium))
                    .foregroundStyle(.colorTextDark.opacity(0.6))
                    .multilineTextAlignment(.center)
                    .padding(.top, normalizeHeight(8))
                    .padding(.horizontal, normalizeWidth(24))

                AgeGateField(birthDate: $birthDate, isOldEnough: $isOldEnough)
                    .padding(.top, normalizeHeight(24))

                CustomButton(
                    title: isSubmitting
                        ? AppLocale.t("guest.entry.opening")
                        : AppLocale.t("guest.entry.setOut"),
                    bgColor: .brand,
                    textColor: .brandTunes950
                ) {
                    startGuestBootstrap()
                }
                .padding(.top, normalizeHeight(24))
                .padding(.horizontal, normalizeWidth(16))
                .disabled(!isOldEnough || isSubmitting)

                // DÜRÜST kırılganlık uyarısı (§6-R7): misafir ilerlemesi bu
                // cihaza bağlıdır; uygulama silinirse geri gelmez. Bağlanınca
                // kalıcılaşır. Bunu SÖYLEMEMEK, kaybettiren sürprizdir.
                Text(LocalizedStringKey("guest.entry.deviceBound"))
                    .font(.inter(normalize(11), weight: .medium))
                    .foregroundStyle(.colorTextDark.opacity(0.45))
                    .multilineTextAlignment(.center)
                    .padding(.top, normalizeHeight(12))
                    .padding(.horizontal, normalizeWidth(32))

                // h.53 — SK eşiğinde (M0 GUEST kartı) hesabı olanın kapısı:
                // bugünkü `AuthOptions` (Register · Sign in). CH eşiğinde bu
                // ekran zaten `AuthOptions`un üstünde; satır orada çıkmaz.
                if SKEsikKapisi.acik {
                    Button {
                        SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
                        router.pushAuthOptions()
                    } label: {
                        Text(SKUyanisMetin.t("esik.hesap"))
                            .font(.interOlcekli(normalize(13), relativeTo: .footnote, weight: .semibold))
                            .foregroundStyle(Color.brandCyan)
                            .frame(minHeight: normalize(44))
                    }
                    .buttonStyle(ScaleButtonStyle())
                    .disabled(isSubmitting)
                }

                Spacer()

                // his:[YOK] — GERİ / KAPATMA. Kapanış animasyonunun kendisi geri bildirimdir
                // (`CurrencyPrimerSheet` kanonu). Ve AN-0'da geri dönmek bir kazanım değil;
                // ona his vermek ilerlemeyle geri gitmeyi aynı ağırlığa koyar.
                Button {
                    router.pop()
                } label: {
                    Text(LocalizedStringKey("guest.entry.back"))
                        .font(.inter(normalize(13), weight: .medium))
                        .foregroundStyle(.colorTextDark.opacity(0.55))
                        .underline()
                }
                .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven
                .padding(.bottom, normalizeHeight(24))
                .disabled(isSubmitting)
            }

            // StartView'un imza perdesi deseni: doğuş anı kör pencere bırakmaz.
            if isSubmitting {
                ReaderLoadingView(note: AppLocale.t("auth.loading.openingGate"))
                    .transition(.opacity)
                    .zIndex(999)
            }
        }
        .alert(isPresented: Binding<Bool>(
            get: { errorMessage != nil || guestDisabledBridge },
            set: { if !$0 { errorMessage = nil; guestDisabledBridge = false } }
        )) {
            // İki sunum AYNI kanalda (StartView T0-8c dersi: iki ayrı .alert
            // aynı düğümde yarışır, biri sessizce ölür). Kapalı-kapı hâli bir
            // hata değil, yol bilgisidir — çıkışı olan sunum ister.
            if guestDisabledBridge {
                Alert(
                    title: Text(LocalizedStringKey("guest.entry.disabledTitle")),
                    message: Text(LocalizedStringKey("guest.entry.disabledBody")),
                    primaryButton: .default(Text(LocalizedStringKey("guest.entry.register"))) {
                        router.pushCreateAccount()
                    },
                    secondaryButton: .cancel(Text(LocalizedStringKey("common.ok")))
                )
            } else {
                // İKİZ EKRAN (2026-08-22): hemen ÜSTTEKİ dal yerelleştirilmiş,
                // bu dal ham İngilizce kalmıştı — TR oyuncu misafir hunisinin
                // ÖN KAPISINDA karışık dil görüyordu. Ayrıca gövde bir
                // CÜMLE-ANAHTARDI (F3.2 yasağı); `errors.unknown`a bağlandı.
                Alert(
                    title: Text(LocalizedStringKey("common.error")),
                    message: Text(errorMessage ?? AppLocale.t("errors.unknown")),
                    dismissButton: .default(Text(LocalizedStringKey("common.ok")))
                )
            }
        }
    }

    private func startGuestBootstrap() {
        guard isOldEnough, !isSubmitting else { return }
        isSubmitting = true
        Task { @MainActor in
            do {
                try await GuestSession.shared.bootstrap(birthDate: birthDate)
                // Sıra sözleşmesi adım 3: refresh → evaluate anonim dal →
                // .complete → .signedIn → AppCoordinator ana akışı açar.
                // isSubmitting BİLEREK true kalır: perde pencere takasına
                // kadar durur (StartView D-15 deseni).
                SessionManager.shared.refresh()
                armGateWatchdog()
            } catch GuestSessionError.guestEntryDisabled {
                isSubmitting = false
                guestDisabledBridge = true
            } catch GuestSessionError.alreadyInFlight {
                // Çift dokunuş — ilk uçuş sürüyor; sonucu o belirler. AMA
                // perde nöbetçisiz kalamaz: uçuştaki bootstrap (ör. arka
                // plandaki recoverOrphanGuest'inki) sessizce düşerse
                // isSubmitting'i indirecek başka yol yok — nöbetçi burada da
                // kurulur; süresinde .signedIn gelmezse perdeyi indirir.
                armGateWatchdog()
            } catch {
                isSubmitting = false
                errorMessage = AppLocale.t("The gate didn't open. Check your connection and tap Set Out again.")
            }
        }
    }

    /// StartView'un D-15 nöbetçisiyle aynı sınıf: refresh sonrası faz geçişi
    /// gelmezse perde sonsuza kadar duramaz.
    private func armGateWatchdog() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 15.0) {
            guard isSubmitting else { return }
            if case .signedIn = SessionManager.shared.phase { return }
            isSubmitting = false
            errorMessage = AppLocale.t("The gate didn't open. Check your connection and tap Set Out again.")
        }
    }
}

#Preview {
    GuestEntryView()
        .environmentObject(AuthFlowRouter())
}
