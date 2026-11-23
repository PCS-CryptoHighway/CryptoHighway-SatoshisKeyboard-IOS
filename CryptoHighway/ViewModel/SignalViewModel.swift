//
//  SignalViewModel.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 3.11.2025.
//

import Combine
import Foundation
import SwiftUI  // 13.2 hex göçü: Color.<token> sabitleri için

/// THE ROAD — kırılma gerçeği (F04 §6.4 kartının verisi). Dört sayı da SUNUCUDAN
/// (`brokenFrom` · `brokenAt` · `longestStreak` · `sealedMilestoneCount`); uydurma yok.
struct RoadBreakNotice: Equatable {
    let days: Int
    let endedAt: Date?
    let longest: Int
    let marks: Int
}

final class SignalViewModel: ObservableObject {
    @Published var signalData: SignalData?
    @Published var signalError: String?
    @Published var isSignalLoading: Bool = false
    /// X251 · ÜÇÜNCÜ HÂL «gerçekten yok»: sunucu `/intel/current` için gerçek
    /// sinyal yokken BİLEREK 404 döner (Server `mission.service.ts` X111 «dürüst
    /// boş hâl»). Bu bir okuma hatası değildir; `signalError` boş kalır, ekran
    /// hata kutusu yerine «Henüz sinyal yok» der. Ağ yok / 5xx eski hata dalında.
    @Published var signalYok: Bool = false

    /// X251 saf karar: yalnız sunucunun 404'ü «sinyal yok»tur; başka her şey hatadır.
    static func sinyalYokMu(_ error: Error) -> Bool {
        if case APIError.server(status: 404, message: _) = error { return true }
        return false
    }

    // Signal Positions
    @Published var signalPositions: [Position] = []
    @Published var isPositionsLoading: Bool = false
    @Published var positionsError: String?
    /// X162: pozisyon okumasının sırası — yalnız EN SON çıkan isteğin yanıtı yazar.
    private var pozSira = SKYanitSirasi()
    /// X162: WS PnL'si (pozisyon → güncelleme + geldiği andaki son istek numarası).
    /// İstek çıktıktan SONRA gelen canlı PnL, o isteğin yanıtıyla ezilmez: yanıt
    /// yazıldıktan sonra aynı güncelleme adlı ev `applyPnL`den yeniden geçer
    /// (`klasik_pnl_455` R2 — `pnlUsd` yalnız adlı evlerde yazılır).
    private var canliPnl: [String: (guncelleme: PnlUpdate, damga: Int)] = [:]

    // Pagination
    private var nextCursor: String? = nil
    private let limit: Int = 20

    init() {
        NotificationCenter.default.publisher(for: .gameActionPerformed)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.fetchSignalPositions(forceRefresh: true)
                self?.checkCanExecute()
            }
            .store(in: &cancellables)

