//
//  Settings.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 2.10.2025.
//

import SwiftUI

struct Settings: View {
    /// SK Ayarlar › Look sayfası (1a) — yalnız SK kabuğunda çizilir.
    @State private var gorunumSayfasi: SKEsikSayfasi?
    @EnvironmentObject private var router: MainFlowRouter
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var appInfoVM: AppInfoViewModel
    @EnvironmentObject var disclaimerVM: DisclaimerViewModel
    @AppStorage("app_language") var currentLanguage: String = "en"

    @State private var showAppVersion: Bool = false
    @State private var showPrivacyPolicy: Bool = false
    @State private var showTerms: Bool = false
    @State private var emailCopied: Bool = false
    // Audio + haptic toggles — bound to SFXManager preferences.
    @AppStorage("sfxEnabled") private var sfxEnabled: Bool = true
    @AppStorage("hapticEnabled") private var hapticEnabled: Bool = true
    @AppStorage("ambienceEnabled") private var ambienceEnabled: Bool = true
    // Görsel efekt kontrolleri Graphics & Performance paneline taşındı (push);
    // burada yalnız mevcut preset adı subtitle olarak gösterilir.
    @AppStorage(EffectsSettings.kQuality) private var fxQuality: String = EffectQuality.max.rawValue
    // UpgradeBadge kullanıcı X ile kapatınca gizlenir (audit: butonlar ölüydü).
    // ADIM-6 [19] — kalıcı sönüş dönemsel oldu: kapatma SÜRÜME damgalanır,
    // yeni sürümde banner geri gelir (sonsuza dek gömülmez).
    @AppStorage("upgradeBadgeDismissedVersion") private var upgradeBadgeDismissedVersion: String = ""
    private var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "0"
    }
    private var upgradeBadgeDismissed: Bool { upgradeBadgeDismissedVersion == appVersion }
    // Ryu Etkisi — kuşanılan doktrin Settings girişinde present olur (WR hesap
    // paneli kimliğinle karşılar). Kuşanma yoksa nötr — hiçbir ek iz yok.
    @AppStorage("identityAmbienceLine") private var wornRaw: String = ""
    private var worn: IdentitySet? { IdentitySet(rawValue: wornRaw) }

    /// X277 (TF 2017 öncesi) — sayfanın süreçteki İLK açılışı tek turda kuruluyordu: 5 ölçümde 224–251 ms
    /// kesintisiz ana thread koşusu, ikisinde Instruments Microhang satırı (250 / 251 ms;
    /// `TF-2017-kanit/X277-ayarlar/OLCUM.md`). Pay tek bir görünümde değil: itme + ağaç kuruluşu (ilk kez
    /// görülen tipler) + bütün sayfanın yerleşimi + CA commit aynı turdaydı. İçerik KADEMELİ kurulur (X256
    /// `CryptoView` emsali) ve kademeler arasında ana thread GERÇEKTEN boşa düşer (`SKBosta`):
    ///   0 zemin (atmosfer + yıldız bandı) + başlık · 1 ekranın görünen kartları (rozet · kullanıcı · Mode ·
    ///   Look · General) · 2 kıvrımın altı (Feedback · Visuals · Account · Legal · About · sürüm satırı).
    /// Ürün ölçümü (`sonra/`, 3 koşu, yük 320–780): en uzun kesintisiz koşu 113–125 ms (itme turu), kademeler
    /// 21–96 ms; Hangs tablosunda satır yok. Dinlenmiş kare aynı (TR + EN piksel karşılaştırması); yalnız ilk
    /// ≈ 0,06–0,10 sn sayfa zeminle gelir. Sayaç bir kez ilerler, geri dönmez (alt sayfadan dönüşte yeniden başlamaz).
    /// 🔒 Nöbet: tools/numbers/x277_ayarlar_perf_guard.py.
    @State private var kademe = 0
    @State private var kademeBasladi = false
    private static let sonKademe = 2
    /// Bir kademe aç, kare ekrana gidip ana thread boşa düşünce sıradakini aç.
    private func kademeIlerlet() {
        guard kademe < Self.sonKademe else { return }
        SKBosta.calistir {
            kademe += 1
            kademeIlerlet()
        }
    }

    var body: some View {
        ZStack {
            DoctrineAtmosphere(worn: worn)

            // 2026-05-02 — LFALaser scaffolding.
            VStack(spacing: 0) {
                Spacer().frame(height: normalizeHeight(RDLOlcu.altBarPayi))
                StarfieldBackdrop(
                    starCount: 36,
                    height: normalizeHeight(220),
                    accent: Color.brandCyan
                )
                // X60-550d: yerel alt-kenar maskesi söküldü — iki kenarlı alfa
                // maskesi artık `StarfieldBackdrop`un kendisinde (X60-547,
                // 24 çağrı yeri tek yerden). İkisi üst üste binince bant iki
                // kez eriyordu.
                .allowsHitTesting(false)
                Spacer()
            }
            .ignoresSafeArea(edges: .horizontal)

            settingsContent()
        }
        .listenToLiveEquity(using: userVM)
        .sheet(isPresented: $showAppVersion) {
            AppVersionSheet()
        }
        .pageTitle(AppLocale.t("page.settings"))
        // X277 — kademeli kuruluş bir kez başlar (alt sayfadan her dönüşte değil).
        .onAppear { if !kademeBasladi { kademeBasladi = true; kademeIlerlet() } }
    }
}

