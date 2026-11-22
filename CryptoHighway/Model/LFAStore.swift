//
//  LFAStore.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 12.12.2025.
//

import SwiftUI
import Combine

enum LFAComboPhase {
    case idle
    case firstTap
    case again
}

@MainActor
class LFAStore: ObservableObject {
    /// Boss fazı sıcak yolunun P1X köprüsü — `UserViewModel` cüzdanı
    /// güncellerken YAZAR, overlay faz açılışında bir kez OKUR.
    /// Gözlem yok: saniyede 30 dokunuş alan bir yüzeye kalıcı abonelik
    /// eklemek 120Hz bütçesini yer.
    static let p1xKopruAnahtari = "lfa.p1xBalance"
    /// Onegetsu'nun sunucudaki bedeli (`lfa.service.ts` ONEGETSU_P1X_COST).
    /// ⚠ Bu sayı iki depoda yaşıyor; `lfa_sabit_aynasi_guard` ayrışmayı görür.
    static let onegetsuP1xBedeli: Double = 1_000_000
    // --- BACKEND STATE (from WebSocket lfa:state_update) ---
    // Hot path: tek @Published = tek willChange/tap. Combo türevleri computed.
    @Published var rawCombo: String = "0"
    @Published var rawScore: String = "0"
    @Published var displayScore: String = "0"
    @Published var isOmegatsuActive: Bool = false
    @Published var isOmegatsuTriggered: Bool = false

    // --- OMEGATSU RESULT (from WebSocket lfa:omegatsu_result) ---
    @Published var omegatsuResult: LFAOmegatsuResult? = nil {
        // Observation'sız gate aynası (CelebrationExclusion) — DailyReturn
        // gibi host'lar LFA store'unu observe etmeden modal durumunu okur.
        didSet { CelebrationExclusion.omegatsuActive = omegatsuResult != nil }
    }

    // --- P1X EARNED (from Ultimate reward) ---
    @Published var lastP1xEarned: String = "0"
    /// KARAR 66/68 — aynı Ultimate ödemesinin Gold bonusu + tavan bayrağı.
    /// `lastP1xEarned`ten ÖNCE yazılır: sonuç bandı onu tetikleyici olarak
    /// dinler ve bu ikisini aynı anda okur.
    @Published var lastGoldEarned: String = "0"
    @Published var lastGoldBonusTavan: Bool = false

    // --- FIRE STACKS (görsel bilgi — otokombo backend'de hesaplanıyor) ---
    @Published var fireStacks: Int = 0

    // --- VISUAL STATES (client-only) ---
    @Published var items: [LFAGameItem] = []
    @Published var slashTrigger: Int = 0
    @Published var isOverlayVisible: Bool = false

    // --- COMPUTED (derived from rawCombo; tap başına 3 ek emission'ı kesen anahtar) ---
    var localCombo: Int { Int(rawCombo) ?? 0 }
    var displayCombo: String { formatCombo(localCombo) }
    var comboPhase: LFAComboPhase {
        let n = localCombo
        return n == 0 ? .idle : (n == 1 ? .firstTap : .again)
    }

    // --- OPTIMISTIC TIMING (private, non-published) ---
    private var lastLocalComboTime: Date = .distantPast
    /// 2026-05-05 — Faz 2.3: server reject geldiğinde true, bir sonraki
    /// state_update stale-guard'ı bypass eder. Onegetsu phase-boundary
    /// race'inde optimistic +10 combo rollback'ini düzeltir.
    private var forceAcceptNextServer: Bool = false

    // --- CHAIN STATE (1.9s windows for Ultimate → Omegatsu) ---
    @Published var canUltimate: Bool = false    // true after Normal/Dash
    @Published var canOmegatsu: Bool = false    // true after Ultimate
    private var ultimateTimer: DispatchWorkItem?
    private var omegatsuTimer: DispatchWorkItem?

    // --- COMBINE ---
    private var cancellables = Set<AnyCancellable>()

    // --- EQUIPMENT STATS ---
    var cpsMaxLimit: Double = 5
    var mugetsuMultiplier: Double = 2
    var cpsPerTrigger: Double? = nil
    var hasCPSMaster: Bool = false

    init() {
        subscribeToWebSocket()
    }

    // MARK: - WebSocket Subscriptions

