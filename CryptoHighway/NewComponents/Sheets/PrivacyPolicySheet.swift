//
//  PrivacyPolicySheet.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 23.01.2026.
//
//  Plan §60.14.1 (2026-04-27) — Apple Guideline 4.5 mixed-language fix.
//  Sheet artık @AppStorage("app_language") flag'iyle EN/TR content render eder.
//  TR-only state Apple ban-blocker idi; bilingual switch ile mitigated.
//

import SwiftUI

struct PrivacyPolicySheet: View {
    @Environment(\.dismiss) var dismiss
    /// SK'de itilen ekran (üst cam `safeAreaInset` + kaydırmada kayar). Sabit
    /// başlık içeriği o payın altında tutuyordu; kayan cam gidince ~110 pt boş
    /// koyu bant kalıyordu (dil-rol 10-07). SK'de başlık kaydırmanın içinde.
    @Environment(\.skItilenEkran) private var skItilen
    @AppStorage("app_language") private var currentLanguage: String = "en"

    private var isTurkish: Bool { currentLanguage == "tr" }

    private var headerTitle: String {
        isTurkish ? "Gizlilik Politikası" : "Privacy Policy"
    }

    private var lastUpdatedLabel: String {
        isTurkish ? "Son Güncelleme: 07.10.2026" : "Last Updated: 2026-10-07"   // dil-rol: canlı dil (Server legal LAST_UPDATED ile aynı)
    }

    private struct PolicySection {
        let number: String
        let title: String
        let content: String
    }

    private var sections: [PolicySection] {
        isTurkish ? trSections : enSections
    }

