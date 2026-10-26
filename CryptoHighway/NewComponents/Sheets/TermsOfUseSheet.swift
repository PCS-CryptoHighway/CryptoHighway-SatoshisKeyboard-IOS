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
//  ✅ KAPI VAR (Blok 480, 2026-10-26): iki gövde ayrışmıştı (12 ↔ 15 bölüm,
//  «trade işlemi», «item'lar», pazar yeri maddesi yok). Gövde Server
//  `TERMS_EN/TR` ile bayt bayt eşitlendi ve artık bir nöbet karşılaştırıyor:
//  `tools/i18n/kosullar_esitlik_480_guard.py`. Sunucudan besleme borcu
//  (offline yedekli) hâlâ açık; kapı ayrışmayı sessiz bırakmaz.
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
        isTurkish ? "Son Güncelleme: 2026-10-26" : "Last Updated: 2026-10-26"   // Server /terms lastUpdatedLabel + LAST_UPDATED (Blok 480 nöbeti)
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
            // Blok 480 (2026-10-26): Server `TERMS_EN` (legal.route.ts) ile bölüm bölüm
            // bayt bayt aynı; Apple-only (§5 Android maddesi `termsPlatformaGore`
            // kuralıyla düşük). Söz önce Server'da onaylanır, bu kopya izler.
            // Kapı: tools/i18n/kosullar_esitlik_480_guard.py
            TermSection(
                number: "1.",
                title: "ACCEPTANCE AND PARTIES",
                content: "These Terms of Use (the \"Terms\") form a binding agreement between you and PCS YAZILIM ORGANIZASYON LİMİTED ŞİRKETİ (the \"Company\", \"we\", \"us\"), the developer and operator of the CryptoHighway mobile app (the \"App\" or \"Service\"). By downloading, installing, creating an account, or otherwise using the App, you confirm that you have read, understood, and agreed to these Terms and our Privacy Policy.\n\nOn first launch, the App also presents a mandatory in-app disclaimer (in English and Turkish) which you must accept before playing. These Terms incorporate and are consistent with that disclaimer. If you do not agree, do not use the App."
            ),
            TermSection(
                number: "2.",
                title: "ELIGIBILITY (17+)",
                content: "The App is rated 17+ because of its virtual-money trading and gambling-themed content. You must be at least 17 years old to use the App. By using the App you represent that you are 17 or older and legally permitted to enter into these Terms. If you use the App in a jurisdiction where such use is restricted, you are responsible for compliance with applicable local laws."
            ),
            TermSection(
                number: "3.",
                title: "SERVICE DESCRIPTION (LIVE DATA · VIRTUAL $)",
                content: "CryptoHighway is a mobile strategy and focus game. Its heart is \"LFA\" (Laser Focus Again), a focus, patience, and skill tapping game with combos, drops, tiers, and a leaderboard. The crypto-trading theme is a wrapper around this gameplay.\n\n• Live data, virtual money. All trading mechanics inside the App are virtual. There is no real money, no real cryptocurrency, no real trades, and no deposits or withdrawals.\n• Virtual currencies and items. The App uses in-game units, virtual dollars (virtual $) and Gold, together with virtual items. Virtual $ is the primary in-game currency. It is never sold and is not included in any purchase or subscription; you receive it only free of charge: a one-time starter amount when you connect your account with Apple or Google, rewards for playing, and rewarded ads where offered. Gold is a secondary currency that can be earned through gameplay or acquired as virtual content via in-app purchase.\n• No real-world value. All virtual currencies, balances, and items are entirely fictional in-game values. They have no monetary equivalent in the real world, cannot be exchanged for real money, real cryptocurrency, or any real-world asset, and cannot be transferred outside the App.\n• Market data is for context only. Real cryptocurrency names and live price data (such as BTC, ETH, SOL) are sourced from public market data feeds (e.g. Binance) and shown only as live context for in-game play with virtual money. Displaying this data gives you no ownership of any real cryptocurrency, and the Company holds no real cryptocurrency on your behalf.\n• Player marketplace. The App includes an in-game marketplace where players may list, buy, and sell virtual items using in-game currency only. Listings, bids, and settlements happen entirely inside the App. No real money is involved on either side of a trade, nothing bought or sold there can leave the App, and no virtual item can be exchanged for real money, real cryptocurrency, or any real-world asset."
            ),
            TermSection(
                number: "4.",
                title: "VIRTUAL GOODS AND IN-APP PURCHASES",
                content: "The App offers optional in-app purchases processed by Apple through the App Store using StoreKit. All purchases grant in-game virtual benefits only. They never grant real money, real cryptocurrency, securities, or any real-world asset. Virtual goods have no real-world monetary value, are non-transferable, cannot be cashed out, and cannot be sold or exchanged outside the App.\n\nTypes of purchases:\n• Consumable virtual Gold — one-time purchases of in-game Gold (offered in several tiers) spent on in-game mechanics and items.\n• Starter Pack — a one-time, non-consumable bundle of virtual in-game content.\n• Auto-renewable subscriptions — Basic, Premium, Pro, and Ultimate tiers (see Section 5).\n\nAn in-app purchase grants only a limited, revocable, non-transferable license to access the relevant virtual content within the App. All rights in the App and its virtual content remain with the Company. We may modify, manage, or discontinue virtual items and the in-game economy as part of normal game operation, to the extent permitted by law."
            ),
            TermSection(
                number: "5.",
                title: "AUTO-RENEWABLE SUBSCRIPTIONS",
                content: "The App offers auto-renewable subscriptions (Basic, Premium, Pro, Ultimate) that grant in-game virtual content such as Gold, equipment, and items, together with ongoing passive in-game bonuses that remain active for as long as the subscription is in effect. All such content is virtual and has no real-world monetary value. The following disclosure applies:\n\n• Payment is charged to your Apple Account at confirmation of purchase.\n• The subscription automatically renews at the price and interval shown on the App Store unless auto-renew is turned off at least 24 hours before the end of the current period.\n• Your Apple Account is charged for renewal within 24 hours prior to the end of the current period, at the then-current subscription price.\n• You can manage or cancel your subscription, and turn off auto-renewal, at any time in your device's Settings → Apple Account → Subscriptions. Cancellation takes effect at the end of the current billing period.\n• Subscription benefits are virtual in-game content only and have no real-world monetary value. Virtual $ is never included in any subscription."
            ),
            TermSection(
                number: "6.",
                title: "LICENSE AND APPLE STANDARD EULA",
                content: "Subject to these Terms, the Company grants you a limited, personal, non-exclusive, non-transferable, revocable license to download and use the App on Apple-branded devices you own or control, solely for your own personal, non-commercial entertainment. You may not copy, modify, reverse-engineer, distribute, or create derivative works of the App except as permitted by applicable law.\n\nThis App is licensed, not sold, to you. In addition to these Terms, your use of the App is governed by Apple's Licensed Application End User License Agreement (Standard EULA), available at https://www.apple.com/legal/internet-services/itunes/dev/stdeula/. Where these Terms and the Apple Standard EULA both apply, these Terms supplement the Apple Standard EULA; in case of conflict regarding the items addressed by the Apple Standard EULA, the Apple Standard EULA governs. You acknowledge that Apple is not a party to these Terms and is not responsible for the App or its content, and that Apple is a third-party beneficiary of these Terms entitled to enforce them."
            ),
            TermSection(
                number: "7.",
                title: "REFUNDS",
                content: "All in-app purchases and subscriptions are processed by Apple. Refunds are handled solely by Apple in accordance with Apple's App Store refund policy. The Company does not directly process payments and does not issue separate cash refunds on its own initiative. To request a refund, use Apple's \"Report a Problem\" page at https://reportaproblem.apple.com or contact Apple Support."
            ),
            TermSection(
                number: "8.",
                title: "ACCEPTABLE USE",
                content: "You agree to use the App only for its intended entertainment and focus-training purposes, and you are responsible for the security of your account credentials and for activity through your account. You agree that you will not:\n• Use exploits, cheats, bots, scripts, or automation to gain an unfair advantage or interfere with normal gameplay;\n• Manipulate, tamper with, or attempt to alter game data, balances, or the in-game economy;\n• Attempt to buy, sell, or exchange in-game virtual currency or items (such as Gold or virtual $) for real money or real-world value with any third party (Real World Trading);\n• Reverse-engineer, decompile, or attempt to extract source code from the App, except as permitted by law;\n• Access the App through unauthorized means, disrupt our servers, or attempt to gain unauthorized access to other accounts or systems;\n• Use the App for any unlawful purpose or in violation of these Terms or applicable law."
            ),
            TermSection(
                number: "9.",
                title: "ACCOUNT SUSPENSION AND TERMINATION",
                content: "To protect the integrity of the game and its community, we may suspend, restrict, or terminate your access to the App or specific features if we reasonably determine that you have violated these Terms or engaged in conduct that harms other players or the Service. Where a violation is detected, we may suspend the account and remove or revoke access to affected in-game items.\n\nBecause all in-game items are virtual, licensed (not owned), and carry no real-world monetary value, any such suspension or removal does not entitle you to compensation. You may also stop using and delete your account at any time (see Section 10). Provisions that by their nature should survive termination — including disclaimers, limitation of liability, and governing law — will survive."
            ),
            TermSection(
                number: "10.",
                title: "ACCOUNT DELETION",
                content: "You can permanently delete your account from within the App at any time, via Profile → Account Info → \"Sign out / Delete account\" → \"Delete Account\". Account deletion triggers a full data cascade that removes your associated account and gameplay data from our active systems, subject to limited records we are required to retain for legal, accounting, security, or fraud-prevention purposes, and to backups cleared on a routine cycle. Deleting your account ends your access to the App and to any virtual currency or items associated with it, which (as virtual content with no real-world value) are not refundable or recoverable."
            ),
            TermSection(
                number: "11.",
                title: "DISCLAIMERS",
                content: "Not financial advice; not a real exchange. CryptoHighway is a game intended for entertainment and focus-training purposes only. It is not a real cryptocurrency exchange, broker, wallet, or financial service. Nothing in the App constitutes financial, investment, trading, tax, or legal advice, an offer, a solicitation, or a recommendation, and nothing in the App guarantees any real-world trading or investment outcome. Real price data shown in the App is provided \"as is\" as live context for in-game play and may be delayed, inaccurate, or interrupted.\n\n\"As is.\" To the maximum extent permitted by law, the App is provided on an \"as is\" and \"as available\" basis without warranties of any kind, whether express or implied, including implied warranties of merchantability, fitness for a particular purpose, and non-infringement. We do not warrant that the App will be uninterrupted, error-free, or secure, or that virtual balances and data will always be preserved without error."
            ),
            TermSection(
                number: "12.",
                title: "LIMITATION OF LIABILITY",
                content: "To the maximum extent permitted by applicable law, the Company and its officers, employees, and affiliates will not be liable for any indirect, incidental, special, consequential, exemplary, or punitive damages, or for any loss of data, loss of virtual currency or virtual items, loss of profits, or loss of goodwill, arising out of or relating to your use of (or inability to use) the App. Because virtual currencies and items have no real-world monetary value, you acknowledge that any loss, removal, or corruption of virtual content has no monetary value. Nothing in these Terms excludes or limits liability that cannot be excluded or limited under applicable law."
            ),
            TermSection(
                number: "13.",
                title: "GOVERNING LAW",
                content: "These Terms are governed by and construed in accordance with the laws of the Republic of Türkiye. For the resolution of disputes arising out of or relating to these Terms or the App, the courts and execution offices of Istanbul, Türkiye shall have jurisdiction, without prejudice to any mandatory consumer-protection rights you may have under the laws of your country of residence."
            ),
            TermSection(
                number: "14.",
                title: "CHANGES TO THESE TERMS",
                content: "We may update these Terms from time to time to reflect changes to the App, our practices, or legal requirements. When we make material changes, we will update the \"Last Updated\" date above and, where appropriate, provide notice within the App. Your continued use of the App after changes take effect constitutes acceptance of the revised Terms. If you do not agree to the changes, please stop using the App and delete your account."
            ),
            TermSection(
                number: "15.",
                title: "CONTACT",
                content: "For support, questions, or complaints regarding the App or these Terms:\n\nCompany: PCS YAZILIM ORGANIZASYON LİMİTED ŞİRKETİ\nEmail: support@cryptohighway.app\nWebsite: https://cryptohighway.app\nAddress: HALKALI MERKEZ MAH. HALKALI CAD. NO:281/24 İÇ KAPI NO: 53 KÜÇÜKÇEKMECE / İSTANBUL"
            )
        ]
    }

    // MARK: - Turkish content (preserved verbatim)

    private var trSections: [TermSection] {
        [
            // Blok 480 (2026-10-26): Server `TERMS_TR` (onay 121) ile bölüm bölüm
            // bayt bayt aynı; Apple-only. EN ile LOCK-STEP.
            // Kapı: tools/i18n/kosullar_esitlik_480_guard.py
            TermSection(
                number: "1.",
                title: "KABUL VE TARAFLAR",
                content: "Bu Kullanım Şartları (\"Şartlar\"), seninle PCS YAZILIM ORGANIZASYON LİMİTED ŞİRKETİ (\"Şirket\") arasında, CryptoHighway mobil uygulamasının (\"Uygulama\" veya \"Hizmet\") geliştiricisi ve işletmecisi olarak bağlayıcı bir anlaşma oluşturur. Uygulamayı indirerek, kurarak, hesap oluşturarak veya başka şekilde kullanarak; bu Şartları ve Gizlilik Politikamızı okuduğunu, anladığını ve kabul ettiğini beyan edersin.\n\nİlk açılışta Uygulama ayrıca, oynamadan önce kabul etmen gereken zorunlu bir uygulama-içi bildirim (İngilizce ve Türkçe) sunar. Bu Şartlar o bildirimi kapsar ve onunla tutarlıdır. Kabul etmiyorsan Uygulamayı kullanma."
            ),
            TermSection(
                number: "2.",
                title: "UYGUNLUK (17+)",
                content: "Uygulama, sanal parayla işlem ve kumar-temalı içeriği nedeniyle 17+ olarak derecelendirilmiştir. Uygulamayı kullanmak için en az 17 yaşında olmalısın. Uygulamayı kullanarak 17 yaş veya üzeri olduğunu ve bu Şartlara girmeye yasal olarak yetkili olduğunu beyan edersin. Uygulamayı bu tür kullanımın kısıtlandığı bir yargı bölgesinde kullanıyorsan, geçerli yerel yasalara uymaktan sen sorumlusun."
            ),
            TermSection(
                number: "3.",
                title: "HİZMETİN TANIMI (CANLI VERİ · SANAL $)",
                content: "CryptoHighway bir mobil strateji ve odak oyunudur. Kalbi \"LFA\"dır (Laser Focus Again); kombolar, düşüşler, kademeler ve lider tablosu olan bir odak, sabır ve beceri oyunu. Kripto-işlem teması bu oynanışın etrafındaki bir sarmaldır.\n\n• Canlı veri, sanal para. Uygulama içindeki tüm işlem mekanikleri sanaldır. Gerçek para, gerçek kripto para, gerçek işlem, para yatırma veya çekme YOKTUR.\n• Sanal para birimleri ve eşyalar. Uygulama sanal dolar (sanal $) ve Gold oyun-içi birimleriyle birlikte sanal eşyalar kullanır. Sanal $ birincil oyun-içi para birimidir. Asla satılmaz ve hiçbir satın alma veya aboneliğe dahil değildir; yalnızca ücretsiz edinilir: Apple veya Google ile hesabını bağladığında bir kerelik başlangıç tutarı, oynama ödülleri ve sunulduğu yerde ödüllü reklamlar. Gold ise oyun-içi kazanılabilen veya uygulama-içi satın alma ile sanal içerik olarak edinilebilen ikincil para birimidir.\n• Gerçek dünya değeri yoktur. Tüm sanal para birimleri, bakiyeler ve eşyalar tamamen kurgusal oyun-içi değerlerdir. Gerçek dünyada parasal karşılığı yoktur, gerçek paraya, gerçek kripto paraya veya herhangi bir gerçek varlığa çevrilemez ve Uygulama dışına aktarılamaz.\n• Piyasa verisi yalnızca bağlam içindir. Gerçek kripto para isimleri ve canlı fiyat verileri (BTC, ETH, SOL gibi) kamuya açık piyasa veri kaynaklarından (örn. Binance) alınır ve yalnızca sanal parayla oynanan oyun için canlı bağlam olarak gösterilir. Bu verinin gösterilmesi sana gerçek bir kripto para mülkiyeti kazandırmaz ve Şirket senin adına gerçek kripto para tutmaz.\n• Oyuncu pazar yeri. Uygulama, oyuncuların sanal eşyaları YALNIZCA oyun-içi para birimiyle listeleyip alıp satabildiği bir oyun-içi pazar yeri içerir. Listeleme, teklif ve sonuçlanma tamamen Uygulama içinde gerçekleşir. Bir işlemin hiçbir tarafında gerçek para yoktur, orada alınan veya satılan hiçbir şey Uygulamadan çıkamaz ve hiçbir sanal eşya gerçek paraya, gerçek kripto paraya veya herhangi bir gerçek varlığa çevrilemez."
            ),
            TermSection(
                number: "4.",
                title: "SANAL ÜRÜNLER VE UYGULAMA-İÇİ SATIN ALMALAR",
                content: "Uygulama, Apple tarafından App Store üzerinden StoreKit ile işlenen isteğe bağlı uygulama-içi satın almalar sunar. Tüm satın almalar yalnızca oyun-içi sanal fayda sağlar. Asla gerçek para, gerçek kripto para, menkul kıymet veya herhangi bir gerçek varlık vermez. Sanal ürünlerin gerçek dünya parasal değeri yoktur, devredilemez, nakite çevrilemez ve Uygulama dışında satılamaz veya takas edilemez.\n\nSatın alma türleri:\n• Tüketilebilir sanal Gold — oyun-içi mekanikler ve eşyalar için harcanan tek seferlik oyun-içi Gold satın almaları (çeşitli kademelerde).\n• Başlangıç Paketi — tek seferlik, tüketilmeyen bir sanal oyun-içi içerik paketi.\n• Auto-renewable abonelikler — Basic, Premium, Pro ve Ultimate kademeleri (bkz. Bölüm 5).\n\nBir uygulama-içi satın alma, yalnızca ilgili sanal içeriğe Uygulama dahilinde erişmek için sınırlı, geri alınabilir ve devredilemez bir lisans sağlar. Uygulamadaki ve sanal içeriğindeki tüm haklar Şirket'e aittir. Normal oyun işletimi kapsamında, yasanın izin verdiği ölçüde sanal eşyaları ve oyun-içi ekonomiyi değiştirebilir, yönetebilir veya sonlandırabiliriz."
            ),
            TermSection(
                number: "5.",
                title: "AUTO-RENEWABLE (OTOMATİK YENİLENEN) ABONELİKLER",
                content: "Uygulama; oyun-içi Gold, teçhizat ve eşya gibi sanal içerik ile birlikte abonelik geçerli olduğu sürece aktif kalan sürekli pasif oyun-içi bonuslar sağlayan otomatik yenilenen abonelikler (Basic, Premium, Pro, Ultimate) sunar. Bu içeriğin tamamı sanaldır ve gerçek dünya parasal değeri yoktur. Aşağıdaki açıklama geçerlidir:\n\n• Ödeme, satın alma onayında Apple Hesabına tahsil edilir.\n• Abonelik, mevcut dönemin bitiminden en az 24 saat önce otomatik yenileme kapatılmadıkça, App Store'da gösterilen fiyat ve dönemde otomatik yenilenir.\n• Apple Hesabın, mevcut dönemin bitiminden önceki 24 saat içinde, o anki abonelik fiyatından yenileme için tahsil edilir.\n• Aboneliğini ve otomatik yenilemeyi istediğin zaman cihazının Ayarlar → Apple Hesabı → Abonelikler bölümünden yönetebilir veya iptal edebilirsin. İptal, mevcut faturalandırma döneminin sonunda yürürlüğe girer.\n• Abonelik faydaları yalnızca sanal oyun-içi içeriktir ve gerçek dünya parasal değeri yoktur. Sanal $ hiçbir aboneliğe dahil değildir."
            ),
            TermSection(
                number: "6.",
                title: "LİSANS VE APPLE STANDART EULA",
                content: "Bu Şartlara tabi olarak Şirket; sana, sahip olduğun veya kontrol ettiğin Apple markalı cihazlarda, yalnızca kişisel, ticari olmayan eğlence amacıyla Uygulamayı indirip kullanman için sınırlı, kişisel, münhasır olmayan, devredilemez ve geri alınabilir bir lisans verir. Yasanın izin verdiği haller dışında Uygulamayı kopyalayamaz, değiştiremez, tersine mühendislik yapamaz, dağıtamaz veya türev çalışmalar oluşturamazsın.\n\nBu Uygulama sana satılmaz, lisanslanır. Bu Şartlara ek olarak, Uygulamayı kullanımın Apple'ın Lisanslı Uygulama Son Kullanıcı Lisans Sözleşmesi'ne (Standart EULA) tabidir: https://www.apple.com/legal/internet-services/itunes/dev/stdeula/. Bu Şartlar ile Apple Standart EULA'nın birlikte geçerli olduğu durumlarda bu Şartlar Apple Standart EULA'yı tamamlar; Apple Standart EULA'nın ele aldığı konularda çelişki olursa Apple Standart EULA geçerlidir. Apple'ın bu Şartların tarafı olmadığını, Uygulamadan veya içeriğinden sorumlu olmadığını ve Apple'ın bu Şartları uygulama hakkına sahip üçüncü taraf lehdarı olduğunu kabul edersin."
            ),
            TermSection(
                number: "7.",
                title: "İADELER",
                content: "Tüm uygulama-içi satın almalar ve abonelikler Apple tarafından işlenir. İadeler yalnızca Apple tarafından, Apple'ın App Store iade politikasına göre yürütülür. Şirket ödemeleri doğrudan işlemez ve kendi inisiyatifiyle ayrı nakit iadesi yapmaz. İade talep etmek için Apple'ın \"Report a Problem\" sayfasını (https://reportaproblem.apple.com) kullan veya Apple Destek'e başvur."
            ),
            TermSection(
                number: "8.",
                title: "KABUL EDİLEBİLİR KULLANIM",
                content: "Uygulamayı yalnızca amaçlanan eğlence ve odak-antrenman amaçlarıyla kullanmayı kabul edersin; hesap bilgilerinin güvenliğinden ve hesabın üzerinden yapılan işlemlerden sen sorumlusun. Şunları yapmayacağını kabul edersin:\n• Haksız avantaj sağlamak veya normal oynanışı bozmak için açık, hile, bot, script veya otomasyon kullanmak;\n• Oyun verilerini, bakiyeleri veya oyun-içi ekonomiyi manipüle etmek, kurcalamak veya değiştirmeye çalışmak;\n• Oyun-içi sanal para veya eşyaları (Gold veya sanal $ gibi) üçüncü şahıslara gerçek para veya gerçek değer karşılığı almaya, satmaya veya takas etmeye çalışmak (gerçek dünya işlemi);\n• Yasanın izin verdiği haller dışında Uygulamayı tersine mühendislemek, kaynak kodunu çıkarmaya çalışmak;\n• Uygulamaya yetkisiz yollarla erişmek, sunucularımızı aksatmak veya başka hesap/sistemlere yetkisiz erişmeye çalışmak;\n• Uygulamayı herhangi bir yasa dışı amaçla veya bu Şartlara ya da geçerli yasaya aykırı kullanmak."
            ),
            TermSection(
                number: "9.",
                title: "HESABIN ASKIYA ALINMASI VE FESİH",
                content: "Oyunun ve topluluğunun bütünlüğünü korumak için; bu Şartları ihlal ettiğini veya diğer oyunculara ya da Hizmete zarar veren bir davranışta bulunduğunu makul şekilde tespit edersek, Uygulamaya veya belirli özelliklere erişimini askıya alabilir, kısıtlayabilir veya sonlandırabiliriz. Bir ihlal tespit edildiğinde, hesabı askıya alabilir ve etkilenen oyun-içi eşyalara erişimi kaldırabilir veya iptal edebiliriz.\n\nTüm oyun-içi eşyalar sanal, lisanslı (mülkiyet değil) ve gerçek dünya parasal değeri taşımadığından, bu tür bir askıya alma veya kaldırma sana tazminat hakkı vermez. Ayrıca istediğin zaman Uygulamayı kullanmayı bırakıp hesabını silebilirsin (bkz. Bölüm 10). Nitelikleri gereği fesihten sonra geçerli kalması gereken hükümler — feragatler, sorumluluk sınırı ve uygulanacak hukuk dahil — geçerliliğini sürdürür."
            ),
            TermSection(
                number: "10.",
                title: "HESAP SİLME",
                content: "Hesabını istediğin zaman Uygulama içinden, Profil → Hesap Bilgisi → \"Çıkış yap / Hesabı sil\" → \"Hesabı Sil\" yoluyla kalıcı olarak silebilirsin. Hesap silme; yasal, muhasebe, güvenlik veya dolandırıcılık-önleme amaçlarıyla tutmamız gereken sınırlı kayıtlar ile rutin döngüde temizlenen yedekler hariç, ilişkili hesap ve oynanış verilerini aktif sistemlerimizden kaldıran tam bir zincirleme veri silmesi tetikler. Hesabını silmek, Uygulamaya ve onunla ilişkili sanal para veya eşyalara erişimini sonlandırır; bunlar (gerçek dünya değeri olmayan sanal içerik olarak) iade veya kurtarma kapsamında değildir."
            ),
            TermSection(
                number: "11.",
                title: "FERAGATLER",
                content: "Finansal tavsiye değildir; gerçek borsa değildir. CryptoHighway yalnızca eğlence ve odak-antrenman amaçlı bir oyundur. Gerçek bir kripto para borsası, aracı, cüzdan veya finansal hizmet değildir. Uygulamadaki hiçbir şey finansal, yatırım, işlem, vergi veya hukuki tavsiye, teklif, davet veya öneri teşkil etmez ve hiçbir şey gerçek dünya işlem veya yatırım sonucu garanti etmez. Uygulamada gösterilen gerçek fiyat verisi, oyun içi canlı bağlam olarak \"olduğu gibi\" sağlanır; gecikmeli, hatalı veya kesintili olabilir.\n\n\"Olduğu gibi.\" Yasanın izin verdiği azami ölçüde Uygulama, satılabilirlik, belirli bir amaca uygunluk ve ihlal-etmeme zımni garantileri dahil olmak üzere açık ya da zımni hiçbir garanti olmaksızın \"olduğu gibi\" ve \"mevcut olduğu şekilde\" sunulur. Uygulamanın kesintisiz, hatasız veya güvenli olacağını ya da sanal bakiye ve verilerin her zaman hatasız korunacağını garanti etmeyiz."
            ),
            TermSection(
                number: "12.",
                title: "SORUMLULUĞUN SINIRLANDIRILMASI",
                content: "Geçerli yasanın izin verdiği azami ölçüde Şirket ile yöneticileri, çalışanları ve bağlı kuruluşları; Uygulamayı kullanmandan (veya kullanamamandan) doğan ya da bununla ilgili dolaylı, arızi, özel, sonuçsal, cezai veya örnek nitelikte zararlardan ya da veri kaybı, sanal para veya sanal eşya kaybı, kâr kaybı veya itibar kaybından sorumlu olmayacaktır. Sanal para birimleri ve eşyalar gerçek dünya parasal değeri taşımadığından, sanal içeriğin kaybı, kaldırılması veya bozulmasının parasal değeri olmadığını kabul edersin. Bu Şartlardaki hiçbir hüküm, geçerli yasa uyarınca hariç tutulamayan veya sınırlandırılamayan sorumluluğu hariç tutmaz veya sınırlamaz."
            ),
            TermSection(
                number: "13.",
                title: "UYGULANACAK HUKUK",
                content: "Bu Şartlar, Türkiye Cumhuriyeti yasalarına tabidir ve bunlara göre yorumlanır. Bu Şartlardan veya Uygulamadan doğan ya da bunlarla ilgili anlaşmazlıkların çözümünde, ikamet ettiğin ülkenin yasaları uyarınca sahip olabileceğin zorunlu tüketici-koruma haklarına halel gelmeksizin, Türkiye'nin İstanbul Mahkemeleri ve İcra Daireleri yetkilidir."
            ),
            TermSection(
                number: "14.",
                title: "ŞARTLARDAKİ DEĞİŞİKLİKLER",
                content: "Uygulamadaki değişiklikleri, uygulamalarımızı veya yasal gereklilikleri yansıtmak için bu Şartları zaman zaman güncelleyebiliriz. Önemli değişiklikler yaptığımızda yukarıdaki \"Son Güncelleme\" tarihini güncelleriz ve uygun olduğunda Uygulama içinde bildirim sağlarız. Değişiklikler yürürlüğe girdikten sonra Uygulamayı kullanmaya devam etmen, revize edilmiş Şartları kabul ettiğin anlamına gelir. Değişiklikleri kabul etmiyorsan lütfen Uygulamayı kullanmayı bırak ve hesabını sil."
            ),
            TermSection(
                number: "15.",
                title: "İLETİŞİM",
                content: "Uygulama veya bu Şartlarla ilgili destek, soru ve şikayetlerin için:\n\nŞirket Ünvanı: PCS YAZILIM ORGANIZASYON LİMİTED ŞİRKETİ\nE-posta: support@cryptohighway.app\nWeb sitesi: https://cryptohighway.app\nAdres: HALKALI MERKEZ MAH. HALKALI CAD. NO:281/24 İÇ KAPI NO: 53 KÜÇÜKÇEKMECE / İSTANBUL"
            )
        ]
    }
}

#Preview {
    TermsOfUseSheet()
}