        // #279 · BAYAT SİNYAL KARTI: sunucu sinyal değişince `signal:update` basar.
        // Önbellek düşer, sinyal yeniden çekilir; açık kart yeniden yüklemeden tazelenir.
        RealTimeCenter.shared.signalUpdates
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.sinyalDegisti() }
            .store(in: &cancellables)
        // WS kopukken kaçan dürtü: yeniden bağlanınca bir kez tazele (ilk değer hariç).
        RealTimeCenter.shared.service.statePublisher
            .map { $0 == .connected }
            .removeDuplicates()
            .dropFirst()
            .filter { $0 }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.sinyalDegisti() }
            .store(in: &cancellables)
    }

    /// Dürtü (WS karesi ya da yeniden bağlanma) → önbellek düşer, sessiz yeniden çekme.
    /// Kart dururken «yükleniyor» hâline geçmez (titreme yok); tepkiler de tazelenir.
    func sinyalDegisti() {
        SignalRepository.shared.invalidateCurrent()
        getCurrentSignal(forceRefresh: true, sessiz: true) { [weak self] in self?.fetchReactions() }
    }

    // Execute Button States
    @Published var isExecuteLoading: Bool = false
    @Published var executeError: String?
    @Published var lastExecuteResult: ExecuteSignalData?

    // Can Execute
    @Published var canExecuteData: CanExecuteData?
    @Published var isCanExecuteLoading: Bool = false

    // Signal Progress (Streak, XP, Level)
    @Published var signalProgress: SignalProgress?
    @Published var isProgressLoading: Bool = false

    // THE ROAD (F04 §3.2, 2026-09-10) — KIRILMA GERÇEĞİ OTURUM BOYUNCA TUTULUR.
    // Sunucu TEK ATIŞ söyler (`brokenNoticeSeenAt`); ikinci `/intel/progress`
    // `false` döner. VM saklar ki fetch'i hangi yüzey tetiklemiş olursa olsun
    // (hub · FounderPeak · LFA sonucu · Signal) gerçek kaybolmasın; oyuncu hub'a
    // gelince okur. Seri yeniden 2'ye yürüyünce düşer — bir daha söylenmez.
    @Published var roadBreak: RoadBreakNotice?
    /// Bu oturumda ack'e GİDEN basamaklar — iki eşzamanlı fetch aynı
    /// `pendingCeremony`yi taşırsa seremoni İKİ KEZ basılmaz, ack İKİ KEZ gitmez.
    private var ackedRoadDays: Set<Int> = []

    // Reactions
    @Published var reactions: [ReactionCount] = []

    // Leaderboard
    @Published var streakLeaderboard: SignalLeaderboardData?
    @Published var executionsLeaderboard: SignalLeaderboardData?
    @Published var isLeaderboardLoading: Bool = false

    // Signal History Cards
    @Published var signalCards: [SignalCard] = []
    @Published var isCardsLoading: Bool = false
    /// 🔴 YALANCI BOŞ DURUM KAPANDI (2026-08-17). `fetchSignalCards`
    /// başarısızlıkta YALNIZ `hasMoreCards = false` yapıyordu — hata
    /// hiçbir yere KAYDEDİLMİYORDU bile. Sonuç: liste boş kalıyor ve ekran
    /// *"No signal history yet"* diyor. Yani uygulama, oyuncunun VERİSİ
    /// HAKKINDA OLGUSAL BİR İDDİADA bulunuyor ve o iddiayı destekleyemiyor.
    /// "Hiçbir şeyin yok" ile "yükleyemedik" AYNI ŞEY DEĞİLDİR.
    @Published var cardsError: String? = nil
    private var cardsCursor: String? = nil
    private var hasMoreCards: Bool = true

    // Legacy
    @Published var isApplyLoading: Bool = false
    @Published var applyError: String?

    private var cancellables = Set<AnyCancellable>()

    func getCurrentSignal(
        forceRefresh: Bool = false,
        sessiz: Bool = false,
        onSuccess: (() -> Void)? = nil
    ) {
        // #279: sessiz tazeleme ekranda kart varken yükleme hâline geçmez.
        let kartKalir = sessiz && signalData != nil
        if !kartKalir {
            signalError = nil
            isSignalLoading = true
        }

        SignalRepository.shared.fetchCurrentSignal(forceRefresh: forceRefresh)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isSignalLoading = false
                switch completion {
                case .finished:
                    onSuccess?()
                case .failure(let error):
                    if Self.sinyalYokMu(error) {
                        // X251: «gerçekten yok» — eski sinyal ekranda kalmaz, hata yazılmaz.
                        self.signalData = nil
                        self.signalYok = true
                        return
                    }
                    // #279: sessiz tazeleme düşerse eldeki kart kalır (bir sonraki dürtü ya da TTL yeniden dener).
                    if kartKalir { return }
                    self.signalYok = false
                    let appError = ErrorMapper.toAppError(error)
                    self.signalError = appError.localizedMessage
                }
            } receiveValue: { [weak self] resp in
                self?.signalYok = false
                self?.signalData = resp
            }
            .store(in: &cancellables)
    }

    // MARK: - Signal Positions
    /// X162: uçuş sürerken gelen `forceRefresh` («değişti»: game action · çekip
    /// yenileme) ATILMAZ — yeni istek çıkar, uçuştaki eski yanıt yazmaz. Düz
    /// çağrı (görünme) uçuştakiyle aynı veriyi ister, yine tek istek.
    func fetchSignalPositions(forceRefresh: Bool = false) {
        guard !isPositionsLoading || forceRefresh else { return }
        let n = pozSira.basla()
        isPositionsLoading = true
        positionsError = nil

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                SignalService.shared.getSignalPositions(
                    bearerToken: token,
                    limit: 50,
                    status: "OPEN"
                )
                .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self, self.pozSira.yazar("", n) else { return }
                self.isPositionsLoading = false
                if case .failure(let error) = completion {
                    let appError = ErrorMapper.toAppError(error)
                    self.positionsError = appError.localizedMessage
                }
            } receiveValue: { [weak self] response in
                guard let self, self.pozSira.yazar("", n) else { return }
                let liste = response.data
                let acik = Set(liste.map(\.id))
                self.canliPnl = self.canliPnl.filter { acik.contains($0.key) }
                let canli = self.canliPnl.values.filter {
                    SKYanitSirasi.canliKalir(canliDamga: $0.damga, yanitNo: n)
                }
                self.signalPositions = liste
                for c in canli { self.applyPnL(update: c.guncelleme) }
            }
            .store(in: &cancellables)
    }

    func applyPnL(update: PnlUpdate) {
        // X162: damga = şu ana dek çıkmış son istek; o ve öncekilerin yanıtı bu değeri ezmez.
        canliPnl[update.positionId] = (update, pozSira.sonNo())
        if let i = signalPositions.firstIndex(where: { $0.id == update.positionId }) {
            var p = signalPositions[i]
            p.pnlUsd = NSDecimalNumber(decimal: update.pnl).stringValue
            signalPositions[i] = p
        }
    }

    // MARK: - Execute Signal (V3)
    /// ⚠ `onFailure` ZORUNLU DEĞİL ama SESSİZLİK YASAK (2026-08-17).
    ///
    /// Denetim şunu buldu: başarısızlıkta YALNIZ `executeError` set ediliyordu
    /// ve o alan **hiçbir view'da okunmuyordu**. `ApplySignalSheet` yalnız
    /// `isExecuteLoading` spinner'ını okuyor — yani istek düşünce spinner
    /// durur ve oyuncuya **HİÇBİR ŞEY söylenmez**. Sinyal uygulamak pozisyon
    /// AÇAR (para eylemi); sessiz başarısızlık burada bir çıkmazdır
    /// (alert sözleşmesi: ne oldu · ne yapılacak · ilerleten aksiyon).
    ///
    /// Çözüm ev deseni: VM `onFailure` çağırır, YÜZEY üç-duyu toast'ını atar
    /// (`cancelBid` emsali). Ek olarak çağıran `onFailure` geçmese bile
    /// sessizlik kalmasın diye VM'in kendisi üç-duyu sinyalini verir.
    /// `allocations`: OYUNCU DAĞITIMI (2026-09-10) — `ApplySignalSheet`in kaydırıcıları
    /// (sembol → yüzde). nil = sinyal varsayılanı (eski davranış). Yüzeyden servise
    /// DEĞİŞTİRİLMEDEN geçer; toplam/sembol kapısı sunucudadır.
    func executeSignal(
        allocations: [String: Double]? = nil,
        onSuccess: (() -> Void)? = nil,
        onFailure: ((String) -> Void)? = nil
    ) {
        isExecuteLoading = true
        executeError = nil
        lastExecuteResult = nil

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                SignalService.shared.executeSignal(bearerToken: token, allocations: allocations)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self else { return }
                self.isExecuteLoading = false
                switch completion {
                case .finished:
                    break
                case .failure(let error):
                    let appError = ErrorMapper.toAppError(error)
                    self.executeError = appError.localizedMessage
                    // SESSİZLİK YASAK — üç duyu + çağırana haber.
                    SFXManager.shared.playEnhanced(ActionSound.error)
                    HapticManager.fire(.error)
                    NotificationCenter.default.post(
                        name: .showInAppToast,
                        object: nil,
                        userInfo: [
                            "title": AppLocale.t("signal.execute.failTitle"),
                            "message": appError.localizedMessage,
                            "icon": "exclamationmark.triangle.fill",
                            "color": Color.hataMercanHex,
                        ]
                    )
                    onFailure?(appError.localizedMessage)
                }
            } receiveValue: { [weak self] response in
                guard let self else { return }
                self.lastExecuteResult = response.data
                self.showExecuteToast(for: response.data)
                onSuccess?()
            }
            .store(in: &cancellables)
    }

    // MARK: - Can Execute Check
    func checkCanExecute() {
        // X162: `.gameActionPerformed` iki yoldan üst üste okuma çıkarır; yalnız EN SON çıkan yazar.
        let n = pozSira.basla("canExecute")
        isCanExecuteLoading = true

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                SignalService.shared.canExecute(bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self, self.pozSira.yazar("canExecute", n) else { return }
                self.isCanExecuteLoading = false
                if case .failure = completion {
                    self.canExecuteData = nil
                }
            } receiveValue: { [weak self] response in
                guard let self, self.pozSira.yazar("canExecute", n) else { return }
                self.canExecuteData = response.data
            }
            .store(in: &cancellables)
    }

    // MARK: - Signal Progress (Streak, XP, Level)
    func fetchSignalProgress(onSuccess: (() -> Void)? = nil) {
        // X162: yalnız EN SON çıkan okuma yazar — eski ilerleme `handleRoad`a da girmez.
        let n = pozSira.basla("progress")
        isProgressLoading = true

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                SignalService.shared.getSignalProgress(bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self, self.pozSira.yazar("progress", n) else { return }
                self.isProgressLoading = false
                if case .failure = completion {
                    // Silent fail — progress is non-critical
                }
            } receiveValue: { [weak self] response in
                guard let self, self.pozSira.yazar("progress", n) else { return }
                self.signalProgress = response.data
                self.handleRoad(response.data)
                onSuccess?()
            }
            .store(in: &cancellables)
    }

    // MARK: - THE ROAD (F04 §3.2 + §5.5) — SUNUCU SÖYLER, İSTEMCİ ÇIKARMAZ

    /// Kırılma + seremoni: ikisi de `/intel/progress` cevabından, ikisi de
    /// sunucu-otoriter. Eski hâl (`StreakHubView.onChange`) merdiveni
    /// `StreakTier.milestones`ten okuyup geçişi `@AppStorage` ile CİHAZDA
    /// çıkarıyordu: ilk fetch'te ateşlenmiyor, tekrar-koruması yeniden kurulumda
    /// sıfırlanıyor, retro kaskadı hiç kutlanmıyordu. Şimdi istemci merdiveni
    /// BİLMEZ (§8.8): gün · ad · rozet sunucudan gelir, ack DB'ye yazılır.
    private func handleRoad(_ p: SignalProgress) {
        // Kırılma gerçeği — tek atış geldiğinde tutulur; seri 2'ye yürüyünce düşer.
        if p.streakBroken == true, let from = p.brokenFrom, from > 0 {
            roadBreak = RoadBreakNotice(
                days: from,
                endedAt: Self.roadDate(p.brokenAt),
                longest: p.longestStreak,
                marks: p.sealedMilestoneCount ?? 0
            )
        } else if p.currentStreak >= 2 {
            roadBreak = nil
        }

        // Bekleyen seremoni — sunucu `ceremonyShownAt IS NULL` satırlarını gönderir.
        let pending = (p.pendingCeremony ?? [])
            .filter { !ackedRoadDays.contains($0.day) }
            .sorted { $0.day < $1.day }
        guard let top = pending.last else { return }

        // TEK SİNYAL: AchievementCelebrationHost tek bekleyen payload tutar (eskisi
        // düşer). Retro kaskadında (7 ve 30 aynı geçişte, Y5) EN YÜKSEK basamak
        // seremoni olur; hepsi ack'lenir — alt basamaklar zaten mühürlü, kayıp yok.
        let title = AppLocale.code.hasPrefix("tr") ? top.titleTr : top.titleEn
        let worn = IdentitySet(rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? "")
        let payload = AchievementUnlockPayload(
            id: "streak-milestone-\(top.day)",
            title: AppLocale.t("road.ceremony.title", title, top.day),
            description: AppLocale.t("road.ceremony.sealed"),
            // 🔴 HAM HEX KOPYASI SÖKÜLDÜ (2026-09-13, G-serisi).
            // Kimlik doktrini renkleri (BUSHIDO/TEMPEST/TETSU) depoda SEKİZ dosyada
            // elle kopyalanmıştı. `kanon_hex_guard` bunları göremiyordu ÇÜNKÜ kanonda
            // yoktu: kopya tespiti kanona bağlı ve kanon eksikti. Üçü `Color.swift`e
            // alınınca nöbet AYNI GÜN 15 kopya saydı.
            // Renkler DEĞİŞMEDİ; yalnız kaynak tekilleşti.
            categoryColor: worn?.accentHex ?? KimlikRenkleri.tempest,
            icon: "flame.fill",
            headerLabel: AppLocale.t("road.ceremony.header"),
            isMilestone: true,
            // "flame.fill" DEĞİL — basamağın KENDİ rozeti (sunucu `markAsset`).
            assetIcon: top.markAsset
        )
        NotificationCenter.default.post(name: .achievementUnlocked, object: payload)

        let days = pending.map(\.day)
        days.forEach { ackedRoadDays.insert($0) }
        ackStreakCeremony(days: days)
    }

    /// `ceremonyShownAt` SUNUCUDA yazılır — tekrar koruması DB kolonu, `@State` değil.
    func ackStreakCeremony(days: [Int]) {
        guard !days.isEmpty else { return }
        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                SignalService.shared.ackStreakCeremony(days: days, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                if case .failure = completion {
                    // Ack düştü → sunucu satırı NULL bıraktı → sonraki fetch aynı
                    // basamağı yeniden getirir. Oturum kilidi kalkar ki tekrar
                    // denensin; seremoni bir kez daha oynayabilir — bu KAYIP değil
                    // TEKRARDIR ve dürüst taraf budur (sessizce yutmak kayıptır).
                    days.forEach { self?.ackedRoadDays.remove($0) }
                }
            } receiveValue: { _ in }
            .store(in: &cancellables)
    }

    /// Sunucu `Date` → JSON ISO-8601 (kesirli saniyeli). İkinci biçim eski/sade
    /// damgalar içindir; ikisi de tutmazsa nil → kart tarih cümlesini BASMAZ.
    private static let roadIso: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return f
    }()
    private static let roadIsoPlain = ISO8601DateFormatter()
    private static func roadDate(_ s: String?) -> Date? {
        guard let s else { return nil }
        return roadIso.date(from: s) ?? roadIsoPlain.date(from: s)
    }

    // MARK: - Execute Feedback (kanonik $+5 dili)
    /// Görsel execute feedback'inin TEK yetkili kaynağı (aksiyon-farkında).
    /// Pozitif aksiyon → merkez $+5 pop (.realizePop); no-op/bilgi → sade pill.
    /// Ses Signal.swift execute yolunda .win ile çalınır → pop sound=.silent.
    private func showExecuteToast(for result: ExecuteSignalData) {
        // #480 — KISMİ UYGULAMA SESSİZ KALMAZ. Sunucu bir varlığı açıp ötekini
        // açamazsa 200 döner ve düşen satır `results[].status == "FAILED"` taşır
        // (hiçbiri açılmazsa 500 · SIGNAL_APPLY_FAILED → `onFailure` yolu). Kutlama
        // açılanı kutlar; düşen semboller ayrıca hata tostuyla söylenir (mevcut
        // anahtarlar: başlık failTitle, gövde errors.http.serverError).
        let dusenler = (result.results ?? [])
            .filter { $0.status == "FAILED" }
            .map { $0.symbol.hasSuffix("USD") ? String($0.symbol.dropLast(3)) : $0.symbol }
        defer {
            if !dusenler.isEmpty {
                SFXManager.shared.playEnhanced(ActionSound.error)
                HapticManager.fire(.error)
                NotificationCenter.default.post(
                    name: .showInAppToast,
                    object: nil,
                    userInfo: [
                        "title": AppLocale.t("signal.execute.failTitle"),
                        "message": dusenler.joined(separator: ", ") + " · " + AppLocale.t("errors.http.serverError"),
                        "icon": "exclamationmark.triangle.fill",
                        "color": Color.hataMercanHex,
                    ]
                )
            }
        }
        // Pozitif aksiyon varyantları — merkez pop (punchy hero/sub).
        // #459 — kutlama yazıları sabit İngilizceydi (TR oyuncu «STREAK EXECUTED»
        // görüyordu); mühür yoktu. Artık anahtarlı; STREAK özel ad (KARAR 121 a).
        let celebration: (hero: String, sub: String?)?
        switch result.action {
        case "APPLIED_FIRST_TIME":          celebration = (AppLocale.t("signal.pop.applied.hero"), AppLocale.t("signal.pop.applied.sub"))
        case "SCALED_WITH_NEW_BALANCE":     celebration = (AppLocale.t("signal.pop.scaled.hero"), AppLocale.t("signal.pop.scaled.sub"))
        case "ROTATED_TO_NEW_SIGNAL":       celebration = (AppLocale.t("signal.pop.rotated.hero"), AppLocale.t("signal.pop.rotated.sub"))
        case "REOPENED_AFTER_MANUAL_CLOSE": celebration = (AppLocale.t("signal.pop.reopened.hero"), nil)
        default:                            celebration = nil
        }

        if let c = celebration {
            NotificationCenter.default.post(
                name: .realizePop,
                object: RealizePayload(
                    heroText: c.hero,
                    subtitle: c.sub,
                    magnitude: .medium,
                    tone: .gain,
                    sound: .silent
                )
            )
            return
        }

        // No-op / bilgi — sade pill (eski kırmızı-uyarı ikonu → nötr info; başarı
        // olmayan durumlar hata gibi görünmesin).
        // #459 (TF 2017 son tarama 10) — başlık ve gövde anahtarlı. Başlıklar
        // sabit İngilizceydi; gövde sunucunun `message`ıydı ve sunucu onu her
        // dilde Türkçe yazar (mission.service.ts SOLD_ALL / NOOP_*) — EN cihazda
        // tek tostta iki dil. Eylem kodu sunucudan, söz bu tablodan.
        let title: String
        let message: String
        switch result.action {
        case "SOLD_ALL":
            title = AppLocale.t("signal.execute.soldAll.title")
            message = AppLocale.t("signal.execute.soldAll.body")
        case "NOOP_ALREADY_APPLIED":
            title = AppLocale.t("signal.execute.alreadyApplied.title")
            message = AppLocale.t("signal.execute.alreadyApplied.body")
        case "NOOP_FOLLOWING":
            title = AppLocale.t("signal.execute.following.title")
            message = AppLocale.t("signal.execute.following.body")
        default:
            title = AppLocale.t("signal.execute.done.title")
            message = AppLocale.t("signal.execute.done.body")
        }
        NotificationCenter.default.post(
            name: .showInAppToast,
            object: nil,
            userInfo: ["title": title, "message": message, "icon": "info.circle", "color": Color.tierPremiumHex]
        )
    }

    // MARK: - Reactions
    func fetchReactions() {
        guard let signalId = signalData?.id else { return }

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                SignalService.shared.getReactions(signalId: signalId, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { _ in } receiveValue: { [weak self] response in
                self?.reactions = response.data
            }
            .store(in: &cancellables)
    }

    func react(emoji: String) {
        guard let signalId = signalData?.id else { return }

        // Save snapshot before optimistic update
        let rollbackReactions = reactions

        // Optimistic update
        if let idx = reactions.firstIndex(where: { $0.emoji == emoji }) {
            let old = reactions[idx]
            reactions[idx] = ReactionCount(emoji: emoji, count: old.count + 1)
        } else {
            reactions.append(ReactionCount(emoji: emoji, count: 1))
        }

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                SignalService.shared.sendReaction(signalId: signalId, emoji: emoji, bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                if case .failure = completion {
                    // Rollback on error
                    self?.reactions = rollbackReactions
                }
            } receiveValue: { _ in }
            .store(in: &cancellables)
    }

    // MARK: - Leaderboard
    func fetchStreakLeaderboard() {
        isLeaderboardLoading = true

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                SignalService.shared.getStreakLeaderboard(bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLeaderboardLoading = false
                if case .failure = completion {
                    self?.streakLeaderboard = nil
                }
            } receiveValue: { [weak self] response in
                self?.streakLeaderboard = response.data
            }
            .store(in: &cancellables)
    }

    func fetchExecutionsLeaderboard() {
        isLeaderboardLoading = true

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { token in
                SignalService.shared.getExecutionsLeaderboard(bearerToken: token)
                    .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLeaderboardLoading = false
                if case .failure = completion {
                    self?.executionsLeaderboard = nil
                }
            } receiveValue: { [weak self] response in
                self?.executionsLeaderboard = response.data
            }
            .store(in: &cancellables)
    }

    // MARK: - Signal History Cards
    func fetchSignalCards(reset: Bool = false) {
        if reset {
            signalCards = []
            cardsCursor = nil
            hasMoreCards = true
        }
        guard !isCardsLoading, hasMoreCards else { return }
        isCardsLoading = true

        FirebaseAuthService.shared.getTokenAsync()
            .mapError { $0 as Error }
            .flatMap { [weak self] token in
                SignalService.shared.getSignalCards(
                    limit: 20,
                    cursor: self?.cardsCursor,
                    bearerToken: token
                )
                .mapError { $0 as Error }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isCardsLoading = false
                if case .failure(let error) = completion {
                    self?.hasMoreCards = false
                    self?.cardsError = ErrorMapper.toAppError(error).localizedMessage
                }
            } receiveValue: { [weak self] response in
                guard let self else { return }
                self.cardsError = nil
                self.signalCards.append(contentsOf: response.data)
                self.cardsCursor = response.cursor
                self.hasMoreCards = response.cursor != nil
            }
            .store(in: &cancellables)
    }

    // MARK: - Legacy Apply (deprecated ama CANLI: TruePositionCard:38)
    func applySignal(onSuccess: (() -> Void)? = nil, onFailure: ((String) -> Void)? = nil) {
        executeSignal(onSuccess: onSuccess, onFailure: onFailure)
    }
}
