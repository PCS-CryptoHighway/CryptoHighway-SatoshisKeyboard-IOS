import SwiftUI
import UserNotifications

struct NotificationsSettingsView: View {
    @EnvironmentObject var router: MainFlowRouter
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var notificationsPreferencesVM:
        NotificationsPreferencesViewModel
    /// Ekranda mı (onAppear/onDisappear). `\.scenePhase` bu UIKit-yaşam-döngülü
    /// uygulamada hep `.background` döner (Blok 527 ölçümü) → öne geliş bildirimden.
    @State private var gorunur = false

    // MARK: - State Properties

    // 1. Cihazın GERÇEK izin durumu — artık ÜÇ DURUMLU (PK-surec-12).
    //
    // KUSUR NEYDİ: burada yalnız bir `Bool` vardı ve `.notDetermined` ile
    // `.denied` onun içinde AYNI değere (false) çöküyordu. Master toggle'a
    // basan oyuncu, izin HİÇ SORULMAMIŞKEN bile "Notifications Disabled →
    // Ayarlar" uyarısını görüyordu: iOS Ayarlar'da bu uygulamanın bildirim
    // satırı henüz DOĞMAMIŞKEN oraya yollanıyordu. İki farklı gerçeği tek
    // bit'e sıkıştırmak ekranın olmayan bir durumu iddia etmesine yol açtı.
    //
    // ÇÖZÜM: kaydın kendisi `UNAuthorizationStatus` olarak tutulur.
    @State private var systemPermissionStatus: UNAuthorizationStatus = .notDetermined

    // Eski `Bool` SİLİNMEDİ, TÜRETİLDİ. Ayrı bir `@State` olarak kalsaydı iki
    // kayıt aynı olguyu iddia ederdi ve biri güncellenip diğeri bayat
    // kalabilirdi — tek gerçek kuralı.
    private var isSystemPermissionAuthorized: Bool {
        switch systemPermissionStatus {
        case .authorized, .provisional, .ephemeral: return true
        default: return false
        }
    }

    // Sistem diyaloğundan ÖNCE gösterilen kendi açıklamamız. Sistem izin
    // diyaloğu kurulum başına TEK ATIŞTIR; bağlam ondan önce verilir.
    @State private var showPermissionPrimer = false

    // 2. Backend'deki "Push Enabled" Ayarı (Toggle buna bağlanacak)
    @State private var isBackendPushEnabled: Bool = false

    // Konu Başlıkları
    @State private var topicSystem: Bool = false
    @State private var topicMarket: Bool = false
    @State private var topicTrade: Bool = false
    @State private var topicMarketing: Bool = false
    // §10 C·SOR — pazarlama RIZASI tercihten AYRIDIR.
    @ObservedObject private var consentVM = MarketingConsentViewModel.shared
    @State private var rizaSoruluyor = false
    @State private var topicSocial: Bool = false

    // Plan §29.4 — local streak reminder (22 h "your streak is at risk").
    // Backend topic değil, client-side LFAStreakReminderScheduler flag'i.
    @AppStorage("lfaStreakRemindersEnabled") private var streakRemindersEnabled: Bool = true

    // Daily Return reset reminder — client-side DailyReturnReminderScheduler
    // flag'i (backend topic değil). Kapatınca bekleyen reminder iptal edilir.
    @AppStorage("dailyReturnRemindersEnabled") private var dailyReturnRemindersEnabled: Bool = true

