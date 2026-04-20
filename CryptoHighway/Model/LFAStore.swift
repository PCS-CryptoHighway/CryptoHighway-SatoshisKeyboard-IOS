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
    // --- BACKEND STATE (from WebSocket lfa:state_update) ---
    @Published var rawCombo: String = "0"
    @Published var displayCombo: String = "0"
    @Published var rawScore: String = "0"
    @Published var displayScore: String = "0"
    @Published var isOmegatsuActive: Bool = false
    @Published var isOmegatsuTriggered: Bool = false

    // --- OMEGATSU RESULT (from WebSocket lfa:omegatsu_result) ---
    @Published var omegatsuResult: LFAOmegatsuResult? = nil

    // --- P1X EARNED (from Ultimate reward) ---
    @Published var lastP1xEarned: String = "0"

    // --- FIRE STACKS (görsel bilgi — otokombo backend'de hesaplanıyor) ---
    @Published var fireStacks: Int = 0

    // --- VISUAL STATES (client-only) ---
    @Published var items: [LFAGameItem] = []
    @Published var slashTrigger: Int = 0
    @Published var comboPhase: LFAComboPhase = .idle
    @Published var isOverlayVisible: Bool = false

    // --- OPTIMISTIC COMBO (client-side prediction) ---
    private var localCombo: Int = 0
    private var lastServerComboTime: Date = .distantPast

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

                // Sunucu değeri lokal combo'dan büyükse veya eşitse → kabul et (authoritative)
                // Sunucu 0 gönderiyorsa → gerçek reset (decay veya overload)
                // Sunucu değeri lokal combo'dan küçükse VE son 500ms içinde tıklama yapıldıysa → atla (gecikmeli mesaj)
                let timeSinceLastServer = Date().timeIntervalSince(self.lastServerComboTime)
                let isStale = serverCombo < self.localCombo && serverCombo > 0 && timeSinceLastServer < 0.5

                if !isStale {
                    self.rawCombo = state.rawCombo
                    self.displayCombo = state.displayCombo
                    self.localCombo = serverCombo
                    self.lastServerComboTime = Date()
                }

                // Score, omegatsu vs. her zaman güncelle
                self.rawScore = state.rawScore
                self.displayScore = state.displayScore
                self.isOmegatsuActive = state.isOmegatsuActive
                self.isOmegatsuTriggered = state.isOmegatsuTriggered

                let comboForPhase = isStale ? self.localCombo : serverCombo
                self.comboPhase = comboForPhase == 0 ? .idle : (comboForPhase == 1 ? .firstTap : .again)

                if state.p1xEarned != "0" {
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
            .sink { rejection in
                NotificationCenter.default.post(
                    name: .showInAppToast,
                    object: nil,
                    userInfo: [
                        "title": "Action Rejected",
                        "message": rejection.reason == "INSUFFICIENT_P1X_FOR_ONEGETSU"
                            ? "Not enough P1X for Onegetsu (1M required)"
                            : rejection.reason,
                        "icon": "xmark.circle.fill",
                        "color": "FF6467"
                    ]
                )
            }
            .store(in: &cancellables)
    }

    // MARK: - Send Actions via WebSocket

    private func sendRaw(_ action: LFAAction) {
        RealTimeCenter.shared.sendLFAAction(action)
        slashTrigger += 1
    }

    /// Tap → Normal (+1 combo). Opens 1.9s Ultimate window.
    func sendNormal() {
        localCombo += 1
        displayCombo = formatCombo(localCombo)
        rawCombo = "\(localCombo)"
        comboPhase = localCombo == 1 ? .firstTap : .again
        sendRaw(.normal)
        openUltimateWindow()
    }

    /// Swipe → Dash (+3 combo). Opens 1.9s Ultimate window.
    func sendDash() {
        localCombo += 3
        displayCombo = formatCombo(localCombo)
        rawCombo = "\(localCombo)"
        comboPhase = .again
        sendRaw(.dash)
        openUltimateWindow()
    }

    private func formatCombo(_ value: Int) -> String {
        if value >= 1_000_000_000 { return String(format: "%.1fB", Double(value) / 1_000_000_000) }
        if value >= 1_000_000 { return String(format: "%.1fM", Double(value) / 1_000_000) }
        if value >= 1_000 { return String(format: "%.1fK", Double(value) / 1_000) }
        return "\(value)"
    }

    /// Left button → Ultimate (consume combo). Opens 1.9s Omegatsu window.
    func sendUltimate() {
        guard canUltimate else { return }
        sendRaw(.ultimate)
        canUltimate = false
        ultimateTimer?.cancel()
        openOmegatsuWindow()
    }

    /// Right button → Onegetsu (+10 combo)
    func sendOnegetsu() {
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

    /// Tap during Omegatsu overlay
    func recordOmegatsuTap() {
        sendRaw(.normal)
        slashTrigger += 1
    }

    // MARK: - Chain Windows (1.9s)

    private func openUltimateWindow() {
        canUltimate = true
        canOmegatsu = false
        ultimateTimer?.cancel()
        omegatsuTimer?.cancel()
        let work = DispatchWorkItem { [weak self] in
            self?.canUltimate = false
        }
        ultimateTimer = work
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.9, execute: work)
    }

    private func openOmegatsuWindow() {
        canOmegatsu = true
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
        fireStacks = stacks
        // Client combo artırmaz — Dumb Client prensibi
        // Backend fire worker her 100ms'de combo artırıp lfa:state_update push ediyor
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
        localCombo = 0
        rawCombo = "0"
        displayCombo = "0"
        rawScore = "0"
        displayScore = "0"
        isOmegatsuActive = false
        isOmegatsuTriggered = false
        omegatsuResult = nil
        comboPhase = .idle
        isOverlayVisible = false
        canUltimate = false
        canOmegatsu = false
        ultimateTimer?.cancel()
        omegatsuTimer?.cancel()
        fireStacks = 0
    }
}
