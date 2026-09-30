//
//  ReviewPrompt.swift
//  CryptoHighway
//
//  PUAN İSTEMİ — yalnız KAZANILMIŞ bir andan sonra, asla zorlamayla.
//
//  ═══ KAPATILAN KUSUR ═══════════════════════════════════════════════════════
//  Depoda `SKStoreReviewController` / `requestReview` / `AppStore.requestReview`
//  geçen TEK satır yoktu (2026-08-22'de ölçüldü: `grep -rn "requestReview"
//  --include="*.swift"` → 0 eşleşme, çıkış 1). Yani App Store puanı isteyen
//  hiçbir yol yoktu.
//
//  ⚠ Ölçüm sırasında tırnaksız `--include=*.swift` zsh'te "no matches found"
//  ile ÖLDÜ ve yine de **çıkış 0** verdi — yani "hiç çağrı yok" ile "grep hiç
//  koşmadı" aynı şekle sahipti ([[feedback-vakum-basari]]). Sıfır iddiası
//  tırnaklı tekrar koşturularak doğrulandı.
//
//  NEDEN ÖNEMLİ: yıldız sayısı ve puan adedi App Store sıralamasının ücretsiz
//  girdisidir. İstemi olmayan bir uygulama yalnız KENDİLİĞİNDEN puan verecek
//  kadar öfkeli ya da coşkulu oyuncuyu toplar; ortadaki memnun kitle sessiz
//  kalır. Bu, dağıtım denkleminin bedava terimini sıfırda tutmaktır.
//
//  ═══ NEDEN "KAZANIM" ŞARTI — SÜS DEĞİL, MEKANİK ════════════════════════════
//  Apple istemi yılda **3 kez** gösterir ve fazlasını SESSİZCE yutar. Yani
//  istem bir düğme değil, TÜKENEN BİR BÜTÇEDİR. Kötü anda harcanan istem geri
//  gelmez: oyuncu likidasyon yemişken sorarsan hem düşük puan alırsın hem de
//  yılın üç hakkından birini yakarsın. Bu yüzden buradaki her kapı bütçeyi
//  korumak içindir, nezaket için değil.
//
//  Deponun kendi yasası da aynı yere bakıyor: oyuncunun İSTEMEDİĞİ bir anda
//  ekrana gelen her şey `CelebrationExclusion.quietForAutoPresent` okur
//  (o dosyanın "YENİ TÖREN HOST'U YAZIYORSAN" bloğu, MEKANİZMA 1). Sistem
//  puan sayfası da tam olarak böyle bir yüzeydir.
//
//  ═══ TASARIM KARARLARI (ve neden başka türlü değil) ════════════════════════
//
//  1) `ClosePopDedup` YENİDEN KULLANILMADI — bilerek.
//     `PnLCelebrationOverlay`de hazır bir kapanış-dedup'ı var ve aynı işi
//     yapıyor gibi görünüyor. AMA `ClosePopDedup.shouldSkip(_:)` SAF DEĞİL:
//     çağrıldığı anda `seen[id] = now` yazar, yani TEK TÜKETİMLİDİR. Buradan
//     çağırsaydık ilk tüketen biz olurduk ve kutlama overlay'i kendi
//     pop'unu "zaten görüldü" sanıp YUTARDI — puan istemi eklemek $+5
//     kutlamasını söndürürdü. Bu yüzden bağımsız, kendi sözlüğümüz var.
//
//  2) SwiftUI observation YOK — imperatif okuma.
//     `CelebrationExclusion` / `SessionHeatTracker` deseni. LFA'da tap başına
//     invalidation üretmemek için hiçbir store observe edilmez; her şey
//     NotificationCenter + UserDefaults üzerinden okunur.
//
//  3) `@AppStorage` yerine `UserDefaults.standard`.
//     `@AppStorage` bir View/ObservableObject property wrapper'ıdır; bu dosya
//     ikisi de değil (ve olsaydı madde 2'yi çiğnerdi). Wrapper'ın ALTINDAKİ
//     depo aynıdır: anahtarlar `Key` altında AÇIKÇA yayımlanır, dolayısıyla
//     herhangi bir view `@AppStorage(ReviewPrompt.Key.earnedMoments)` ile aynı
//     sayacı okuyabilir. Deponun kendi idiyomu da bu (`MantraVault`,
//     `EffectsSettings` doğrudan `UserDefaults.standard` kullanır).
//
//  4) Sahne çözümü `connectedScenes.first` DEĞİL.
//     `AppleSignInDelegate`in 25 canlı hatayla öğrendiği ders: `connectedScenes`
//     bir **Set**'tir, SIRASIZ — arka plandaki bir sahne dönebilir ve orada
//     hiçbir şey sunulamaz. Burada ön planda AKTİF sahne aranır, bulunamazsa
//     istem HARCANMADAN ertelenir (bütçe yanmaz).
//
//  5) Metin YOK. Sistem sayfasının tamamını Apple çizer; uygulama tek kelime
//     koyamaz. Bu yüzden bu dosya EN/TR sözlüğe hiçbir anahtar eklemez —
//     lock-step ihlali imkânsızdır.
//

