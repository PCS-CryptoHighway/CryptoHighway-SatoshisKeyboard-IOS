//
//  AccountInfo.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 1.10.2025.
//

import FirebaseAuth
import SwiftUI

struct AccountInfo: View {
    @EnvironmentObject private var router: MainFlowRouter
    @EnvironmentObject var userVM: UserViewModel
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var avatarVM: AvatarViewModel
    @EnvironmentObject var disclaimerVM: DisclaimerViewModel

    // [85]/[109] — doğrulama satırının kendi durumu. Leaf: yalnız bu satır
    // yeniden çizilir, ekranın kalanı etkilenmez.
    @State private var dogrulamaGonderiliyor = false
    @State private var dogrulamaGonderildi = false
    @State private var dogrulamaHatasi: String?
    /// Ekranda mı (onAppear/onDisappear). `\.scenePhase` bu UIKit-yaşam-döngülü
    /// uygulamada hep `.background` döner (Blok 527 ölçümü) → öne geliş bildirimden.
    @State private var gorunur = false

    // MARK: - TEK SUNUM YUVASI (PK-teknik-04)
    //
    // KUSUR: bu ekranın modifier zincirinde ALTI ayrı sheet sunumu asılıydı —
    // `$showAccountSwitch` · `$showLinkSheet` · `$showClaimSheet` ·
    // `$showDeleteAccountSheet` · `$showUpdateAvatar` ve zincirin dibinde satır
    // içi `Binding` ile sunulan OAuth reauth sheet'i (altıncısı, envanterde bile
    // yoktu). SwiftUI'da aynı güncelleme turunda iki sunum istenirse İKİNCİSİ
    // SESSİZCE DÜŞER; hata yok, log yok, ekran hiç oluşmaz. Dosyanın kendi
    // notları bunu zaten itiraf ediyordu: `asyncAfter(0.35)` (SwitchAccountSheet
    // → delete/link) ve `asyncAfter(0.3)` (Error alert → retry) yamaları vardı.
    // Düşen sunumun bedeli iki yerde PARA/RED: `deleteAccount` dalı Apple
    // 5.1.1(v) (in-app hesap silme ZORUNLU, ekran oluşmazsa RET), `link` dalı
    // misafir→kalıcı dönüşümün TEK kapısı (prod: 0/14).
    //
    // ÇÖZÜM: yuva TEK. Aynı anda iki sunum artık TEMSİL EDİLEMEZ — gecikmeler
    // bir kuralı değil yalnız geçiş animasyonunu koruyor. Kaçan dal enum'a
    // eklenmeden yazılamaz; zincir sessizce yeniden doğamaz.
    private enum AccountSheet: String, Identifiable {
        case accountSwitch, link, claim, deleteAccount, updateAvatar, oauthReauth
        // [52] — isim rengi (500 Gold). TEK YUVA kuralı gereği kendi
        // `.sheet`ini AÇMAZ; bu enuma katılır.
        case nameColor
        var id: String { rawValue }
    }

    /// Yerel (kullanıcı dokunuşuyla açılan) dallar. `oauthReauth` BURADA
    /// TUTULMAZ — kaynağı `userVM`dir, aşağıdaki `sheetYuvasi` onu türetir.
    /// 🔴 SİLİNECEK OLANIN SAYIMI — PK-guvenlik-12.
    ///
    /// Onay metni "geri alınamaz" diyordu ve NE'nin geri alınamayacağını
    /// söylemiyordu. Oyuncu, hiç görmediği şeyleri kaybetmeye onay veriyordu.
    ///
    /// ⚠ DOLU ALAN, DOĞRU DEĞER DEMEK DEĞİLDİR
    /// ([[feedback_dolu_alan_dogru_deger_degil]]): envanter HENÜZ ÇEKİLMEDİYSE
    /// `userItems` BOŞTUR ve "0 eşya" yazmak bir YALAN olurdu — üstelik
    /// oyuncuyu silmeye CESARETLENDİREN bir yalan. Bu yüzden sayım
    /// YOKLUĞUNDA SATIR HİÇ BASILMAZ; boş dize döner ve onay metni eski
    /// hâlinde kalır. "Bilmiyorum" ile "sıfır" aynı şey değildir.
    private var kaybolacakSatiri: String {
        let esyalar = userVM.userItems.filter { $0.itemCode != "GOLD" }
        // Gold TEK kaynaktan (K3): `userItems` ilk sayfası GOLD'u taşımayabilir.
        let gold = userVM.goldBakiyesi
        // Envanter hiç gelmediyse SUS.
        if userVM.userItems.isEmpty { return "" }
        var parcalar: [String] = []
        if let g = gold, g > 0 {
            parcalar.append(AppLocale.t("account.delete.loss.gold") + " " + TrueScale.exact(g, dil: AppLocale.paraDili))
        }
        if !esyalar.isEmpty {
            parcalar.append(AppLocale.t("account.delete.loss.items") + " \(esyalar.count)")
        }
        if parcalar.isEmpty { return "" }
        return "\n\n" + AppLocale.t("account.delete.loss.title") + "\n· "
            + parcalar.joined(separator: "\n· ")
    }

