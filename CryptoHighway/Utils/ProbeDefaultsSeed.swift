//
//  ProbeDefaultsSeed.swift
//  CryptoHighway
//
//  ÖLÇÜM ALTYAPISI — `-seedProbeDefaults` (DEBUG-only, 2026-08-17)
//
//  ═══ NEDEN VAR ═════════════════════════════════════════════════════════════
//  Planın kanıt yasası: *"rapor metin değil GÖRÜNTÜDÜR"*. Ama kimlik arkasındaki
//  yüzeylerin (Purchase / Packs / Gold / Activity …) simülatörde karesi
//  alınamıyordu ve tek görsel doğrulama yolu The Reader'ın telefonuydu — yani
//  yasa fiilen bir insana bağımlıydı.
//
//  `-fbCustomToken` oturumu kuruyor (`SessionManager:99`) AMA yetmiyor: oturum
//  kurulduktan sonra ekranı İLK-AÇILIŞ PERDELERİ kapatıyor (kapatılamaz
//  disclaimer + welcome carousel + coachmark turu). 2026-08-17'de ölçüldü:
//  token basıldı, oturum açıldı, kare yine disclaimer'ı gösterdi.
//
//  F0-A ölçüm turunda bu, elle `UserDefaults` tohumlamasıyla çözülmüştü — ama
//  o reçete HİÇBİR YERDE YAZILI DEĞİLDİ, yani her seferinde yeniden keşif
//  gerekiyordu. Bu dosya o boşluğu kapatıyor.
//
//  ═══ NEDEN SWIFT'TE, SCRIPT'TE DEĞİL ══════════════════════════════════════
//  Anahtarları bir shell script'ine liste olarak yazmak BAYATLAR: yeni bir
//  `CoachmarkScreen` case'i eklenince liste onu görmez ve tur sessizce
//  perdeyi geri getirir — kapsam kaybının en sessiz biçimi. Burada tamlığı
//  `CoachmarkScreen.allCases` GARANTİ EDİYOR: enum büyürse tohum da büyür.
//
//  ═══ SÖZLEŞME ══════════════════════════════════════════════════════════════
//  · YALNIZ `#if DEBUG` — Release'e derlenmez, cihaz/yayın davranışı DEĞİŞMEZ.
//  · YALNIZ "görüldü" bayrakları yazılır. Oyun verisi, bakiye, sahiplik,
//    doktrin ya da izin durumu ASLA yazılmaz — tohum bir hesabı zenginleştirmez,
//    yalnız ANLATIM PERDELERİNİ susturur. (Aksi hâlde ölçüm kirlenir ve
//    "kostümsüz hâl" gibi turlar yalan söyler.)
//  · Idempotent: iki kez koşmak bir kez koşmakla aynı.
//
//  ═══ KULLANIM ══════════════════════════════════════════════════════════════
//    bash ../CryptoH1/CryptoHighwayServer/scripts/mint-sim-token.sh
//    xcrun simctl terminate <sim> com.pcs.cryptohighway
//    xcrun simctl launch <sim> com.pcs.cryptohighway \
//      -fbCustomToken "$(cat .sim-token)" -seedProbeDefaults -noPushPrompt \
//      -uiProbe store
//
//  ⚠ İLK KOŞUDA perde yine görünebilir: tohum uygulama AÇILIRKEN yazılır,
//  perdelerin kararı ise aynı açılışta okunmuş olabilir. Reçete bu yüzden
//  İKİ AŞAMALI: bir kez `-seedProbeDefaults` ile başlat, `terminate` et,
//  sonra ölçüm koşusunu yap. Script bunu zaten böyle yapıyor.
//

import Foundation

