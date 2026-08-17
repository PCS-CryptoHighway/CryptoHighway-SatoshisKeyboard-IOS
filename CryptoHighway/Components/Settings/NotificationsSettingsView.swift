import SwiftUI
import UserNotifications

struct NotificationsSettingsView: View {
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var notificationsPreferencesVM:
        NotificationsPreferencesViewModel
    @Environment(\.scenePhase) var scenePhase

    // MARK: - State Properties

    // 1. Cihazın Gerçek İzin Durumu (Sadece Okuma Amaçlı Kontrol)
    @State private var isSystemPermissionAuthorized: Bool = false

    // 2. Backend'deki "Push Enabled" Ayarı (Toggle buna bağlanacak)
    @State private var isBackendPushEnabled: Bool = false

    // Konu Başlıkları
    @State private var topicSystem: Bool = false
    @State private var topicMarket: Bool = false
    @State private var topicTrade: Bool = false
    @State private var topicMarketing: Bool = false
    @State private var topicSocial: Bool = false

    // Plan §29.4 — local streak reminder (22 h "your streak is at risk").
    // Backend topic değil, client-side LFAStreakReminderScheduler flag'i.
    @AppStorage("lfaStreakRemindersEnabled") private var streakRemindersEnabled: Bool = true

    // Daily Return reset reminder — client-side DailyReturnReminderScheduler
    // flag'i (backend topic değil). Kapatınca bekleyen reminder iptal edilir.
    @AppStorage("dailyReturnRemindersEnabled") private var dailyReturnRemindersEnabled: Bool = true

    @State private var showSettingsAlert = false
    // W8 — kayıt teyidi ("Saved") + debounce + programatik-doldurma kilidi.
    @State private var saveConfirmVisible = false
    @State private var saveDebounce: DispatchWorkItem?
    @State private var togglesHydrated = false

    var action: () -> Void = {}

    // MARK: - Body
    var body: some View {
        ZStack(alignment: .top) {
            DoctrineAtmosphere()

            // İçerik
            mainContent
                .opacity(
                    notificationsPreferencesVM
                        .isGetUserNotificationsPreferencesLoading ? 0.3 : 1.0
                )

            // Loading
            loadingIndicator

            // W8 — kayıt teyidi: değişiklik backend'e yazılınca 2 sn görünür.
            if saveConfirmVisible {
                VStack {
                    Spacer()
                    HStack(spacing: normalizeWidth(6)) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: normalize(12)))
                        Text(AppLocale.t("settings.notif.saved"))
                            .font(.system(size: normalize(11), weight: .semibold, design: .monospaced))
                            .tracking(0.6)
                    }
                    .foregroundStyle(Color.brandCyan)
                    .padding(.horizontal, normalizeWidth(14))
                    .padding(.vertical, normalizeHeight(8))
                    .background(Capsule().fill(.colorBlack.opacity(0.55)))
                    .padding(.bottom, normalizeHeight(24))
                }
                .allowsHitTesting(false)
                .transition(.opacity.combined(with: .move(edge: .bottom)))
            }
        }
        .presentationDragIndicator(.visible)
        // W8 — kullanıcı dokunuşunda teyitli autosave (tek onChange; Bool
        // dizisi Equatable). Programatik doldurma togglesHydrated ile ayrık.
        .onChange(of: [isBackendPushEnabled, topicSystem, topicMarket,
                       topicTrade, topicMarketing, topicSocial]) { _, _ in
            scheduleAutosave()
        }
        .onDisappear {
            saveSettingsToBackend()
        }
        .onAppear {
            // Cache kontrolü
            if let existingData = notificationsPreferencesVM
                .notificationsPreferences
            {
                updateUIToggles(with: existingData)
            }

            // Gecikmeli yükleme ve İzin Kontrolü
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                checkAndRequestPermission()  // Sayfaya girince izin iste
                refreshBackendData()
            }
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active {
                //                print("App Active: İzinler ve Veriler kontrol ediliyor...")
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    checkAndRequestPermission()
                    refreshBackendData()
                }
            }
        }
        .onChange(of: notificationsPreferencesVM.notificationsPreferences) {
            _,
            newData in
            if let data = newData {
                updateUIToggles(with: data)
            }
        }
        .alert("Notifications Disabled", isPresented: $showSettingsAlert) {
            Button(AppLocale.t("common.cancel"), role: .cancel) {}
            Button(AppLocale.t("common.settings")) {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
        } message: {
            Text(
                "Please enable notifications in iOS Settings to use this feature."
            )
        }
        .pageTitle(AppLocale.t("page.notifications"))
    }
}

// MARK: - Subviews
extension NotificationsSettingsView {

