//
//  AuthOptions.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 27.08.2025.
//

import SwiftUI

struct AuthOptions: View {
    @EnvironmentObject private var router: AuthFlowRouter
    @State private var currentPage = 0
    @State private var dragOffset: CGFloat = 0
    var signIn: String = "Sign in"
    var createAccount: String = "Register"

    // T5(a) — sayfa-türevli tek satır. SAF türetim: @State yok, onAppear yok
    // (Canvas-stateless kuralının aynısı). Anahtarlar Localizable.strings'te
    // EN/TR olarak var (lock-step).
    // DENETİM BLOKER 2 — üçüncü satır "Nothing is bought that isn't earned."
    // idi. YALAN: oyunda gerçek satın almalar var (PACK, Genesis Founder,
    // Highway Pass premium, VIP). App Store'un ilk gördüğü yüzeyde satın
    // almayı inkâr eden bir cümle duramaz. Doktrinin 4. kuralı ile
    // değiştirildi — aynı "hak etme" damarı, ama DOĞRU.
    private static let gateLines = [
        "Focus is the only currency here.",
        "It is going to hurt more. That is the point.",
        "Don't try to feel good. Earn the right to feel proud.",
    ]

    var body: some View {
        GeometryReader { geo in
            let safeTop = geo.safeAreaInsets.top
            // 482 idi — o yükseklik tam-genişlik bir GÖRSEL içindi. Marka
            // kilidi daha az yer tutuyor; artan alan aşağıdaki karşılama
            // bloğuna gidiyor, ekranın ortasında delik kalmıyor.
            let imageHeight = normalizeWidth(408)

            ZStack(alignment: .top) {
                Color.colorTabBar
                    .ignoresSafeArea()

               

                // MARKA KAPISI — eski üç stok görselin yerine.
                //
                // Kaldırılanlar (2026-08-05) ve NEDENİ:
                //   authoptions1 → "Pro / Ultra / DRiP / Studio / Portfolio /
                //     Lend / Stake / Perps" — hiçbiri bu uygulamada YOK.
                //   authoptions3 → başka bir borsanın (Jupiter) pazarlama
                //     görseli: gerçek token'lar, gerçek dolar fiyatları,
                //     "New Proposal: DAO Resolution / Vote Now".
                // İkisi de üçüncü tarafın markasını izinsiz taşıyordu ve
                // "burada gerçek para yok" çerçevesini daha ilk ekranda
                // yalanlıyordu. Yerine KENDİ işaretimiz + künyemiz geçti.
                //
                // Kaydırma jesti korunur: değişen şey görsel değil, aşağıdaki
                // doktrin satırı. Kimlik sabit kalır, söz döner.
                VStack(spacing: 0) {
                    Spacer(minLength: 0)

                    BrandGateMark(size: normalizeWidth(152))

                    // Wordmark BİLEREK kısık: hemen altındaki karşılama
                    // başlığı zaten adı yüksek sesle söylüyor. Bu bir logo
                    // kilidi, bir manşet değil — ikisi yarışırsa ikisi de
                    // kaybeder.
                    Text("CRYPTOHIGHWAY")
                        .font(.inter(normalize(14), weight: .semibold))
                        .tracking(normalize(5.5))
                        .foregroundStyle(.colorTextDark.opacity(0.72))
                        .padding(.top, normalizeHeight(20))

                    // KÜNYE işaretin ALTINDA, ondan kopuk değil: ikisi tek bir
                    // kimlik kilidi. Önceki denemede araya Spacer girmişti ve
                    // ekranın ortasında boş bir delik açıyordu.
                    Spacer().frame(height: normalizeHeight(34))

                    // Dürüst atıf. "Powered by Binance" DEMİYORUZ:
                    // ortaklık/onay/lisans ima eder, öyle bir ilişki yok.
                    // Olan şey Binance'ın HERKESE AÇIK piyasa verisini
                    // okumamız — cümle tam olarak onu söyler.
                    VStack(spacing: normalizeHeight(6)) {
                        Rectangle()
                            .fill(Color.colorTextDark.opacity(0.10))
                            .frame(width: normalizeWidth(52), height: 1)
                            .padding(.bottom, normalizeHeight(4))

                        Text(AppLocale.t("auth.footer.marketData"))
                        Text(AppLocale.t("auth.footer.builtBy"))
                    }
                    .font(.system(size: normalize(9), weight: .semibold, design: .monospaced))
                    .tracking(normalize(1.2))
                    .foregroundStyle(.colorTextDark.opacity(0.32))
                    .multilineTextAlignment(.center)

                    Spacer(minLength: 0)
                }
                // Yükseklik aşağıdaki bloğun ayırdığı alanla BİREBİR aynı
                // olmalı. Ayrıca .padding(.top, safeTop) vermek bloğu
                // ayrılan alandan safeTop kadar taşırıyordu; büyük ekranda
                // görünmüyor ama dar ekranda künye alttaki başlığa girerdi.
                // Çentik boşluğunu Spacer'lar zaten veriyor.
                .frame(width: geo.size.width, height: imageHeight + safeTop)
                .clipped()
                .contentShape(Rectangle())
                .gesture(
                    DragGesture()
                        .onChanged { value in
                            dragOffset = value.translation.width
                        }
                        .onEnded { value in
                            let threshold = geo.size.width * 0.3
                            withAnimation(.easeInOut(duration: 0.3)) {
                                if value.translation.width < -threshold, currentPage < 2 {
                                    currentPage += 1
                                } else if value.translation.width > threshold, currentPage > 0 {
                                    currentPage -= 1
                                }
                                dragOffset = 0
                            }
                        }
                )

                VStack(spacing: 0) {
                    Spacer().frame(height: imageHeight + safeTop)

                    ThresholdEyebrow(.arrive)
                        .padding(.top, normalizeHeight(20))

                    Text(LocalizedStringKey("welcome_message"))
                        .font(.inter(normalize(34), weight: .bold))
                        .multilineTextAlignment(.center)
                        .foregroundStyle(LinearGradient(colors: [Color.brandTunes500, Color.brandCyan], startPoint: .topTrailing, endPoint: .bottomLeading))
                        .padding(.horizontal, normalizeWidth(16))

                    Text(LocalizedStringKey(Self.gateLines[min(max(currentPage, 0), 2)]))
                        .font(.inter(normalize(13), weight: .medium))
                        .foregroundStyle(.colorTextDark.opacity(0.6))
                        .multilineTextAlignment(.center)
                        .padding(.top, normalizeHeight(10))
                        .padding(.horizontal, normalizeWidth(28))
                        .animation(.easeInOut(duration: 0.25), value: currentPage)

                    Spacer()

                    HStack(spacing: normalizeWidth(6)) {
                        ForEach(0..<3, id: \.self) { index in
                            Capsule()
                                .fill(index == currentPage ? .white : Color.white.opacity(0.3))
                                .frame(
                                    width: index == currentPage ? normalizeWidth(20) : normalizeWidth(8),
                                    height: normalizeWidth(8)
                                )
                                .animation(.easeInOut(duration: 0.25), value: currentPage)
                        }
                    }
                    .padding(.bottom, normalizeHeight(18))

                    Spacer()
                }
                .safeAreaInset(edge: .bottom) {
                    VStack(spacing: 0) {
                        CustomButton(
                            title: createAccount,
                            bgColor: .brandTunes500,
                            textColor: .brandTunes950
                        ) {
                            router.pushCreateAccount()
                        }
                        .padding(.horizontal, normalizeWidth(16))

                        CustomButton(
                            title: signIn,
                            bgColor: .clear,
                            textColor: .colorTextDark
                        ) {
                            router.pushSignIn()
                        }
                        .padding(.top, normalizeHeight(8))
                        .padding(.horizontal, normalizeWidth(16))

                        // MİSAFİR S6 — üçüncü eylem (§3.3): üçüncü bir .clear
                        // CustomButton görsel hiyerarşiyi düzlerdi; düz
                        // metin-eylem. Asenkron iş bu ekranda DEĞİL —
                        // GuestEntryView kendi in-flight durumunu taşır.
                        Button {
                            router.pushGuestEntry()
                        } label: {
                            Text(LocalizedStringKey("guest.entry.cta"))
                                .font(.inter(normalize(13), weight: .medium))
                                .foregroundStyle(.colorTextDark.opacity(0.55))
                                .underline()
                        }
                        .padding(.top, normalizeHeight(10))
                        .padding(.bottom, normalizeHeight(2))
                    }
                }
            }
        }
        .ignoresSafeArea(edges: .top)
    }
}

#Preview {
    AuthOptions()
}