    @State private var showSettingsAlert = false
    // W8 — kayıt teyidi ("Saved") + debounce.
    @State private var saveConfirmVisible = false
    @State private var saveDebounce: DispatchWorkItem?
    // IOS-SIGNAL (2026-10-02) — programatik-doldurma kilidi + konu koruması.
    // Eski `togglesHydrated` bayrağı toggle'larla AYNI `main.async` bloğunda
    // açılıyordu; `.onChange` ondan SONRA koştuğu için ekrana dokunmadan
    // girmek bile POST atıyor ve SIGNAL'i siliyordu (ölçüldü, 1,24 sn).
    // Kilit artık verinin kendisi: taze sunucu okuması yoksa ya da ekran
    // sunucudan farklı değilse hiçbir yol yazamaz (`BildirimKonuKaydi`).
    @State private var kayit = BildirimKonuKaydi()
    // Tercih okuması düştüyse sunucunun mesajı — ekranda dürüst hata satırı.
    @State private var yuklemeHatasi: String?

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
                            .rdlYazi(.bolum)
                            .skTekSatir()
                    }
                    .foregroundStyle(Color.brandCyan)
                    .padding(.horizontal, normalizeWidth(12))
                    .padding(.vertical, normalizeHeight(8))
                    .background(Capsule().fill(Color.rdlCukur(0.55)))
                    .padding(.bottom, normalizeHeight(24))
                }
                .allowsHitTesting(false)
                .transition(.opacity.combined(with: .move(edge: .bottom)))
            }

            // PK-surec-12 — SİSTEM DİYALOĞUNDAN ÖNCE BİZİM CÜMLEMİZ.
            //
            // Neden sistem `alert`i DEĞİL: bu depoda RDL mandalı
            // (tools/numbers/rdl_alert_guard.py) sistem alert'ini TEK YÖNLÜ
            // geri çekiyor ve bu dosyanın tabanı 1. İkinci bir markasız iOS
            // kutusu eklemek o mandalı kırardı; doğru cevabı zaten mandalın
            // kendisi yazıyor: "yüzeyi RDL kart/overlay diline çevir".
            if showPermissionPrimer {
                permissionPrimerOverlay
                    .transition(.opacity)
                    .zIndex(10)
            }
        }
        .presentationDragIndicator(.visible)
        // W8 — kullanıcı dokunuşunda teyitli autosave (tek onChange; Bool
        // dizisi Equatable). Programatik doldurma togglesHydrated ile ayrık.
        // §10 C·SOR — izin KARTI (alert DEĞİL). Gerekçe kartın başlığında:
        // `rdl_alert_guard` sistem alert'ini reddediyor ve runbook §10 zaten
        // "izin kartı" diyor; hukuki metin bir alert gövdesine sığmaz.
        .sheet(isPresented: $rizaSoruluyor) {
            MarketingConsentSheet(onGranted: { topicMarketing = true })
        }
        .onChange(of: [isBackendPushEnabled, topicSystem, topicMarket,
                       topicTrade, topicMarketing, topicSocial]) { _, _ in
            scheduleAutosave()
        }
        .onDisappear {
            // Bekleyen debounce ÇIKIŞTA yazılır (tek sefer) — ama yalnız
            // kilit açıksa ve oyuncu bir şey DEĞİŞTİRDİYSE (`kayitGovdesi`).
            // Okuma düştüyse ekrandan çıkmak hiçbir şey yazmaz.
            saveDebounce?.cancel()
            saveDebounce = nil
            saveSettingsToBackend()
        }
        .onAppear {
            // §10 — rıza DURUMU sunucudan; toggle onsuz doğru çizilemez.
            consentVM.fetch()
            // Önbellek YALNIZ ÇİZİLİR, kilidi AÇMAZ: kilit taze okumayla
            // açılır. Kilit zaten açıksa (ekran yığında yaşadı) önbelleğe
            // dönülmez — önbellek bu ekranın kendi yazdıklarını bilmez.
            if !kayit.hidrasyonTamam,
               let existingData = notificationsPreferencesVM.notificationsPreferences
            {
                ekranaCiz(BildirimKonuKaydi.ekranHali(
                    push: existingData.pushEnabled,
                    konular: existingData.allowedTopics
                ))
            }

            // Gecikmeli yükleme ve izin durumu OKUMASI.
            //
            // Buradaki çağrı eskiden `checkAndRequestPermission()`di ve adı
            // gibi davranıyordu: sayfaya girer girmez sistem izin diyaloğunu
            // patlatıyordu (eski yorum bile "Sayfaya girince izin iste"
            // diyordu). Artık YALNIZ OKUR — istek yolu oyuncunun toggle'ına
            // bağlı.
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                refreshPermissionState()
                refreshBackendData()
            }
        }
        .onAppear { gorunur = true }
        .onDisappear { gorunur = false }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            if gorunur {
                // İKİNCİ TETİK (kalemin bilmediği): uygulamaya geri dönmek
                // bile diyaloğu tetikleyebiliyordu — oyuncu bu ekranı açık
                // bırakıp başka uygulamaya geçip döndüğünde. Burada da
                // yalnızca okuma kaldı; Ayarlar'dan izin verip dönen oyuncu
                // ekranı GERÇEK durumuyla bulur.
                //
                // Sunucu tazelemesi YALNIZ bekleyen değişiklik yokken: kendi
                // izin diyaloğumuzdan dönüş de `didBecomeActive` doğurur ve o
                // an toggle'ın autosave'i (`saveDebounce`) bekliyordur —
                // `refreshBackendData()` onu iptal edip eski sunucu haliyle
                // toggle'ı söndürüyordu (Blok 529-d1 denetimi).
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    refreshPermissionState()
                    if saveDebounce == nil && kayit.kayitGovdesi(ekran: ekranHali) == nil {
                        refreshBackendData()
                    }
                }
            }
        }
        // IOS-SIGNAL — `.onChange(of: notificationsPreferences)` doldurma yolu
        // KALDIRILDI: değer aynı dönünce hiç tetiklenmiyordu (düşmüş okumadan
        // sonra yeniden deneme kilidi açamazdı). Ekran artık kendi okumasının
        // `onSuccess`inde doldurulur — tek yol `refreshBackendData()`.
        .alert(AppLocale.t("notifications.disabled.title"), isPresented: $showSettingsAlert) {
            Button(AppLocale.t("common.cancel"), role: .cancel) {}
            Button(AppLocale.t("common.settings")) {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
        } message: {
            Text(AppLocale.t("notifications.disabled.body"))
        }
        .pageTitle(AppLocale.t("page.notifications"))
    }
}