    private var mainContent: some View {
        VStack(spacing: 0) {
            headerView
            masterToggleSection
            gameRemindersSection
            topicsHeaderView
            topicsScrollView
        }
    }

    /// Plan §29.4 — local-notification toggle for the 22 h streak reminder.
    /// Distinct from backend FCM topics: this is delivered by iOS itself
    /// from a UNTimeIntervalNotificationTrigger scheduled in
    /// LFAStreakReminderScheduler. Toggling off cancels any pending
    /// reminder immediately.
    private var gameRemindersSection: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            Text("Game Reminders")
                .font(.inter(normalize(12), weight: .regular))
                .foregroundStyle(.colorTextDark.opacity(0.6))

            HStack(alignment: .center) {
                VStack(alignment: .leading) {
                    Text("Streak Reminder")
                        .font(.dmSans(normalize(16), weight: .bold))
                        .foregroundStyle(.colorTextDark)

                    Text("22 h after each Omegatsu — \"your streak is at risk\"")
                        .font(.dmSans(normalize(12), weight: .regular))
                        .foregroundStyle(.colorTextMutedDark)
                }

                Toggle(
                    "",
                    isOn: Binding(
                        get: { streakRemindersEnabled },
                        set: { newValue in
                            streakRemindersEnabled = newValue
                            if newValue {
                                // Toggling ON: if the user has an active
                                // streak from a recent chain (LFAOmegatsuResultHost
                                // persists ts + streak in UserDefaults), schedule
                                // for the REMAINING time so the user doesn't
                                // have to wait for the next Omegatsu before the
                                // reminder kicks in.
                                let lastTs = UserDefaults.standard.double(forKey: "lfaLastChainTs")
                                let lastStreak = UserDefaults.standard.integer(forKey: "lfaLastChainStreak")
                                if lastTs > 0, lastStreak > 0 {
                                    let elapsed = Date().timeIntervalSince1970 - lastTs
                                    let remaining = 22.0 * 60 * 60 - elapsed
                                    if remaining > 60 {
                                        let convergenceOverride = OrdersViewModel.shared
                                            .convergenceReminderOverride(fireInSeconds: remaining)
                                        LFAStreakReminderScheduler.schedule(
                                            afterSeconds: remaining,
                                            orderOverride: convergenceOverride
                                        )
                                    }
                                }
                            } else {
                                LFAStreakReminderScheduler.cancel()
                            }
                        }
                    )
                )
                .tint(.brand)
            }
            .padding(.vertical, normalizeHeight(20))
            .padding(.horizontal, normalizeWidth(16))
            .background(
                RoundedRectangle(cornerRadius: normalize(24))
                    .foregroundStyle(.colorBlack.opacity(0.2))
            )