//  6) `@MainActor` BİLEREK YOK — `SessionHeatTracker`/`CelebrationExclusion`
//     deseni. O dosyanın kendi notu gerekçeyi yazıyor: bu yardımcılar plain
//     tutulur ki main-thread kutlama closure'larından (asyncAfter / `.main`
//     kuyruklu gözlemciler) izolasyon hatası olmadan çağrılabilsinler. Tüm
//     giriş noktaları zaten main thread'dedir; tek istisna aşağıda `AppStore`
//     çağrısında AÇIKÇA işaretlenmiştir.
//

import Foundation
import StoreKit
import UIKit

enum ReviewPrompt {

    // MARK: - Kalıcı sayaçlar (ömürlük)

    /// UserDefaults anahtarları AÇIKÇA yayımlanır ki bir view gerekirse
    /// `@AppStorage(ReviewPrompt.Key.earnedMoments)` ile aynı sayacı okusun.
    enum Key {
        /// Ömürlük KAZANIM sayısı (kârlı kapanış + açılan başarım).
        static let earnedMoments = "reviewPrompt.earnedMoments"
        /// Ömürlük gerçekten SORULAN istem sayısı.
        static let asksTotal = "reviewPrompt.asksTotal"
        /// Son 365 günde sorulan istemlerin zaman damgaları (epoch, [Double]).
        static let askTimestamps = "reviewPrompt.askTimestamps"
        /// Son ACI (likidasyon) anı — epoch. Acının hemen ardından sorulmaz.
        static let lastHurtAt = "reviewPrompt.lastHurtAt"
    }

    // MARK: - Eşikler
    //
    // Hepsi Apple'ın 3/yıl bütçesini korumak için; sayılar keyfî değil,
    // gerekçesi yanında yazılı.

    /// İlk istemden önce gereken ömürlük kazanım sayısı.
    /// NEDEN 12: tek bir şanslı kapanış "bağlanmış oyuncu" demek değildir.
    /// Oyuncunun oyuna DÖNDÜĞÜNÜ gösteren bir derinlik eşiği gerekiyor.
    private static let minEarnedMoments = 12

    /// İki istem arası en az süre.
    /// NEDEN 45 gün: yılda 3 hak var; 45 gün aralık, üç hakkın yılın tamamına
    /// yayılmasını garanti eder (3 × 45 = 135 gün < 365).
    private static let minSecondsBetweenAsks: TimeInterval = 45 * 86_400

    /// Kendi yıllık tavanımız — Apple'ınkiyle AYNI (3). Fazlası zaten sessizce
    /// yutulur; saymak "sorduk sanıyorduk ama gösterilmedi" körlüğünü kapatır.
    private static let maxAsksPerYear = 3

    /// Likidasyondan sonra susma süresi.
    /// NEDEN VAR: bu oyunun 1. kuralı "it is going to hurt more". Acının
    /// ardından puan istemek hem düşük puan toplar hem yılın hakkını yakar.
    private static let hurtCooldown: TimeInterval = 20 * 60

    /// Bir kazanımdan sonra istemin inmesi için beklenen süre — kutlama
    /// bitsin, ekran boşalsın diye. (RealizePop + finisher süpürmesi.)
    private static let settleDelay: TimeInterval = 4.0

    /// Ortam sakinleşmezse kaç kez daha denenir. SINIRLI olması şart:
    /// sınırsız yeniden planlama, hiç sönmeyen bir zamanlayıcı bırakırdı.
    private static let maxSettleRetries = 3

    // MARK: - Kazanım sebepleri

    /// İstemin bağlı olduğu KAZANIM bayrağı. Sebep vermeden istem YOK —
    /// tip sistemi koşulsuz çağrıyı imkânsız kılar.
    enum EarnReason: String {
        /// Kârlı pozisyon kapanışı (likidasyon DEĞİL).
        case profitableClose
        /// Başarım töreni bitti (oyuncu zirveyi gördü, ekran boşaldı).
        case achievementSettled
    }

