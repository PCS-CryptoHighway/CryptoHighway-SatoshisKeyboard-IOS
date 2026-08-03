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
            let imageHeight = normalizeWidth(482)

            ZStack(alignment: .top) {
                Color.colorTabBar
                    .ignoresSafeArea()

               

                // Carousel: DragGesture ile paging, TabView kullanılmıyor
                ZStack {
                    ForEach(0..<3, id: \.self) { index in
                        Image("authoptions\(index + 1)")
                            .resizable()
                            .scaledToFill()
                            .frame(width: geo.size.width, height: imageHeight + safeTop)
                            .clipped()
                            .offset(x: CGFloat(index - currentPage) * geo.size.width + dragOffset)
                    }
                }
                .frame(width: geo.size.width, height: imageHeight + safeTop)
                .clipped()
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
