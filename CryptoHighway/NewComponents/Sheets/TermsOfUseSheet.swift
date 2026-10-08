//
//  TermsOfUseSheet.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 23.01.2026.
//
//  Plan §60.14.1 (2026-04-27) — Apple Guideline 4.5 mixed-language fix.
//  Sheet artık @AppStorage("app_language") flag'iyle EN/TR content render eder.
//  TR-only state Apple ban-blocker idi; bilingual switch ile mitigated.
//
//  ═══ 🔴 BU BELGE İKİZDİR VE AYRIŞTI (2026-08-19) ═════════════════════════
//  Yayında İKİ Kullanım Şartları var:
//    · ASC formundaki URL  → sunucu `legal.route.ts` (kanonik, locale-duyarlı)
//    · BURASI              → paywall'dan linklenen uygulama-içi kopya
//  Bu kopya 7 ay bayat kalmıştı (23.01.2026 ↔ sunucuda 09.08.2026) ve Apple'ın
//  paywall belgesinden İSTEDİĞİ iki maddeyi taşımıyordu:
//    · 17+ uygunluk beyanı
//    · Apple Standart EULA atfı + Apple'ın üçüncü-taraf lehdar olduğu
//  Ayrıca §7 "Google Play Store" diyordu — Guideline 2.3.10 (başka mobil
//  platform referansı) ve tam da reviewer'ın 3.1.2 için ZORUNLU gittiği ekran.
//  Üçü de kapatıldı; tarih sunucuyla hizalandı.
//
//  ⚠ KALICI RİSK — SÖZLEŞME BURAYA YAZILIR: bu iki belge AYRI YAŞIYOR ve
//  hiçbir kapı onları karşılaştırmıyor. `legal.route.ts` değişirse BURASI DA
//  değişmeli; yoksa aynı submission iki farklı sözleşme sunar ve reviewer
//  hangisinin bağlayıcı olduğunu sormaz, reddeder.
//  Kalıcı çözüm bu kopyayı sunucudan beslemektir (offline yedekle) — inceleme
//  açıkken yapılmadı, çünkü compliance yüzeyini aceleyle yeniden kurmak
//  düzeltmekten daha risklidir. Borç olarak YAZILIYOR, gizlenmiyor.
//

import SwiftUI

struct TermsOfUseSheet: View {
    @Environment(\.dismiss) var dismiss
    /// SK'de itilen ekran (üst cam `safeAreaInset` + kaydırmada kayar). Sabit
    /// başlık içeriği o payın altında tutuyordu; kayan cam gidince ~110 pt boş
    /// koyu bant kalıyordu (dil-rol 10-07). SK'de başlık kaydırmanın içinde.
    @Environment(\.skItilenEkran) private var skItilen
    @AppStorage("app_language") private var currentLanguage: String = "en"

    private var isTurkish: Bool { currentLanguage == "tr" }

    private var headerTitle: String {
        isTurkish ? "Kullanım Şartları ve Koşulları" : "Terms of Use"
    }

    private var lastUpdatedLabel: String {
        isTurkish ? "Son Güncelleme: 07.10.2026" : "Last Updated: 2026-10-07"   // dil-rol: canlı dil + sanal $ maddesi (Server legal LAST_UPDATED ile aynı)
    }

    private struct TermSection {
        let number: String
        let title: String
        let content: String
    }