    /// Kapının verdiği hüküm. `Bool` yerine enum: nöbet ve DEBUG günlüğü
    /// "sorulmadı"nın HANGİ sebeple olduğunu ayırt edebilsin — sessiz
    /// başarısızlık bu depoda en pahalı hata sınıfı.
    enum Outcome: String {
        case asked
        case notEarnedYet
        case tooSoonSinceLastAsk
        case yearlyCapReached
        case sceneNotQuiet
        case tooSoonAfterHurt
        case noForegroundScene
    }

    // MARK: - KAPI — tek çıkış noktası

    /// Puan istemini YALNIZ kazanılmış bir andan sonra sunar.
    ///
    /// `reason` zorunludur ve `EarnReason` tipindedir: bu fonksiyonu bir
    /// kazanım bağlamı olmadan çağırmak DERLENMEZ. "Koşulsuz istem" bu
    /// dosyada bir disiplin sorusu değil, tip hatasıdır.
    @discardableResult
    static func requestReviewIfEarned(reason: EarnReason) -> Outcome {
        let d = UserDefaults.standard
        let now = Date()

        // ── 1. DERİNLİK: yeterince kazanım birikmiş mi?
        let earned = d.integer(forKey: Key.earnedMoments)
        guard earned >= minEarnedMoments else {
            return log(.notEarnedYet, reason, "kazanım \(earned)/\(minEarnedMoments)")
        }

        // ── 2. ACI PENCERESİ: likidasyonun hemen ardından sorulmaz.
        let lastHurt = d.double(forKey: Key.lastHurtAt)
        if lastHurt > 0, now.timeIntervalSince1970 - lastHurt < hurtCooldown {
            return log(.tooSoonAfterHurt, reason, nil)
        }

        // ── 3. BÜTÇE: yıllık tavan + aralık. Pencere HER OKUMADA budanır,
        //    yoksa dizi ömür boyu büyür ve 365 günü aşan damgalar tavanı
        //    yanlışlıkla dolu gösterirdi.
        var stamps = (d.array(forKey: Key.askTimestamps) as? [Double]) ?? []
        let yearAgo = now.timeIntervalSince1970 - 365 * 86_400
        stamps = stamps.filter { $0 > yearAgo }

        guard stamps.count < maxAsksPerYear else {
            d.set(stamps, forKey: Key.askTimestamps)   // budanmış hâli geri yaz
            return log(.yearlyCapReached, reason, "\(stamps.count)/\(maxAsksPerYear)")
        }
        if let last = stamps.max(), now.timeIntervalSince1970 - last < minSecondsBetweenAsks {
            d.set(stamps, forKey: Key.askTimestamps)
            return log(.tooSoonSinceLastAsk, reason, nil)
        }

        // ── 4. SESSİZLİK: MEKANİZMA 1 — auto-present yüzeyi, tören üstüne inmez.
        guard CelebrationExclusion.quietForAutoPresent else {
            return log(.sceneNotQuiet, reason, nil)
        }

        // ── 5. SAHNE: ön planda AKTİF sahne. Yoksa istem HARCANMADAN düşer —
        //    damga yazılmaz, bütçe yanmaz (madde 4, dosya başlığı).
        guard let scene = foregroundScene() else {
            return log(.noForegroundScene, reason, nil)
        }

        // Damga ÖNCE yazılır: `requestReview` senkron dönse de sayfayı asenkron
        // sunar; iki hızlı kazanım arka arkaya gelirse ikisi de "son istem yok"
        // görüp çift sorabilirdi.
        stamps.append(now.timeIntervalSince1970)
        d.set(stamps, forKey: Key.askTimestamps)
        d.set(d.integer(forKey: Key.asksTotal) + 1, forKey: Key.asksTotal)

        // iOS 17.6 taban → `AppStore.requestReview(in:)` (iOS 16+) kullanılır.
        // `SKStoreReviewController.requestReview(in:)` iOS 18'de deprecated.
        //
        // `assumeIsolated`: dosyanın tek `@MainActor` API'si burası. İddia
        // GÜVENLİ çünkü buraya giden HER yol main thread'dedir — gözlemciler
        // `queue: .main` ile kurulur, gecikmeli deneme `DispatchQueue.main`
        // üzerindedir. İddia yanlış olsaydı sessizce yanlış davranmaz, ANINDA
        // trap eder (deponun "sessiz başarısızlık en pahalısıdır" yasası).
        MainActor.assumeIsolated {
            AppStore.requestReview(in: scene)
        }

        return log(.asked, reason, nil)
    }

    // MARK: - Kazanım kaydı

