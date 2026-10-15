//
//  CelebrationExclusion.swift
//  CryptoHighway
//
//  Yüksek-frekans store'ları OBSERVE ETMEDEN "şu an tam-ekran sahne
//  açılabilir mi?" sorusuna imperatif cevap veren statik ayna.
//
//  Neden var (2026-07-18 denetim bulguları #2/#12): DailyReturnSceneHost
//  önce lfaStore/coachmark'ı @EnvironmentObject ile observe ediyordu →
//  LFA'da tap başına invalidation (kasma). Observation kaldırılınca
//  omegatsu + coachmark gate'leri de düşmüştü → sahne Chain Complete
//  modalının / tutorial spotlight'ının üstüne açılabiliyordu. Bu köprü
//  iki dünyanın en iyisi: kaynak store'lar durumu didSet ile buraya
//  yazar (yayın maliyeti sıfır), host'lar deneme ANINDA okur.
//
//  Yalnız main thread'den yazılır/okunur (her iki kaynak da main-actor).
//

import Foundation

enum CelebrationExclusion {
    /// LFAStore.omegatsuResult != nil aynası (Chain Complete modalı görünür).
    static var omegatsuActive = false
    /// TutorialCoordinator.activeScreen != nil aynası (spotlight aktif).
    static var coachmarkActive = false
    /// Welcome Carousel bekliyor/görünüyor — SUNUMDAN ÖNCE set edilir ki
    /// coachmark/daily-return yarışı deterministik kapansın (MONEY IN hunisi).
    static var welcomeCarouselBlocking = false
    /// Founder Peak Card görünür (ilk-kâr zirve kartı).
    static var founderPeakActive = false
    /// Set-tamamlama seremonisi görünür (kimlik hattı 5/5 kabul töreni).
    static var setCeremonyActive = false
    /// Purchase Ascension taç-giyme töreni görünür (MONEY IN). Achievement host
    /// bu pencerede sahnesini ERTELER (grant milestone'u çift full-screen olmasın).
    static var purchaseAscensionActive = false

    /// 🔴 PARA KARARI EKRANDA (2026-08-17) — satın alma yüzeyi görünürken
    /// auto-present tören AÇILMAZ.
    ///
    /// NASIL BULUNDU: yeni `sim-probe` aleti ilk koşuşunda `karne/probe/store.png`
    /// karesini üretti ve satın alma ekranının ÜSTÜNDE set-tamamlama töreni
    /// duruyordu — tier kartının metniyle üst üste binmiş, ikisi de okunmuyordu.
    /// (İlk okumamda "iki tören birden" sandım; ölçtüm, ÇÜRÜDÜ: beş metnin
    /// tamamı TEK törenden — `SetCompletionCeremonyView` başlık + set adı +
    /// gövde + doktrin satırı + "devam için dokun"u birlikte çiziyor. Yarış
    /// YOK; sorun törenin İNDİĞİ YER.)
    ///
    /// NEDEN BU BİR KUSUR — iki gerekçe, ikisi de deponun kendi yasası:
    ///  1. OKUNABİLİRLİK: iki katman üst üste; oyuncu ne ödediğini ne
    ///     kazandığını okuyamıyor.
    ///  2. BASKI: bu depo ödeme butonunun 40pt üstündeki kimlik-aidiyet
    ///     baskısını BİLEREK kaldırdı (`InsufficientBalanceSheet:60-75` —
    ///     "ödeme butonunun 40pt üstünde baskı aracı olamaz"). Tam ekranı
    ///     kaplayan bir kimlik töreni AYNI baskının daha güçlü hâlidir.
    ///
    /// NEDEN ERTELEME KAYIP DEĞİL: her iki host `quietForAutoPresent`i
    /// DENEME ANINDA okuyor ve sessizlik gelene kadar yeniden deniyor —
    /// tören kaybolmaz, para kararından SONRAYA kalır. Kazanılmış bir tören
    /// silinmiyor, SIRAYA giriyor.
    ///
    /// ⚠ SIZMA RİSKİ VE NEDEN KABUL EDİLEBİLİR: bu bayrak `true` kalıp
    /// temizlenmezse TÜM auto-present törenler sessizce ölür — kapsam
    /// kaybının en pahalı biçimi. Üç koruma: (a) tek yazıcı var
    /// (`PurchaseScreen`), (b) yazım `onAppear`/`onDisappear` ÇİFTİ (pushed
    /// rota pop'ta onDisappear'ı ateşler; `modalSheetActive`in
    /// `IdentityClaimCeremonyHost`teki deseniyle aynı), (c) DEBUG'da her iki
    /// geçiş loglanır ki asılı kalan bayrak görünür olsun.
    /// Router singleton OLMADIĞI için durumsuz (rota okuyan) alternatif yok;
    /// ve bu dosyanın kendi kararı merkez bayraktan yana ("her host'un tek tek
    /// hatırlaması yerine tek merkez kural").
    static var moneySurfaceActive = false {
        didSet {
            #if DEBUG
            if oldValue != moneySurfaceActive {
                print("[CelebrationExclusion] moneySurfaceActive=\(moneySurfaceActive)")
            }
            #endif
        }
    }
    /// Celebration-anchored reveal kartı görünür (yeni hat tanıtımı).
    static var identityRevealActive = false
    /// Dalga 7 fix — Item drop popup'ı görünür: omegatsuActive modal
    /// kapanışında düşüyordu ama popup +0.18s'te açılıp ~6s yaşıyor;
    /// bu pencerede auto-present sahneleri popup'ın ALTINA açılabiliyordu.
    static var dropPopupActive = false
    /// Dalga 7 (sentez P3) — UIKit sheet/fullScreenCover katmanı MainTab
    /// overlay'lerinin ÜSTÜNDE render olur: sheet açıkken sunulan founder
    /// peak kartı GÖRÜNMEZ sunulup ömürlük tek-atım bayrağını yakıyordu
    /// (MONEY IN hunisi kaybı). Sheet açıkken auto-present bekler.
    static var modalSheetActive = false
    /// Ryu Etkisi (The Investiture) — doktrin kuşanma töreni görünür.
    /// Hat geçişinde (none→X / X→Y) ~1.6s tam-ekran dönüşüm anı açılır;
    /// eşzamanlı auto-present sahnelerinin üstüne binmesini engeller.
    static var doctrineInvestitureActive = false
    /// Dalga 8 — Cüzdan servet kilometre taşı reveal'i görünür (~1.4s,
    /// non-blocking, subtle). Diğer auto-present sahneler üstüne binmesin.
    static var walletMilestoneActive = false
    /// MONEY IN — Teslim töreni (PackRevealHost) görünür: satın alınan paketin
    /// BİLİNEN içeriği coronation'dan sonra iner. Bu pencerede auto-present
    /// sahneleri bekler (aynı anda ikinci tam-genişlik kutlama açılmasın).
    static var packRevealActive = false