    private var sections: [TermSection] {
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

    // MARK: - Helper View Builder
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

    private var enSections: [TermSection] {
        [
            // ═══ 🔴 SÖZLEŞMENİN TARAFI TESCİLLİ UNVANDIR (2026-08-22) ═══════
            // KUSUR: bu paragraf şirketi "PCS Yazılım Organizasyon Limited
            // Şirketi" (okunur biçim) diye anıyordu. Sunucudaki KANONİK Şartlar
            // aynı cümlede tescilli unvanı basıyor:
            //     legal.route.ts · TERMS_EN §1 → ${COMPANY_LEGAL_NAME}
            //     legal.route.ts · TERMS_TR §1 → ${COMPANY_LEGAL_NAME}
            // CANLI ÖLÇÜM (2026-08-22): api.cryptohighway.app/terms ve
            // /terms?lang=tr → büyük-harfli unvan 3 kez, okunur biçim 0 kez.
            //
            // NASIL GÖRÜNÜYORDU: paywall'dan açılan uygulama-içi Şartlar,
            // oyuncunun KABUL ETTİĞİ ve reviewer'ın ASC formundan gördüğü
            // yayımlanmış /terms metniyle SÖZLEŞMENİN TARAFI üzerinde
            // anlaşmıyordu — aynı submission iki farklı taraf adı gösteriyordu.
            //
            // NEDEN BU YÖN (ve neden Gizlilik'e DOKUNULMADI): ayrım kaza değil,
            // sunucuda ADLANDIRILMIŞ tasarım — `COMPANY_LEGAL_NAME` (tescilli)
            // ≠ `COMPANY_DISPLAY_NAME` (okunur). Bağlayıcı sözleşmenin tarafı
            // tescilli unvandır; Gizlilik'in tanıtım cümlesi okunur biçimi
            // korur ve `PrivacyPolicySheet` zaten /privacy ile ÖRTÜŞÜYOR.
            // "Hepsini büyük harfe çevir" reçetesi kusuru kapatmaz, YERİNİ
            // DEĞİŞTİRİRDİ: Gizlilik sheet'i servis edilenden ayrılırdı.
            // Yön tek yönlüdür — uygulama-içi kopya servis edilen metne uyar.
            //
            // Bu ayrışmayı bir daha sessizce yaşatmayan kapı:
            //     tools/i18n/hukuk_unvan_paritesi_guard.py
            TermSection(
                number: "1.",
                title: "INTRODUCTION AND PARTIES",
                content: "These Terms of Use (\"Terms\") govern the use of the CryptoHighway mobile app (\"App\" or \"Service\") developed and operated by PCS YAZILIM ORGANIZASYON LİMİTED ŞİRKETİ (\"Company\").\n\nBy downloading the App, creating an account, or using it, you confirm that you have read, understood, and accepted these Terms and our Privacy Policy."
            ),
            // ═══ 🔴 APPLE'IN İKİ ZORUNLU MADDESİ (2026-08-19) ══════════════
            // Bu sheet paywall'dan linkleniyor — yani Apple 3.1.2'nin EULA
            // yükümlülüğünü karşılaması gereken belge BU. Ama iki madde
            // YOKTU ve ikisi de yayındaki /terms belgesinde VARDI:
            //   · 17+ uygunluk beyanı
            //   · Apple Standart EULA atfı + Apple'ın üçüncü-taraf lehdar
            //     olduğu (özel EULA kullanılıyorsa asgari şart)
            // Reviewer paywall'dan bu belgeyi, ASC formundan ise 15 bölümlük
            // BAŞKA bir belgeyi görüyordu. Aynı submission iki farklı sözleşme
            // sunduğunda reviewer hangisinin bağlayıcı olduğunu sormaz.
            TermSection(
                number: "2.",
                title: "ELIGIBILITY (17+)",
                content: "The App is rated 17+ because of its virtual-money trading and gambling-themed content. You must be at least 17 years old to use the App. By using the App you represent that you are 17 or older and legally permitted to enter into these Terms. If you use the App in a jurisdiction where such use is restricted, you are responsible for compliance with applicable local laws."
            ),
            TermSection(
                number: "3.",
                title: "LICENSE AND APPLE STANDARD EULA",
                content: "The Company grants you a limited, non-exclusive, non-transferable, revocable licence to use the App on Apple-branded devices you own or control, as permitted by the App Store Terms of Service.\n\nExcept where these Terms state otherwise, Apple's Standard End User Licence Agreement applies:\nhttps://www.apple.com/legal/internet-services/itunes/dev/stdeula/\n\nApple is not a party to these Terms and is not responsible for the App or its content. Apple is a third-party beneficiary of these Terms and is entitled to enforce them against you."
            ),
            TermSection(
                number: "4.",
                title: "SERVICE DESCRIPTION AND GAME STRUCTURE",
                // ÇELİŞKİ DÜZELTİLDİ (2026-08-12): bu cümle P1X'in de satın
                // alınabildiğini söylüyordu. Mağaza tam tersini yazıyor
                // ("P1X is earned in play — never sold", `PurchaseScreen:1701`
                // ve `currency.rule.strip`), ve KOD mağazadan yana:
                // `tier-grant.config.ts` her tier'da `p1x: '0'`,
                // `topup.seed.json` yalnız GOLD. Yani yanlış olan Terms'ti —
                // aynı akışta iki karşıt gerçek (Apple 2.3.1).
                content: "CryptoHighway is a mobile strategy game with various mini-games and activities. Players progress by making strategic decisions in a virtual environment.\n\nThe app uses two virtual units: Gold and virtual dollars (virtual $). Gold can be earned in play or acquired through in-app purchases. Virtual $ is never sold and is received only free of charge: a one-time starter amount when you connect your account with Apple or Google, rewards for playing, and rewarded ads where offered. These units are used for in-game mechanics and to spend on in-game items."
            ),
            TermSection(
                number: "5.",
                title: "VIRTUAL ASSETS, VIRTUAL CURRENCY AND OWNERSHIP",
                content: """
                A. No Real-World Monetary Value
                All virtual dollars (virtual $), Gold and wallet balances inside the app are entirely fictional, in-game virtual values. These units have NO monetary equivalent or validity in the real world. Virtual $ is never sold and is not included in any purchase or subscription; you receive it only free of charge: a one-time starter amount when you connect your account with Apple or Google, rewards for playing, and rewarded ads where offered.

                B. Crypto Market Data Display
                Some sections of the app may display market data for Bitcoin (BTC) or other cryptocurrencies fetched from public APIs (e.g. Binance). This data is live context for in-game play with virtual money. The user acknowledges that this display does not give them ownership of any real Bitcoin or cryptocurrency, that the Company holds no real cryptocurrency on the user's behalf, and that no real trading occurs inside the app.

                C. No Cash-Out
                None of the Virtual Currency or Virtual Items earned or purchased inside the app can be converted into real money, real cryptocurrency, or any security. They cannot be transferred outside the app, refunded, or sold.

                D. License Right
                In-app purchases made by the user with real money grant the user only a limited, revocable, non-transferable license to use the relevant virtual content within the App. Ownership rights remain with the Company at all times.
                """
            ),
            TermSection(
                number: "6.",
                title: "GAME MECHANICS AND VIRTUAL ECONOMY",
                content: "This app is a fully virtual gameplay experience. In-game currencies (virtual $, Gold) and items hold no real-world value. In-game buy-and-sell mechanics are entirely part of the gameplay experience and are unrelated to real financial transactions."
            ),
            TermSection(
                number: "7.",
                title: "USER ACCOUNT AND PROHIBITED ACTIVITIES",
                content: """
                A. Account Security
                The user is solely responsible for the security of their account information and for all transactions made through their account.

                B. Prohibited Actions
                Detection of the following actions may result in permanent account closure:
                • Using app exploits, cheats, bots, or automation to gain unfair advantages.
                • Attempting to sell in-app virtual units (Gold/virtual $) to third parties for real money (Real World Trading).
                • Manipulating the system to alter game data.
                """
            ),
            TermSection(
                number: "8.",
                title: "WARRANTY DISCLAIMER AND LIABILITY LIMIT",
                content: "The app is provided \"as-is\". The Company does not warrant flawlessness regarding technical errors, server outages, or data losses (including virtual balance errors). To the extent permitted by law, the Company is not liable for any damages arising from the loss of in-game virtual assets."
            ),
            TermSection(
                number: "9.",
                title: "IN-APP PURCHASES AND REFUNDS",
                // ABONELİK ŞARTLARI (2026-08-12) — Apple 3.1.2, bu belge
                // paywall'dan linklenen EULA'dır ve abonelik hakkında TEK
                // cümle taşımıyordu (`renew|cancel|subscription` araması: 0).
                // Metin uydurulmadı: paywall şeridinin (`PurchaseScreen:200`)
                // ve ASC ürün kopyasının (`docs/asc-product-metadata.md:49`)
                // aynı cümlesi.
                content: "In-app purchases are processed by Apple through the App Store using StoreKit. Refund requests are handled by Apple and can be submitted at https://reportaproblem.apple.com. The Company does not issue direct cash refunds at its own initiative.\n\nSubscriptions are billed monthly and renew automatically unless auto-renew is turned off at least 24 hours before the end of the current period. Your account is charged for renewal within 24 hours prior to the end of the current period. You can manage or cancel a subscription at any time in Settings → Apple ID → Subscriptions; cancellation takes effect at the end of the paid period, and the remaining days stay available until then."
            ),
            TermSection(
                number: "10.",
                title: "CHANGES AND TERMINATION",
                content: "The Company reserves the right to update these Terms at any time. If the user violates these Terms, the Company may suspend or terminate the user's account, which may result in the forfeiture of any virtual items in that account. Virtual items are licensed, not owned, and have no real-world monetary value."
            ),
            TermSection(
                number: "11.",
                title: "GOVERNING JURISDICTION",
                content: "In the resolution of any disputes arising from these Terms, the laws of the Republic of Türkiye apply, and the courts and execution offices of Istanbul are competent."
            ),
            TermSection(
                number: "12.",
                title: "CONTACT",
                content: """
                For app-related support, suggestions, and complaints:

                Company: PCS YAZILIM ORGANIZASYON LİMİTED ŞİRKETİ
                Email: support@cryptohighway.app
                Address: HALKALI MERKEZ MAH. HALKALI CAD. NO:281/24 İÇ KAPI NO: 53 KÜÇÜKÇEKMECE / İSTANBUL
                """
            )
        ]
    }

    // MARK: - Turkish content (preserved verbatim)

    private var trSections: [TermSection] {
        [
            // LOCK-STEP: yukarıdaki EN §1 ile AYNI turda düzeltildi (2026-08-22).
            // Gerekçenin tamamı `enSections` §1'in üstündedir. Tek dilde
            // düzeltmek, kusuru İKİZİNDE yaşatırdı ([[feedback_ikiz_ekran]]) ve
            // TR storefront'ta oyuncu hâlâ okunur biçimi kabul etmiş olurdu —
            // oysa canlı /terms?lang=tr tescilli unvanı basıyor.
            TermSection(
                number: "1.",
                title: "GİRİŞ VE TARAFLAR",
                content: "Bu Kullanım Şartları ve Koşulları (\"Şartlar\"), PCS YAZILIM ORGANIZASYON LİMİTED ŞİRKETİ (\"Şirket\") tarafından geliştirilen ve işletilen CryptoHighway mobil uygulamasının (\"Uygulama\" veya \"Hizmet\") kullanımını düzenler.\n\nUygulamayı indirerek, hesap oluşturarak veya kullanarak; bu Şartları ve Gizlilik Politikamızı okuduğunuzu, anladığınızı ve kabul ettiğinizi beyan edersiniz."
            ),
            TermSection(
                number: "2.",
                title: "UYGUNLUK (17+)",
                content: "Uygulama, sanal parayla ticaret ve kumar temalı içeriği nedeniyle 17+ olarak derecelendirilmiştir. Uygulamayı kullanmak için en az 17 yaşında olmanız gerekir. Uygulamayı kullanarak 17 yaşından büyük olduğunuzu ve bu Şartları kabul etmeye hukuken ehil olduğunuzu beyan edersiniz. Uygulamayı, bu tür kullanımın kısıtlandığı bir ülkede kullanıyorsanız yerel mevzuata uyum sizin sorumluluğunuzdadır."
            ),
            TermSection(
                number: "3.",
                title: "LİSANS VE APPLE STANDART EULA",
                content: "Şirket size, App Store Hizmet Şartlarının izin verdiği ölçüde, sahibi olduğunuz veya kontrol ettiğiniz Apple markalı cihazlarda Uygulamayı kullanmanız için sınırlı, münhasır olmayan, devredilemez ve geri alınabilir bir lisans verir.\n\nBu Şartlarda aksi belirtilmedikçe Apple'ın Standart Son Kullanıcı Lisans Sözleşmesi geçerlidir:\nhttps://www.apple.com/legal/internet-services/itunes/dev/stdeula/\n\nApple bu Şartların tarafı değildir ve Uygulamadan ya da içeriğinden sorumlu değildir. Apple bu Şartların üçüncü-taraf lehdarıdır ve Şartları size karşı icra etme hakkına sahiptir."
            ),
            TermSection(
                number: "4.",
                title: "HİZMETİN TANIMI VE OYUN YAPISI",
                content: "CryptoHighway, çeşitli mini oyunlar ve aktiviteler içeren bir mobil strateji oyunudur. Oyuncular sanal bir ortamda stratejik kararlar alarak ilerler.\n\nUygulama içerisinde iki temel sanal birim bulunmaktadır: Gold ve sanal dolar (sanal $). Gold, oyun içi aktivitelerle kazanılabilir ya da uygulama içi satın alma yoluyla edinilebilir. Sanal $ asla satılmaz ve yalnızca ücretsiz edinilir: Apple veya Google ile hesabınızı bağladığınızda bir kerelik başlangıç tutarı, oynama ödülleri ve sunulduğu yerde ödüllü reklamlar. Bu birimler, oyun içi mekaniklerde kullanılır ve oyun içi öğeler (Itemler) satın almak için harcanır."
            ),
            TermSection(
                number: "5.",
                title: "SANAL VARLIKLAR, SANAL PARA VE MÜLKİYET",
                content: """
                A. Gerçek Parasal Değeri Yoktur
                Uygulama içindeki sanal dolar (sanal $), Gold ve cüzdan bakiyesinde gösterilen tüm birimler tamamen kurgusal, oyun içi sanal değerlerdir. Bu birimlerin gerçek dünyada bir nakdi karşılığı veya herhangi bir geçerliliği YOKTUR. Sanal $ asla satılmaz ve hiçbir satın alma veya aboneliğe dahil değildir; yalnızca ücretsiz edinilir: Apple veya Google ile hesabınızı bağladığınızda bir kerelik başlangıç tutarı, oynama ödülleri ve sunulduğu yerde ödüllü reklamlar.

                B. Kripto Piyasa Verisi Gösterimi
                Uygulamanın bazı bölümlerinde Bitcoin (BTC) veya diğer kripto para birimlerine ait kamuya açık API'lerden alınan piyasa verileri (Binance gibi) gösterilebilir. Bu veriler yalnızca sanal parayla oynanan oyun için canlı bağlamdır. Kullanıcı, bu gösterimin kendisine gerçek bir Bitcoin veya kripto para mülkiyeti kazandırmadığını, Şirket'in kullanıcı adına herhangi bir gerçek kripto para saklamadığını ve Uygulama içinde gerçek bir trade işlemi yapılmadığını kabul eder.

                C. Nakde Çevrilemez (No Cash-Out)
                Uygulama içerisinde kazanılan veya satın alınan hiçbir Sanal Para veya Sanal Eşya; gerçek paraya, gerçek kripto paraya veya herhangi bir menkul kıymete dönüştürülemez. Uygulama dışına transfer edilemez, iade edilemez ve satılamaz.

                D. Lisans Hakkı
                Kullanıcının gerçek parayla yaptığı uygulama içi satın alımlar, kullanıcıya yalnızca ilgili sanal içerikleri Uygulama dahilinde kullanması için sınırlı, geri alınabilir ve devredilemez bir lisans hakkı sağlar. Mülkiyet hakları daima Şirket'e aittir.
                """
            ),
            TermSection(
                number: "6.",
                title: "OYUN MEKANİKLERİ VE SANAL EKONOMİ",
                content: "Bu uygulama tamamen sanal bir oyun deneyimidir. Oyun içi para birimleri (sanal $, Gold) ve item'lar gerçek dünyada herhangi bir değer taşımaz. Oyun içi alım-satım mekanikleri tamamen oyun deneyiminin bir parçasıdır ve gerçek finansal işlemlerle ilişkisi yoktur."
            ),
            TermSection(
                number: "7.",
                title: "KULLANICI HESABI VE YASAKLI FAALİYETLER",
                content: """
                A. Hesap Güvenliği
                Kullanıcı, hesap bilgilerinin güvenliğinden ve hesabı üzerinden gerçekleşen tüm işlemlerden bizzat sorumludur.

                B. Yasaklı Eylemler
                Aşağıdaki eylemlerin tespiti halinde hesap kalıcı olarak kapatılabilir:
                • Uygulama açıkları, hile (cheat), bot veya otomasyon yazılımları kullanarak haksız kazanç sağlamak.
                • Uygulama içi sanal birimleri (Gold/sanal $) gerçek para karşılığında üçüncü şahıslara satmaya çalışmak (Real World Trading).
                • Sistemi manipüle ederek oyun verilerini değiştirmeye çalışmak.
                """
            ),
            TermSection(
                number: "8.",
                title: "GARANTİDEN FERAGAT VE SORUMLULUK SINIRI",
                content: "Uygulama \"olduğu gibi\" sunulmaktadır. Şirket; teknik hatalar, sunucu kesintileri veya veri kayıpları (sanal bakiye hataları dahil) konusunda kusursuzluk garantisi vermez. Hukukun izin verdiği ölçüde Şirket, oyun içi sanal varlıkların kaybından doğabilecek hiçbir zarardan sorumlu tutulamaz."
            ),
            TermSection(
                number: "9.",
                title: "UYGULAMA İÇİ SATIN ALIMLAR VE İADELER",
                content: "Uygulama içi satın alımlar, Apple tarafından App Store üzerinden StoreKit ile işlenir. İade talepleri Apple tarafından karşılanır ve https://reportaproblem.apple.com adresinden iletilebilir. Şirket, kendi inisiyatifiyle doğrudan nakit iadesi yapmaz.\n\nAbonelikler aylık faturalandırılır ve mevcut dönemin bitiminden en az 24 saat önce otomatik yenileme kapatılmadıkça kendiliğinden yenilenir. Yenileme ücreti, mevcut dönemin bitiminden önceki 24 saat içinde hesabınızdan tahsil edilir. Aboneliğinizi istediğiniz zaman Ayarlar → Apple Kimliği → Abonelikler üzerinden yönetebilir ya da iptal edebilirsiniz; iptal, ödenmiş dönemin sonunda geçerli olur ve kalan günler o ana dek kullanılabilir kalır."
            ),
            TermSection(
                number: "10.",
                title: "DEĞİŞİKLİKLER VE FESİH",
                content: "Şirket, bu şartları dilediği zaman güncelleme hakkını saklı tutar. Kullanıcının bu Şartları ihlal etmesi durumunda, Şirket kullanıcının hesabını askıya alabilir veya sonlandırabilir; bu durumda hesaptaki sanal öğeler geçerliliğini yitirebilir. Sanal öğeler lisanslıdır, mülkiyet konusu değildir ve gerçek dünyada parasal değeri yoktur."
            ),
            TermSection(
                number: "11.",
                title: "YETKİLİ MAHKEME",
                content: "Bu Şartlardan doğabilecek her türlü ihtilafın çözümünde, Türkiye Cumhuriyeti Kanunları geçerli olup, İstanbul Mahkemeleri ve İcra Daireleri yetkilidir."
            ),
            TermSection(
                number: "12.",
                title: "İLETİŞİM",
                content: """
                Uygulama ile ilgili destek, öneri ve şikayetleriniz için:

                Şirket Ünvanı: PCS YAZILIM ORGANIZASYON LİMİTED ŞİRKETİ
                E-posta: support@cryptohighway.app
                Adres: HALKALI MERKEZ MAH. HALKALI CAD. NO:281/24 İÇ KAPI NO: 53 KÜÇÜKÇEKMECE / İSTANBUL
                """
            )
        ]
    }
}

#Preview {
    TermsOfUseSheet()
}
