//
//  QuestHomeViewModel.swift
//  CryptoHighway
//
//  Dalga 12 (FAZ-2 quest-engine v1) — günlük görev durumu. Server tek
//  karar mercii (QUESTS_ENABLED + tanım active); available:false iken
//  Activity'de SIFIR iz (self-gating, dark-launch uyumu).
//

import Combine
import Foundation

@MainActor
final class QuestHomeViewModel: ObservableObject {
    static let shared = QuestHomeViewModel()

    @Published private(set) var home: QuestHomeData?
    @Published private(set) var claimingCode: String?
    /// Satır-içi claim kutlaması: az önce claim edilen görev kodu (1.6s).
    @Published private(set) var justClaimedCode: String?

    private var lastFetch: Date?
    private var cancellables = Set<AnyCancellable>()
    /// X162: talep/olay sonrası `fetch()` uçuştaki `fetchIfStale` okumasıyla üst üste biner;
    /// yalnız EN SON çıkan okumanın yanıtı yazar (eski yanıt talep öncesi hâli geri getirmez).
    private var sira = SKYanitSirasi()

    private init() {}

    func fetchIfStale() {
        if let lastFetch, Date().timeIntervalSince(lastFetch) < 60 { return }
        fetch()
    }

    func fetch() {
        let n = sira.basla("home")
        lastFetch = Date()
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token -> AnyPublisher<QuestHomeResponse, Error> in
                QuestService.shared.getHome(bearerToken: token)
                    .mapError { $0 as Error }
                    .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { _ in
                // Sessiz düş — görevler kritik yol değil; şerit görünmez kalır.
            } receiveValue: { [weak self] response in
                guard let self, self.sira.yazar("home", n) else { return }
                self.home = response.data
            }
            .store(in: &cancellables)
    }