    /// KALP döngüsü — Dōjō dönüş kartı görünür (likidasyon sonrası hurt→train
    /// daveti; alttan kayan bottom-card, DojoReturnCardHost). Diğer auto-present
    /// sahneler üstüne binmesin (simetrik gate — FounderPeak/Daily ile aynı desen).
    static var dojoReturnActive = false

    /// Denetim fix (build 201) — achievement kutlaması (AchievementCelebrationHost)
    /// aktif. PACK reveal ile KARŞILIKLI gate: ikisi de .purchaseAscensionEnded
    /// ekseninde replay ediyordu → satın-alma bir achievement açınca çift
    /// sting/haptic/shake (guardrail "çift sting yok" ihlali). PackRevealHost bunu
    /// bekler; achievement açıkken teslim töreni ertelenir.
    static var achievementActive = false

    /// Denetim fix (build 205) — dojo hand-off pill'i (DojoHandoffHost) görünür.
    /// Exclusion önceden TEK yönlüydü (pill başkalarını bekliyordu ama kendini
    /// İLAN ETMİYORDU) → pill açıkken başka auto-present üstüne binebilirdi.
    static var dojoHandoffActive = false

    /// Denetim fix (build 205) — Side-Navigator (drawer) açık. Auto-present
    /// kartlar (DojoReturn/Handoff/FounderPeak/Daily) menünün üstüne binmesin /
    /// menü arkasına route etmesin; MainTabView showSidebar onChange yazar.
    static var sideMenuActive = false

    /// ADIM-6 [22] (2026-08-15) — GUARD THE STREAK bildirim ön-kartı görünür.
    /// Mekanizma 1'in tam üyesi: sunum öncesi quietForAutoPresent okur,
    /// göründüğünde bu bayrağı ilan eder (tek yönlü exclusion yasağı).
    static var streakGuardActive = false

    /// N-10 (2026-08-11) — İLK AÇILIŞ DISCLAIMER'I EKRANDA.
    ///
    /// `DisclaimerModal` **kapatılamaz** (compliance): oyuncu "I Understand"e
    /// basana kadar orada durur. Ama defterdeki hiçbir kapı bunu bilmiyordu —
    /// yani ilk oturumda Daily Return / DojoHandoff / FounderPeak gibi bir
    /// auto-present, App Review'ın okumak ZORUNDA olduğu metnin üstüne
    /// açılabiliyordu. İki ayrı zarar: (1) compliance metni örtülür,
    /// (2) tören ilk oturumda **görülmeden** harcanır — dōjō ve FOUNDER
    /// törenlerinin bugün görünmemesinin sebeplerinden biri budur.
    ///
    /// Kaynak: `MainTabView:811` `disclaimerVM.showFirstLaunchModal`.
    static var firstLaunchDisclaimerBlocking = false