    /// Bir kazanımı ömürlük sayaca işler ve güncel değeri döndürür.
    /// İstemi KENDİ BAŞINA tetiklemez — derinlik ile sunum ayrı tutulur.
    @discardableResult
    static func registerEarnedMoment(_ reason: EarnReason) -> Int {
        let d = UserDefaults.standard
        let n = d.integer(forKey: Key.earnedMoments) + 1
        d.set(n, forKey: Key.earnedMoments)
        #if DEBUG
        print("[ReviewPrompt] kazanım #\(n) ← \(reason.rawValue)")
        #endif
        return n
    }

    /// Likidasyon anını damgalar — `hurtCooldown` boyunca istem susar.
    static func registerHurt() {
        UserDefaults.standard.set(Date().timeIntervalSince1970, forKey: Key.lastHurtAt)
    }

    // MARK: - Kendi kendine bağlanma (NotificationCenter)

    private static var started = false
    private static var seenCloses: [String: Date] = [:]
    private static let closeDedupTTL: TimeInterval = 30

    /// Gözlemcileri kurar. Idempotent — iki kez çağrılırsa ikinci çağrı no-op.
    ///
    /// ⚠ Bu tek satır uygulamanın açılışında ÇAĞRILMALIDIR (`AppDelegate` ya da
    /// `MainTabView.onAppear`). Çağrılmazsa bu dosya sessizce ölüdür; o yüzden
    /// DEBUG'da kurulum loglanır.
    static func begin() {
        guard !started else { return }
        started = true

        // `queue: .main` ŞART: gövdeler UserDefaults sözlüğüne ve
        // `CelebrationExclusion`a dokunuyor; ikisi de yalnız main thread'den
        // okunur/yazılır (`CelebrationExclusion` dosya başlığı).
        NotificationCenter.default.addObserver(
            forName: .positionClosed, object: nil, queue: .main
        ) { note in
            handlePositionClosed(note)
        }

        NotificationCenter.default.addObserver(
            forName: .achievementCelebrationEnded, object: nil, queue: .main
        ) { _ in
            registerEarnedMoment(.achievementSettled)
            // Tören ZATEN bitti (host `achievementActive`i temizleyip bu
            // bildirimi attı) → ekran boş, kısa bir nefes yeter.
            armAsk(reason: .achievementSettled, after: 0.8)
        }

        #if DEBUG
        print("[ReviewPrompt] gözlemciler kuruldu")
        #endif
    }

    private static func handlePositionClosed(_ note: Notification) {
        guard let p = note.object as? PnLClosePayload else { return }

        // LİKİDASYON = ACI. Kazanım değil; üstelik istemi susturur.
        if (p.closeReason ?? "").buyukHarf(.kod) == "LIQUIDATION" {
            registerHurt()
            return
        }
        guard p.pnlUsd > 0 else { return }   // zararla/başabaş kapanış kazanım değil

        // ── BAĞIMSIZ DEDUP (dosya başlığı, madde 1).
        // Aynı kapanış iki kaynaktan yayınlanıyor (WS `positionClosedDetail` +
        // view/VM close akışı). `ClosePopDedup` TÜKETİCİDİR, çağıramayız.
        if let id = p.positionId {
            let now = Date()
            seenCloses = seenCloses.filter { now.timeIntervalSince($0.value) < closeDedupTTL }
            if let last = seenCloses[id], now.timeIntervalSince(last) < closeDedupTTL {
                return
            }
            seenCloses[id] = now
        }

        registerEarnedMoment(.profitableClose)
        armAsk(reason: .profitableClose, after: settleDelay)
    }

    /// Kutlama sönsün diye bekletip dener; ortam hâlâ meşgulse SINIRLI sayıda
    /// yeniden planlar. Sınır olmasaydı hiç sönmeyen bir zamanlayıcı kalırdı.
    private static func armAsk(reason: EarnReason, after delay: TimeInterval, retry: Int = 0) {
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
            let outcome = requestReviewIfEarned(reason: reason)
            if outcome == .sceneNotQuiet, retry < maxSettleRetries {
                armAsk(reason: reason, after: 2.5, retry: retry + 1)
            }
        }
    }

    // MARK: - Yardımcılar

    /// Ön planda AKTİF sahne. `connectedScenes.first` KULLANILMAZ — Set sırasız
    /// (`AppleSignInDelegate` gerekçesi).
    private static func foregroundScene() -> UIWindowScene? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first { $0.activationState == .foregroundActive }
    }

    @discardableResult
    private static func log(_ o: Outcome, _ r: EarnReason, _ detay: String?) -> Outcome {
        #if DEBUG
        print("[ReviewPrompt] \(o.rawValue) ← \(r.rawValue)\(detay.map { " (\($0))" } ?? "")")
        #endif
        return o
    }
}