    func claim(_ code: String) {
        guard claimingCode == nil else { return }
        claimingCode = code
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token -> AnyPublisher<QuestClaimResponse, Error> in
                QuestService.shared.claim(code: code, bearerToken: token)
                    .mapError { $0 as Error }
                    .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] result in
                if case .failure(let error) = result {
                    self?.claimingCode = nil
                    // İŞLEV #3 — sessiz yutma yerine dürüst degraded sinyal
                    // (guard-toast grameri; azar yok, kayıp iması yok).
                    SFXManager.shared.playEnhanced(ActionSound.error, haptic: .warning)
                    let appError = ErrorMapper.toAppError(error)
                    if appError.code == .accountLinkRequired {
                        // Misafir köprüsü — kapı İLERLETİR: dürüst sebep +
                        // LinkAccountSheet (alert sözleşmesi; T0-8 dersi).
                        NotificationCenter.default.post(
                            name: .showInAppToast,
                            object: nil,
                            userInfo: [
                                "title": AppLocale.t("guest.claim.gateTitle"),
                                "message": AppLocale.t("errors.backend.accountLinkRequired"),
                                "icon": "person.crop.circle.badge.exclamationmark",
                                "color": RenkHex.statusRehber,
                            ]
                        )
                        // `object` = duvarı açan yüzeyin adı (PK-surec-09) —
                        // etiketsiz post, dört rayı tek isimsiz sayıya düşürüp
                        // "hangi ray tıkandı"yı ölçülemez kılıyordu. Olay
                        // BURADA basılmaz: tek sayım noktası AccountLinkBridge.
                        NotificationCenter.default.post(
                            name: .presentAccountLink,
                            object: "quest_home"
                        )
                        return
                    }
                    NotificationCenter.default.post(
                        name: .showInAppToast,
                        object: nil,
                        userInfo: [
                            "title": AppLocale.t("quest.claim.failTitle"),
                            "message": AppLocale.t("quest.claim.failBody"),
                            "icon": "seal",
                            "color": RenkHex.statusRehber,
                        ]
                    )
                }
            } receiveValue: { [weak self] response in
                guard let self else { return }
                claimingCode = nil
                if response.data.claimed {
                    // Yeni yüzey ses sözleşmesi: playEnhanced + ödül haptic'i.
                    SFXManager.shared.playEnhanced(.success, haptic: .successPop)
                    AnalyticsManager.shared.track("quest_claimed", props: ["quest": code])
                    justClaimedCode = code
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) { [weak self] in
                        if self?.justClaimedCode == code { self?.justClaimedCode = nil }
                    }
                    maybeCelebrateBoardCleared(claimedCode: code)
                }
                // Durumu tazele (claimed işareti + cüzdan yansıması).
                fetch()
                NotificationCenter.default.post(name: .gameActionPerformed, object: nil)
            }
            .store(in: &cancellables)
    }

    /// Ryu/altın-standart — TÜM günlük görevler bitince (board temizlendi)
    /// mevcut achievement host'unu reuse ederek günde-BİR şölen (ekstra host/
    /// gesture YOK). "The chain holds." winner-community mührü.
    private func maybeCelebrateBoardCleared(claimedCode: String) {
        guard let quests = home?.quests, !quests.isEmpty else { return }
        // Bu claim'i de sayarak hepsi claimed mi?
        let allCleared = quests.allSatisfy { $0.code == claimedCode || $0.claimed }
        guard allCleared else { return }

        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.timeZone = TimeZone(identifier: "UTC")
        let dateKey = f.string(from: Date())
        // Günde bir kez — aynı gün tekrar tetiklenmesin.
        guard UserDefaults.standard.string(forKey: "questDailyClearedDay") != dateKey else { return }
        UserDefaults.standard.set(dateKey, forKey: "questDailyClearedDay")

        // Ryu Etkisi — şölen oyuncunun KİM olduğunu bilmeli. Kuşanılan doktrine
        // göre accent/dil/sting kişiselleşir: "oyun beni STORMBORN olarak
        // görüyor ve öyle kutluyor" = bağ. Kuşanılmamışsa nötr winner-community
        // mührü. worn varsa milestone → host worn.sting'i çalar (kimlik leitmotif).
        let worn = IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")
        let (color, desc, header): (String, String, String) = {
            switch worn {
            case .bushido:
                // 🔴 HAM HEX KOPYASI SÖKÜLDÜ (2026-09-13, G-serisi).
                // Kimlik doktrini renkleri (BUSHIDO/TEMPEST/TETSU) depoda SEKİZ dosyada
                // elle kopyalanmıştı. `kanon_hex_guard` bunları göremiyordu ÇÜNKÜ kanonda
                // yoktu: kopya tespiti kanona bağlı ve kanon eksikti. Üçü `Color.swift`e
                // alınınca nöbet AYNI GÜN 15 kopya saydı.
                // Renkler DEĞİŞMEDİ; yalnız kaynak tekilleşti.
                return (KimlikRenkleri.bushido, AppLocale.t("quest.cer.voice.bushido"), String(format: AppLocale.t("quest.cer.header.worn"), "STILL HAND"))
            case .tempest:
                return (KimlikRenkleri.tempest, AppLocale.t("quest.cer.voice.tempest"), String(format: AppLocale.t("quest.cer.header.worn"), "STORMBORN"))
            case .tetsu:
                return (KimlikRenkleri.tetsu, AppLocale.t("quest.cer.voice.tetsu"), String(format: AppLocale.t("quest.cer.header.worn"), "UNBROKEN"))
            case .none:
                return (KimlikRenkleri.tempest, AppLocale.t("quest.cer.voice.none"), AppLocale.t("quest.cer.header"))
            }
        }()

        // Satır-içi claim kutlaması söndükten sonra host'a bırak.
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.7) {
            NotificationCenter.default.post(
                name: .achievementUnlocked,
                object: AchievementUnlockPayload(
                    id: "daily-ops-cleared-\(dateKey)",
                    title: AppLocale.t("quest.dailyOpsCleared"),
                    description: desc,
                    categoryColor: color,
                    icon: "checkmark.seal.fill",
                    headerLabel: header,
                    isMilestone: worn != nil
                )
            )
        }
    }
}