enum ProbeDefaultsSeed {
    /// Launch-arg verilmişse anlatım perdelerini "görüldü" işaretler.
    /// Release'de gövdesi BOŞTUR.
    static func applyIfRequested() {
        #if DEBUG
        guard ProcessInfo.processInfo.arguments.contains("-seedProbeDefaults") else { return }
        let d = UserDefaults.standard

        // 1) Kapatılamaz compliance disclaimer (`DisclaimerViewModel:21`).
        d.set(true, forKey: "hasSeenFirstLaunchDisclaimer")
        // 🔴 [94] POLİTİKA SÜRÜMÜ (2026-09-04): `hasSeen` yetmiyordu — sunucu
        // `policyVersion` gönderiyor ve `policy.seenVersion` küçükse disclaimer
        // MEŞRU olarak yeniden açılıyor ("materyal değişiklik"). Probe bu
        // yüzden `leaderboard` karesinde disclaimer gösterdi (ölçüldü: simde
        // seenVersion=1, sunucu daha büyük). Tohum sürümü yüksek yazar ki
        // ölçüm koşusu yeniden-onay perdesine takılmasın. Yalnız DEBUG +
        // `-seedProbeDefaults` — gerçek oyuncunun yeniden-onay akışına ETKİSİ YOK.
        d.set(9_999, forKey: DisclaimerViewModel.gorulenSurumAnahtari)

        // 2) Welcome carousel (`WelcomeCarouselHost:27-28`) — `pending` de
        //    temizlenir, yoksa disclaimer kapanışında kuyruktan geri gelir.
        d.set(true, forKey: "welcomeCarouselShown")
        d.set(false, forKey: "welcomeCarouselPending")

        // 3) TÜM coachmark turları. Anahtar formatı `CoachmarkEngine:460-461`
        //    ile BİREBİR: `coach_<rawValue>_done`. Liste ELLE YAZILMIYOR —
        //    `allCases` üzerinden dönüyor ki yeni bir tur eklenince tohum onu
        //    kendiliğinden kapsasın.
        for ekran in CoachmarkScreen.allCases {
            d.set(true, forKey: "coach_\(ekran.rawValue)_done")
        }

        // 4) 2.0'ın tek seferlik kabuk kartı (M1-B4). Kare koşusunda kart
        //    Classic'in üstünü örterdi ve ölçülen şey kabuk değil kart olurdu.
        //    Tohum bir CEVAP yazar (`classic`), çünkü kartın anahtarı üç hâlli
        //    değil iki hâllidir: boş = sorulmadı, dolu = cevaplandı. Kartın
        //    KENDİ karesi bu tohum olmadan çekilir.
        //    ⚠ `-sk_kart` verilirse bu satır ATLANIR: kartın KENDİ karesi
        //      seedin geri kalanına (disclaimer, coachmark) ihtiyaç duyar
        //      ama kartı kapatmamalıdır. Tek kare için ikinci bir tohum
        //      yazmak iki gerçek üretirdi.
        if !ProcessInfo.processInfo.arguments.contains("-sk_kart") {
            d.set(KabukModu.classic.rawValue, forKey: SKKabukKarti.anahtar)
        }

        // İDDİASINI DOĞRULAYAN KAPI: yazdım demek yeterli değil, GERİ OKU.
        // Sessizce başarısız bir tohum, karenin neden perde gösterdiğini
        // saatlerce aratır (bugün tam o yaşandı).
        let disclaimerOK = d.bool(forKey: "hasSeenFirstLaunchDisclaimer")
        let coachOK = CoachmarkScreen.allCases.allSatisfy {
            d.bool(forKey: "coach_\($0.rawValue)_done")
        }
        let kabukKartiOK = !(d.string(forKey: SKKabukKarti.anahtar) ?? "").isEmpty
        print(
            "[ProbeDefaultsSeed] disclaimer=\(disclaimerOK) carousel=\(d.bool(forKey: "welcomeCarouselShown")) "
            + "coachmark=\(coachOK) (\(CoachmarkScreen.allCases.count) tur) kabukKarti=\(kabukKartiOK)"
        )
        #endif
    }
}
