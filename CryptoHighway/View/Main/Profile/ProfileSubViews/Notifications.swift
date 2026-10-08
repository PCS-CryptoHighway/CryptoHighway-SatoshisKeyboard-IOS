//
//  Notifications.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 12.11.2025.
//

import SwiftUI

struct Notifications: View {
    @EnvironmentObject private var router: MainFlowRouter
    @EnvironmentObject private var userVM: UserViewModel
    @EnvironmentObject var authVM: AuthViewModel
    @State private var selectedTab: NotificationType = .all
    // Ryu Etkisi — kuşanılan doktrin bu utiliter yüzeyde de konuşur:
    // header worn accent'te yanar; kuşanma yoksa brandCyan bit-for-bit
    // korunur (self-gating). @AppStorage equip frekansında yazılır.
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    private var worn: IdentitySet? { IdentitySet(rawValue: wornRaw) }
    private var headerAccent: Color { Color.brandCyan }
    @State private var headerRevealed: Bool = false

    private var headerTitle: String {
        return selectedTab == .all
            ? "All Notifications"
            : "\(selectedTab.title) Notifications"
    }

    private var filteredNotifications: [NotificationsData] {
        if selectedTab == .all {
            return Array(userVM.notificationsItems)
        } else {
            return userVM.notificationsItems.filter { item in
                return item.topic.buyukHarf(.kod) == selectedTab.rawValue
            }
        }
    }

    var body: some View {
        ZStack {
            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))

            // 2026-05-02 — LFALaser scaffolding.
            VStack(spacing: 0) {
                Spacer().frame(height: normalizeHeight(RDLOlcu.altBarPayi))
                StarfieldBackdrop(
                    starCount: 36,
                    height: normalizeHeight(220),
                    accent: Color.brandCyan
                )
                .allowsHitTesting(false)
                Spacer()
            }
            .ignoresSafeArea(edges: .horizontal)