            HStack(alignment: .center) {
                VStack(alignment: .leading) {
                    Text(AppLocale.t("settings.notif.dailyReturn"))
                        .font(.dmSans(normalize(16), weight: .bold))
                        .foregroundStyle(.colorTextDark)

                    // W8 (Z-14 hizası) — ayar satırı GERÇEKTEN gönderilen
                    // cümleyi alıntılar (DailyReturnReminderScheduler başlığı).
                    Text(AppLocale.t("settings.notif.dailyReturn.sub"))
                        .font(.dmSans(normalize(12), weight: .regular))
                        .foregroundStyle(.colorTextMutedDark)
                }

                Toggle(
                    "",
                    isOn: Binding(
                        get: { dailyReturnRemindersEnabled },
                        set: { newValue in
                            dailyReturnRemindersEnabled = newValue
                            if newValue {
                                // Bugün claim edilmişse mevcut home'dan reset
                                // reminder'ı yeniden kur (sonraki claim de kurar).
                                DailyReturnViewModel.shared
                                    .rescheduleReturnReminderFromCurrentState()
                            } else {
                                DailyReturnReminderScheduler.cancel()
                            }
                        }
                    )
                )
                .tint(.brand)
            }
            .padding(.vertical, normalizeHeight(20))
            .padding(.horizontal, normalizeWidth(16))
            .background(
                RoundedRectangle(cornerRadius: normalize(24))
                    .foregroundStyle(.colorBlack.opacity(0.2))
            )
        }
        .padding(.top, normalizeHeight(16))
        .padding(.horizontal, normalizeWidth(16))
    }

    private var headerView: some View {
        HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")
    }

    private var masterToggleSection: some View {
        VStack(alignment: .leading) {
            Text("General")
                .font(.inter(normalize(12), weight: .regular))
                .foregroundStyle(.colorTextDark.opacity(0.6))
            HStack(alignment: .center) {
                VStack(alignment: .leading) {
                    Text("Push Notifications")
                        .font(.dmSans(normalize(16), weight: .bold))
                        .foregroundStyle(.colorTextDark)

                    Text("Enable or disable push notifications")
                        .font(.dmSans(normalize(12), weight: .regular))
                        .foregroundStyle(.colorTextMutedDark)
                }

                // Toggle artık Backend State'ine bağlı
                Toggle(
                    "",
                    isOn: Binding(
                        get: { isBackendPushEnabled },
                        set: { newValue in
                            handleBackendToggleChange(newValue)
                        }
                    )
                )
                .tint(.brand)
            }
            .padding(.vertical, normalizeHeight(20))
            .padding(.horizontal, normalizeWidth(16))
            .background(
                RoundedRectangle(cornerRadius: normalize(24))
                    .foregroundStyle(.colorBlack.opacity(0.2))
            )
        }
        .padding(.top, normalizeHeight(20))
        .padding(.horizontal, normalizeWidth(16))
    }

    private var topicsHeaderView: some View {
        HStack {
            Text("Notification Topics")
                .font(.dmSans(normalize(20), weight: .bold))
                .foregroundStyle(.colorTextDark)
            Spacer()
        }
        .padding(.top, normalizeHeight(32))
        .padding(.horizontal, normalizeWidth(16))
    }

    private var topicsScrollView: some View {
        ScrollView {
            VStack(spacing: 0) {
                topicRow(title: "System", icon: "gearshape.fill", isOn: $topicSystem)
                divider
                topicRow(title: "MarketPlace", icon: "bag.fill", isOn: $topicMarket)
                divider
                topicRow(title: "Trade", icon: "arrow.left.arrow.right", isOn: $topicTrade)
                divider
                topicRow(title: "Marketing", icon: "megaphone.fill", isOn: $topicMarketing)
                divider
                topicRow(title: "Social", icon: "person.2.fill", isOn: $topicSocial)
            }
            .disabled(!isBackendPushEnabled)
            .opacity(isBackendPushEnabled ? 1.0 : 0.5)
            .padding(.horizontal, normalizeWidth(16))
        }
    }

    @ViewBuilder
    private var loadingIndicator: some View {
        if notificationsPreferencesVM.isGetUserNotificationsPreferencesLoading {
            ProgressView()
                .scaleEffect(1.5)
                .tint(.white)
        }
    }

    @ViewBuilder
    private func topicRow(title: String, icon: String, isOn: Binding<Bool>) -> some View {
        HStack(alignment: .center, spacing: normalizeWidth(12)) {
            // Konu ikonu — çıplak metin yerine feed dili; aktifken brand,
            // pasifken soluk (durum bir bakışta okunur).
            Image(systemName: icon)
                .font(.system(size: normalize(15), weight: .medium))
                .foregroundStyle(Color.brand.opacity(isOn.wrappedValue ? 1 : 0.4))
                .frame(width: normalize(24))
            Text(LocalizedStringKey(title))
                .font(.inter(normalize(15), weight: .semibold))
                .foregroundStyle(.colorTextDark)
            Spacer()
            Toggle("", isOn: isOn)
                .labelsHidden()
                .tint(.brand)
        }
        .padding(.top, normalizeHeight(16))
    }

    private var divider: some View {
        Rectangle()
            .frame(height: 0.5)
            .foregroundStyle(.colorTextMutedDark)
            .padding(.top, normalizeHeight(16))
    }
}

// MARK: - Logic Functions
extension NotificationsSettingsView {

    // 1. İzinleri Kontrol Et ve Gerekirse İste
    private func checkAndRequestPermission() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                // Durumu güncelle
                self.isSystemPermissionAuthorized =
                    (settings.authorizationStatus == .authorized
                        || settings.authorizationStatus == .provisional)