    private func subscribeToWebSocket() {
        RealTimeCenter.shared.service.lfaStateUpdates
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                guard let self else { return }

                let serverCombo = Int(state.rawCombo) ?? 0

                // 2026-05-05 — Faz 2.2: stale-guard smoothing.
                // Sunucu değeri lokal combo'dan büyükse veya eşitse → kabul et (authoritative).
                // Sunucu 0 gönderiyorsa → gerçek reset (decay veya overload).
                // Sunucu değeri lokal combo'dan küçük + son 750ms içinde tıklama yapıldıysa → atla
                // (eski 500ms boundary'de rapid 4+ tap → 600ms idle → server overtake → display flicker).
                // 750ms WAN jitter buffer'ı için yeterli; user-perceptible monotonicity korunur.
                //
                // Faz 2.3 partial: forceAcceptNextServer flag — reject geldiğinde set edilir,
                // bir sonraki state_update isStale guard'ını bypass eder (optimistic +10/+30
                // rollback otomatik gerçekleşir).
                // Stale-guard: combo aktif oyunda MONOTONİK olmalı. Sunucudan gelen
                // daha DÜŞÜK (ama >0) combo, son TIKLAMADAN kısa süre sonra geldiyse
                // out-of-order/gecikmiş frame'dir → ATLA.
                // ESKİ BUG: süre son KABUL EDİLEN SERVER güncellemesinden ölçülüyordu;
                // sunucu aynı combo'yu tekrar gönderince (no-op) sayaç eskiyor, gecikmiş
                // düşük frame 0.75s sonra kabul edilip combo geri düşüyordu (425→300).
                // Artık son TIKLAMADAN ölçülüyor (2.0s pencere) → aktif oyunda her tap
                // guard'ı taze tutar; combo organik birikir, geri düşmez.
                let timeSinceLastLocal = Date().timeIntervalSince(self.lastLocalComboTime)
                let isStale = serverCombo < self.localCombo && serverCombo > 0 && timeSinceLastLocal < 2.0
                let shouldForce = self.forceAcceptNextServer

                // Server-authoritative alanları sadece değişmişse yaz (no-op willChange'leri keser).
                if (shouldForce || !isStale) && state.rawCombo != self.rawCombo {
                    self.rawCombo = state.rawCombo
                    if shouldForce {
                        self.forceAcceptNextServer = false
                    }
                }

                if state.rawScore != self.rawScore { self.rawScore = state.rawScore }
                if state.displayScore != self.displayScore { self.displayScore = state.displayScore }
                if state.isOmegatsuActive != self.isOmegatsuActive { self.isOmegatsuActive = state.isOmegatsuActive }
                if state.isOmegatsuTriggered != self.isOmegatsuTriggered { self.isOmegatsuTriggered = state.isOmegatsuTriggered }

                if state.p1xEarned != "0" {
                    self.lastGoldEarned = state.goldEarned
                    self.lastGoldBonusTavan = state.goldBonusTavan
                    self.lastP1xEarned = state.p1xEarned
                }
                self.updateFireStacks(state.fireStacks)
            }
            .store(in: &cancellables)

        RealTimeCenter.shared.service.lfaOmegatsuResults
            .receive(on: DispatchQueue.main)
            .sink { [weak self] result in
                guard let self else { return }
                self.omegatsuResult = result
                self.isOverlayVisible = false
            }
            .store(in: &cancellables)