// MARK: - Subviews
extension NotificationsSettingsView {

    private var mainContent: some View {
        VStack(spacing: 0) {
            headerView
            loadFailRow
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
            Text(AppLocale.t("settings.notif.gameReminders"))
                .font(.inter(normalize(12), weight: .regular))
                .foregroundStyle(Color.rdlMetin.opacity(0.6))

            HStack(alignment: .center) {
                VStack(alignment: .leading) {
                    Text(AppLocale.t("settings.notif.streakReminder"))
                        .font(.inter(normalize(16), weight: .bold))
                        .foregroundStyle(Color.rdlMetin)

                    Text(AppLocale.t("settings.notif.streakReminderHint"))
                        .font(.inter(normalize(12), weight: .regular))
                        .foregroundStyle(Color.rdlSolukAcik)
                        // IOS-SIGNAL — hata satırı ekranı uzatınca alt yazı tek satıra
                        // kırpılıyordu (ölçüldü, sim); kısalan konu listesi kayar, metin değil.
                        .fixedSize(horizontal: false, vertical: true)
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
                .tint(Color.rdlVurgu)
            }
            .padding(.vertical, normalizeHeight(20))
            .padding(.horizontal, normalizeWidth(16))
            .background(
                RoundedRectangle(cornerRadius: normalize(24))
                    .foregroundStyle(Color.rdlKart)
            )

            HStack(alignment: .center) {
                VStack(alignment: .leading) {
                    Text(AppLocale.t("settings.notif.dailyReturn"))
                        .font(.inter(normalize(16), weight: .bold))
                        .foregroundStyle(Color.rdlMetin)

                    // W8 (Z-14 hizası) — ayar satırı GERÇEKTEN gönderilen
                    // cümleyi alıntılar (DailyReturnReminderScheduler başlığı).
                    Text(AppLocale.t("settings.notif.dailyReturn.sub"))
                        .font(.inter(normalize(12), weight: .regular))
                        .foregroundStyle(Color.rdlSolukAcik)
                        // IOS-SIGNAL — hata satırı ekranı uzatınca alt yazı tek satıra
                        // kırpılıyordu (ölçüldü, sim); kısalan konu listesi kayar, metin değil.
                        .fixedSize(horizontal: false, vertical: true)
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
                .tint(Color.rdlVurgu)
            }
            .padding(.vertical, normalizeHeight(20))
            .padding(.horizontal, normalizeWidth(16))
            .background(
                RoundedRectangle(cornerRadius: normalize(24))
                    .foregroundStyle(Color.rdlKart)
            )
        }
        .padding(.top, normalizeHeight(16))
        .padding(.horizontal, normalizeWidth(16))
    }

    private var headerView: some View {
        HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")
    }

    /// IOS-SIGNAL — DÜRÜST HATA SATIRI. Tercihler okunamadıysa anahtarlar
    /// kilitlidir (yazma yok) ve sebep burada, anahtarların hemen üstünde
    /// yazar; toast geçip gider, satır kalır. Görsel dil emsali
    /// `Notifications` liste hata dalı (üçgen + metin + `.ikincil` kurtarma).
    @ViewBuilder
    private var loadFailRow: some View {
        if !kayit.hidrasyonTamam, let yuklemeHatasi {
            VStack(alignment: .leading, spacing: normalizeHeight(8)) {
                HStack(alignment: .top, spacing: normalizeWidth(8)) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.rdlZararCH)
                    VStack(alignment: .leading, spacing: normalizeHeight(2)) {
                        Text(AppLocale.t("notif.prefs.loadFailTitle"))
                            .rdlYazi(.kartBasligi)
                            .foregroundStyle(Color.rdlMetin)
                            .fixedSize(horizontal: false, vertical: true)
                        Text(verbatim: yuklemeHatasi)
                            .rdlYazi(.satirMetni)
                            .foregroundStyle(Color.rdlSolukAcik)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                Button(AppLocale.t("common.retry")) {
                    SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
                    refreshBackendData()
                }
                .rdlTus(.ikincil)
                .buttonStyle(LFAPressStyle())
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, normalizeHeight(16))
            .padding(.horizontal, normalizeWidth(16))
            .background(
                RoundedRectangle(cornerRadius: normalize(24))
                    .foregroundStyle(Color.rdlKart)
            )
            .padding(.top, normalizeHeight(20))
            .padding(.horizontal, normalizeWidth(16))
        }
    }

    /// PK-surec-12 — İZİN PRIMER'I. Sistem diyaloğundan ÖNCE ne
    /// göndereceğimizi DÜRÜSTÇE sayar; sahte aciliyet ve "tek dokunuş"
    /// zahmetsizlik dili yoktur, çünkü sorulan şey bir kolaylık değil bir
    /// izindir. Görsel dil emsali `CurrencyPrimerSheet` (başlık dmSans bold
    /// + iki kapsül kapı + LFAPressStyle) — yeni bir dil doğmaz.
    ///
    /// CTA `brandCyan`dir, `brandGold` DEĞİL: altın yalnız KAZANILANA aittir.
    private var permissionPrimerOverlay: some View {
        ZStack {
            Color.rdlOrtu.opacity(0.55)
                .ignoresSafeArea()
                // his:[YOK]
            .onTapGesture { dismissPermissionPrimer() }

            VStack(alignment: .leading, spacing: normalizeHeight(12)) {
                Text(AppLocale.t("notifications.primer.title"))
                    .font(.inter(normalize(20), weight: .bold))
                    .foregroundStyle(Color.rdlMetin)

                Text(AppLocale.t("notifications.primer.body"))
                    .font(.inter(normalize(13), weight: .regular))
                    .foregroundStyle(Color.rdlSolukAcik)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: normalizeWidth(8)) {
                    // his:[YOK]
                    Button {
                        dismissPermissionPrimer()
                    } label: {
                        // İKİNCİ SÖZLÜK KALEMİ AÇILMADI: `common.notNow`
                        // zaten "Not now" / "Şimdi değil" diyor. Aynı cümle
                        // için ikinci anahtar, ikinci gerçektir.
                        Text(AppLocale.t("common.notNow"))
                            .font(.inter(normalize(12), weight: .black))
                            .foregroundStyle(Color.rdlMetin)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, normalizeHeight(12))
                            .background(
                                Capsule().stroke(
                                    Color.rdlMetin.opacity(0.25),
                                    lineWidth: 1)
                            )
                            .skTekSatir()
                    }
                    .buttonStyle(LFAPressStyle())

                    // A · ÖMÜRDE BİR KEZ — sistem izin diyaloğunu açan tek tuş.
                    Button {
                        SFXManager.shared.playEnhanced(.action, haptic: .medium)
                        dismissPermissionPrimer()
                        requestSystemPermissionAfterPrimer()
                    } label: {
                        Text(AppLocale.t("notifications.primer.cta"))
                            .font(.inter(normalize(12), weight: .black))
                            .foregroundStyle(Color.rdlVurguUstu)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, normalizeHeight(12))
                            .background(Capsule().fill(Color.brandCyan))
                            .skTekSatir()
                    }
                    .buttonStyle(LFAPressStyle())
                }
                .padding(.top, normalizeHeight(4))
            }
            .padding(.horizontal, normalizeWidth(16))
            .padding(.vertical, normalizeHeight(20))
            .cardStyle(cornerRadius: normalize(24), accent: .brandCyan)
            .padding(.horizontal, normalizeWidth(20))
        }
        // 15.4 · VoiceOver kaçış (iki parmak Z): arka plana dokunmanın erişilebilir ikizi
        .accessibilityAction(.escape) { dismissPermissionPrimer() }
    }

    private var masterToggleSection: some View {
        VStack(alignment: .leading) {
            Text("General")
                .font(.inter(normalize(12), weight: .regular))
                .foregroundStyle(Color.rdlMetin.opacity(0.6))
            HStack(alignment: .center) {
                VStack(alignment: .leading) {
                    Text(AppLocale.t("settings.notif.push"))
                        .font(.inter(normalize(16), weight: .bold))
                        .foregroundStyle(Color.rdlMetin)

                    Text(AppLocale.t("settings.notif.pushHint"))
                        .font(.inter(normalize(12), weight: .regular))
                        .foregroundStyle(Color.rdlSolukAcik)
                        // IOS-SIGNAL — hata satırı ekranı uzatınca alt yazı tek satıra
                        // kırpılıyordu (ölçüldü, sim); kısalan konu listesi kayar, metin değil.
                        .fixedSize(horizontal: false, vertical: true)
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
                .tint(Color.rdlVurgu)
                // IOS-SIGNAL — taze okuma yokken anahtar yazamaz; basılabilir
                // bırakmak kaydedilmeyecek bir hâli iddia etmek olurdu. Sebep:
                // yüklenirken gösterge, okuma düştüyse `loadFailRow`.
                .disabled(!kayit.hidrasyonTamam)
            }
            .padding(.vertical, normalizeHeight(20))
            .padding(.horizontal, normalizeWidth(16))
            .background(
                RoundedRectangle(cornerRadius: normalize(24))
                    .foregroundStyle(Color.rdlKart)
            )
            .opacity(kayit.hidrasyonTamam ? 1.0 : 0.5)
        }
        .padding(.top, normalizeHeight(20))
        .padding(.horizontal, normalizeWidth(16))
    }

    private var topicsHeaderView: some View {
        HStack {
            Text(AppLocale.t("settings.notif.topics"))
                .font(.inter(normalize(20), weight: .bold))
                .foregroundStyle(Color.rdlMetin)
            Spacer()
        }
        .padding(.top, normalizeHeight(32))
        .padding(.horizontal, normalizeWidth(16))
    }

    private var topicsScrollView: some View {
        ScrollView {
            VStack(spacing: 0) {
                topicRow(title: AppLocale.t("settings.notif.topic.system"), icon: "gearshape.fill", isOn: $topicSystem)
                divider
                topicRow(title: AppLocale.t("settings.notif.topic.marketplace"), icon: "bag.fill", isOn: $topicMarket)
                divider
                topicRow(title: AppLocale.t("settings.notif.topic.trade"), icon: "arrow.left.arrow.right", isOn: $topicTrade)
                divider
                // 🔴 RIZA KAPISI (§10 C·SOR). Bu satır bir TERCİH toggle'ıydı ve
                // SESSİZCE YALAN SÖYLÜYORDU: oyuncu açıyordu, `allowedTopics`e
                // yazılıyordu, ama sunucu kampanyayı KANITLI RIZA olmadan
                // göndermiyor — yani toggle açık, kanal KAPALI, kimse söylemiyor.
                //
                // Artık açmak AÇIK ONAY ister (KVKK/İYS): metin gösterilir,
                // oyuncu onaylarsa rıza KAYDI yazılır ve toggle ancak ondan
                // SONRA açılır. Kapatmak reddi ANINDA işler.
                topicRow(
                    title: AppLocale.t("settings.notif.topic.marketing"),
                    icon: "megaphone.fill",
                    isOn: Binding(
                        get: { topicMarketing && consentVM.granted },
                        set: { istenen in
                            if istenen {
                                rizaSoruluyor = true      // onay ALINMADAN açılmaz
                            } else {
                                consentVM.revoke { _ in }
                                topicMarketing = false
                            }
                        }
                    )
                )
                divider
                topicRow(title: AppLocale.t("settings.notif.topic.social"), icon: "person.2.fill", isOn: $topicSocial)
            }
            .disabled(!isBackendPushEnabled)
            .disabled(!kayit.hidrasyonTamam)
            .opacity(isBackendPushEnabled && kayit.hidrasyonTamam ? 1.0 : 0.5)
            .padding(.horizontal, normalizeWidth(16))
        }
    }

    @ViewBuilder
    private var loadingIndicator: some View {
        if notificationsPreferencesVM.isGetUserNotificationsPreferencesLoading {
            ProgressView()
                .scaleEffect(1.5)
                .tint(Color.rdlMetin)
        }
    }

    @ViewBuilder
    private func topicRow(title: String, icon: String, isOn: Binding<Bool>) -> some View {
        HStack(alignment: .center, spacing: normalizeWidth(12)) {
            // Konu ikonu — çıplak metin yerine feed dili; aktifken brand,
            // pasifken soluk (durum bir bakışta okunur).
            Image(systemName: icon)
                .font(.system(size: normalize(14), weight: .medium))
                .foregroundStyle(Color.rdlVurgu.opacity(isOn.wrappedValue ? 1 : 0.4))
                .frame(width: normalize(24))
            Text(LocalizedStringKey(title))
                .font(.inter(normalize(14), weight: .semibold))
                .foregroundStyle(Color.rdlMetin)
            Spacer()
            Toggle("", isOn: isOn)
                .labelsHidden()
                .tint(Color.rdlVurgu)
        }
        .padding(.top, normalizeHeight(16))
    }

    private var divider: some View {
        Rectangle()
            .frame(height: 0.5)
            .foregroundStyle(Color.rdlSolukAcik)
            .padding(.top, normalizeHeight(16))
    }
}

