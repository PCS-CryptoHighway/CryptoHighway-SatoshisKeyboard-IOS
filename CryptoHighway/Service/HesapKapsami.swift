//
//  HesapKapsami.swift
//  CryptoHighway
//
//  CİHAZDAKİ HESAP SINIRI — 20.33 (2026-09-06)
//  ==========================================
//  KUSUR (ölçüldü): oyuncunun KAZANDIĞI her şey `UserDefaults.standard`da
//  cihaz-global duruyordu ve `SessionManager.signOut()` bunlardan HİÇBİRİNE
//  dokunmuyordu. Aynı telefonda ikinci bir hesap açan oyuncu (uygulamada
//  `SwitchAccountSheet` VAR — çoklu hesap tasarlanmış bir yol) öncekinin
//  tüm-zamanlar zincir rekorunu, kuşandığı doktrinini, streak kilometre
//  taşlarını, TME defterini, rekor kütüğünü KENDİSİNİNMİŞ gibi görüyordu.
//
//  NEDEN ÖNEMLİ (para/etik): rekor bir KAZANIMDIR — zorluk mülkiyet kanıtıdır
//  (TME öğretisi). Kazanılmamış bir rekoru göstermek, oyunun tek gerçek
//  vaadini (authenticity) yalanlar. Ters yön de aynı sınıf: yeni oyuncu,
//  başkasının 51 milyarlık rekorunu görünce kendi ilk zincirini bir hiç sanır.
//
//  ═══ ÜÇ KAPSAM ═══════════════════════════════════════════════════════════
//   • HESAP   — kazanım/ilerleme/kimlik. Cihazda hesap DEĞİŞİNCE silinir.
//   • CİHAZ   — tercih, dil, perde, telemetri kimliği. Kalır (oyuncuya değil
//               TELEFONA aittir; disclaimer/onboarding compliance gereği de).
//   • KORUNAN — bekleyen KUYRUK ve PARA yolu. Kapsamı ne olursa olsun ASLA
//               silinmez: `iap.grantRoutes.v1` silinirse "oyuncu ödedi, ürünü
//               almadı" doğar; telemetri kuyrukları silinirse ölçüm kaybolur.
//
//  ⚠ SİLME ANI = uid DEĞİŞİMİ, çıkış DEĞİL. Çıkıp aynı hesaba dönen oyuncu
//    kendi rekorunu bulur. Misafir→hesap bağlama `linkWithCredential` uid'i
//    KORUR (`FirebaseAuth.swift:351`) ⇒ bağlanan misafirin ilerlemesi silinmez.
//
//  ⚠ LİSTE ELLE TAM TUTULMAZ, NÖBET ZORLAR: `tools/numbers/hesap_kapsam_guard.py`
//    kaynaktaki HER `UserDefaults`/`@AppStorage` anahtarını çıkarır ve üç
//    listeden birinde OLMAYAN anahtarda KIRMIZI yanar. Yeni bir anahtar
//    eklemek, onu sınıflandırmayı ZORUNLU kılar (kapsamı elle hatırlamak
//    bir mekanizma değildir).
//
import Foundation

enum HesapKapsami {

    /// Bu cihazda en son hangi hesabın oturumu açıktı (CİHAZ kapsamlı —
    /// silinmez, yoksa her açılış "hesap değişti" sanılır).
    static let sonHesapAnahtari = "chw.lastAccountUid"

    // MARK: - HESAP kapsamı (hesap değişince silinir)