        RealTimeCenter.shared.service.lfaActionRejections
            .receive(on: DispatchQueue.main)
            .sink { [weak self] rejection in
                // 2026-05-05 — Faz 2.3: server reject geldiğinde optimistic
                // local combo (sendOnegetsu/recordOmegatsuTap +10, recordOmegatsuSwipe
                // +30) artık ekrana yazılmış olabilir. forceAcceptNextServer
                // flag'i bir sonraki state_update'i stale-guard'sız geçirir →
                // server-truth combo otomatik yerleşir; kullanıcı yalan
                // sayı görmez.
                self?.forceAcceptNextServer = true

                NotificationCenter.default.post(
                    name: .showInAppToast,
                    object: nil,
                    userInfo: [
                        "title": AppLocale.t("lfa.action.rejected.title"),   // #459 · başlık da anahtarlı
                        // V15 (2026-08-17) — sayı İngilizce cümlenin İÇİNE gömülüydü
                        // ("(1M required)") ve sunucu bedeli değiştirirse burası
                        // sessizce yalan söylerdi. Artık tek kaynaktan + anahtarlı
                        // (hata metni [Ç] ÇEVRİLİR — F3.1).
                        "message": rejection.reason == "INSUFFICIENT_P1X_FOR_ONEGETSU"
                            ? String(format: AppLocale.t("lfa.onegetsu.insufficient"),
                                     LFACost.onegetsuP1XExact)   // GEREK-0084 · uyarı = tam rakam
                            : rejection.reason,
                        "icon": "xmark.circle.fill",
                        "color": Color.hataMercanHex
                    ]
                )
            }
            .store(in: &cancellables)
    }

    // MARK: - Send Actions via WebSocket

    private func sendRaw(_ action: LFAAction) {
        // Her kullanıcı aksiyonu combo koruma penceresini tazeler — stale-guard
        // (subscribeToWebSocket) bu zamandan ölçer, böylece aktif oyunda gecikmiş
        // düşük server frame'leri combo'yu geri düşüremez.
        lastLocalComboTime = Date()
        RealTimeCenter.shared.sendLFAAction(action)
        slashTrigger += 1
    }

    /// Tap → Normal (+1 combo). Opens 1.9s Ultimate window.
    /// Tek @Published yazımı — displayCombo/comboPhase/localCombo bu satırdan türüyor.
    func sendNormal() {
        // ÖLÇÜM (2026-08-06) — "oyunu bir kez bile oynadı mı" sorusunun
        // paydası. Tek Int artırımı + tek Bool karşılaştırması; disk okuması
        // YOK (bayrak açılışta belleğe alınır), olay yayını yalnız ömür boyu
        // İLK dokunuşta. Mekaniğe temas YOK: rawCombo/localCombo/comboPhase,
        // 1.9 sn penceresi, drop hesabı ve çarpanlar DONUK kalır.
        FunnelTelemetry.shared.noteCoreAction()
        rawCombo = "\(localCombo + 1)"
        sendRaw(.normal)
        openUltimateWindow()
    }

    /// Swipe → Dash (+3 combo). Opens 1.9s Ultimate window.
    func sendDash() {
        rawCombo = "\(localCombo + 3)"
        sendRaw(.dash)
        openUltimateWindow()
    }

    // K1 (2026-08-05, The Reader kararı) — GÖSTERİM yuvarlaması AŞAĞI.
    // Neden: `String(format:"%.1f")` en yakına yuvarlıyordu, yani 12.999 combo
    // ekrana "13.0K" düşüyordu — oyuncuya SAHİP OLMADIĞI bir sayı gösterilmiş
    // oluyordu. Uygulamanın kanonik kısa-sayı formatter'ı (SymbolFormatting'teki
    // formatToShortNumber) bu yasayı zaten uyguluyor ("hiçbir yuvarlama oyuncunun
    // lehine olamaz"); combo tek istisnaydı, istisna kapatıldı.
    // Neden ikinci bir formatter açılmadı: tek gerçek kaynağı korumak için.
    // displayCombo'yu tüketen üç yüzey (InstantComboView, LFAButton, LFAGame
    // STATS) dokunulmadan doğru yönü alır.
    // KAPSAM UYARISI: burada YALNIZCA ekrana yazılan metin değişir. rawCombo,
    // localCombo, comboPhase, drop hesabı, çarpanlar ve eşikler DONUK.
    private func formatCombo(_ value: Int) -> String {
        // Neden kayan nokta değil tam sayı aritmetiği: `floor(x*10)/10` bazı
        // değerlerde çift-yuvarlama yüzünden bir ondalığı YUKARI itebilir ve
        // yasayı sessizce delerdi. Tam sayı bölmesi her zaman aşağı keser.
        func floored(_ unit: Int, _ suffix: String) -> String {
            "\(value / unit).\((value % unit) * 10 / unit)\(suffix)"
        }
        if value >= 1_000_000_000 { return floored(1_000_000_000, "B") }
        if value >= 1_000_000 { return floored(1_000_000, "M") }
        if value >= 1_000 { return floored(1_000, "K") }
        // 1000 altı çıktı birebir korunur — yeni oyuncu için sıfır değişim.
        return "\(value)"
    }

    /// Left button → Ultimate (consume combo). Opens 1.9s Omegatsu window.
    func sendUltimate() {
        guard canUltimate else { return }
        // Ultimate combo'yu TÜKETİR → sunucu düşük/sıfır combo gönderecek;
        // stale-guard'ı bypass edip bu MEŞRU düşüşü hemen kabul et (yoksa
        // combo 2s boyunca eski yüksek değerde takılı görünürdü).
        forceAcceptNextServer = true
        sendRaw(.ultimate)
        canUltimate = false
        ultimateTimer?.cancel()
        openOmegatsuWindow()
    }

    /// Right button → Onegetsu (+10 combo).
    /// 2026-05-05 — Faz 3.2: pre-action phase consistency check.
    /// Phase tam bitiyor sırada Onegetsu race'inde server "yasak" der reject eder;
    /// optimistic +10 yazılmış olur. forceAcceptNextServer (Faz 2.3) sonra rollback
    /// yapar AMA arada 200-500ms görsel yalan görünür. Burada local check ekleniyor:
    /// isOmegatsuActive true ise Onegetsu HİÇ gönderilmez (UI'da rightButton zaten
    /// disabled ama race-anında bu fonksiyon doğrudan çağrılabilir).
    func sendOnegetsu() {
        guard !isOmegatsuActive else { return }
        rawCombo = "\(localCombo + 10)"
        sendRaw(.onegetsu)
    }

    /// Right button (after Ultimate) → Omegatsu (boss phase 3.7s)
    func sendOmegatsu() {
        guard canOmegatsu else { return }
        sendRaw(.omegatsu)
        canOmegatsu = false
        omegatsuTimer?.cancel()
        isOverlayVisible = true

        // Fallback: 4s sonra overlay'i kapat (sunucu yanıtı gelmezse bile)
        DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) { [weak self] in
            self?.isOverlayVisible = false
        }
    }

    /// 2026-05-11 — Spec NOTE re-interpretation (user direktifi):
    /// "Phase'de sadece Normal/Dash" kuralı LEADERBOARD/APS sayımı için
    /// (biyolojik action adaleti). **Onegetsu phase'de atılabilir**; APS 1
    /// sayılır (Normal gibi), ama combo Onegetsu base (10) × phase 10× ×
    /// streak × omegatsu_master ile katlanır.
    ///
    /// Tap during Omegatsu overlay → Onegetsu action (+1 APS, +10 combo base).
    /// Backend phase multiplier (lfa.redis.ts) Onegetsu için uygular:
    ///   10 (base) × 10 (phase) × streak × omegatsu_master
    ///   = streak 18 ile 1800 combo per tap
    ///
    /// Eski davranış (Normal'a dönüştürme) kaldırıldı. Optimistic combo
    /// güncellemesi backend hesabıyla uyumlu: base 10 (server multiplier
    /// uygular sonradan).
    /// Boss fazında bir dokunuş.
    ///
    /// 🔴 `onegetsu` PARAMETRESİ BİR BUG DÜZELTMESİDİR, mekanik değişikliği
    /// DEĞİL (2026-08-24). Önceki hâl faz içindeki HER dokunuşu
    /// `.onegetsu` olarak gönderiyordu ve Onegetsu 1.000.000 P1X ister.
    /// Zincir prod'a karşı ölçüldü:
    ///
    ///   iOS her tap → .onegetsu
    ///     → `lfa.service` P1X yetmez → REDDET
    ///       → `lfa.socket` reddedileni `return` eder, Redis'e HİÇ girmez
    ///         → `scoreBN += 1n` çalışmaz  → skor ≈ 0
    ///         → `apsHistory.push()` çalışmaz → peak_aps = 0 → MR = 0
    ///
    /// Prod (43 oyuncu): medyan P1X **3.000**. Yani oyuncuların **%88'i**
    /// oyunun ZİRVE anında tek bir aksiyon bile kaydettiremiyordu — ve
    /// üstüne `lfa:action_rejected` toast yağmuru alıyordu. Reader'ın iki
    /// ayrı şikâyeti ("hiçbir buton istenilen gibi çalışmıyor", "skor da
    /// bozuk mr sistemi de bozuk") tam olarak bu zincirdi.
    ///
    /// Karar K-LFA-1 (Reader, 2026-08-14): Onegetsu faz içinde **SEÇENEKTİR**
    /// — yasak değil, otomatik de değil. Sağ bölge Onegetsu, orta Normal,
    /// swipe Dash. Sunucudaki hiçbir formüle dokunulmadı (LFA DONUK).
    func recordOmegatsuTap(onegetsu: Bool = false) {
        // 🔴 OPTİMİSTİK COMBO DA BÖLGEYE BAĞLI (K-LFA-2, 2026-08-24).
        // Sunucu `LFA_CONFIG.ACTIONS` × faz çarpanı (10×):
        //     Normal    combo 1  → fazda  +10
        //     Onegetsu  combo 10 → fazda +100
        // Eski kod HER tap'i Onegetsu gönderip ekranda **+10** yazıyordu —
        // yani gönderilen aksiyonla gösterilen sayı da ayrışıktı. Reader'ın
        // K-LFA-2 kararı zaten "+100 (10 × 10)" diyor.
        rawCombo = "\(localCombo + (onegetsu ? 100 : 10))"
        // ÇİFT ATEŞLEME SÖKÜLDÜ (2026-08-12): `sendRaw` zaten `slashTrigger += 1`
        // yapıyor. Emsal `sendNormal`/`sendDash`: ikisi de fazladan artırım YAPMIYOR.
        //
        // ⚠ Optimistic combo (+10) BİLEREK aynı bırakıldı: sunucu gerçek değeri
        // döndürür ve senkronize eder. Burada iki ayrı sayı tutmak, stale-guard
        // penceresinde iki farklı yalan üretirdi.
        sendRaw(onegetsu ? .onegetsu : .normal)
    }

    /// Swipe during Omegatsu overlay → Dash action (+3 APS, +30 combo phase'de).
    /// Plan §60 PASS 28 — multi-touch overlay support için Dash detection.
    /// Plan §60 PASS 30 — Optimistic +30 combo (phase Dash amplification).
    func recordOmegatsuSwipe() {
        rawCombo = "\(localCombo + 30)"
        // Bkz. `recordOmegatsuTap` — aynı çift artırım buradaydı.
        sendRaw(.dash)
    }

    // MARK: - Chain Windows (1.9s)

    private func openUltimateWindow() {
        // Hızlı ardışık tap'te canUltimate zaten true; no-op willChange'i kes.
        if !canUltimate { canUltimate = true }
        ultimateTimer?.cancel()
        let work = DispatchWorkItem { [weak self] in
            self?.canUltimate = false
        }
        ultimateTimer = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.9, execute: work)
        // 2026-05-05 — Spec audit fix: Normal/Dash artık canOmegatsu'yu
        // ÖLDÜRMEZ. User raporu: "Ultimate → tap → Right Omegatsu" zincirini
        // ara tap'ler kıryordu. Eski kod canOmegatsu=false set ediyordu →
        // chain coppurdu. Spec ("Omegatsu: Ultimate -> Rgt + 3.7s") sadece
        // Ultimate sonrası Right press gerektiriyor; ara Normal/Dash zinciri
        // kırmamalı. canOmegatsu kendi 1.9s timer'ında bağımsız expire eder.
    }

    private func openOmegatsuWindow() {
        if !canOmegatsu { canOmegatsu = true }
        omegatsuTimer?.cancel()
        let work = DispatchWorkItem { [weak self] in
            self?.canOmegatsu = false
        }
        omegatsuTimer = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.9, execute: work)
    }

    // MARK: - Fire Stacks (Client-side otokombo)

    /// Backend'den gelen fire stack sayısını güncelle (sadece görsel bilgi)
    /// Combo artırma backend'de yapılıyor (fire worker), client sadece gösteriyor
    private func updateFireStacks(_ stacks: Int) {
        if stacks != fireStacks { fireStacks = stacks }
    }

    // MARK: - Equipment

    func configureEquipmentStats(cpsMaxLimit: Double, mugetsuMultiplier: Double, cpsPerTrigger: Double?, hasCPSMaster: Bool) {
        self.cpsMaxLimit = cpsMaxLimit
        self.mugetsuMultiplier = mugetsuMultiplier
        self.cpsPerTrigger = cpsPerTrigger
        self.hasCPSMaster = hasCPSMaster
    }

    func setItems(_ newItems: [LFAGameItem]) {
        self.items = newItems
    }

    var hasFireItem: Bool {
        items.contains { $0.name.lowercased().contains("fire") }
    }

    // MARK: - Reset

    func resetGame() {
        // rawCombo sıfırlanınca displayCombo/comboPhase/localCombo otomatik = 0/"0"/.idle
        rawCombo = "0"
        rawScore = "0"
        displayScore = "0"
        isOmegatsuActive = false
        isOmegatsuTriggered = false
        omegatsuResult = nil
        isOverlayVisible = false
        canUltimate = false
        canOmegatsu = false
        ultimateTimer?.cancel()
        omegatsuTimer?.cancel()
        fireStacks = 0
    }
}