// MARK: - Logic Functions
extension NotificationsSettingsView {

    // 1. İZİN DURUMUNU YALNIZCA OKU — buradan ASLA istek çıkmaz.
    //
    // KUSUR NEYDİ: bu fonksiyonun adı `checkAndRequestPermission()`di ve
    // adının ikinci yarısını da yapıyordu — durumu okuyor, `.notDetermined`
    // görünce AYNI BLOKTA `requestAuthorization` çağırıyordu. Çağrıldığı
    // yerler ise `.onAppear` ve öne geliş tetiğiydi: yani ekran
    // AÇILIR AÇILMAZ ve uygulamaya her geri dönüşte, oyuncu hiçbir şeye
    // basmadan sistem izin diyaloğu patlıyordu.
    //
    // NEDEN ÖNEMLİ: iOS bu diyaloğu kurulum başına BİR KEZ gösterir.
    // Bağlamsız patlayan bir istek reddedilirse kanal KALICI olarak kapanır
    // ve tek dönüş yolu iOS Ayarlar'dır. Yani "sonra sorarız" diye bir şey
    // yok; ilk soru tek sorudur ve bağlamıyla birlikte sorulmalıdır.
    //
    // ÇÖZÜM: okuma ile isteme AYRILDI. İstek tek bir yerden çıkar:
    // `requestSystemPermissionAfterPrimer()` — ve oraya yalnız primer'ın
    // onay düğmesinden gidilir.
    private func refreshPermissionState() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                self.systemPermissionStatus = settings.authorizationStatus
            }
        }
    }

    /// Sistem izin diyaloğunun TEK çıkış noktası.
    ///
    /// Yalnız `permissionPrimerOverlay`in onay düğmesinden çağrılır: oyuncu
    /// master toggle'a bastı, ne gönderileceğini okudu ve "sor" dedi.
    private func requestSystemPermissionAfterPrimer() {
        UNUserNotificationCenter.current().requestAuthorization(
            options: [.alert, .sound, .badge]
        ) { granted, _ in
            DispatchQueue.main.async {
                // Durum ÇIKARIMLA değil, sistemden OKUMAYLA tazelenir:
                // `granted` yalnız bu çağrının sonucudur; kaydın kendisi
                // UNUserNotificationCenter'dadır ve tek gerçek odur.
                self.refreshPermissionState()

                if granted {
                    // İzin verildiyse APNS kaydı (AppDelegate'de yoksa)
                    UIApplication.shared.registerForRemoteNotifications()
                    self.isBackendPushEnabled = true
                    // Opt-in başarı chime'ı — izin VAR + ON geçişi (AYNEN).
                    SFXManager.shared.playEnhanced(.success, haptic: .successPop)
                }
                // Reddedildiyse hiçbir şey İDDİA EDİLMEZ: toggle kapalı
                // kalır (zaten kapatılmıştı) ve oyuncu Ayarlar'a
                // YOLLANMAZ — az önce kendi kararıyla hayır dedi.
            }
        }
    }

    /// Primer'ı kapatır. "Şimdi değil" de, perdeye dokunmak da buraya düşer —
    /// tek kapanış yolu, iki farklı davranış doğmasın diye.
    private func dismissPermissionPrimer() {
        withAnimation(RDLMotion.honest(RDLMotion.state)) { showPermissionPrimer = false }
    }

    private func refreshBackendData() {
        // 🔴 OKUMA DÜŞÜŞÜ ARTIK SESSİZ DEĞİL (2026-09-15). Tercihler
        //    yüklenemezse anahtarlar VARSAYILAN konumda kalır ve ekran
        //    oyuncunun ayarı değil bir TAHMİN gösterir. Yazma yolunun
        //    2026-08-17'de aldığı üç-duyu grameri BİREBİR buraya da geldi.
        notificationsPreferencesVM.getUserNotificationsPreferences(onSuccess: {
            // IOS-SIGNAL — kilidin TEK açılış yolu: bu ekranın taze okuması.
            guard let veri = notificationsPreferencesVM.notificationsPreferences else {
                kayit.kilitle()
                return
            }
            yuklemeHatasi = nil
            ekranaCiz(kayit.sunucuOkundu(push: veri.pushEnabled, konular: veri.allowedTopics))
        }, onFailure: { message in
            // Okuma düştü → kilit kapanır, bekleyen kayıt iptal: ekran
            // sunucunun ne dediğini bilmiyor, hiçbir şey yazmaz.
            kayit.kilitle()
            saveDebounce?.cancel()
            saveDebounce = nil
            yuklemeHatasi = message
            SFXManager.shared.playEnhanced(ActionSound.error)
            HapticManager.fire(.error)
            NotificationCenter.default.post(
                name: .showInAppToast,
                object: nil,
                userInfo: [
                    "title": AppLocale.t("notif.prefs.loadFailTitle"),
                    "message": message,
                    "icon": "exclamationmark.triangle.fill",
                    "color": Color.hataMercanHex,
                ]
            )
        })
    }

    // 2. Sunucu hâlini UI'a işle — YALNIZ çizer; kilidi açan/kapatan
    // `kayit`tir. Bu doldurmanın tetiklediği `.onChange` bir şey yazamaz:
    // ekran sunucuyla aynıdır, `kayitGovdesi` nil döner.
    private func ekranaCiz(_ hal: BildirimEkranHali) {
        withAnimation {
            isBackendPushEnabled = hal.push
            topicSystem = hal.konular["SYSTEM"] ?? false
            topicMarket = hal.konular["MARKETPLACE"] ?? false
            topicTrade = hal.konular["TRADE"] ?? false
            topicMarketing = hal.konular["MARKETING"] ?? false
            topicSocial = hal.konular["SOCIAL"] ?? false
        }
    }

    /// Ekranın şu anki hâli — `kayit`a sorulan tek girdi.
    private var ekranHali: BildirimEkranHali {
        BildirimEkranHali(push: isBackendPushEnabled, konular: [
            "SYSTEM": topicSystem,
            "MARKETPLACE": topicMarket,
            "TRADE": topicTrade,
            "MARKETING": topicMarketing,
            "SOCIAL": topicSocial,
        ])
    }

    // W8 — SESSİZ KAYIT SİNYALLENİR: değişiklik 1.2s debounce ile backend'e
    // yazılır ve "Saved" satırı görünür (onDisappear bekleyeni yazar).
    // IOS-SIGNAL — kapı `kayit.kayitGovdesi`: kilit kapalıysa ya da ekran
    // sunucuyla aynıysa (açılış doldurması, aç-kapa) zamanlayıcı kurulmaz.
    private func scheduleAutosave() {
        saveDebounce?.cancel()
        saveDebounce = nil
        guard kayit.kayitGovdesi(ekran: ekranHali) != nil else { return }
        let work = DispatchWorkItem { saveSettingsToBackend() }
        saveDebounce = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2, execute: work)
    }

    // 3. Kullanıcı Master Toggle'a bastığında — İZNİN TEK KAPISI.
    //
    // KUSUR NEYDİ: burası izin durumunu tek bir `Bool` üzerinden okuyordu ve
    // `.notDetermined` ile `.denied`i AYIRAMIYORDU — ikisinde de
    // "Notifications Disabled → Ayarlar" diyordu. İzin hiç sorulmamış bir
    // oyuncu, iOS Ayarlar'da o uygulama için bildirim satırı DAHA YOKKEN
    // oraya yollanıyordu: gidip yapacak bir şey bulamıyordu.
    //
    // ÇÖZÜM: üç durum, üç farklı yol.
    private func handleBackendToggleChange(_ newValue: Bool) {
        guard newValue else {
            // Kullanıcı KAPATMAK istiyor. Her zaman kapatabilir
            // (Backend'e false gidecek).
            self.isBackendPushEnabled = false
            return
        }

        switch systemPermissionStatus {
        case .notDetermined:
            // Hiç sorulmamış → ÖNCE ne göndereceğimizi söyle. Sistem
            // diyaloğu buradan değil, primer onaylanınca çıkar. Toggle
            // sonuç belli olana kadar kapalı kalır: arayüz yalan söylemez.
            self.isBackendPushEnabled = false
            withAnimation(RDLMotion.honest(RDLMotion.reveal)) { self.showPermissionPrimer = true }

        case .denied:
            // Gerçekten reddedilmiş → Ayarlar TEK dönüş yolu ve o satır
            // artık iOS Ayarlar'da GERÇEKTEN var.
            self.isBackendPushEnabled = false
            self.showSettingsAlert = true

        default:
            // .authorized / .provisional / .ephemeral → aç.
            // İleride eklenecek bilinmeyen bir durum türetilmiş Bool'a
            // düşer ve muhafazakâr dalı seçer.
            if isSystemPermissionAuthorized {
                self.isBackendPushEnabled = true
                // Opt-in başarı chime'ı (yalnız izin VAR + ON geçişinde).
                SFXManager.shared.playEnhanced(.success, haptic: .successPop)
            } else {
                self.isBackendPushEnabled = false
                self.showSettingsAlert = true
            }
        }
    }

    // 4. Kaydetme İşlemi
    //
    // IOS-SIGNAL — gönderilen liste ekrandaki beş anahtardan KURULMAZ:
    // sunucunun listesi AYNEN ± yalnız oyuncunun değiştirdiği konular
    // (`kayitGovdesi`). Ekranda olmayan konu (SIGNAL, rızasız MARKETING,
    // bilinmeyen) sunucudaki değeriyle geri yazılır. nil = yazma YOK.
    private func saveSettingsToBackend() {
        guard let govde = kayit.kayitGovdesi(ekran: ekranHali) else { return }
        kayit.gonderildi(govde)

        // Y-08 — cihaz kimliği DEĞİL uygulama dili: region=TR + dil=EN
        // telefonda push yanlış dilde gidiyordu (DevicesViewModel ile aynı
        // kaynak — iki kayıt yolu tek dil konuşur).
        let locale = AppLocale.pushLocale()
        let timezone = TimeZone.current.identifier

        // ÖNEMLİ: pushEnabled parametresine artık UI'daki toggle değerini (backend tercihi) gönderiyoruz.
        // isSystemPermissionGranted göndermiyoruz.
        notificationsPreferencesVM.createOrUpdateNotificationsPreferences(
            pushEnabled: govde.pushEnabled,
            locale: locale,
            timezone: timezone,
            allowedTopics: govde.allowedTopics
        ) {
            // "Saved" yalnız sunucu KABUL EDİNCE görünür (eskiden istek
            // yola çıkarken yanıyordu — düşen kayıtta da "Saved" diyordu).
            withAnimation(RDLMotion.honest(RDLMotion.reveal)) { saveConfirmVisible = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                withAnimation(RDLMotion.honest(.easeIn(duration: 0.3))) { saveConfirmVisible = false }
            }
            action()
        } onFailure: { message in
            // ARAYÜZ YALAN SÖYLEMEZ: kayıt düşünce toggle'ı olduğu yerde
            // BIRAKMAK, sunucuda olmayan bir durumu iddia etmektir. Kilit
            // kapanır, sunucu gerçeği yeniden yüklenir → ekran neyse onu
            // gösterir (okuma da düşerse `loadFailRow`).
            kayit.kilitle()
            refreshBackendData()
            SFXManager.shared.playEnhanced(ActionSound.error)
            HapticManager.fire(.error)
            NotificationCenter.default.post(
                name: .showInAppToast,
                object: nil,
                userInfo: [
                    "title": AppLocale.t("notif.prefs.saveFailTitle"),
                    "message": message,
                    "icon": "exclamationmark.triangle.fill",
                    "color": Color.hataMercanHex,
                ]
            )
        }
    }
}

#Preview {
    NotificationsSettingsView()
        .environmentObject(NotificationsPreferencesViewModel())
}