    static let hesapAnahtarlari: Set<String> = [
        // Oyuncunun kendi yazdığı dizilimler. HESABA aittir: aynı
        // telefondaki ikinci oyuncu birincinin dizilimini görmemeli.
        "footing.written.v1",
        // Arka plan IAP teslim defteri (DERSLER KARAR 19c, 2026-09-27): "hangi
        // ödenmiş işlem ne zaman, hangi tetikle teslim edildi". HESABA aittir —
        // asıl kayıt sunucudaki `Purchase`; bu defter hesabın teslimleridir,
        // aynı telefondaki ikinci oyuncu birincinin teslimlerini görmemeli.
        "iap.teslimDefteri.v1",
        // Ritüel mührünün TÖREN damgası: "bugün töreni oynattım mı".
        // HESABA aittir — hesap değişince yeni oyuncu töreni GÖRMELİ.
        // Cihazda kalsaydı aynı telefondaki ikinci oyuncu onu hiç
        // görmezdi (sessiz kayıp).
        "ritual.envelopeDay",
        // LFA — kazanım ve öğretim sicili
        "lfaPeakCombo", "lfaAllTimeBestScore", "lfaLastChainStreak", "lfaLastChainTs",
        "lfaApsNamedOnce", "lfaTierNamedOnce", "lfaCoreFirstTapHintCount",
        "lfaOmegatsuHintCount", "lfaUltimateHintCount", "lfaTryAgainMessageIndex",
        "lfa.seal.lastSeenAt", "mantraOmegatsuCount",
        // Dönüş / streak / görev
        "dailyReturnCrownedStreak", "dailyReturnAutoShownDay",
        "dailyReturnLifetimeCount", "dailyReturnLifetimeSeeded",
        "dailyChallengeFirstClaimEver", "questDailyClearedDay",
        "streak.milestone.celebrated", "streak.milestone.seeded", "firstStreakEverShown",
        "pathVowLastStreak", "dojoHomeguardDate",
        // ÇIPLAK ZİNCİR çentiği — yemin HESABA aittir, cihaza değil. Aynı
        // telefondaki ikinci oyuncu birincinin yeminini TAŞIYAMAZ; "kimin
        // yaptığının kaydı" kimliği değişince kayıt da değişir. Değer
        // sunucudan yeniden iner (`RekorDefteri.sadeceInen`), yani silmek
        // kayıp değil TAZELEMEDİR.
        "vowBareChain",
        // Cüzdan / ustalık / rekor kütüğü
        "wallet.lastMilestone", "mastery.originStrand.v1",
        "achievement.baseline.v1", "records.baseline.v1",
        // Kimlik (kuşanılan doktrin = KAZANIM)
        "identityAmbienceLine", "identitySetComplete", "identitySetCompleteFor",
        "identitySetProven",
        // Kademe / sezon
        "vip.lastKnownTier", "highwayPeakTierAllTime",
        // Rozet / nabız
        "pulseActivityClaims", "pulseMenuClaims", "pulseRootKind",
        // Tek-atış törenler (oyuncunun yolculuğuna bağlı)
        "orderWinCelebrated", "hasSeenFirstLiquidation", "hasSeenFirstTriumph",
        "founderFirstWinNudgeShown", "earlySupporterToastShown", "proSimNoticeShown",
        "upgradeBadgeDismissedVersion", "firstSessionLanded",
        "notif.preprompt.shown", "notif.denied.bridge.shown",
        // Oyun durumu / tercih-sanılan ama hesaba ait olanlar
        "fightArenaStance", "LastSelectedPairId", "LeverageWarningLastShown",
        "EmailVerificationStatus",
        "heaterPhase", "heater.hasOpenPositions", "heater.inProfit",
        // Misafir oturumu (yeni hesabın kendi işareti olmalı)
        "guest.bootstrapCompleted", "guest.birthDate", "guest.linkPendingRepair",
        // TME
        "tme.floorSeen",
        // Aidiyet (Orders) — kolektif ilerleme ve görülme izleri
        "ordersHomecomingWeekKey", "ordersHomecomingCrests", "ordersHomecomingMembers",
        "ordersHomecomingMyRank", "ordersHomecomingCollectivePoints",
        "ordersHomecomingLastSeen", "crestHallEmberWeekKey",
        // Abonelik kıdemi · VIP saltanatı · kervan defteri
        "patronTenurePeakDays", "patronTenureMilestoneShown",
        "vipReignLifetimePoints", "vipReignLastSeen",
        "caravanLedgerSeenPeak",
        // X210: P18 SIRADAKİ seçimi — hesabın seferine bağlı tek yuva kayıt (`SKP18Kapi.secimAnahtari`).
        "SKKalipAkis.siradakiSecim",
    ]

