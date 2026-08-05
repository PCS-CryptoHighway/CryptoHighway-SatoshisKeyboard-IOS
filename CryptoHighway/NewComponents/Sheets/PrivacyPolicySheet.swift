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
    @AppStorage("app_language") private var currentLanguage: String = "en"

    private var isTurkish: Bool { currentLanguage == "tr" }

    private var headerTitle: String {
        isTurkish ? "Gizlilik Politikası" : "Privacy Policy"
    }

    private var lastUpdatedLabel: String {
        isTurkish ? "Son Güncelleme: 23.01.2026" : "Last Updated: 2026-01-23"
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
                Arrow_Header(title: "") {
                    dismiss()
                }
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: normalizeHeight(16)) {

                        // MARK: - Header Section
                        Group {
                            Text(headerTitle)
                                .font(.inter(normalize(24), weight: .bold))
                                .foregroundStyle(.colorTextDark)

                            Text(lastUpdatedLabel)
                                .font(.inter(normalize(12), weight: .regular))
                                .foregroundStyle(.colorTextMutedDark2)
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
                    .foregroundStyle(.colorTextDark)

                Text(title)
                    .font(.inter(normalize(16), weight: .bold))
                    .foregroundStyle(.colorTextDark)
            }

            Text(content)
                .font(.inter(normalize(14), weight: .regular))
                .foregroundStyle(.colorTextMutedDark2)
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
                content: "In line with our Data Safety declaration we collect:\n\nA. Personal Information\n• Name and Email Address: collected for Account Management and App Functionality.\n• User Identifiers: unique identifiers tied to your account.\n• Other Information: details you provide in your profile.\n\nB. Device or Other Identifiers\n• Device IDs: collected for App Functionality, security, and push notification delivery.\n\nC. Diagnostic Records (anonymous)\n• When sign-up or sign-in fails, the app sends a short technical record to our own servers: the step that failed, a fixed error code, the HTTP status, app and iOS version, and language.\n• This record carries NO account identifier and is not linked to you. It never contains your email address, password, name, verification code, or any server text.\n• It includes a random installation ID that is created on your device and deleted when you delete the app — it is not an advertising or device identifier.\n• Purpose: so a sign-up that fails on your phone is visible to us and can be fixed."
            ),
            PolicySection(
                number: "3.",
                title: "PURPOSE OF DATA USE",
                content: "Collected data is processed for these primary purposes:\n• App Functionality: providing core features, saving your progress, running the simulation.\n• Account Management: verifying your identity, creating your account, managing preferences.\n• Security: preventing fraud and cheating."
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
                content: "Veri Güvenliği beyanımıza uygun olarak aşağıdaki veri türlerini toplamaktayız:\n\nA. Kişisel Bilgiler\n• Ad ve E-posta Adresi: Hesap Yönetimi ve Uygulama İşlevselliği için toplanır.\n• Kullanıcı Kimlikleri: Hesabınızla ilişkilendirilen benzersiz tanımlayıcılar.\n• Diğer Bilgiler: Profiliniz için sağladığınız ek bilgiler.\n\nB. Cihaz veya Diğer Kimlikler\n• Cihaz Kimlikleri: Uygulama İşlevselliği, güvenlik ve bildirim gönderimi için toplanır.\n\nC. Tanı Kayıtları (anonim)\n• Kayıt ya da giriş başarısız olduğunda uygulama kendi sunucumuza kısa bir teknik kayıt gönderir: hangi adımın başarısız olduğu, sabit bir hata kodu, HTTP durumu, uygulama ve iOS sürümü, dil.\n• Bu kayıt HİÇBİR hesap kimliği taşımaz ve size bağlanmaz. E-posta adresinizi, şifrenizi, adınızı, doğrulama kodunuzu ya da sunucudan gelen metni asla içermez.\n• İçinde cihazınızda üretilen ve uygulamayı sildiğinizde kaybolan rastgele bir kurulum kimliği bulunur — reklam ya da cihaz kimliği değildir.\n• Amacı: telefonunuzda başarısız olan bir kaydın bizim tarafımızdan görülebilmesi ve düzeltilebilmesi."
            ),
            PolicySection(
                number: "3.",
                title: "VERİLERİN KULLANIM AMACI",
                content: "Toplanan veriler şu temel amaçlarla işlenmektedir:\n• Uygulama İşlevselliği: Oyunun temel özelliklerini sunmak, ilerlemenizi kaydetmek ve simülasyonu çalıştırmak.\n• Hesap Yönetimi: Kimliğinizi doğrulamak, hesabınızı oluşturmak ve tercihlerinizi yönetmek.\n• Güvenlik: Hile ve dolandırıcılığı önlemek."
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