    @ObservedObject private var cosmeticVM = CosmeticViewModel.shared
    @State private var aktifSheet: AccountSheet?
    @State private var selectedAvatarUrl: String = ""
    @State private var reauthPassword: String = ""
    // MİSAFİR S7 — bağlama girişi + misafir kimliği. Kaynak Firebase oturumu:
    // backend user modeli isGuest taşımıyor ve taşısa da bayat olabilirdi.
    private var isGuestSession: Bool { Auth.auth().currentUser?.isAnonymous == true }
    // MİSAFİR S8 — töreni erteleyen/kaçıran oyuncu için KALICI giriş.
    // Nadir-yayınlı throttled singleton; AccountInfo push ekranı (MainTabView
    // kökü değil) — observation güvenli. Flag kapalıyken enabled:false →
    // giriş görünmez (dark-launch sıfır iz).
    @ObservedObject private var claimVM = IdentityClaimViewModel.shared

    var body: some View {
        ZStack {
            DoctrineAtmosphere(worn: IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""))

            VStack(spacing: 0) {
                HeaderView(avatarUrl: authVM.user?.avatarUrl ?? "")

                VStack {
                    HStack {
                        EditAvatar {
                            aktifSheet = .updateAvatar
                        }
                        Text(authVM.user?.username ?? "—")
                            .font(.inter(normalize(16), weight: .bold))
                            .foregroundStyle(Color.rdlMetin)
                        // S8 kalıcı giriş: isimsizse "ismini talep et", isimliyse
                        // bedelli değiştirme — ikisi de AYNI sheet, karar sunucuda.
                        if claimVM.state?.enabled == true,
                           claimVM.isCeremonyReady || claimVM.isRenameEntryVisible {
                            // A · SONUÇLU — kimlik talebi töreninin kapısı.
                            Button {
                                SFXManager.shared.playEnhanced(.action, haptic: .medium)
                                aktifSheet = .claim
                            } label: {
                                Image(systemName: claimVM.isCeremonyReady ? "seal" : "pencil")
                                    .font(.system(size: normalize(13), weight: .semibold))
                                    .foregroundStyle(Color.brandCyan.opacity(0.8))
                            }
                        }
                        Spacer()
                    }
                    .frame(maxWidth: .infinity)

                    if isGuestSession {
                        // Misafirde e-posta YOK — satır yalan söylemesin; yerine
                        // bağlama çağrısı: ilerlemenin kalıcılaşacağı tek kapı.
                        // A · KİMLİK — hesap bağlama.
                        Button {
                            SFXManager.shared.playEnhanced(.login, haptic: .medium)
                            aktifSheet = .link
                        } label: {
                            HStack(spacing: normalizeWidth(8)) {
                                Image(systemName: "link.badge.plus")
                                    .font(.system(size: normalize(14), weight: .semibold))
                                    .foregroundStyle(Color.brandCyan)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(LocalizedStringKey("guest.link.rowTitle"))
                                        .font(.inter(normalize(13), weight: .bold))
                                        .foregroundStyle(Color.rdlMetin)
                                    Text(LocalizedStringKey("guest.link.rowBody"))
                                        .font(.inter(normalize(11), weight: .regular))
                                        .foregroundStyle(Color.rdlSoluk)
                                        .multilineTextAlignment(.leading)
                                }
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.system(size: normalize(11), weight: .semibold))
                                    .foregroundStyle(Color.rdlSolukIkincil)
                            }
                            .padding(normalize(8))
                            .background(
                                RoundedRectangle(cornerRadius: normalize(8))
                                    .fill(Color.brandCyan.opacity(0.08))
                            )
                        }
                        .padding(.top, normalizeHeight(8))
                    } else {
                        EditItem(
                            title: "account.registration.title",
                            info: authVM.user?.email ?? ""
                        )
                        .padding(.top, normalizeHeight(8))

                        // 🔴 DOĞRULAMA DURUMU GÖRÜNÜR OLDU (envanter [85]/[109]).
                        //
                        // E-posta bugüne dek DURUMSUZ basılıyordu. Oysa
                        // `isVerified` gerçek bir kapı: `account-link.guard.ts`
                        // doğrulanmamış bağlı hesabı reddediyor. Yani oyuncu
                        // bazı şeylerin neden çalışmadığını göremiyordu ve
                        // düzeltmenin yolu hiçbir yüzeyde yoktu —
                        // `sendEmailVerification` deposunda ÇAĞIRANI OLMAYAN
                        // bir fonksiyon olarak duruyordu.
                        //
                        // Kaynak BACKEND'in `isVerified`i: haklar ona bağlı.
                        // Firebase'in yerel `isEmailVerified`i tek başına
                        // yeterli olsaydı sunucu farklı düşünürken ekran
                        // "doğrulandı" diyebilirdi.
                        if authVM.user?.isVerified == false {
                            dogrulamaSatiri
                                .padding(.top, normalizeHeight(8))
                        }
                    }
                }
                .padding(.horizontal, normalizeWidth(8))
                .padding(.vertical, normalizeHeight(8))
                .background(
                    RoundedRectangle(cornerRadius: normalize(16))
                        .foregroundStyle(Color.rdlKart)
                )
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(20))

                // Plan §15.5 + §35.3 — Apple compliance: surface the
                // first-launch disclaimer so users (and reviewers) can
                // re-read the virtual-only / Quantum Forge / auto-renewal
                // disclosure at any time, not just on first launch.
                // [52] — İSİM RENGİ (Gold sink). Satır yalnız katalog
                // yüklenince çizilir: fiyatı bilmeden "satın al" demek,
                // sunucunun söylemediği bir şeyi söylemek olurdu.
                if cosmeticVM.catalog != nil {
                    Button {
                        hapticFeedback()
                        aktifSheet = .nameColor
                    } label: {
                        HStack(spacing: normalizeWidth(12)) {
                            Image(systemName: "paintpalette.fill")
                                .font(.system(size: normalize(14), weight: .semibold))
                                .foregroundStyle(Color.brandAmber)
                                .frame(width: normalizeWidth(28))

                            VStack(alignment: .leading, spacing: 2) {
                                Text(LocalizedStringKey("namecolor.row.title"))
                                    .font(.inter(normalize(14), weight: .bold))
                                    .foregroundStyle(Color.rdlMetin)
                                Text(LocalizedStringKey("namecolor.row.body"))
                                    .font(.inter(normalize(11), weight: .medium))
                                    .foregroundStyle(Color.rdlSoluk)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.system(size: normalize(11), weight: .bold))
                                .foregroundStyle(Color.rdlSolukIkincil)
                        }
                        // X310 · G24 — kart kalıbı: altındaki «Yasal Uyarı» / «Çıkış yap» ile
                        // aynı iç pay, zemin ve dış pay (simge ve ok ekran kenarına yapışıktı).
                        .padding(normalizeWidth(12))
                        .background(
                            RoundedRectangle(cornerRadius: normalize(8))
                                .foregroundStyle(Color.rdlGirdi)
                        )
                        .contentShape(Rectangle())   // ölü alan: satırın tamamı dokunulur
                    }
                    .buttonStyle(LFAPressStyle())
                    .padding(.horizontal, normalizeWidth(16))
                    .padding(.top, normalizeHeight(12))
                }

                // F11.7 (2026-09-04) — KOLTUK PAYLAŞIMI. Uygulama içi ön kayıt
                // formu BİLEREK yok (SKILL: harcama — PREREG rezervi 10.000
                // dolmadan anlamsız (bugün 18), misafir duvarının OTP
                // dönüşümünü yer, e-posta sonrası devam hattı yok). Kurulum
                // getiren istemci bu paylaşım bağlantısıdır: web formu →
                // doğrulama maili → arkadaş aynı e-postayla kayıt olunca
                // PREREG koltuk (`checkAndGrantFirstNUsersReward`). Kaynak
                // `?ref=share-ios` sunucuda HAM saklanır (raporda referral).
                ShareLink(
                    item: URL(string: "https://cryptohighway.app/?ref=share-ios")!,
                    subject: Text(AppLocale.t("account.seatShare.title")),
                    message: Text(AppLocale.t("account.seatShare.message"))
                ) {
                    HStack(spacing: normalizeWidth(12)) {
                        Image(systemName: "person.badge.plus")
                            .font(.system(size: normalize(14), weight: .semibold))
                            .foregroundStyle(Color.brandAmber)
                            .frame(width: normalizeWidth(28))

                        VStack(alignment: .leading, spacing: 2) {
                            Text(AppLocale.t("account.seatShare.title"))
                                .font(.inter(normalize(14), weight: .bold))
                                .foregroundStyle(Color.rdlMetin)
                            Text(AppLocale.t("account.seatShare.body"))
                                .font(.inter(normalize(11), weight: .medium))
                                .foregroundStyle(Color.rdlSoluk)
                        }
                        Spacer()
                        Image(systemName: "square.and.arrow.up")
                            .font(.system(size: normalize(11), weight: .bold))
                            .foregroundStyle(Color.rdlSolukIkincil)
                    }
                    // X310 · G24 — aynı kart kalıbı (İsim Rengi · Yasal Uyarı · Çıkış yap).
                    .padding(normalizeWidth(12))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(8))
                            .foregroundStyle(Color.rdlGirdi)
                    )
                }
                .buttonStyle(LFAPressStyle())
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(12))
                .simultaneousGesture(
                    TapGesture().onEnded {
                        SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
                        FunnelTelemetry.shared.emit(.seatShareTap, props: ["source": "account_info"])
                    }
                )

                // B · KÖPRÜ — hukuki metni yeniden açar.
                Button {
                    SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
                    disclaimerVM.presentDisclaimerAgain()
                } label: {
                    HStack(spacing: normalizeWidth(12)) {
                        Image(systemName: "doc.text.fill")
                            .font(.system(size: normalize(14), weight: .semibold))
                            .foregroundStyle(Color.brandCyan)
                            .frame(width: normalizeWidth(28))

                        VStack(alignment: .leading, spacing: 2) {
                            Text("Disclaimer")
                                .font(.inter(normalize(14), weight: .bold))
                                .foregroundStyle(Color.rdlMetin)
                            Text(AppLocale.t("account.info.virtualOnly"))
                                .font(.inter(normalize(11), weight: .regular))
                                .foregroundStyle(Color.rdlSoluk)
                                .lineLimit(2)
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)
                        }

                        Spacer()

                        Image(systemName: "chevron.right")
                            .font(.system(size: normalize(12), weight: .semibold))
                            .foregroundStyle(Color.rdlSolukIkincil)
                    }
                    .padding(normalizeWidth(12))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(8))
                            .foregroundStyle(Color.rdlGirdi)
                    )
                }
                .buttonStyle(LFAPressStyle())
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(12))

                // Apple Guideline 5.1.1(v) — in-app account deletion
                // ZORUNLU (account create eden app). SwitchAccountSheet
                // hem Logout hem Delete Account içeriyor; bu satır
                // entry-point yokluğunu kapatır (kritik launch blocker).
                // B · KÖPRÜ — hesap değiştirme sayfası.
                Button {
                    SFXManager.shared.playEnhanced(.select, haptic: .selectionChange)
                    aktifSheet = .accountSwitch
                } label: {
                    HStack(spacing: normalizeWidth(12)) {
                        Image(systemName: "rectangle.portrait.and.arrow.right")
                            .font(.system(size: normalize(14), weight: .semibold))
                            .foregroundStyle(Color.brandRed)
                            .frame(width: normalizeWidth(28))

                        VStack(alignment: .leading, spacing: 2) {
                            Text(AppLocale.t("account.signOutDelete.title"))
                                .font(.inter(normalize(14), weight: .bold))
                                .foregroundStyle(Color.rdlMetin)
                            Text(AppLocale.t("account.signOutDelete.body"))
                                .font(.inter(normalize(11), weight: .regular))
                                .foregroundStyle(Color.rdlSoluk)
                                .lineLimit(2)
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)
                        }

                        Spacer()

                        Image(systemName: "chevron.right")
                            .font(.system(size: normalize(12), weight: .semibold))
                            .foregroundStyle(Color.rdlSolukIkincil)
                    }
                    .padding(normalizeWidth(12))
                    .background(
                        RoundedRectangle(cornerRadius: normalize(8))
                            .foregroundStyle(Color.rdlGirdi)
                    )
                }
                .buttonStyle(LFAPressStyle())
                .padding(.horizontal, normalizeWidth(16))
                .padding(.top, normalizeHeight(12))

                Spacer()
            }
        }
        .listenToLiveEquity(using: userVM)
        .onAppear {
            DispatchQueue.main.async {
                authVM.getAuthUser()
            }
        }
        // ⬇︎ ALTI SUNUM, TEK YUVA. Dalların gövdesi `sheetIcerigi(_:)`de.
        .sheet(item: sheetYuvasi) { hangi in
            sheetIcerigi(hangi)
        }
        .onAppear {
            // Kalıcı girişin görünürlüğü sunucudan; 60sn throttle — ekran
            // her açılışta ağı dövmez. Flag kapalıyken tek GET, sıfır iz.
            claimVM.fetchIfStale()
            // [52] — fiyat + palet sunucudan; satır ancak yüklenince çizilir.
            cosmeticVM.fetchIfStale()
        }
        // SHEET ↔ ALERT ÇAKIŞMASI — KAYDA GEÇTİ (PK-teknik-04 adım 2).
        // Alert'ler enum'a TAŞINMADI: SwiftUI'da alert ayrı bir sunum
        // yüzeyidir, sheet yuvasıyla aynı yarışı paylaşmaz. Zincirde üç
        // alert kaldı ve reauth dalında hangisinin kazandığı ŞANSA
        // BIRAKILMADI — iki yüzeyin koşulu BİRBİRİNİ DIŞLAR:
        //   alert  →  showReauthAlert &&  providerIDs.contains("password")
        //   sheet  →  showReauthAlert && !providerIDs.contains("password")
        // Aynı `showReauthAlert` bayrağı, tümleyen iki yordam. Parola
        // sağlayıcısı olan hesap ALERT görür, olmayan SHEET; ikisi birden
        // ASLA sunulamaz, ve hiçbir sağlayıcı ikisini birden kaçıramaz.
        // Kalan iki alert (`reauthError` · `deleteAuthUserError`) sheet
        // KAPANDIKTAN sonra doğar: her iki dal da bayrağı/yuvayı önce
        // temizler (`onCancel` · `onCredential` · DeleteItemSheet eylemi).
        // Email/password reauth alert
        .alert(AppLocale.t("auth.reauth.title"), isPresented: Binding(
            get: { userVM.showReauthAlert && userVM.reauthProviderIDs.contains("password") },
            set: { if !$0 { userVM.showReauthAlert = false } }
        )) {
            SecureField(AppLocale.t("auth.reauth.passwordPlaceholder"), text: $reauthPassword)

            // "İPTAL" YANLIŞ KELİMEYDİ (2026-08-12): bu istem yalnız backend
            // silme 204 döndükten SONRA çıkar (silme sırası bilinçli
            // backend-önce, `UserViewModel:366-371`). Yani hesap verisi
            // ZATEN GİTTİ; iptal edilecek bir şey yok. Eski dal sadece
            // bayrakları sıfırlıyordu → oyuncu, sunucuda karşılığı olmayan
            // bir oturumla oyunun içinde kalıyordu (her istek düşer, hiçbir
            // şey söylenmez). Çıkış artık ilerleten aksiyondur.
            Button(AppLocale.t("account.signOut"), role: .cancel) {
                userVM.isDeleteAuthUserLoading = false
                reauthPassword = ""
                SessionManager.shared.signOut()
            }

            Button(AppLocale.t("account.confirmDelete"), role: .destructive) {
                userVM.confirmReauthAndDelete(password: reauthPassword) {
                    SessionManager.shared.signOut()
                }
                reauthPassword = ""
            }
        } message: {
            Text(AppLocale.t("account.delete.strandedBody"))
        }
        .alert(
            "Error",
            isPresented: Binding<Bool>(
                get: { userVM.reauthError != nil },
                set: { _ in userVM.reauthError = nil }
            )
        ) {
            // 🔴 ÇIKMAZ KAPANDI (2026-08-17, alert sözleşmesi denetimi).
            //
            // Bu alert YALNIZ hesap-silme reauth'u başarısız olunca çıkar ve
            // oraya gelmenin ön koşulu backend silmenin BAŞARILI olmasıdır.
            // Yani oyuncu bu alert'i gördüğünde verisi ZATEN GİTMİŞ, oturumu
            // duruyor. Tek buton "OK" idi ve `showReauthAlert`i geri açan
            // TEK satır (`UserViewModel:433`) yalnız silme akışında koşuyor —
            // yani şifreyi yanlış yazan oyuncu istemi bir daha HİÇ göremiyor,
            // sunucuda karşılığı olmayan bir oturumda kalıyordu (her istek
            // düşer, hiçbir şey söylenmez).
            //
            // Aynı tuzak bu dosyanın 15 satır yukarısında İPTAL butonu için
            // zaten teşhis edilmişti (`:285-291`); yanlış-şifre yolu onu
            // yeniden üretiyordu. İki çıkış da oradaki dersle aynı: ya istemi
            // geri aç (yeniden dene), ya temiz çık.
            Button(AppLocale.t("auth.signin.fault.action.retry")) {
                // Sunum devri: bu alert kapanmadan ikincisini istemek SwiftUI'da
                // sessizce düşer (emsal `LongShortSheet:91-92`, aynı 0.3 sn).
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    userVM.showReauthAlert = true
                }
            }
            Button(AppLocale.t("account.signOut"), role: .cancel) {
                userVM.isDeleteAuthUserLoading = false
                SessionManager.shared.signOut()
            }
        } message: {
            Text(userVM.reauthError ?? "")
        }
        // Silme hatası (backend/Firebase) sessiz kalmasın — reauthError
        // alert'iyle aynı desen (5.1.1(v): reviewer silmeyi dener).
        .alert(
            "Error",
            isPresented: Binding<Bool>(
                get: { userVM.deleteAuthUserError != nil },
                set: { _ in userVM.deleteAuthUserError = nil }
            )
        ) {
            // İKİ HÂL, TEK CÜMLE İDİ (2026-08-17). `deleteStrandedAfterDataWipe`
            // ayrımı olmadan bu alert hem "hiçbir şey silinmedi" hem "veri
            // gitti, oturum kaldı" durumuna aynı şeyi söylüyordu — ve ikincisi
            // OK'le kapanınca oyuncu mahsur kalıyordu.
            if userVM.deleteStrandedAfterDataWipe {
                // Veri gitti: yeniden denemek YANLIŞ cevap (silinecek bir şey
                // yok). İlerleten aksiyon temiz çıkıştır.
                Button(AppLocale.t("account.signOut"), role: .cancel) {
                    userVM.isDeleteAuthUserLoading = false
                    SessionManager.shared.signOut()
                }
            } else {
                // Hesap sağlam: silme istemi yeniden açılır.
                Button(AppLocale.t("auth.signin.fault.action.retry")) {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        aktifSheet = .deleteAccount
                    }
                }
                Button(AppLocale.t("common.ok"), role: .cancel) {}
            }
        } message: {
            Text(userVM.deleteAuthUserError ?? "")
        }
        .pageTitle(AppLocale.t("page.account"))
        // Oyuncu posta uygulamasına gidip bağlantıya tıklayınca BURAYA döner.
        // Firebase claim'i değişmiş olur ama elimizdeki token hâlâ eskidir —
        // zorla tazelenmezse ekran "hâlâ doğrulanmamış" der ve az önce
        // kapattığımız yalanın yenisi doğar.
        .onAppear { gorunur = true }
        .onDisappear { gorunur = false }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            guard gorunur, authVM.user?.isVerified == false else { return }
            dogrulamaDurumunuTazele()
        }
        // #461: bağlantı dönüşü — öne gelişle AYNI tazeleme (perde kalkınca sunucudan yeniden okunur).
        .onReceive(SKBaglantiDonusu.donus) { _ in
            guard gorunur, authVM.user?.isVerified == false else { return }
            dogrulamaDurumunuTazele()
        }
    }

    // MARK: - Sunum yuvası

    /// OAuth reauth İSTENİYOR mu. Kaynak `userVM` — silme akışında bayrak
    /// ViewModel'de doğar, kullanıcı dokunuşuyla değil.
    /// Tümleyeni aşağıdaki "Security Verification" alert'idir: parola
    /// sağlayıcısı VARSA alert, YOKSA bu sheet. İkisi aynı anda ASLA.
    private var oauthReauthIsteniyor: Bool {
        userVM.showReauthAlert && !userVM.reauthProviderIDs.contains("password")
    }

    /// TEK sunum yuvası.
    ///
    /// NEDEN türetilmiş `Binding`, neden `.onChange` köprüsü değil: reauth'un
    /// kaynağı yerel `@State` değil `userVM`. Köprü kurulsaydı bayrağın
    /// doğduğu tur ile yuvanın yazıldığı tur arasında bir kare kayma olurdu —
    /// tam da bu dosyanın `asyncAfter` yamalarını doğuran sınıf hata. Yuva
    /// doğrudan okuyunca kayacak bir şey kalmıyor.
    ///
    /// ÖNCELİK: reauth her şeyi bastırır. Silme akışının kilit adımıdır;
    /// altında kalan bir sheet onu görünmez kılarsa oyuncunun verisi
    /// sunucuda silinmiş, oturumu açık kalır (bu dosyanın "stranded" dersi).
    private var sheetYuvasi: Binding<AccountSheet?> {
        Binding(
            get: { oauthReauthIsteniyor ? .oauthReauth : aktifSheet },
            set: { yeni in
                guard yeni == nil else {
                    aktifSheet = yeni
                    return
                }
                // Aşağı kaydırarak kapatma yuvaya YALNIZ `nil` olarak ulaşır;
                // SwiftUI hangi dalın kapandığını söylemez. Reauth dalında
                // `showReauthAlert` temizlenmezse `get:` bir sonraki turda
                // yine `.oauthReauth` döner ve sheet ANINDA yeniden doğar —
                // sökülen satır içi Binding'in `set:` dalının tek işi buydu,
                // AYNEN korunuyor.
                if oauthReauthIsteniyor {
                    userVM.showReauthAlert = false
                } else {
                    aktifSheet = nil
                }
            }
        )
    }

    @ViewBuilder
    private func sheetIcerigi(_ hangi: AccountSheet) -> some View {
        switch hangi {
        case .nameColor:
            NameColorSheet()
                // 🔴 ÇÖKME — PARA YOLUNDA (2026-09-10, çürütme turu buldu).
                // Sheet ortamı MİRAS ALMAZ: `Friends.swift:339` kuralı bu
                // depoda ZATEN yazılı ("ikisi de açıkça geçilir") ve aynı
                // `switch`teki `IdentityClaimSheet` (:567) ortamını AÇIKÇA
                // alıyor. `NameColorSheet` ise `@EnvironmentObject var userVM`
                // okuyor ama kimse ona vermiyordu. Eksik bir
                // `@EnvironmentObject` nil DEĞİL, ÇÖKMEDİR — ve bu ekran
                // 500 Gold harcatan ekran.
                .environmentObject(userVM)
        case .accountSwitch:
            SwitchAccountSheet(
                // Sunum bir tur ertelenir; emsal `PackRevealHost.swift`.
                // Yuva artık tek olduğu için bu gecikme bir KURALI değil
                // yalnız kapanış animasyonunu koruyor: sheet kapanmadan
                // ikincisini yazmak yeni sunumu görsel olarak yutardı.
                deleteAccount: {
                    aktifSheet = nil
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                        aktifSheet = .deleteAccount
                    }
                },
                linkAccount: {
                    aktifSheet = nil
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                        aktifSheet = .link
                    }
                }
            )
        case .link:
            LinkAccountSheet()
        case .claim:
            IdentityClaimSheet()
                .environmentObject(authVM)
                // Bkz. IdentityClaimCeremonyHost — aynı gerekçe.
                .environmentObject(router)
        case .deleteAccount:
            DeleteItemSheet(
                title: AppLocale.t("account.delete.title"),
                // 5.1.1(v) — aktif abonelikler silmeyle İPTAL OLMAZ; onay
                // metni bunu açıkça söylemek zorunda. Anahtarlar
                // Localizable.strings'e ayrıca eklenir.
                description:
                    AppLocale.t("account.delete.confirm.body")
                    + "\n\n"
                    + AppLocale.t("account.delete.confirm.subscriptionWarning")
                    // 18.9 — Apple-bağlı hesapta Apple sayfası açılacak; onay metni
                    // bunu ÖNCEDEN söyler (sürpriz istem = güvensizlik).
                    + (FirebaseAuthService.shared.currentUserProviderIDs.contains("apple.com")
                        ? "\n\n" + AppLocale.t("account.delete.confirm.appleStep") : "")
                    // 🔴 PK-guvenlik-12 — ONAY NE GİDECEĞİNİ SAYAR.
                    // Eskiden yalnız "geri alınamaz" diyordu: oyuncu, hiç
                    // GÖRMEDİĞİ şeyleri kaybetmeye onay veriyordu. Kazanım bir
                    // MÜLKİYET KANITIDIR ([[user_zorluk_gece_bekcisi]]) ve
                    // sayılmadan silinmesi sessiz kayıptır.
                    + kaybolacakSatiri,
                actionButtonName: "Apply",
                sheetHeight: 300
            ) {
                // In-flight kilidi: çift tap çift DELETE atmasın.
                guard !userVM.isDeleteAuthUserLoading else { return }
                // Yuva boşalır ki hata alert'i / reauth sheet'i AccountInfo
                // üzerinde gerçekten sunulabilsin.
                aktifSheet = nil
                // 18.9 — Apple-bağlı hesapta silme, Apple sayfasında yeniden
                // yetkilendirmeyle başlar (taze kod → grant iptali).
                userVM.deleteAuthUser(appleKodu: { try await authVM.tazeAppleYetkiKodu() }) {
                    SessionManager.shared.signOut()
                }
            }
        case .updateAvatar:
            AvatarUpdateView(
                selectedAvatarUrl: $selectedAvatarUrl,
                action: {
                    authVM.updateAuthUser(avatarUrl: selectedAvatarUrl) {
                        // Kimlik commit'i sessiz kalmasın — onay imzası (feeling).
                        SFXManager.shared.playEnhanced(.success, haptic: .successPop)
                        aktifSheet = nil
                        authVM.getAuthUser(forceRefresh: true)
                    }
                }
            )
            .environmentObject(avatarVM)
        case .oauthReauth:
            // Apple / Google reauth. `onCancel`ın `signOut()` YAN ETKİSİ
            // KORUNDU: bu istem yalnız backend silme 204 döndükten SONRA
            // çıkar — hesap verisi ZATEN GİTTİ. İptalde oturumda bırakmak
            // sunucuda karşılığı olmayan bir kullanıcı üretir (her istek
            // düşer, hiçbir şey söylenmez). Çıkış ilerleten aksiyondur.
            OAuthReauthSheet(
                providerIDs: userVM.reauthProviderIDs,
                onCancel: {
                    userVM.showReauthAlert = false
                    userVM.isDeleteAuthUserLoading = false
                    SessionManager.shared.signOut()
                },
                onCredential: { credential in
                    userVM.showReauthAlert = false
                    userVM.confirmOAuthReauthAndDelete(credential: credential) {
                        SessionManager.shared.signOut()
                    }
                },
                authVM: authVM
            )
        }
    }

    // MARK: - [85]/[109] Doğrulama satırı
    /// Alert sözleşmesi: NE OLDU · NE YAPILACAK · en az bir İLERLETEN aksiyon.
    private var dogrulamaSatiri: some View {
        VStack(alignment: .leading, spacing: normalizeHeight(8)) {
            HStack(spacing: normalizeWidth(6)) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: normalize(11), weight: .semibold))
                    .foregroundStyle(Color.brandAmber)
                Text(AppLocale.t("account.email.unverified.badge"))
                    .rdlYazi(.satir)
                    .foregroundStyle(Color.brandAmber)
            }
            // NE OLDU + NE YAPILACAK — tek cümle, vaat yok.
            Text(AppLocale.t("account.email.unverified.body"))
                .font(.inter(normalize(11), weight: .regular))
                .foregroundStyle(Color.rdlMetin.opacity(0.6))
                .fixedSize(horizontal: false, vertical: true)

            if let hata = dogrulamaHatasi {
                // Hata metni SEBEBİ söyler; "bir hata oluştu" demez.
                Text(hata)
                    .font(.inter(normalize(11), weight: .medium))
                    .foregroundStyle(Color.rdlZararCH)
                    .fixedSize(horizontal: false, vertical: true)
            } else if dogrulamaGonderildi {
                // ⚠ "Gönderildi" TESLİM KANITI DEĞİLDİR — bu deponun kayıtlı
                // dersi. Metin de öyle söylüyor: kutunu kontrol et, dön.
                Text(AppLocale.t("account.email.verification.sent"))
                    .font(.inter(normalize(11), weight: .medium))
                    .foregroundStyle(Color.brandCyan)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Button {
                hapticFeedback()
                dogrulamaBaglantisiGonder()
            } label: {
                HStack(spacing: normalizeWidth(6)) {
                    if dogrulamaGonderiliyor {
                        ProgressView().scaleEffect(0.6).tint(Color.rdlZemin)
                    }
                    Text(AppLocale.t(dogrulamaGonderildi
                                     ? "account.email.verification.resend"
                                     : "account.email.verification.send"))
                        .font(.inter(normalize(12), weight: .black))
                        .foregroundStyle(Color.rdlVurguUstu)
                        .skTekSatir()
                }
                .padding(.horizontal, normalizeWidth(12))
                .padding(.vertical, normalizeHeight(8))
                .background(Capsule().fill(Color.brandAmber))
            }
            .buttonStyle(LFAPressStyle())
            .disabled(dogrulamaGonderiliyor)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(normalize(8))
        .background(
            RoundedRectangle(cornerRadius: normalize(8))
                .fill(Color.brandAmber.opacity(0.08))
        )
    }

    private func dogrulamaBaglantisiGonder() {
        dogrulamaGonderiliyor = true
        dogrulamaHatasi = nil
        SessionManager.shared.sendEmailVerification { hata in
            DispatchQueue.main.async {
                dogrulamaGonderiliyor = false
                if let hata {
                    dogrulamaHatasi = ErrorMapper.toAppError(hata).localizedDescription   // uygulama dili (K6)
                } else {
                    dogrulamaGonderildi = true
                }
            }
        }
    }

    /// Firebase claim'ini zorla tazeler, sonra BACKEND kaydını yeniden çeker.
    /// İki adım da şart: claim tazelenmezse sunucu eski `email_verified`i
    /// okur; backend çekilmezse ekran eski `isVerified`i gösterir.
    private func dogrulamaDurumunuTazele() {
        FirebaseAuthService.shared.refreshEmailVerification { sonuc in
            DispatchQueue.main.async {
                if case .success(true) = sonuc {
                    authVM.getAuthUser(forceRefresh: true)
                }
            }
        }
    }
}

#Preview {
    AccountInfo()
        .environmentObject(UserViewModel())
        .environmentObject(AuthViewModel())
        .environmentObject(SignalViewModel())
}