#Preview {
    Settings()
        .environmentObject(UserViewModel())
        .environmentObject(SignalViewModel())
        .environmentObject(AuthViewModel())
        .environmentObject(AppInfoViewModel())
        .environmentObject(RealTimeViewModel())
}

extension Settings {
    private func settingsContent() -> some View {
        VStack(spacing: 0) {

            ScrollView(showsIndicators: false) {
                // 🔴 ÇOK KATLI ÇERÇEVE ÇÖZÜLDÜ — READER TALİMATI (2026-09-15):
                //    *"top navigatörünü de ... VIP sayfasındaki gibi kayınca kaysın."*
                //    Bu sayfada şerit TEK BAŞINA donmuş değildi: üstünde birkaç kat
                //    daha vardı ve hepsi birlikte *"kocaman kalın bir çerçeve"*
                //    yapıyordu. Katların TAMAMI içeriğin başına indi — sıra, geometri
                //    ve davranış aynı; yalnız artık kımıldıyorlar (VIP'te olduğu gibi).
                HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")

                if kademe >= 1 {   // X277 kademe 1 — ekranın görünen kartları
                if !upgradeBadgeDismissed {
                    UpgradeBadge(
                        onUpgrade: { router.pushPurchase(tab: .subscriptions) },
                        onClose: { withAnimation { upgradeBadgeDismissedVersion = appVersion } }
                    )
                    .padding(.top, normalizeHeight(20))
                }
            
                UserCard(imageName: authVM.user?.avatarUrl ?? "human_1", name: authVM.user?.gorunenAd ?? "—", username: authVM.user?.username ?? "—")
                .padding(.top, normalizeHeight(16))

                // ═══ MODE — Classic ↔ Satoshi's Keyboard (M1-B4) ═════════
                // Plan §0.3 (h.46): anahtar ÜÇ yerde durur ve biri burasıdır.
                // "General"ın ÜSTÜNDE, çünkü bu bir ayar değil bir KABUK
                // seçimidir: dil ya da ses gibi bir tercihin yanına koymak
                // onu kendisinden küçük gösterirdi.
                //
                // ⚠ ANAHTAR BURADA ÇİZİLMEZ. Çizim `SKKabukAnahtari`dedir —
                //   üç yerin üçü de aynı bileşeni çağırır (§0.3 rol kuralı:
                //   aynı rol, aynı görünüm, iki gramerde).
                SettingsSectionTitle(title: "sk.kabuk.baslik")

                SettingsSectionCard {
                    SKKabukAnahtari(baslikGoster: false)
                    // ⚠ BU SATIR ROL TABLOSUYLA KONUŞUR, KOMŞULARIYLA DEĞİL.
                    //   Çevresindeki Ayarlar satırları `.inter(normalize(13))`
                    //   yazıyor ve ilk yazımda ben de öyle yazdım —
                    //   `dinamik_tip_guard` mandalı 2092 → 2093'e çıkardı ve
                    //   HAKLIYDI: sabit punto bir borçtur, yeni metin o borcu
                    //   büyütemez. Üstündeki anahtar zaten §0.3'ün rol
                    //   tablosunu okuyor; bu bölüm baştan sona tek gramerdir.
                    Text(AppLocale.t("sk.kabuk.aciklama",
                                     value: "Same account, same progress — a different shell."))
                        .rdlYazi(.satirMetni)
                        .foregroundStyle(Color.rdlSoluk)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                // ═══ LOOK — yalnız SK kabuğunda (M1-C 1a) ═════════════════
                // Eşik seçicisinin AYNISI (`SKGorunumSecici`: aynı liste, aynı
                // kayıt). Classic lite'tır ve kendi sabit görünümünü giyer
                // (1b) ⇒ Classic Ayarlar'ına satır EKLENMEZ.
                // Biçim komşularınki (`.ayarlar`): aynı rol = aynı görünüm —
                // başlık aralığı ve satır bileşeni General/Visuals'la aynı.
                if SKKabukSecimi.ortak.mod == .sk {
                    SettingsSectionTitle(title: SKUyanisMetin.t("ayar.gorunum"))
                        .padding(.top, normalizeHeight(16))

                    SKGorunumSecici(sayfa: $gorunumSayfasi, bicim: .ayarlar)
                }

                SettingsSectionTitle(title: AppLocale.t("settings.section.general"), accent: worn != nil ? Color.brandCyan : nil)
                    .padding(.top, normalizeHeight(16))

                SettingsSectionCard {
                    SettingsSectionRow(title: AppLocale.t("chrome.notifications")) {
                        router.pushNotificationsSettings()
                    }
                    SettingsDivider()
                    SettingsSectionRow(
                        title: AppLocale.t("page.language"),
                        subtitle: currentLanguage == "tr" ? "Türkçe" : "English"
                    ) {
                        router.pushChooseLanguage()
                    }
                }
                }   // X277 kademe 1

                if kademe >= 2 {   // X277 kademe 2 — kıvrımın altı
                // Audio + Haptic — billionaire-app courtesy.
                // Bound to SFXManager preferences via @AppStorage.
                SettingsSectionTitle(title: AppLocale.t("settings.section.feedback"))
                    .padding(.top, normalizeHeight(16))

                SettingsSectionCard {
                    HStack {
                        Image(systemName: sfxEnabled ? "speaker.wave.2.fill" : "speaker.slash.fill")
                            .font(.system(size: normalize(14), weight: .semibold))
                            .foregroundStyle(sfxEnabled ? Color.rdlVurgu : Color.rdlMetin.opacity(0.4))
                            .frame(width: normalize(20))
                        Toggle(isOn: $sfxEnabled) {
                            Text(AppLocale.t("settings.soundEffects"))
                                .font(.inter(normalize(14), weight: .semibold))
                                .foregroundStyle(Color.rdlMetin)
                        }
                        .tint(Color.rdlVurgu)
                        // Canlı teyit — SFX açılınca kendini duyurur (feeling).
                        .onChange(of: sfxEnabled) { _, on in
                            if on { SFXManager.shared.playEnhanced(.success, haptic: .light) }
                        }
                    }
                    SettingsDivider()
                    HStack {
                        Image(systemName: hapticEnabled ? "iphone.radiowaves.left.and.right" : "iphone.slash")
                            .font(.system(size: normalize(14), weight: .semibold))
                            .foregroundStyle(hapticEnabled ? Color.rdlVurgu : Color.rdlMetin.opacity(0.4))
                            .frame(width: normalize(20))
                        Toggle(isOn: $hapticEnabled) {
                            Text(AppLocale.t("settings.haptics"))
                                .font(.inter(normalize(14), weight: .semibold))
                                .foregroundStyle(Color.rdlMetin)
                        }
                        .tint(Color.rdlVurgu)
                        // Parmakta canlı teyit — haptik açılınca hissedilir.
                        .onChange(of: hapticEnabled) { _, on in
                            if on { SFXManager.shared.haptic(.successPop) }
                        }
                    }
                    SettingsDivider()
                    HStack {
                        Image(systemName: ambienceEnabled ? "speaker.wave.3.fill" : "speaker.wave.3")
                            .font(.system(size: normalize(14), weight: .semibold))
                            .foregroundStyle(ambienceEnabled ? Color.rdlVurgu : Color.rdlMetin.opacity(0.4))
                            .frame(width: normalize(20))
                        Toggle(isOn: $ambienceEnabled) {
                            Text("Ambience")
                                .font(.inter(normalize(14), weight: .semibold))
                                .foregroundStyle(Color.rdlMetin)
                        }
                        .tint(Color.rdlVurgu)
                        .onChange(of: ambienceEnabled) { _, on in
                            AmbienceManager.shared.setEnabled(on, currentTrack: .menu)
                        }
                    }
                }

                // Görsel efektler + performans — profesyonel panele push (FPS limiti,
                // render scale, FPS sayacı, preset spec dökümleri, bireysel kanallar).
                SettingsSectionTitle(title: AppLocale.t("settings.section.visuals"))
                    .padding(.top, normalizeHeight(16))

                SettingsSectionCard {
                    SettingsSectionRow(
                        title: AppLocale.t("settings.row.graphics"),
                        subtitle: EffectQuality(rawValue: fxQuality)?.title
                            ?? (fxQuality == EffectQuality.customRaw ? "Custom" : EffectQuality.max.title)
                    ) {
                        router.pushGraphicsSettings()
                    }
                }

                SettingsSectionTitle(title: AppLocale.t("settings.section.account"))
                    .padding(.top, normalizeHeight(16))

                SettingsSectionCard {
                    // PAROLA SAĞLAYICISI YOKSA BU SATIR ÖLÜ (2026-08-12):
                    // `FirebaseAuth.swift:274-281` reauth'u
                    // `EmailAuthProvider.credential` ile kuruyor — Apple/Google
                    // ile giren ya da misafir hesapta bu daima hata verir,
                    // "sıfırlama e-postası" kaçışı da parola üretmez. İncelemeci
                    // çoğunlukla Sign in with Apple ile girer.
                    if FirebaseAuthService.shared.currentUserProviderIDs
                        .contains("password") {
                        SettingsSectionRow(title: AppLocale.t("settings.row.changePassword")) {
                            router.pushUpdatePassword()
                        }
                        SettingsDivider()
                    }

                    // APPLE 5.1.1(v) — silme seçeneği "kolay bulunur" olmalı.
                    // Tek yol Profile başlığındaki avatarın ETİKETSİZ
                    // `.onTapGesture`ıydı (`ProfileHeader.swift:23-32`); bir
                    // incelemecinin bunu bulması beklenemez. Yeni ekran/rota
                    // yok — mevcut `pushAccountInfo` kullanılıyor.
                    SettingsSectionRow(title: AppLocale.t("account.delete.title")) {
                        router.pushAccountInfo()
                    }
                }

                SettingsSectionTitle(title: AppLocale.t("settings.section.legal"))
                    .padding(.top, normalizeHeight(16))

                SettingsSectionCard {
                    // Plan §15.5 + §35.3 — first-launch disclaimer should
                    // also be reachable from Settings (Apple Guideline 3.2.2
                    // transparency). Re-presents the modal regardless of
                    // hasSeen flag.
                    SettingsSectionRow(title: AppLocale.t("settings.row.disclaimer")) {
                        disclaimerVM.presentDisclaimerAgain()
                    }
                    SettingsDivider()
                    SettingsSectionRow(title: AppLocale.t("purchase.legal.privacy")) {
                        router.pushPrivacyPolicy()
                    }
                    SettingsDivider()
                    SettingsSectionRow(title: AppLocale.t("purchase.legal.terms")) {
                        router.pushTermsOfUse()
                    }
                    SettingsDivider()
                    SettingsSectionRow(title: AppLocale.t("settings.row.openSourceLicenses")) {
                        router.pushOpenSourceLicenses()
                    }
                }

                SettingsSectionTitle(title: AppLocale.t("settings.section.about"))
                    .padding(.top, normalizeHeight(16))

                SettingsSectionCard {

                    Button {
                        UIPasteboard.general.string = "support@cryptohighway.app"
                        SFXManager.shared.playEnhanced(.select, haptic: .light)
                        emailCopied = true
                        Task {
                            try? await Task.sleep(for: .seconds(2))
                            emailCopied = false
                        }
                    } label: {
                        HStack {
                            Text(AppLocale.t("settings.contactUs"))
                                .font(.inter(normalize(14), weight: .semibold))
                                .foregroundStyle(Color.rdlMetin)

                            Spacer()

                            if emailCopied {
                                Text("Copied!")
                                    .font(.inter(normalize(13), weight: .regular))
                                    .foregroundStyle(Color.rdlMetin.opacity(0.6))
                            } else {
                                Text(verbatim: "support@cryptohighway.app")
                                    .font(.inter(normalize(13), weight: .regular))
                                    .foregroundStyle(Color.rdlMetin.opacity(0.6))
                            }
                        }
                        .contentShape(Rectangle())   // ölü alan: satırın tamamı dokunulur
                    }
                    // Plan §54 — Settings inline Contact Us button tactile.
                    .buttonStyle(LFAPressStyle())

                    SettingsDivider()
                    SettingsSectionRow(title: AppLocale.t("settings.row.checkUpdates")) {
                        // 🔴 2026-09-17 — BAĞLANTI PAKET ADIYLA KURULUYORDU VE AÇMIYORDU.
                        // Eski hâl `…/app/\(bundleId)` idi ve yorumu "post-launch it
                        // deep-links into the live listing automatically" diyordu. Bu bir
                        // VARSAYIMDI: `itms-apps://` şeması SAYISAL app id ister, paket
                        // adıyla mağaza sayfası AÇILMAZ. Düğme sessizce hiçbir şey
                        // yapmıyordu — kusurun şekli "hata" değil SESSİZLİK.
                        //
                        // Kimlik UYDURULMADI, App Store Connect'ten okundu
                        // (`npm run kapi:durum` → `id=6758083635`, 2026-09-17).
                        // Tek kullanım yeri burası; ikinci bir kopya doğarsa ikisi
                        // ayrışabilir, bu yüzden sabit ADIYLA ve gerekçesiyle duruyor.
                        let appStoreId = "6758083635"
                        if let url = URL(string: "itms-apps://itunes.apple.com/app/id\(appStoreId)") {
                            UIApplication.shared.open(url)
                        }
                    }
                }

                // Görsel tur 2026-08 — sürüm/telif satırı safeAreaInset'ten
                // (arka plansız sabit şerit: scroll içeriği altından geçip
                // metin-üstü-metin çakışması yapıyordu) içeriğin SONUNA taşındı.
                HStack {
                    Text("Version") + Text(verbatim: " \(appInfoVM.localVersionDisplay)")
                    Text(AppLocale.t("legal.rightsReserved"))
                }
                .font(.inter(normalize(12), weight: .regular))
                .foregroundStyle(Color.rdlMetin.opacity(0.6))
                .frame(maxWidth: .infinity)
                .padding(.top, normalizeHeight(24))
                .padding(.bottom, normalizeHeight(12))
                }   // X277 kademe 2
            }
            // X258: üst 20 pt İÇERİĞİN payı (`contentMargins`), kabın değil. `.padding(.top)`
            // ScrollView'u güvenli alanın kenarından ayırıyordu: SK'de üst çubuk içerikle kayıp
            // gidince yerinde ≈160 pt boş koyu bant kalıyordu (TF 2017 EN-TURU S-1, kare
            // `X258-kare/once/en-pro-settings-orta.png`). İlk görünüş aynı: içerik yine 20 pt aşağıda başlar.
            .contentMargins(.top, normalizeHeight(20), for: .scrollContent)
        }
        .padding(.horizontal, normalizeWidth(20))
    }

    struct SettingsSectionCard<Content: View>: View {
        @ViewBuilder var content: () -> Content

        var body: some View {
            VStack(spacing: normalizeHeight(16)) {
                content()
            }
            .padding(.vertical, normalizeHeight(20))
            .padding(.horizontal, normalizeWidth(20))
            .background(
                RoundedRectangle(cornerRadius: normalize(24))
                    .foregroundStyle(Color.rdlKart)
            )
        }
    }

    struct SettingsSectionRow: View {
        var title: String
        var subtitle: String? = nil
        var action: () -> Void = {}

        var body: some View {
            Button(action: {
                hapticFeedback()
                action()
            }) {
                HStack {
                    Text(LocalizedStringKey(title))
                        .font(.inter(normalize(14), weight: .semibold))
                        .foregroundStyle(Color.rdlMetin)

                    Spacer()

                    if let subtitle {
                        Text(subtitle)
                            .font(.inter(normalize(13), weight: .regular))
                            .foregroundStyle(Color.rdlMetin.opacity(0.6))
                    }

                    Image("CaretRight")
                        .resizable()
                        .frame(
                            width: normalizeWidth(12),
                            height: normalizeWidth(12)
                        )
                        .foregroundStyle(Color.rdlMetin.opacity(0.6))

                }
                .contentShape(Rectangle())   // ölü alan: satırın tamamı dokunulur
            }
            // Plan §54 — Settings row tactile feedback (component-level).
            // Tüm Account / Notifications / Legal rows tek edit ile upgrade.
            .buttonStyle(LFAPressStyle())
        }
    }

    struct SettingsDivider: View {
        var body: some View {
            Rectangle()
                .frame(height: 1)
                .foregroundStyle(Color.rdlMetin.opacity(0.05))
        }
    }
}