            VStack(spacing: 0) {
                HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")

                HStack(spacing: normalizeWidth(6)) {
                    Image(systemName: "bell.fill")
                        .font(.system(size: normalize(13), weight: .bold))
                        .foregroundStyle(headerAccent)
                    Text(AppLocale.t("etiket.notifications"))
                        .foregroundStyle(headerAccent)
                        .rdlYazi(.bolum)
                    Spacer()
                    if userVM.isNotificationsLoading
                        || !userVM.notificationsItems.isEmpty
                    {
                        Button {
                            // 'inbox zero' tamamlama mührü (feeling).
                            SFXManager.shared.playEnhanced(.success, haptic: .successPop)
                            userVM.readAllNotifications()
                        } label: {
                            Text(AppLocale.t("notifications.readAll"))
                                .font(.inter(normalize(12), weight: .medium))
                                .foregroundStyle(Color.rdlMetin.opacity(0.6))
                                .padding(.vertical, normalizeHeight(8))
                                .padding(.horizontal, normalizeWidth(12))
                                .background(
                                    RoundedRectangle(
                                        cornerRadius: normalize(12)
                                    )
                                    .foregroundStyle(
                                        .colorTextDark.opacity(0.05)
                                    )
                                )
                        }
                        .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven

                        Button {
                            hapticFeedback()
                            userVM.deleteAllNotifications()
                        } label: {
                            Image("delete")
                                .resizable()
                                .frame(
                                    width: normalizeWidth(20),
                                    height: normalizeWidth(20)
                                )
                                .padding(.vertical, normalizeHeight(6))
                                .padding(.horizontal, normalizeWidth(8))
                                .background(
                                    RoundedRectangle(
                                        cornerRadius: normalize(12)
                                    )
                                    .foregroundStyle(
                                        Color.colorError.opacity(0.1)
                                    )
                                )
                        }
                        .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven
                    }
                }
                .padding(.top, normalizeHeight(20))
                .opacity((worn == nil || headerRevealed) ? 1 : 0)
                .offset(y: (worn == nil || headerRevealed) ? 0 : normalizeHeight(-6))
                .onAppear {
                    guard worn != nil, !headerRevealed else { return }
                    withAnimation(RDLMotion.honest(RDLMotion.arrive)?.delay(0.05)) {
                        headerRevealed = true
                    }
                }

                if userVM.isNotificationsLoading
                    || !userVM.notificationsItems.isEmpty
                {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            ForEach(NotificationType.allCases) { type in
                                Button(action: {
                                    selectedTab = type
                                }) {
                                    Text(LocalizedStringKey(type.title))
                                        .font(
                                            .inter(
                                                normalize(12),
                                                weight: .medium
                                            )
                                        )
                                        .foregroundStyle(
                                            selectedTab == type
                                                ? .brand
                                                : Color.rdlMetin.opacity(0.6)
                                        )
                                        .padding(
                                            .vertical,
                                            normalizeHeight(8.5)
                                        )
                                        .padding(
                                            .horizontal,
                                            normalizeWidth(12)
                                        )
                                        .background(
                                            RoundedRectangle(
                                                cornerRadius: normalize(16)
                                            )
                                            .foregroundStyle(
                                                selectedTab == type
                                                    ? .brand
                                                        .opacity(
                                                            0.2
                                                        )
                                                    : .clear
                                            )
                                        )
                                }
                            }
                        }
                    }
                    .padding(.vertical, normalizeHeight(2))
                    .padding(.horizontal, normalizeWidth(2))
                    .background {
                        RoundedRectangle(
                            cornerRadius: normalize(16)
                        )
                        .foregroundStyle(
                            Color.rdlKart
                        )
                    }
                    .padding(.top, normalizeHeight(12))
                }  // end if notifications not empty

                if userVM.isNotificationsLoading {
                    ProgressView().tint(.colorPrimary2)
                        .padding(.top, normalizeHeight(12))
                } else if userVM.notificationsErrorMessage != nil {
                    // 🔴 YALANCI BOŞ DURUM KAPANDI (2026-08-17). Çekim
                    // düşünce liste boş kalıyor ve ekran "No notifications
                    // yet" diyordu — oyuncunun VERİSİ HAKKINDA olgusal bir
                    // iddia, ve destekleyemediğimiz bir iddia.
                    // "Bildirimin yok" ≠ "yükleyemedik".
                    Spacer()
                    VStack(spacing: normalizeHeight(8)) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .resizable()
                            .scaledToFit()
                            .foregroundStyle(.colorError)
                            .frame(width: normalizeWidth(34), height: normalizeWidth(34))
                        Text(AppLocale.t("notif.list.loadFail"))
                            .font(.inter(normalize(14), weight: .semibold))
                            .foregroundStyle(Color.rdlMetin)
                            .multilineTextAlignment(.center)
                        // 🔴 HATA EKRANINDA KURTARMA TUŞU ÇIPLAKTI (2026-09-15)
                        //    Reader: *"butonlar görsel deneyim hâlâ bozuk."*
                        //    `tus_grameri_guard` 22 çıplak metin tuşu saydı;
                        //    sınıflandırınca en ağırı bunlar çıktı: oyuncu bir
                        //    HATAYA çarpmış ve tek çıkışı düz metin gibi duruyor.
                        //    Kanonun ikinci basamağı (`ikincil` — çerçeveli
                        //    kapsül) takıldı: yeni görsel dil YOK, 44pt dokunma
                        //    alanı da kanondan geliyor.
                        Button(AppLocale.t("common.retry")) {
                            userVM.getUserNotifications(forceRefresh: true)
                        }
                        .rdlTus(.ikincil)
                        .buttonStyle(LFAPressStyle())
                    }
                    .padding(.horizontal, normalizeWidth(24))
                    Spacer()
                } else if userVM.notificationsItems.isEmpty {
                    // PK-gorsel-12 (2026-08-22) — GÖVDE `emptyState` SEMBOLÜNE
                    // TAŞINDI. İki `Spacer()` dalda KALIR: gövdeyle birlikte tek
                    // bir iç VStack'e sarılsalardı o VStack içeriğine göre
                    // boyutlanır ve Spacer'lar ÇÖKERDİ — boş durum ekranın
                    // dikey ortasından kayardı. Görünen ağaç birebir aynı.
                    Spacer()
                    emptyState
                    Spacer()
                } else {
                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: normalizeHeight(8)) {
                            ForEach(
                                filteredNotifications
                            ) { item in
                                let notificationType =
                                    NotificationType(
                                        rawValue: item.topic.buyukHarf(.kod)
                                    ) ?? .system
                                NotificationsItem(
                                    imageName: notificationType.iconName,
                                    notificationName: item.topic,
                                    sentAt: item.sentAt,
                                    title: item.title,
                                    description: item.body,
                                    isDetail: true
                                )
                                .onTapGesture {
                                    // B · KÖPRÜ — bildirim rotasına gider.
                                    SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
                                    handleNotificationTap(item)
                                }
                                .accessibilityAddTraits(.isButton)   // 12.2 · VoiceOver bunu DÜĞME duyursun

                            }
                        }
                    }
                    .padding(.top, normalizeHeight(16))
                    .refreshable {
                        userVM.getUserNotifications(forceRefresh: true)
                        userVM.getUnreadNotificationCount()
                    }
                }
            }
            .padding(.horizontal, normalizeWidth(16))
        }
        .listenToLiveEquity(using: userVM)
        .onAppear {
            DispatchQueue.main.async {
                userVM.getUserNotifications()
                userVM.getUnreadNotificationCount()
            }
        }
        .pageTitle(AppLocale.t("page.notifications"))
    }

    // MARK: - Empty State

    /// PK-gorsel-12 (2026-08-22) — KAPATILAN KUSUR: ÖLÇÜLEMEZLİK.
    ///
    /// Bu boş durum dört parçayı (glif → başlık → SEBEP → kapı) zaten
    /// taşıyordu, ama `if ...isEmpty {` dalının İÇİNE çizildiği için ortada
    /// ölçülecek bir SEMBOL yoktu. `bos_durum_altin_standart_guard.py`
    /// adayları `emptyState` / `<ad>EmptyState` adından keşfeder; adsız gövde
    /// o nöbetin görüş alanının dışında kalıyordu ve nöbet "✅ TEMİZ (7 aday)"
    /// basarken bu ekrana HİÇ BAKMAMIŞTI. Yasa bozulsaydı kimse duymazdı.
    ///
    /// Gövde BİREBİR taşındı — tek bir modifier bile değişmedi. Kanonik
    /// `EmptyListView`e GÖÇÜRÜLMEDİ ve bu bilinçli: primitif glifini parametre
    /// almıyor, sabit `Image("Info")`u 16×16 çiziyor. Buradaki glif 40pt
    /// `notification-fill` + `.brand` daire rozeti, kapı da `brandChipBackground`
    /// çipi — göç, bu ekranın kimliğini genel bir "Info" noktasına indirirdi.
    /// Yasa "hepsi AYNI GÖRÜNSÜN" değil, "hepsi ÖLÇÜLSÜN"dür.
    ///
    /// 🔴 HATA DALI AYRI DURUR ve öyle kalmalıdır: yukarıdaki
    /// `notificationsErrorMessage != nil` kolu kırmızı `exclamationmark.triangle`
    /// + `notif.list.loadFail` + `common.retry` çizer. "Bildirimin yok" ile
    /// "yükleyemedik" oyuncunun VERİSİ HAKKINDA iki AYRI iddiadır; ikisi tek
    /// gövdede birleştirilirse hata sessizleşir ve ekran destekleyemediğimiz
    /// bir olgu iddia eder.
    private var emptyState: some View {
        VStack(spacing: normalizeHeight(8)) {
            Image("notification-fill")
                .resizable()
                .renderingMode(.template)
                .foregroundStyle(.brand)
                .frame(
                    width: normalizeWidth(40),
                    height: normalizeWidth(40)
                )
                .padding(normalize(12))
                .background(
                    Circle()
                        .foregroundStyle(.brand.opacity(0.2))
                )

            Text(AppLocale.t("notif.list.empty.title"))
                .font(.inter(normalize(16), weight: .semibold))
                .foregroundStyle(Color.rdlMetin)
                .padding(.top, normalizeHeight(12))

            Text(AppLocale.t("notif.list.empty.body"))
                .font(.inter(normalize(13), weight: .regular))
                .foregroundStyle(Color.rdlMetin.opacity(0.6))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, normalizeWidth(24))

            Button {
                hapticFeedback()
                router.pushNotificationsSettings()
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "gear")
                    Text(AppLocale.t("notifications.preferences"))
                }
                .font(.inter(normalize(12), weight: .bold))
                .foregroundStyle(.brand)
                .padding(.horizontal, normalizeWidth(12))
                .padding(.vertical, normalizeHeight(8))
                .brandChipBackground(accent: .brand)
            }
            .buttonStyle(ScaleButtonStyle())   // 12.1 · merdiven
            .padding(.top, normalizeHeight(8))
        }
        .padding(.bottom, normalizeHeight(24))
    }

    private func handleNotificationTap(_ item: NotificationsData) {
        // Mark as read locally + backend.
        userVM.readNotification(id: item.id)

        // Deep-link based on topic. Plan §29 retention loop:
        // tap → land on the relevant surface so the notification is
        // actionable, not just informational.
        let topic = item.topic.buyukHarf(.kod)
        switch topic {
        case "MARKETPLACE":
            router.selectedBottomTab = .main
            router.activeTab = .main
        case "TRADE":
            router.pushHistoryView()
        case "SOCIAL":
            // Friends/social activity — open profile hub.
            router.pushProfile(context: .terminal)
        case "SYSTEM", "MARKETING":
            // Keep user where they are — system messages typically
            // don't have a single deep target.
            break
        default:
            break
        }
    }
}

#Preview {
    Notifications()
        .environmentObject(AuthViewModel())
        .environmentObject(UserViewModel())
        .environmentObject(SignalViewModel())
        .environmentObject(NotificationsDevicesViewModel())
}
