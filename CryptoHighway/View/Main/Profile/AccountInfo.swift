//
//  AccountInfo.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 1.10.2025.
//

import SwiftUI

struct AccountInfo: View {
    @EnvironmentObject private var router: MainFlowRouter
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var authVM: AuthViewModel
    @State private var showAccountSwitch = false
    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.colorBackgroundDark
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    ArrowHeader(title: "Account Info") {
                        showAccountSwitch = true
                    }

                    ScoreHeading()

                    VStack {
                        HStack {
                            EditAvatar()
                            Text(authVM.user?.username ?? "")
                                .font(.dmSans(normalize(16), weight: .bold))
                                .foregroundStyle(.colorTextDark)
                            Spacer()
                        }
                        .frame(maxWidth: .infinity)
                        .overlay(alignment: .topTrailing) {
                            Button {
                                //MARK: Share Button
                            } label: {
                                Image("UploadSimple")
                                    .resizable()
                                    .renderingMode(.template)
                                    .frame(
                                        width: normalizeWidth(16),
                                        height: normalizeHeight(16)
                                    )
                                    .foregroundStyle(.colorTextMutedDark2)
                            }
                        }

                        EditItem(
                            title: "CryptoHighwayId",
                            info: "1200000",
                            imageName: "CopySimple"
                        )

                        EditItem(
                            title: "Registration Info",
                            info: "+90 5555555555",
                            imageName: "Eye"
                        )
                    }
                    .padding(.horizontal, normalizeWidth(10))
                    .padding(.vertical, normalizeHeight(10))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(8))
                            .foregroundStyle(.colorSurfaceDark2)
                    )
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.top, normalizeHeight(16))

                    AccountInfoItem(
                        imageName: "UserCircle",
                        title: "Verifications",
                        subtitle: "Verified",
                        buttonImageName: "CaretRight"
                    )
                    .padding(.top, normalizeHeight(27))

                    AccountInfoItem(
                        imageName: "FingerprintSimple",
                        title: "Security",
                        buttonImageName: "CaretRight"
                    )
                    .padding(.top, normalizeHeight(8))

                    Spacer()
                }
            }
            .onAppear {
                authVM.getAuthUser()
            }
            .sheet(isPresented: $showAccountSwitch) {
                SwitchAccountSheet()
            }
        }
    }
}

#Preview {
    AccountInfo()
        .environmentObject(UserViewModel())
        .environmentObject(AuthViewModel())
}