    var body: some View {
        ZStack {
            DoctrineAtmosphere()

            VStack(spacing: 0){
                if !skItilen {
                    Arrow_Header(title: "") {
                        dismiss()
                    }
                }
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: normalizeHeight(16)) {
                        if skItilen {
                            Arrow_Header(title: "") {
                                dismiss()
                            }
                        }

                        // MARK: - Header Section
                        Group {
                            Text(headerTitle)
                                .font(.inter(normalize(24), weight: .bold))
                                .foregroundStyle(Color.rdlMetin)

                            Text(lastUpdatedLabel)
                                .font(.inter(normalize(12), weight: .regular))
                                .foregroundStyle(Color.rdlSolukIkincil)
                                .padding(.bottom, normalize(8))

                            Divider()
                                .overlay(.colorTextMutedDark2.opacity(0.2))
                        }

                        // MARK: - Sections (dynamic EN/TR)
                        ForEach(sections, id: \.number) { sec in
                            termSection(number: sec.number, title: sec.title, content: sec.content)
                        }

                        // Alt boşluk (Padding bottom)
                        Spacer()
                            .frame(height: normalize(40))

                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, normalize(24))
                }

            }
            .padding(.horizontal, normalizeWidth(16))
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }

    func termSection(number: String, title: String, content: String) -> some View {
        VStack(alignment: .leading, spacing: normalize(8)) {
            HStack(alignment: .top, spacing: normalizeWidth(8)) {
                Text(number)
                    .font(.inter(normalize(16), weight: .bold))
                    .foregroundStyle(Color.rdlMetin)

                Text(title)
                    .font(.inter(normalize(16), weight: .bold))
                    .foregroundStyle(Color.rdlMetin)
            }

            Text(content)
                .font(.inter(normalize(14), weight: .regular))
                .foregroundStyle(Color.rdlSolukIkincil)
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.bottom, normalize(12))
    }

    // MARK: - English content (default storefront language)

    private var enSections: [PolicySection] {
        [
            PolicySection(
                number: "1.",
                title: "INTRODUCTION",
                content: "This Privacy Policy describes how PCS Yazılım Organizasyon Limited Şirketi (\"Company\") collects and uses data within the CryptoHighway mobile app."
            ),
            PolicySection(
                number: "2.",
                title: "DATA COLLECTED",
                content: "In line with our Data Safety declaration we collect:\n\nA. Personal Information\n• Name and Email Address: collected for Account Management and App Functionality.\n• User Identifiers: unique identifiers tied to your account.\n• Other Information: details you provide in your profile.\n\nB. Device or Other Identifiers\n• Device IDs: collected for App Functionality, security, and push notification delivery.\n\nC. Diagnostic Records (anonymous)\n• When sign-up or sign-in fails, the app sends a short technical record to our own servers: the step that failed, a fixed error code, the HTTP status, app and iOS version, and language.\n• This record carries NO account identifier and is not linked to you. It never contains your email address, password, name, verification code, or any server text.\n• It includes a random installation ID that is created on your device and deleted when you delete the app — it is not an advertising or device identifier.\n• Purpose: so a sign-up that fails on your phone is visible to us and can be fixed.\n\nD. First-Session Measurement (anonymous)\n• The app also sends short anonymous records of PROGRESS, not just failure: that the app was opened, which onboarding page was reached, that the disclaimer was shown and accepted, which tutorial step was reached, that the game screen was reached, and a summary of a focus session (its length in seconds, number of taps, highest combo).\n• It also records whether the previous session closed cleanly. If it did not, the app sends the last step it had reached and, for Objective-C exceptions, the exception class name — never the error text and never a stack trace. This is how we measure crashes without any third-party crash SDK.\n• These records carry NO account identifier, are not linked to you, and contain no email address, name, password, verification code, balance, or purchase amount. They include the same random installation ID described above.\n• Purpose: to see where new players get stuck in their first session and to fix it. This data goes only to our own servers. We use no third-party analytics, advertising, or tracking SDKs.\n\nE. Purchase records\n• Records of in-app purchases, such as which product was bought and the corresponding virtual benefit granted. In-app purchases are processed by Apple through StoreKit; we never receive or store your full payment-card details.\n\nF. Usage analytics (first-party only)\n• In-app usage events — such as which screens you view, which game features you use, session identifiers, app version, and platform — linked to your user identifier.\n• These events are sent only to our own servers and are used to understand how the game is played, balance the in-game economy, improve features, and fix problems.\n• Your usage data is never sold, shared with data brokers, or used to track you across other companies' apps or websites."
            ),
            PolicySection(
                number: "3.",
                title: "PURPOSE OF DATA USE",
                content: "Collected data is processed for these primary purposes:\n• App Functionality: providing core features, saving your progress, running the game.\n• Account Management: verifying your identity, creating your account, managing preferences.\n• Security: preventing fraud and cheating."
            ),
            PolicySection(
                number: "4.",
                title: "DATA SHARING",
                content: "Your personal data is never sold to third parties. Data may be shared only with technical infrastructure providers (e.g. Firebase, Cloud Servers) required for App Functionality."
            ),
            PolicySection(
                number: "5.",
                title: "DATA RETENTION AND DELETION",
                content: "Your data is stored for as long as you use the app. From Profile → Account Info → 'Sign out / Delete account', the 'Delete Account' option lets you request deletion of your account and associated data. Upon request your data is permanently removed from our servers."
            ),
            PolicySection(
                number: "6.",
                title: "SECURITY",
                content: "Industry-standard security measures (HTTPS/SSL encryption) are used to protect your data."
            ),
            PolicySection(
                number: "7.",
                title: "CONTACT",
                content: """
                For privacy-related questions:

                Company: PCS YAZILIM ORGANIZASYON LİMİTED ŞİRKETİ
                Email: support@cryptohighway.app
                Address: HALKALI MERKEZ MAH. HALKALI CAD. NO:281/24 İÇ KAPI NO: 53 KÜÇÜKÇEKMECE / İSTANBUL
                """
            )
        ]
    }

    // MARK: - Turkish content (preserved verbatim)

    private var trSections: [PolicySection] {
        [
            PolicySection(
                number: "1.",
                title: "GİRİŞ",
                content: "Bu Gizlilik Politikası, PCS Yazılım Organizasyon Limited Şirketi (\"Şirket\") tarafından geliştirilen CryptoHighway mobil uygulamasında verilerin nasıl toplandığını ve kullanıldığını açıklar."
            ),
            PolicySection(
                number: "2.",
                title: "TOPLANAN VERİLER",
                content: "Veri Güvenliği beyanımıza uygun olarak aşağıdaki veri türlerini toplamaktayız:\n\nA. Kişisel Bilgiler\n• Ad ve E-posta Adresi: Hesap Yönetimi ve Uygulama İşlevselliği için toplanır.\n• Kullanıcı Kimlikleri: Hesabınızla ilişkilendirilen benzersiz tanımlayıcılar.\n• Diğer Bilgiler: Profiliniz için sağladığınız ek bilgiler.\n\nB. Cihaz veya Diğer Kimlikler\n• Cihaz Kimlikleri: Uygulama İşlevselliği, güvenlik ve bildirim gönderimi için toplanır.\n\nC. Tanı Kayıtları (anonim)\n• Kayıt ya da giriş başarısız olduğunda uygulama kendi sunucumuza kısa bir teknik kayıt gönderir: hangi adımın başarısız olduğu, sabit bir hata kodu, HTTP durumu, uygulama ve iOS sürümü, dil.\n• Bu kayıt HİÇBİR hesap kimliği taşımaz ve size bağlanmaz. E-posta adresinizi, şifrenizi, adınızı, doğrulama kodunuzu ya da sunucudan gelen metni asla içermez.\n• İçinde cihazınızda üretilen ve uygulamayı sildiğinizde kaybolan rastgele bir kurulum kimliği bulunur — reklam ya da cihaz kimliği değildir.\n• Amacı: telefonunuzda başarısız olan bir kaydın bizim tarafımızdan görülebilmesi ve düzeltilebilmesi.\n\nD. İlk Oturum Ölçümü (anonim)\n• Uygulama yalnız başarısızlığı değil, İLERLEMEYİ de kısa ve anonim kayıtlarla bildirir: uygulamanın açıldığı, tanıtım akışında kaçıncı sayfaya gelindiği, yasal uyarının gösterildiği ve kabul edildiği, rehberli turun kaçıncı adımına gelindiği, oyun ekranına ulaşıldığı ve bir odak seansının özeti (kaç saniye sürdüğü, kaç dokunuş yapıldığı, en yüksek combo).\n• Ayrıca bir önceki oturumun temiz kapanıp kapanmadığı kaydedilir. Temiz kapanmadıysa uygulama, ulaşılmış son adımı ve Objective-C istisnaları için istisnanın sınıf adını gönderir — hata metnini ve yığın izini ASLA göndermez. Çöküşleri üçüncü taraf bir çöküş SDK'sı olmadan bu şekilde ölçüyoruz.\n• Bu kayıtlar HİÇBİR hesap kimliği taşımaz, size bağlanmaz; e-posta, isim, şifre, doğrulama kodu, bakiye veya satın alma tutarı içermez. İçlerinde yukarıda anlatılan aynı rastgele kurulum kimliği bulunur.\n• Amacı: yeni oyuncuların ilk oturumda nerede takıldığını görmek ve düzeltmek. Bu veri yalnız kendi sunucumuza gider. Üçüncü taraf analitik, reklam veya izleme SDK'sı kullanmıyoruz.\n\nE. Satın alma kayıtları\n• Uygulama-içi satın almaların kaydı: hangi ürünün alındığı ve karşılığında verilen sanal fayda. Uygulama-içi satın almalar Apple tarafından StoreKit üzerinden işlenir; tam ödeme kartı bilgilerinizi hiçbir zaman almayız ve saklamayız.\n\nF. Kullanım analitiği (yalnız birinci taraf)\n• Uygulama-içi kullanım olayları — hangi ekranları görüntülediğiniz, hangi oyun özelliklerini kullandığınız, oturum kimlikleri, uygulama sürümü ve platform — kullanıcı kimliğinize BAĞLI olarak.\n• Bu olaylar yalnız kendi sunucularımıza gider; oyunun nasıl oynandığını anlamak, oyun-içi ekonomiyi dengelemek, özellikleri iyileştirmek ve sorunları gidermek için kullanılır.\n• Kullanım verileriniz asla satılmaz, veri simsarlarıyla paylaşılmaz ve başka şirketlerin uygulama ya da sitelerinde sizi izlemek için kullanılmaz."
            ),
            PolicySection(
                number: "3.",
                title: "VERİLERİN KULLANIM AMACI",
                content: "Toplanan veriler şu temel amaçlarla işlenmektedir:\n• Uygulama İşlevselliği: Oyunun temel özelliklerini sunmak, ilerlemenizi kaydetmek ve oyunu çalıştırmak.\n• Hesap Yönetimi: Kimliğinizi doğrulamak, hesabınızı oluşturmak ve tercihlerinizi yönetmek.\n• Güvenlik: Hile ve dolandırıcılığı önlemek."
            ),
            PolicySection(
                number: "4.",
                title: "VERİLERİN PAYLAŞIMI",
                content: "Kişisel verileriniz kesinlikle üçüncü taraflara satılmaz. Veriler, yalnızca Uygulama İşlevselliği için gerekli olan teknik altyapı sağlayıcıları (örn. Firebase, Bulut Sunucular) ile paylaşılabilir."
            ),
            PolicySection(
                number: "5.",
                title: "VERİ SAKLAMA VE SİLME",
                content: "Verileriniz, uygulamayı kullandığınız süre boyunca saklanır. Profil → Hesap Bilgisi → 'Çıkış yap / Hesabı sil' altındaki 'Hesabı Sil' seçeneği ile hesabınızın ve ilişkili verilerin silinmesini talep edebilirsiniz. Talep üzerine verileriniz sunucularımızdan kalıcı olarak silinir."
            ),
            PolicySection(
                number: "6.",
                title: "GÜVENLİK",
                content: "Verilerinizi korumak için endüstri standardı güvenlik önlemleri (HTTPS/SSL şifreleme) kullanılmaktadır."
            ),
            PolicySection(
                number: "7.",
                title: "İLETİŞİM",
                content: """
                Gizlilik ile ilgili sorularınız için:

                Şirket Ünvanı: PCS YAZILIM ORGANIZASYON LİMİTED ŞİRKETİ
                E-posta: support@cryptohighway.app
                Adres: HALKALI MERKEZ MAH. HALKALI CAD. NO:281/24 İÇ KAPI NO: 53 KÜÇÜKÇEKMECE / İSTANBUL
                """
            )
        ]
    }
}

#Preview {
    PrivacyPolicySheet()
}
