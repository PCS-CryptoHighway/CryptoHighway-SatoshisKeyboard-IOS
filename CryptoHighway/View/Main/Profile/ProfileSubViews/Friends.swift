//
//  Friends.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 21.10.2025.
//

import SwiftUI

struct Friends: View {
    @EnvironmentObject private var router: MainFlowRouter
    @EnvironmentObject var friendsVM: FriendsViewModel
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var authVM: AuthViewModel
    @State private var showDelete: Bool = false
    @State private var showDeleteSuccess: Bool = false
    @State private var selection: Int = 0

    // ─────────────────────────────────────────────────────────────────────
    // İSTEK GÖNDERME — zincirin ilk halkası (2026-08-27)
    //
    // Bu ekran 247 satırdı ve TAMDI: iki sekme, sayfalama, retry, kabul/ret.
    // Ama besleyeceği liste YAPISAL OLARAK asla dolamazdı, çünkü kimse istek
    // gönderemiyordu. `FeatureGate.friendsSurfaceEnabled` mührü tam bunu
    // yazıyordu ve ekrana giden bütün kapıları kapatıyordu.
    //
    // ⚠ Yeni bir tasarım dili İCAT EDİLMEDİ: `CustomTextInput` (ForgotPassword
    // /SignIn/CreateUsername emsali) + `CustomButton` + ekranın kendi
    // `normalize*` ölçüleri.
    // ─────────────────────────────────────────────────────────────────────
    @State private var yeniKullaniciAdi: String = ""

    private var oyuncuEkleBlogu: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            Text(AppLocale.t("friends.add.title"))
                .font(.dmSans(normalize(10), weight: .semibold))
                .tracking(1.2)
                .foregroundStyle(.colorTextMutedDark2)

            CustomTextInput(
                input: $yeniKullaniciAdi,
                placeholder: AppLocale.t("friends.add.placeholder"),
                iconName: "Users",
                error: friendsVM.sendRequestError != nil,
                keyboard: .default,
                contentType: .username,
                submit: .send,
                onSubmit: { gonder() }
            )

            CustomButton(
                title: friendsVM.isSendingRequest
                    ? AppLocale.t("friends.add.sending")
                    : AppLocale.t("friends.add.cta"),
                bgColor: .colorSurfaceDark,
                textColor: .colorPrimary2,
                action: { gonder() }
            )
            .disabled(friendsVM.isSendingRequest)
            .opacity(friendsVM.isSendingRequest ? 0.6 : 1)