                // Eğer hiç sorulmamışsa, hemen sor
                if settings.authorizationStatus == .notDetermined {
                    UNUserNotificationCenter.current().requestAuthorization(
                        options: [.alert, .sound, .badge]) { granted, _ in
                            DispatchQueue.main.async {
                                self.isSystemPermissionAuthorized = granted
                                // İzin verildiyse APNS kaydı yapabilirsin (AppDelegate'de yoksa)
                                if granted {
                                    UIApplication.shared
                                        .registerForRemoteNotifications()
                                }
                            }
                        }
                }
            }
        }
    }

    private func refreshBackendData() {
        notificationsPreferencesVM.getUserNotificationsPreferences()
    }

    // 2. Backend'den gelen veriyi UI'a işle
    private func updateUIToggles(with data: NotificationsPreferencesData) {
        //        print("📥 Backend Data: Enabled: \(data.pushEnabled), Topics: \(data.allowedTopics)")

        let activeTopics = Set(data.allowedTopics.map { $0.uppercased() })

        DispatchQueue.main.async {
            withAnimation {
                // Backend'deki ana switch durumu
                self.isBackendPushEnabled = data.pushEnabled

                // Konular
                self.topicSystem = activeTopics.contains("SYSTEM")
                self.topicMarket = activeTopics.contains("MARKETPLACE")
                self.topicTrade = activeTopics.contains("TRADE")
                self.topicMarketing = activeTopics.contains("MARKETING")
                self.topicSocial = activeTopics.contains("SOCIAL")
            }
            // W8 — programatik doldurma autosave tetiklemesin; kullanıcı
            // dokunuşları bundan SONRA teyitli kaydedilir.
            self.togglesHydrated = true
        }
    }

    // W8 — SESSİZ KAYIT SİNYALLENİR: değişiklik 1.2s debounce ile backend'e
    // yazılır ve "Saved" satırı görünür (onDisappear kaydı yedek olarak kalır;
    // createOrUpdate idempotent). Programatik doldurma togglesHydrated ile ayrık.
    private func scheduleAutosave() {
        guard togglesHydrated else { return }
        saveDebounce?.cancel()
        let work = DispatchWorkItem {
            saveSettingsToBackend()
            withAnimation(.easeOut(duration: 0.2)) { saveConfirmVisible = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                withAnimation(.easeIn(duration: 0.3)) { saveConfirmVisible = false }
            }
        }
        saveDebounce = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2, execute: work)
    }

    // 3. Kullanıcı Master Toggle'a bastığında
    private func handleBackendToggleChange(_ newValue: Bool) {
        if newValue {
            // Kullanıcı AÇMAK istiyor.
            // ÖNCE Cihaz İzni var mı kontrol et.
            if isSystemPermissionAuthorized {
                // İzin var -> Açmasına izin ver
                self.isBackendPushEnabled = true
                // Opt-in başarı chime'ı (yalnız izin VAR + ON geçişinde).
                SFXManager.shared.playEnhanced(.success, haptic: .successPop)
            } else {
                // İzin yok -> Açamazsın, Ayarlara gitmelisin
                self.isBackendPushEnabled = false  // Geri kapat
                self.showSettingsAlert = true
            }
        } else {
            // Kullanıcı KAPATMAK istiyor.
            // Her zaman kapatabilir (Backend'e false gidecek)
            self.isBackendPushEnabled = false
        }
    }

    // 4. Kaydetme İşlemi
    private func saveSettingsToBackend() {
        var selectedTopics: [String] = []
        if topicSystem { selectedTopics.append("SYSTEM") }
        if topicMarket { selectedTopics.append("MARKETPLACE") }
        if topicTrade { selectedTopics.append("TRADE") }
        if topicMarketing { selectedTopics.append("MARKETING") }
        if topicSocial { selectedTopics.append("SOCIAL") }

        // Y-08 — cihaz kimliği DEĞİL uygulama dili: region=TR + dil=EN
        // telefonda push yanlış dilde gidiyordu (DevicesViewModel ile aynı
        // kaynak — iki kayıt yolu tek dil konuşur).
        let locale = AppLocale.pushLocale()
        let timezone = TimeZone.current.identifier

        // ÖNEMLİ: pushEnabled parametresine artık UI'daki toggle değerini (backend tercihi) gönderiyoruz.
        // isSystemPermissionGranted göndermiyoruz.
        notificationsPreferencesVM.createOrUpdateNotificationsPreferences(
            pushEnabled: isBackendPushEnabled,
            locale: locale,
            timezone: timezone,
            allowedTopics: selectedTopics
        ) {
            action()
        } onFailure: { message in
            // ARAYÜZ YALAN SÖYLEMEZ: kayıt düşünce toggle'ı olduğu yerde
            // BIRAKMAK, sunucuda olmayan bir durumu iddia etmektir. Sunucu
            // gerçeği yeniden yüklenir → ekran neyse onu gösterir.
            notificationsPreferencesVM.getUserNotificationsPreferences()
            SFXManager.shared.playEnhanced(ActionSound.error)
            HapticManager.fire(.error)
            NotificationCenter.default.post(
                name: .showInAppToast,
                object: nil,
                userInfo: [
                    "title": AppLocale.t("notif.prefs.saveFailTitle"),
                    "message": message,
                    "icon": "exclamationmark.triangle.fill",
                    "color": "FF6467",
                ]
            )
        }
    }
}

#Preview {
    NotificationsSettingsView()
        .environmentObject(NotificationsPreferencesViewModel())
}
