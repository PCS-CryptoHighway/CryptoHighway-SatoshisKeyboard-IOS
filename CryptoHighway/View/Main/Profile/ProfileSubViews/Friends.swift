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

    /// TEK MODAL YUVASI — `sheet_zinciri_guard`ın istediği şekil.
    /// `nil` = hiçbir şey açık değil.
    private enum Modal: Identifiable {
        case hediye(Friend)
        case takas(Friend)
        /// THE WITNESS (F21.6, 2026-09-10) — arkadaşın vitrini. Aynı yuva,
        /// yeni dal: ikinci bir `.sheet` AÇILMAZ (yarış yapısal olarak imkânsız).
        case vitrin(Friend)
        case silmeOnayi
        case silmeBasarili

        var id: String {
            switch self {
            case .hediye(let f): return "hediye-\(f.id)"
            case .takas(let f): return "takas-\(f.id)"
            case .vitrin(let f): return "vitrin-\(f.id)"
            case .silmeOnayi: return "silme"
            case .silmeBasarili: return "silme-ok"
            }
        }
    }

    @State private var acikModal: Modal?

    private var oyuncuEkleBlogu: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            Text(AppLocale.t("friends.add.title"))
                .font(.inter(normalize(10), weight: .semibold))
                .tracking(1)
                .foregroundStyle(Color.rdlSolukIkincil)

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
                bgColor: Color.rdlGirdi,
                textColor: .colorPrimary2,
                action: { gonder() }
            )
            .disabled(friendsVM.isSendingRequest)

            // ⚠ Sonuç satırı DAİMA yer kaplamaz — boşken hiç çizilmez ki
            // liste yukarı zıplamasın. Ve başarı ile hata AYRI renkte:
            // ikisini tek renge indirmek oyuncuyu kendi durumunu göremez
            // bırakırdı.
            if let hata = friendsVM.sendRequestError {
                Text(hata)
                    .font(.inter(normalize(12), weight: .medium))
                    .foregroundStyle(.colorError)
            } else if friendsVM.sendRequestSuccess {
                Text(AppLocale.t("friends.add.sent"))
                    .font(.inter(normalize(12), weight: .medium))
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
                                    .inter(normalize(14), weight: .medium)
                                )
                                .foregroundStyle(.colorError)
                                .padding(.top, normalizeHeight(16))
                            Button(AppLocale.t("common.retry")) {
                                friendsVM.loadFirstPage(forceRefresh: true)
                            }
                            .buttonStyle(ScaleButtonStyle())   // 12.1 · yeniden dene — ikincil bağlantı
                            .font(.inter(normalize(14), weight: .semibold))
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

                        // ✅ VAAT ARTIK KARŞILANIYOR (2026-08-27).
                        //
                        // 2026-08-12'de bu satır "tanıştığın oyuncuları EKLE"
                        // diyordu ve YALANDI: istemcide istek gönderen yol
                        // yoktu, yani ekran oyuncudan yapması İMKÂNSIZ bir şey
                        // istiyordu. O gün cümle dürüstleştirildi ("göndermek
                        // uygulamada yok").
                        //
                        // Bugün yol indi (`oyuncuEkleBlogu` yukarıda) ve o
                        // dürüst cümle bu kez TERS YÖNDEN yalan oldu. Metin
                        // yeniden yazıldı: artık ekleme yolunu TARİF ediyor.
                        // ⚠ Kayıt kodla birlikte güncellenir; bayat bir yorum,
                        // bir sonraki denetimi yanlış işe gönderir.
                        //
                        // Yüzey GİZLENMEDİ: bu bir kapsam kararıdır ve The
                        // Reader'ındır. Yapılan tek şey, cümlenin doğru olması.
                        // Gönderme yolu geldiği gün bu iki dize geri gelir.
                        Text(LocalizedStringKey("friends.empty.title"))
                            .font(.inter(normalize(12), weight: .medium))
                            .foregroundStyle(Color.rdlSolukIkincil)
                            .padding(.top, normalizeHeight(8))

                        Text(LocalizedStringKey("friends.empty.reason"))
                        .font(.inter(normalize(12), weight: .medium))
                        .foregroundStyle(Color.rdlSolukIkincil)
                        .multilineTextAlignment(.center)
                        .padding(.top, normalizeHeight(8))
                    } else {
                        ScrollView(showsIndicators: false) {
                            LazyVStack(spacing: normalizeHeight(8)) {
                                ForEach(friendsVM.friends) { friends in
                                    FriendsDetailItem(
                                        username: friends.username,
                                        avatarUrl: friends.avatarUrl,
                                        deleteAction: { acikModal = .silmeOnayi },
                                        // ⚠ Hediye YALNIZ arkadaş satırında.
                                        // İstek satırına konsaydı, henüz
                                        // arkadaş olmayan birine hediye
                                        // vaat edilirdi ve sunucu reddederdi.
                                        giftAction: { acikModal = .hediye(friends) },
                                        barterAction: { acikModal = .takas(friends) },
                                        // ⚠ MESAJ bir SHEET DEĞİL, bir SAYFA:
                                        // sohbet bir işlem değil bir YERdir;
                                        // sheet'te geçmiş kaydırılamaz ve
                                        // klavye alanı yarıya iner.
                                        messageAction: {
                                            router.pushDirectMessage(
                                                peerId: friends.id,
                                                peerUsername: friends.username
                                            )
                                        },
                                        // THE WITNESS — avatar+ad alanı vitrini açar
                                        // (`/showcases/:username`; çapa username).
                                        // ⚠ Memberwise SIRA: `showcaseAction` en son
                                        // bildirilen alan → argüman da en sonda
                                        // (öne alınırsa derlenmez).
                                        showcaseAction: { acikModal = .vitrin(friends) }
                                    )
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
                                    .inter(normalize(14), weight: .medium)
                                )
                                .foregroundStyle(.colorError)
                                .padding(.top, normalizeHeight(16))
                            Button(AppLocale.t("common.retry")) {
                                friendsVM.loadRequestFirstPage(
                                    forceRefresh: true
                                )
                            }
                            .buttonStyle(ScaleButtonStyle())   // 12.1 · yeniden dene — ikincil bağlantı
                            .font(.inter(normalize(14), weight: .semibold))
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
                            .font(.inter(normalize(12), weight: .medium))
                            .foregroundStyle(Color.rdlSolukIkincil)
                            .padding(.top, normalizeHeight(8))

                        // Aynı gerçek: davet edebilecek bir istemci yok.
                        Text(LocalizedStringKey("friends.requests.empty.reason"))
                        .font(.inter(normalize(12), weight: .medium))
                        .foregroundStyle(Color.rdlSolukIkincil)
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
                        .padding(.bottom, normalizeHeight(RDLOlcu.altBarPayi))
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
        // 🔴 BİR TİP, BİR YUVA (`sheet_zinciri_guard`, emsal `AccountInfo` 6→1).
        //
        // Hediye sheet'ini eklerken yuva sayısı 2→3 oldu ve nöbet kırdı.
        // Kural teknik bir titizlik değil: SwiftUI'da aynı ağaçta birden çok
        // `.sheet` yuvası, ikisi aynı anda tetiklenirse birinin SESSİZCE
        // yutulmasına yol açar — ve hangisinin yutulduğu sıraya bağlıdır.
        // Tek yuva + `enum` bunu yapısal olarak imkânsız kılar.
        .sheet(item: $acikModal) { modal in
            switch modal {
            case .vitrin(let hedef):
                // THE WITNESS — tahta satırıyla AYNI yaprak (ikiz ekran: tek uç,
                // tek görünüm). Detent'ler yaprağın içinde; iki yüzey ayrışamaz.
                WitnessSheet(username: hedef.username)
                    .environmentObject(userVM)
                    .environmentObject(router)
            case .hediye(let hedef):
                GiftSheet(toUserId: hedef.id, toUsername: hedef.username)
                    // ⚠ Sheet ortamı MİRAS ALMAZ — ikisi de açıkça geçilir.
                    .environmentObject(userVM)
                    .environmentObject(router)
                    .presentationDragIndicator(.visible)
                    .presentationDetents([.height(normalizeHeight(520))])
            case .takas(let hedef):
                BarterSheet(
                    toUserId: hedef.id,
                    toUsername: hedef.username,
                    myUserId: authVM.user?.id ?? ""
                )
                .environmentObject(userVM)
                .environmentObject(router)
                .presentationDragIndicator(.visible)
                .presentationDetents([.height(normalizeHeight(620))])
            case .silmeOnayi:
                DeleteItemSheet(
                    title: AppLocale.t("friends.remove.title"),
                    description:
                        "You’ll no longer see this player in your friends list.",
                    action: {
                        //MARK: Delete Friend
                    }
                )
            case .silmeBasarili:
                Image_TextSheet(
                    imageName: "success-2",
                    text: AppLocale.t("friends.remove.done")
                )
                .presentationDragIndicator(.visible)
                .presentationDetents([.height(normalizeHeight(212))])
            }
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