    /// Blok 269 (T5) — sunucu denemesinin sineması görünür (10./20. dakika
    /// açılımı, replay, 30. dakika bitişi; `SKDenemeToreni`). Mekanizma 1'in
    /// tam üyesi: sunmadan önce `quietForAutoPresent` okur
    /// (`SKDenemeTorenKapisi.ac()`), açılınca bu bayrağı ilan eder; kapanış
    /// bitirişte ve `onDisappear`da (`kapat()`). Gösterim sunucuda kaybolmaz
    /// (`SKIlerlemeServisi.denemeGosterimi` kapatılana dek durur) — sessizlik
    /// gelene kadar SIRAYA girer. Nöbet: `sk_deneme_toreni_guard` C1.
    static var trialCeremonyActive = false

    // ═══════════════════════════════════════════════════════════════════
    //  YENİ TÖREN HOST'U YAZIYORSAN: ÜÇ MEKANİZMADAN BİRİNİ SEÇ
    //  (2026-08-11 denetimi — katman temiz çıktı, ama AYRIM YAZILI DEĞİLDİ;
    //   o yüzden "boşluk" gibi görünüyordu. Artık burada.)
    //
    //  1) OTOMATİK AÇILAN KART → `quietForAutoPresent` OKU.
    //     Kanonik yol. Oyuncunun İSTEMEDİĞİ bir anda ekrana gelen her şey
    //     buraya girer: dönüş kartları, kimlik törenleri, milestone'lar.
    //     Emsal: `DailyReturnSceneHost:95`, `IdentityRevealHost:77`,
    //     `SKDenemeTorenKapisi.ac()` (deneme sineması, Blok 269).
    //
    //  2) DAR KAPI → yalnız ilgili bayrakları doğrudan sor.
    //     Tüm sessizliği beklemesi gerekmeyen ama belirli bir töreni
    //     örtmemesi gereken yüzeyler. Emsal: `PackRevealHost:138`
    //     (`omegatsuActive || dropPopupActive`).
    //
    //  3) SORMA — ama YALNIZ şu üç gerekçeden biriyle ve YAZARAK:
    //     (a) Kullanıcının kendi tetiklediği SONUÇ ekranı (satın alma tacı,
    //         Omegatsu sonucu). Bekleyecek olan taraf DİĞERLERİDİR.
    //         Emsal: `PurchaseAscensionHost`, `LFAOmegatsuResultHost`.
    //     (b) Kendi bayrağını set ettiği için kapıyı sorarsa KENDİNİ
    //         bloklar. Emsal: `WelcomeCarouselHost:73`.
    //     (c) Merkezî kart DEĞİL — kenar çipi/toast, `allowsHitTesting(false)`,
    //         hiçbir töreni örtmüyor. Emsal: `OrderContributionToastHost`
    //         (bottom+96pt, tab bar üstü).
    //
    //  HER DURUMDA: kendi bayrağını İLAN ET. Tek yönlü exclusion (bekleyen
    //  ama kendini duyurmayan host) build 205'te canlı hataya yol açmıştı.
    //  En temiz ilan deseni `didSet` + türetilmiş boolean — açma/kapama tek
    //  yerde, kaçak imkânsız: `didSet { CelebrationExclusion.x = y != nil }`.
    // ═══════════════════════════════════════════════════════════════════

    /// Auto-present için ortam sakin mi? (kapıların negatifi)
    /// Denetim fix (HIGH, build 205): achievementActive de dahil — Daily Return
    /// sahnesi (ve diğer auto-present'ler) ÇALIŞAN full-screen kutlamanın üstüne
    /// açılıp onu görünmez gömemez (Convergence zaferi sahne altında yanıyordu).
    static var quietForAutoPresent: Bool {
        !omegatsuActive && !coachmarkActive && !welcomeCarouselBlocking
            && !founderPeakActive && !setCeremonyActive && !identityRevealActive
            && !dropPopupActive && !modalSheetActive && !doctrineInvestitureActive
            && !walletMilestoneActive && !packRevealActive && !dojoReturnActive
            && !dojoHandoffActive && !sideMenuActive && !achievementActive
            && !streakGuardActive
            // Blok 269 — deneme sineması açıkken öteki auto-present'ler bekler.
            && !trialCeremonyActive
            // N-10 — kapatılamaz ilk-açılış disclaimer'ı en sert kapıdır:
            // oyuncunun ekrandan çıkma imkânı bile yokken üstüne kart açılamaz.
            && !firstLaunchDisclaimerBlocking
            // Denetim fix (MEDIUM) — TAÇ TÖRENİ de sessizlik gerektirir: coronation
            // sırasında FounderPeak/Daily/DojoReturn gibi auto-present kartlar
            // açılamaz (her host'un tek tek hatırlaması yerine tek merkez kural).
            && !purchaseAscensionActive
            // 2026-08-17 — PARA KARARI: satın alma yüzeyi görünürken tören
            // inmez (gerekçe `moneySurfaceActive` tanımında).
            && !moneySurfaceActive
    }
}
