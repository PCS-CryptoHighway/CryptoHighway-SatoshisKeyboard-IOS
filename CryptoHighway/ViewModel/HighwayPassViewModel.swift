//
//  HighwayPassViewModel.swift
//  CryptoHighway
//
//  FAZ-3 — Highway Pass okuma + claim VM'i. Server-authoritative: home tek
//  kaynak; claim tetikler, sonuç geri gelince home yeniden çekilir (claimed
//  durumu server'dan). Kutlama+ses burada (QuestHome/DailyChallenge deseni);
//  bakiye tazeleme (userVM.refreshAfterAction) VIEW'ın onGold callback'inde.
//
//  Karanlık uyum: SEASON_ENABLED kapalıyken /season/home available:false →
//  home boş → tüm yüzeyler ve giriş noktaları görünmez.
//

import Combine
import Foundation
import SwiftUI  // 13.2 hex göçü: `Color.<token>Hex` sabitleri için

@MainActor
final class HighwayPassViewModel: ObservableObject {
    static let shared = HighwayPassViewModel()

    @Published private(set) var home: SeasonHomeData?
    @Published private(set) var isLoading = false
    /// Şu an claim edilen "tier:track" (buton spinner/disable için). "ALL" = claim-all.
    @Published private(set) var claimingKey: String?
    /// Kısa süreli "az önce claim edildi" morph anahtarı.
    @Published private(set) var justClaimedKey: String?

    private var lastFetch: Date?
    private var cancellables = Set<AnyCancellable>()
    /// X162: talep/olay sonrası `fetch()` uçuştaki `fetchIfStale` okumasıyla üst üste biner;
    /// yalnız EN SON çıkan okumanın yanıtı yazar (eski yanıt talep öncesi hâli geri getirmez).
    private var sira = SKYanitSirasi()

    private init() {}

    var available: Bool { home?.available == true }

    func fetchIfStale() {
        if let lastFetch, Date().timeIntervalSince(lastFetch) < 30 { return }
        fetch()
    }

