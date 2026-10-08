//
//  PushDeepLinkHost.swift
//  CryptoHighway
//
//  Uzak-push deepLink'lerinin tüketicisi — MainTabView overlay'inde LEAF
//  (kök yalnız @AppStorage okur — AttributeGraph dersi korunur; reaktif
//  abonelik bu izole host'ta yaşar). Yol haritası backend şablonlarının
//  deepLink sözlüğüyle birebir; bilinmeyen yol güvenli no-op.
//

import SwiftUI

struct PushDeepLinkHost: View {
    @EnvironmentObject private var router: MainFlowRouter

    var body: some View {
        Color.clear
            .frame(width: 0, height: 0)
            .allowsHitTesting(false)
            .onAppear {
                // Cold-start: bildirim UI'dan önce geldiyse burada tüketilir.
                if let path = PushDeepLinkRouter.shared.consumePending() {
                    route(path)
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: PushDeepLinkRouter.notificationName)) { _ in
                if let path = PushDeepLinkRouter.shared.consumePending() {
                    route(path)
                }
            }
    }

    private func route(_ path: String) {
        switch path {
        // 🔴 SEKME YENİDEN DİZİLİNCE BU SATIR SESSİZCE YANLIŞ EKRANA GİTTİ
        //    (2026-09-15 · hüküm 21.226'nın kardeşi). `.main` bir zamanlar
        //    TERMINAL'di; LFA · Activity · Pro dizilişinden sonra ACTIVITY.
        //    Bu satır o turda okunmadı ve KULLANICI YOLUNDAYDI: Terminal
        //    isteyen oyuncu Activity'de kalıyordu. Terminal artık bir SEKME
        //    değil İTİLEN bir ekran.
        //    ⚠ BU DAL BİR PUSH BİLDİRİMİ DEEP-LINK'İYDİ: sunucu
        //      `/terminal` yolluyordu, uygulama açılıyor ve oyuncu
        //      Activity'de kalıyordu. Sessiz kayıp, tam da bu.
        case "/terminal":
            router.navigateToTerminal(.item)
        // 🔴 İKİ ALAN KURALI BU İKİ DALDA TUTULMUYORDU (2026-09-15).
        //    Depo bu kuralı DÖRT ayrı dosyada yazmış: *"kanonik iki-alan
        //    deseni: `selectedBottomTab` tek başına `activeTab`ı güncellemez
        //    (tabBinding.set programatik değişimde koşmaz) → push'lar
        //    GÖRÜNMEZ YIĞINA giderdi."* Ama bu iki PUSH DEEP-LINK'i tek alan
        //    yazıyordu: sekme görünürde değişiyor, sonraki her push yanlış
        //    yığına düşüyordu. Kural dört yerde yazılıp beşincide
        //    uygulanmamış ([[feedback_hatirlamak_mekanizma_degil]]).
        case "/pro":
            router.selectedBottomTab = .pro
            router.activeTab = .pro
        case "/lfa":
            // N-05 (2026-08-11): `.lfa` sekmesi kayıtlı DEĞİL (`showLfaTab=false`);
            // bu dal bir ÖLÜ ROTAYDI — sunucu `/lfa` deep-link'i gönderiyor,
            // uygulama açılıyor, hiçbir yere gitmiyordu. LFAPlayView `.streak`
            // tag'inde yaşıyor (`MainTabView:298-314`).
            router.selectedBottomTab = .streak
            router.activeTab = .streak
        case "/activity":
            // ⚠ YORUM TERS YÖNDE BAYATTI (2026-09-15): *"Activity bir sekme
            //   değil"* artık YANLIŞ — Activity ORTA SEKME ve oyunun iniş
            //   sayfası. Davranış doğru (`pushActivity` bugün push ETMİYOR,
            //   sekmeye geçiyor; iki ActivityView açılışta çökertmişti), ama
            //   ANLATIM yanlıştı. Bir yorumun bayatlaması da kayıttır:
            //   bir sonraki okuyan onu gerçek sanar.
            router.pushActivity()
        case "/friends":
            // 🔴 ARKADAŞLIK BİLDİRİMLERİ BUGÜNE DEK HİÇBİR YERE AÇIYORDU
            // (2026-08-27). Şablonlarında `deepLink` YOKTU; oyuncu dokunuyor,
            // uygulama açılıyor, hiçbir şey olmuyordu — ve hiçbir hata da
            // çıkmıyordu (bilinmeyen yol güvenli no-op). Şablona varış
            // eklendi, karşılığı da burada.
            router.pushFriends()
        case "/dm-inbox":
            // 🔴 BİLDİRİM SOHBETE DEĞİL GELEN KUTUSUNA İNER (2026-08-27).
            // Doğrudan bir sohbete atmak, oyuncunun HANGİ sohbetin geldiğini
            // görmeden içine düşmesi demekti — ve iki mesaj aynı anda
            // gelirse yanlış olanı açardı. Kutu neyin geldiğini SÖYLER.
            router.pushDmInbox()
        case "/store":
            router.pushPurchase()
        case "/signals":
            router.pushSignal()
        case "/market/deployments":
            router.pushTrade()
        case "/inventory":
            // 🔴 ÖDÜL BİLDİRİMİ ÇIKMAZDI (19.4, 2026-09-10): sunucu `leaderboard_reward`
            // şablonu `/inventory`ye götürüyor ("{{itemName}} envanterine geçti");
            // burada karşılığı yoktu — bilinmeyen yol güvenli no-op, yani oyuncu
            // ödülünü aramak zorunda kalıyordu. Haber artık ödülün yanına iner.
            router.pushInventory()
        case "/invite":
            // M3 (I4-K): davet linkinin evi INVITE & GIFT. Kodu kabul etmek
            // (`POST /sk/invite/accept`) ekranın işi (I4-D); yol burada biter.
            router.pushSkInviteGift()
        case "/train":
            // TI-5: Train'in evi SK'de LESSONS kökü (`SKTrainKoku`) — çekmecenin
            // TRAIN kök satırıyla aynı yol: pil LESSONS, açık çip düşer, yığın
            // boşalır. Bayrak kapalıysa kök "kapalı"yı dürüstçe yazar. Classic
            // kabukta Train yüzeyi YOK: uydurma varış yerine no-op (DURUM bulgusu).
            if SKKabukSecimi.ortak.mod == .sk {
                SKKabukDurumu.ortak.dunyaKokuneGit(.train, pil: "lessons", router: router)
            }
        default:
            // Bilinmeyen yol: no-op — eski build yeni şablon linkinde kırılmaz.
            break
        }
    }
}