    /// Ön ekle doğan aileler (sezon kodu · ekran adı · olay kodu · deed adı).
    static let hesapOnEkleri: [String] = [
        "records.hw.", "records.rung.", "records.trace.",
        "coach_",
        "pulse.seen.event.",
        "highwaySeenTier.", "highwaySeenPremium.",
        "identityRevealShown.", "setCeremonyShown.",
        "tme.ceremony.",
        "achievement.unlocked.",
    ]

    // MARK: - CİHAZ kapsamı (kalır)

    static let cihazAnahtarlari: Set<String> = [
        // Perde / compliance (telefona ait: disclaimer bu cihazda gösterildi)
        "hasLaunchedOnce", "hasSeenOnboarding", "hasSeenFirstLaunchDisclaimer",
        "policy.seenVersion", "welcomeCarouselShown", "welcomeCarouselPending",
        // Tercih
        "app_language", "AppleLanguages", "userThemePreference", "sideMenu.lastSection",
        // `sk_tema` — 2.0'ın dokuz temasından seçilen (M1-B1). CİHAZ'dır,
        // `app_language` ve `userThemePreference` ile aynı gerekçeyle: bir
        // görünüm tercihi TELEFONA aittir, hesap değişince sıfırlanmaz.
        // (Aynı anahtar `-sk_tema <ad>` başlatma argümanıyla da verilir;
        //  argüman alanı UÇUCUdur, kalıcı tercihi bozmaz.)
        "sk_tema",
        // `sk_yazi` — eşik seçicisinin yazı preseti (h.53). `sk_tema`nın
        // kardeşi, aynı gerekçe; yoksa "Auto" (temanın yazısı).
        "sk_yazi",
        // `sk_kabuk` ve `sk_pil_*` — 2.0 kabuğunun KONUMU (M1-B2): hangi kabuk
        // (Classic ↔ SK) ve her dünyanın pili nerede duruyordu. `sk_tema` ile
        // aynı sınıf: bunlar bir KAZANIM değil bir TERCİH/KONUMdur, telefona
        // aittir ve hesap değişince sıfırlanması oyuncuyu şaşırtır.
        // ⚠ `sk_pil_pro` bugün YAZILMIYOR (Pro'nun coin'i `proSelectedCoin`ta,
        //   tek sahibi `CryptoView`); anahtar yine de sınıflandırıldı, çünkü
        //   sonradan doğarsa sessizce sınıfsız kalmasın.
        "sk_kabuk",
        "sk_pil_terminal", "sk_pil_train", "sk_pil_keyboard",
        "sk_pil_signal", "sk_pil_pro",
        // `sk_kabuk_karti` — 2.0'ın ilk açılışında bir kez çıkan kartın
        // CEVABI (M1-B4). CİHAZ'dır ve gerekçesi `sk_kabuk`unkinden biraz
        // farklı, o yüzden ayrı yazılı: kart bir kazanım ya da tercih değil,
        // bu TELEFONA bir kez söylenmiş bir HABERdir. Aynı telefonda ikinci
        // hesap açan oyuncuya "Satoshi's Keyboard geldi" demek, ona zaten
        // bildiği bir şeyi ikinci kez söylemek olurdu.
        "sk_kabuk_karti",
        // `sk_uyanis` — uyanış (M1-C) bu cihazda bitirildi mi. Kapı HESAP
        // başınadır (h.52: sunucunun `SkOnboarding` kaydı); bu işaret yalnız
        // sunucu cevap vermezken (bağlantı yok, bayrak kapalı) okunan CİHAZ
        // yedeğidir — o yüzden hesap değişince sıfırlanmaz.
        "sk_uyanis",
        // `sk_uyanis_uid` — uyanışı bu cihazda BİTİREN hesabın uid'si (Blok 245).
        // CİHAZ'dır: hesap değişince silinirse bitiren hesaba dönüşte bitiş
        // garantisi koşmazdı; uid'nin kendisi hangi hesaba ait olduğunu söyler.
        "sk_uyanis_uid",
        "sfxEnabled", "hapticEnabled", "ambienceEnabled",
        "lfaStreakRemindersEnabled", "dailyReturnRemindersEnabled",
        "rememberMe", "lastEmail",
        // Cihaz kimliği / telemetri durumu / uzak yapılandırma
        "chw.installId", "chw.devTouched", "chw.device.registeredId",
        "chw.funnel.sessionOpen", "chw.funnel.lastStage", "chw.funnel.sessionBuild",
        "chw.funnel.launchCount", "chw.funnel.firstCoreActionDone",
        "chw.lastAccountUid",
        "remoteConfig.flags.v1", "experiments.assignments.v1",
        "perf.ekran",
    ]

