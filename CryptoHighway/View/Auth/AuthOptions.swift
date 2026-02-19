//
//  AuthOptions.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 27.08.2025.
//

import SwiftUI

struct AuthOptions: View {
    @EnvironmentObject private var router: AuthFlowRouter
    @StateObject private var authVM = AuthViewModel()
    @State private var currentPage = 0
    @State private var dragOffset: CGFloat = 0
    var signIn: String = "Sign in"
    var createAccount: String = "Register"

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

                    Text(LocalizedStringKey("welcome_message"))
                        .font(.inter(normalize(34), weight: .bold))
                        .multilineTextAlignment(.center)
                        .foregroundStyle(LinearGradient(colors: [Color(hex: "00F5A0"), Color(hex: "00D9F5")], startPoint: .topTrailing, endPoint: .bottomLeading))
                        .padding(.horizontal, normalizeWidth(16))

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
                            bgColor: Color(hex: "#00FFE6"),
                            textColor: Color(hex: "#002420")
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