    func fetch(showLoading: Bool = true) {
        let n = sira.basla("home")
        lastFetch = Date()
        if showLoading { isLoading = true }
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token -> AnyPublisher<SeasonHomeResponse, Error> in
                SeasonService.shared.getHome(bearerToken: token)
                    .mapError { $0 as Error }
                    .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                guard let self, self.sira.yazar("home", n) else { return }
                self.isLoading = false // sessiz düş — yüzey karanlık kalır
            } receiveValue: { [weak self] response in
                guard let self, self.sira.yazar("home", n) else { return }
                self.home = response.data
                self.isLoading = false
                // SIRA ÖNEMLİ (adversarial-verify): coronation ÖNCE (purchaseAscensionActive
                // set eder) → tek response hem tier-up hem premium-flip taşırsa checkTierUp'ın
                // achievement'ı exclusion guard'a takılıp .purchaseAscensionEnded'de replay olur
                // (çift full-screen kutlama YOK). Tersinde achievement açılıp coronation üstüne binerdi.
                self.checkPremiumUnlock(response.data)
                self.checkTierUp(response.data)
            }
            .store(in: &cancellables)
    }

    /// TIER UP — XP bir tier sınırını geçince (battle-pass'in kanonik dopamine
    /// anı). CLAIM zaten kutlanıyordu; asıl "yükseldin" anı (gameplay XP'siyle
    /// sınırı aşmak) sessizdi. Zirve KUŞANILAN DOKTRİNİN sesiyle mühürlenir:
    /// achievement host milestone → worn.sting (davul/örs/fırtına) + ışık bloom +
    /// doktrin felsefe satırı + accent. Karakter (doktrin) her tırmanışta ismiyle
    /// anılır → bağ. Per-season baseline (ilk görüşte sessiz seed → sahte patlama
    /// yok); available:false iken hiç dokunmaz (karanlık = sıfır iz).
    private func checkTierUp(_ data: SeasonHomeData) {
        guard data.available, let season = data.season, let progress = data.progress
        else { return }
        let key = "highwaySeenTier.\(season.code)"
        let defaults = UserDefaults.standard
        let tier = progress.tier

        // İlk görüş: sessiz seed (mevcut oyuncu update'inde 0→N sahte patlaması yok).
        guard defaults.object(forKey: key) != nil else {
            defaults.set(tier, forKey: key)
            return
        }
        let seen = defaults.integer(forKey: key)
        guard tier > seen else {
            if tier != seen { defaults.set(tier, forKey: key) } // sezon reset → sessiz düşür
            return
        }
        defaults.set(tier, forKey: key)

        let worn = IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")
        let header: String = worn.map { String(format: AppLocale.t("pass.cer.header.worn"), $0.title, tier) }
            ?? String(format: AppLocale.t("pass.cer.header.plain"), tier)
        let voice: String = {
            switch worn {
            case .bushido: return String(format: AppLocale.t("pass.cer.bushido"), tier)
            case .tempest: return String(format: AppLocale.t("pass.cer.tempest"), tier)
            case .tetsu:   return String(format: AppLocale.t("pass.cer.tetsu"), tier)
            // Görsel tur 3 (2026-08-10) — "Tier N reached." gövdeden atıldı:
            // başlık zaten "Tier N Reached", eyebrow zaten "TIER N"; aynı cümle
            // art arda üç kez okunuyordu (şablon-kopya pürüzü).
            case .none:    return AppLocale.t("pass.cer.plain")
            }
        }()
        let color = worn.map { colorHex($0) } ?? Color.brandGoldHex

        NotificationCenter.default.post(
            name: .achievementUnlocked,
            object: AchievementUnlockPayload(
                id: "season-tierup-\(season.code)-\(tier)",
                title: AppLocale.t("pass.notif.tierUp", tier),
                description: voice,
                categoryColor: color,
                icon: "chevron.up.circle.fill",
                headerLabel: header,
                isMilestone: true
            )
        )
    }

    /// PREMIUM UNLOCK — ödenen otoban şeridi false→true olunca (ownership flip)
    /// dönüşte TAÇLA açılır (conversion/return payoff; premium satın-alması sessizce
    /// premium=true'ya döner, asıl "şeridin açıldı" anı kutlanmıyordu). checkTierUp
    /// deseniyle aynı: ilk görüş sessiz seed (sahte patlama yok), available:false iken
    /// dokunma (karanlık = sıfır iz), per-season key. Satın-alma coronation'ı oynuyorsa
    /// ERTELENİR (seed yazılmaz → sonraki SESSİZ dönüşte patlar; çift tören yok).
    private func checkPremiumUnlock(_ data: SeasonHomeData) {
        guard data.available, let season = data.season, let progress = data.progress
        else { return }
        let key = "highwaySeenPremium.\(season.code)"
        let defaults = UserDefaults.standard
        let owned = progress.premium

        // İlk görüş: sessiz seed (mevcut sahibin update'inde sahte tören yok).
        guard defaults.object(forKey: key) != nil else {
            defaults.set(owned, forKey: key)
            return
        }
        let seen = defaults.bool(forKey: key)
        guard owned, !seen else {
            if seen != owned { defaults.set(owned, forKey: key) } // premium değişti → sessiz senkron
            return
        }
        // Satın-alma töreni oynuyorsa ertele (seed YAZMA → sonraki sessiz dönüşte patlar).
        guard !CelebrationExclusion.purchaseAscensionActive else { return }
        defaults.set(true, forKey: key)

        // MONEY IN — Ryu: premium şerit TAÇLA açılır. accentHex worn doktrin / amber —
        // brandGold KULLANILMAZ (earned-only). Title saf statü (compliance, virtual).
        let worn = IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")
        let ascHex = worn?.accentHex ?? Color.brandAmberBrightHex
        NotificationCenter.default.post(
            name: .purchaseAscension,
            object: PurchaseAscensionPayload(
                title: AppLocale.t("pass.unlocked.title"),
                subtitle: AppLocale.t("pass.unlocked.sub"),
                accentHex: ascHex,
                rank: 2,
                isSpend: true  // satın alınmış premium'un taçlanması — Order-witness
            )
        )
    }

    /// İŞLEV #9 — sessiz claim düşüşleri konuşur (guard-toast grameri):
    /// azar yok, kayıp iması yok; global .showInAppToast host'u reuse edilir.
    private static func postClaimGuardToast(title: String, message: String) {
        HapticManager.fire(.warning)
        NotificationCenter.default.post(
            name: .showInAppToast,
            object: nil,
            userInfo: [
                "title": title,
                "message": message,
                "icon": "seal",
                "color": Color.statusRehberHex,
            ]
        )
    }

    private func colorHex(_ set: IdentitySet) -> String {
        switch set {
        // 🔴 HAM HEX KOPYASI SÖKÜLDÜ (2026-09-13, G-serisi).
        // Kimlik doktrini renkleri (BUSHIDO/TEMPEST/TETSU) depoda SEKİZ dosyada
        // elle kopyalanmıştı. `kanon_hex_guard` bunları göremiyordu ÇÜNKÜ kanonda
        // yoktu: kopya tespiti kanona bağlı ve kanon eksikti. Üçü `Color.swift`e
        // alınınca nöbet AYNI GÜN 15 kopya saydı.
        // Renkler DEĞİŞMEDİ; yalnız kaynak tekilleşti.
        case .bushido: return KimlikRenkleri.bushido
        case .tempest: return KimlikRenkleri.tempest
        case .tetsu:   return KimlikRenkleri.tetsu
        }
    }

    /// Tek tier claim. Başarıda ses+kutlama (VM) + home yenileme; `onGold`
    /// VIEW'da cüzdanı tazeler (BalanceDeltaWatcher +N GOLD toast'ı bedava).
    func claim(tier: Int, track: String, onGold: @escaping (Int) -> Void) {
        let key = "\(tier):\(track)"
        guard claimingKey == nil else { return }
        claimingKey = key
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token -> AnyPublisher<SeasonClaimResponse, Error> in
                SeasonService.shared.claim(tier: tier, track: track, bearerToken: token)
                    .mapError { $0 as Error }
                    .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.claimingKey = nil
                if case .failure = completion {
                    Self.postClaimGuardToast(
                        title: AppLocale.t("pass.err.title"),
                        message: AppLocale.t("pass.err.one")
                    )
                }
            } receiveValue: { [weak self] response in
                guard let self else { return }
                self.claimingKey = nil
                let gold = response.data.reward?.deltaGold ?? 0
                if response.data.claimed {
                    let isMax = tier == (self.home?.season?.maxTier ?? 0)
                    self.celebrate(
                        title: String(format: AppLocale.t("pass.claim.one"), tier),
                        detail: gold > 0
                            ? String(format: AppLocale.t("pass.claim.gold"), formattedQuantity(gold, dil: AppLocale.paraDili))
                            : AppLocale.t("pass.claim.plain"),
                        track: track,
                        milestone: isMax,
                        idSuffix: key
                    )
                    self.justClaimedKey = key
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) { [weak self] in
                        if self?.justClaimedKey == key { self?.justClaimedKey = nil }
                    }
                    onGold(gold)
                } else {
                    // 🔴 SESSİZ 200 (2026-08-23). Yukarıdaki `.failure` kolu
                    // AĞ hatasını konuşturuyor; ama sunucu bu dalı HATA olarak
                    // DÖNDÜRMÜYOR. `season.service.claimReward` yorumu birebir:
                    // *"Hiçbir adayda alınmamış kopya kalmadıysa bu bir HATA
                    // değil, bir DURUMDUR … çağıran taraf 409 görmez"* →
                    // `{ claimed: false, alreadyClaimed: true }` ile HTTP 200.
                    // Diğer TÜM dallar `throw` eder, yani burada
                    // `claimed == false` ⟺ `alreadyClaimed == true`.
                    //
                    // Eski davranış: spinner durur, kutlama yok, toast yok; hemen
                    // ardındaki `fetch` node'u claimable→claimed'e çevirir. Ödenmiş
                    // şeritte parlayan bir düğüm SESSİZCE griye dönüyordu — bu,
                    // "ödülüm gitti" diye okunan tam o an.
                    Self.postClaimGuardToast(
                        title: AppLocale.t("pass.none.title"),
                        message: AppLocale.t("pass.none.one")
                    )
                }
                self.fetch(showLoading: false) // claimed durumu server'dan
                // 🔴 PULSE DÖNGÜSÜ (2026-08-17, plan §2B "turun kesintisizliği").
                // `fetch` YALNIZ bu VM'i tazeler → rozet söner. Ama defterin
                // "topladın, hemen yenisi var" turu DİĞER kaynakların da
                // tazelenmesini ister ve o tur `.gameActionPerformed` ile
                // dönüyor (PulseLedger.activate 2. blok, 1 sn debounce).
                // Bu sinyal dosyada HİÇ YOKTU: Quest ve DailyChallenge atıyor,
                // DailyReturn `.dailyReturnSceneDismissed` ile karşılıyor —
                // sezon kademesi claim edildiğinde tur SESSİZCE KOPUYORDU.
                NotificationCenter.default.post(name: .gameActionPerformed, object: nil)
            }
            .store(in: &cancellables)
    }

    /// Tüm claimable tier'ları topla — retro-unlock kaskadı (server sıralı+idempotent).
    func claimAll(onTotal: @escaping (Int) -> Void) {
        guard claimingKey == nil else { return }
        claimingKey = "ALL"
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token -> AnyPublisher<SeasonClaimAllResponse, Error> in
                SeasonService.shared.claimAll(bearerToken: token)
                    .mapError { $0 as Error }
                    .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.claimingKey = nil
                if case .failure = completion {
                    Self.postClaimGuardToast(
                        title: AppLocale.t("pass.err.title"),
                        message: AppLocale.t("pass.err.many")
                    )
                }
            } receiveValue: { [weak self] response in
                guard let self else { return }
                self.claimingKey = nil
                let granted = response.data.granted.filter { $0.claimed }
                let total = granted.reduce(0) { $0 + ($1.reward?.deltaGold ?? 0) }
                if !granted.isEmpty {
                    self.celebrate(
                        title: String(format: AppLocale.t("pass.claim.many"), granted.count),
                        detail: total > 0 ? String(format: AppLocale.t("pass.claim.manyGold"), "\(total)") : AppLocale.t("pass.claim.manyPlain"),
                        track: "PREMIUM",
                        milestone: true,
                        idSuffix: "all"
                    )
                    onTotal(total)
                } else {
                    // 🔴 SESSİZ 200 — TOPLU KOL (2026-08-23). `claimAll` sunucuda
                    // İKİ ayrı yoldan boş dönebilir ve İKİSİ de HTTP 200'dür:
                    //   · her kalem `alreadyClaimed` (yarış / ikinci cihaz), ve
                    //   · her kalem `throw` etti — `season.service.claimAll`
                    //     döngüsü `catch`te yalnız `logger.warn` yazıp devam eder,
                    //     sonra `{ granted: [] }` döner. TAM BAŞARISIZLIK burada
                    //     TAM BAŞARIYLA AYNI ŞEKLE sahip: 200 + boş liste.
                    // İstemci ikisini AYIRT EDEMEZ (`SeasonClaimAllData` yalnız
                    // `granted` taşır) — bu yüzden metin bir SEBEP UYDURMAZ,
                    // yalnız "bu turda hiçbir kademe alınmadı" der. Alttaki
                    // `fetch` tabloyu tazeler: gerçekten alınmışsa node'lar
                    // griye döner, alınmamışsa claimable kalır ve tekrar denenir.
                    Self.postClaimGuardToast(
                        title: AppLocale.t("pass.none.title"),
                        message: AppLocale.t("pass.none.many")
                    )
                }
                self.fetch(showLoading: false)
                // Aynı gerekçe (claimAll dalı) — toplu claim turu de kapatır.
                NotificationCenter.default.post(name: .gameActionPerformed, object: nil)
            }
            .store(in: &cancellables)
    }

    private func celebrate(
        title: String,
        detail: String,
        track: String,
        milestone: Bool,
        idSuffix: String
    ) {
        // 🔴 SES OTORİTESİ SEREMONİDEDİR — burada ÇİFTLENMEZ (2026-08-23).
        //
        // Burada bir `playEnhanced(.win, haptic: .successPop)` duruyordu ve tek
        // claim'de ÜÇ katman üst üste biniyordu:
        //   1) bu lokal .win + successPop
        //   2) hemen aşağıdaki `.achievementUnlocked` → AchievementCelebrationOverlay
        //      (`worn.sting`/`.rare` + successPop; isMilestone'da `.heavy` +
        //      `.screenShake` + 0.35 sn sonra İKİNCİ bir `.win`)
        //   3) ~1 sn içinde BalanceDeltaWatcher'ın "+N GOLD" `.reward` çanı
        //      (satır 190 yorumu bu toast'ın geleceğini zaten biliyor)
        // claimAll milestone'unda oyuncu tek dokunuşta DÖRT sting işitiyordu.
        //
        // Deponun kendi yazılı kuralı bunu iki yerde uyguluyor:
        //   `View/Main/Streak/StreakHubView.swift` — "Ses/haptik AUTHORITY
        //     seremonidedir; local sting/haptic ÇİFTLENMEZ." (seremoni yolu
        //     VARSA yalnız payload post edilir; lokal ses yalnız seremoni
        //     yolunun OLMADIĞI dalda çalar)
        //   `ViewModel/VIPViewModel.swift` — "Sesi tek kaynağa bırak: …
        //     Buradaki ayrı equipPrimal ÜÇÜNCÜ katmandı → üst üste binme."
        //
        // Sessizlik riski YOK: host payload'ı DÜŞÜRMEZ, ERTELER
        // (`AchievementCelebrationOverlay.present` guard'ı `pendingPayload`a
        // atar; `.purchaseAscensionEnded` / `.dailyReturnSceneDismissed` /
        // `omegatsuResult` onChange eksenleri replay eder) — ses seremoniyle
        // birlikte, gecikmeli de olsa MUTLAKA gelir.
        let payload = AchievementUnlockPayload(
            id: "season-claim-\(idSuffix)",
            title: title,
            description: detail,
            categoryColor: track == "PREMIUM" ? Color.tierPremiumHex : Color.brandGoldHex,
            icon: "flag.checkered",
            headerLabel: AppLocale.t("pass.cer.footer"),
            isMilestone: milestone
        )
        NotificationCenter.default.post(name: .achievementUnlocked, object: payload)
    }
}