    /// ⚠ `reviewPrompt.` CİHAZ'dır ve olmalıdır: App Store puanlama isteminin
    /// yıllık üst sınırı CİHAZ başınadır (SKStoreReviewController). Hesap
    /// değişiminde sıfırlansaydı gerçek bir insana üst üste istem giderdi.
    /// `fx.` grafik ayarları ve `deeplink.unhandled.` teşhis sayaçları da
    /// telefona aittir.
    static let cihazOnEkleri: [String] = [
        "fx.", "reviewPrompt.", "deeplink.unhandled.",
    ]

    // MARK: - KORUNAN (kapsamı ne olursa olsun ASLA silinmez)

    static let korunanAnahtarlar: Set<String> = [
        "iap.grantRoutes.v1",              // ödendi ama teslim edilmedi yolu
        "chw.funnelTelemetry.pending",     // gönderilmemiş ölçüm
        "chw.authTelemetry.pending",
        "chw.analytics.pending",
    ]

    // MARK: - Karar + uygulama

    /// Bu anahtar hesap değişiminde silinir mi? KORUNAN her zaman yener.
    static func hesapKapsamli(_ anahtar: String) -> Bool {
        if korunanAnahtarlar.contains(anahtar) { return false }
        if hesapAnahtarlari.contains(anahtar) { return true }
        return hesapOnEkleri.contains { anahtar.hasPrefix($0) }
    }

    /// Cihazdaki hesap DEĞİŞTİYSE önceki hesabın izlerini siler.
    /// İlk kez görülen cihazda (ya da bu sürüme ilk yükseltmede) hiçbir şey
    /// silinmez — yalnız imza yazılır; oyuncunun kendi verisi durur.
    @discardableResult
    static func hesapDegistiyseTemizle(uid: String) -> Int {
        let d = UserDefaults.standard
        let onceki = d.string(forKey: sonHesapAnahtari)
        guard onceki != uid else { return 0 }
        d.set(uid, forKey: sonHesapAnahtari)
        guard let onceki, !onceki.isEmpty else { return 0 }
        let silinen = temizle()
        // Sessiz düşme yok: sıklık ancak sayılırsa ölçülebilir (geçmiş
        // ölçülemez, gelecek ölçülür). uid GÖNDERİLMEZ — yalnız sayı.
        FunnelTelemetry.shared.emit(.accountSwitch, props: ["wiped": String(silinen)])
        return silinen
    }

    /// HESAP kapsamlı her anahtarı siler; KORUNAN'a dokunmaz.
    @discardableResult
    static func temizle() -> Int {
        let d = UserDefaults.standard
        var silinen = 0
        for anahtar in d.dictionaryRepresentation().keys where hesapKapsamli(anahtar) {
            d.removeObject(forKey: anahtar)
            silinen += 1
        }
        return silinen
    }
}