            // ⚠ Sonuç satırı DAİMA yer kaplamaz — boşken hiç çizilmez ki
            // liste yukarı zıplamasın. Ve başarı ile hata AYRI renkte:
            // ikisini tek renge indirmek oyuncuyu kendi durumunu göremez
            // bırakırdı.
            if let hata = friendsVM.sendRequestError {
                Text(hata)
                    .font(.dmSans(normalize(12), weight: .medium))
                    .foregroundStyle(.red)
            } else if friendsVM.sendRequestSuccess {
                Text(AppLocale.t("friends.add.sent"))
                    .font(.dmSans(normalize(12), weight: .medium))
                    .foregroundStyle(.colorPrimary2)
            }
        }
        .padding(.horizontal, normalizeWidth(16))
        .padding(.top, normalizeHeight(16))
    }

    private func gonder() {
        friendsVM.sendFriendRequest(username: yeniKullaniciAdi) {
            yeniKullaniciAdi = ""
            SFXManager.shared.playEnhanced(.win, haptic: .successPop)
        }
    }

    var body: some View {
        ZStack {
            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))

            VStack(spacing: 0) {
                HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")

                UnderlineSegmentedPicker(
                    selection: $selection,
                    items: ["Friends", "Requests"]
                )
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(20))

                // Ekleme bloğu YALNIZ "Friends" sekmesinde. İstekler
                // sekmesinde göstermek, gelen kutusuna bakan oyuncuya
                // ilgisiz bir eylem dayatırdı.
                if selection == 0 {
                    oyuncuEkleBlogu
                }

                if selection == 0 {
                    if friendsVM.isLoadingFirstPage
                        && friendsVM.friends.isEmpty
                    {
                        ProgressView()
                            .tint(.colorPrimary2)
                            .padding(.top, normalizeHeight(16))
                    } else if let err = friendsVM.errorMessage,
                        friendsVM.friends.isEmpty
                    {
                        VStack(spacing: normalizeHeight(8)) {
                            Text(err)
                                .font(
                                    .dmSans(normalize(14), weight: .medium)
                                )
                                .foregroundStyle(.red)
                                .padding(.top, normalizeHeight(16))
                            Button(AppLocale.t("common.retry")) {
                                friendsVM.loadFirstPage(forceRefresh: true)
                            }
                            .font(.dmSans(normalize(14), weight: .semibold))
                            .foregroundStyle(.colorPrimary2)
                        }
                    } else if friendsVM.friends.isEmpty {
                        Image("Users")
                            .resizable()
                            .renderingMode(.template)
                            .frame(
                                width: normalizeWidth(30),
                                height: normalizeWidth(30)
                            )
                            .foregroundStyle(.colorTextMutedDark)
                            .padding(.top, normalizeHeight(16))

                        // KARŞILANAMAYAN VAAT KALDIRILDI (2026-08-12, F0-F
                        // okunmamış-rota denetimi).
                        //
                        // Bu satır "tanıştığın oyuncuları EKLE" diyordu. Ama
                        // istemcide arkadaşlık isteği GÖNDEREN bir yol YOK:
                        // `FriendsService` yalnız listeler, kabul eder, reddeder
                        // (`POST /friends/requests` sunucuda var, istemcide
                        // çağıranı yok). Kimse istek gönderemediği için kimse
                        // istek de alamaz → bu liste YAPISAL OLARAK asla
                        // dolamaz. Yani ekran, oyuncudan yapması imkânsız bir
                        // şey istiyordu.
                        //
                        // Yüzey GİZLENMEDİ: bu bir kapsam kararıdır ve The
                        // Reader'ındır. Yapılan tek şey, cümlenin doğru olması.
                        // Gönderme yolu geldiği gün bu iki dize geri gelir.
                        Text(LocalizedStringKey("friends.empty.title"))
                            .font(.dmSans(normalize(12), weight: .medium))
                            .foregroundStyle(.colorTextMutedDark2)
                            .padding(.top, normalizeHeight(8))

                        Text(LocalizedStringKey("friends.empty.reason"))
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(.colorTextMutedDark2)
                        .multilineTextAlignment(.center)
                        .padding(.top, normalizeHeight(8))
                    } else {
                        ScrollView(showsIndicators: false) {
                            LazyVStack(spacing: normalizeHeight(8)) {
                                ForEach(friendsVM.friends) { friends in
                                    FriendsDetailItem(
                                        username: friends.username,
                                        avatarUrl: friends.avatarUrl
                                    ) {
                                        showDelete = true
                                    }
                                    .onAppear {
                                        DispatchQueue.main.async {
                                            if friends.id
                                                == friendsVM.friends.suffix(
                                                    3
                                                )
                                                .first?.id
                                            {
                                                friendsVM.loadMore()
                                            }
                                        }
                                    }
                                }
                            }
                        }
                        .padding(.top, normalizeHeight(16))
                    }
                } else {
                    if friendsVM.isLoadingRequestFirstPage
                        && friendsVM.requests.isEmpty
                    {
                        ProgressView()
                            .tint(.colorPrimary2)
                            .padding(.top, normalizeHeight(16))
                    } else if let err = friendsVM.requestErrorMessage,
                        friendsVM.requests.isEmpty
                    {
                        VStack(spacing: normalizeHeight(8)) {
                            Text(err)
                                .font(
                                    .dmSans(normalize(14), weight: .medium)
                                )
                                .foregroundStyle(.red)
                                .padding(.top, normalizeHeight(16))
                            Button(AppLocale.t("common.retry")) {
                                friendsVM.loadRequestFirstPage(
                                    forceRefresh: true
                                )
                            }
                            .font(.dmSans(normalize(14), weight: .semibold))
                            .foregroundStyle(.colorPrimary2)
                        }
                    } else if friendsVM.requests.isEmpty {
                        Image("Users")
                            .resizable()
                            .renderingMode(.template)
                            .frame(
                                width: normalizeWidth(30),
                                height: normalizeWidth(30)
                            )
                            .foregroundStyle(.colorTextMutedDark)
                            .padding(.top, normalizeHeight(16))

                        Text(LocalizedStringKey("friends.requests.empty.title"))
                            .font(.dmSans(normalize(12), weight: .medium))
                            .foregroundStyle(.colorTextMutedDark2)
                            .padding(.top, normalizeHeight(8))

                        // Aynı gerçek: davet edebilecek bir istemci yok.
                        Text(LocalizedStringKey("friends.requests.empty.reason"))
                        .font(.dmSans(normalize(12), weight: .medium))
                        .foregroundStyle(.colorTextMutedDark2)
                        .multilineTextAlignment(.center)
                        .padding(.top, normalizeHeight(8))
                    } else {
                        ScrollView(showsIndicators: false) {
                            LazyVStack(spacing: normalizeHeight(8)) {
                                ForEach(friendsVM.requests) { request in
                                    FriendsRequestDetailItem(
                                        username: request.username,
                                        avatarUrl: request.avatarUrl,
                                        acceptAction: {
                                            // Bağ anı sessiz kalmasın — bağlantı imzası.
                                            SFXManager.shared.playEnhanced(.win, haptic: .successPop)
                                            friendsVM.acceptRequest(
                                                id: request.id
                                            )
                                        },
                                        rejectAction: {
                                            friendsVM.rejectRequest(
                                                id: request.id
                                            )
                                        }
                                    )
                                    .onAppear {
                                        DispatchQueue.main.async {
                                            if request.id
                                                == friendsVM.requests
                                                .suffix(3)
                                                .first?.id
                                            {
                                                friendsVM.loadRequestsMore()
                                            }
                                        }
                                    }
                                }
                            }
                        }
                        .padding(.top, normalizeHeight(16))
                        .padding(.bottom, normalizeHeight(60))
                    }
                }

                Spacer()

            }
        }
        .listenToLiveEquity(using: userVM)
        .onAppear {
            DispatchQueue.main.async {
                friendsVM.loadFirstPage()
                friendsVM.loadRequestFirstPage()
            }
        }
        .sheet(
            isPresented: $showDelete,
            content: {
                DeleteItemSheet(
                    title: "Remove friend?",
                    description:
                        "You’ll no longer see this player in your friends list.",
                    action: {
                        //MARK: Delete Friend
                    }
                )
            }
        )
        .sheet(isPresented: $showDeleteSuccess) {
            Image_TextSheet(
                imageName: "success-2",
                text: "Removed from your friends list."
            )
            .presentationDragIndicator(.visible)
            .presentationDetents([.height(normalizeHeight(212))])
        }
        .pageTitle(AppLocale.t("page.friends"))
    }
}

#Preview {
    Friends()
        .environmentObject(UserViewModel())
        .environmentObject(FriendsViewModel())
        .environmentObject(SignalViewModel())
        .environmentObject(AuthViewModel())
}
