//
//  LFAStore.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 12.12.2025.
//

import SwiftUI
import Combine
import QuartzCore

enum LFAComboPhase {
    case idle
    case firstTap
    case again
}

enum LFAGameMode: String, CaseIterable, Identifiable {
    case mini = "Mini"
    case classic = "Classic"
    case laser = "Laser"

    var id: String { rawValue }

    var subtitle: String {
        switch self {
        case .mini: return "Quick tap session"
        case .classic: return "Extended clicker mode"
        case .laser: return "3.7s burst score"
        }
    }

    var icon: String {
        switch self {
        case .mini: return "bolt.fill"
        case .classic: return "flame.fill"
        case .laser: return "scope"
        }
    }

    var accentColor: Color {
        switch self {
        case .mini: return Color(hex: "2DD4A8")
        case .classic: return Color(hex: "F59E0B")
        case .laser: return Color(hex: "8B5CF6")
        }
    }

    /// Mini & Classic use claim, Laser uses score
    var usesClaim: Bool {
        self != .laser
    }
}

@MainActor
class LFAStore: ObservableObject {
    // --- OYUN VERİLERİ ---
    @Published var combo: Int = 0
    @Published var cps: Double = 0
    @Published var items: [LFAGameItem] = []
    @Published var gameMode: LFAGameMode = .mini
    
    // --- EFEKT STATELERİ ---
    @Published var isOnegetsuActive: Bool = false // Sağ butonu aktif eden mod
    @Published var isOverlayVisible: Bool = false // Siyah ekranın açık olup olmadığı
    
    @Published var manualClickCount: Int = 0
    @Published var slashTrigger: Int = 0
    @Published var comboPhase: LFAComboPhase = .idle
    
    // --- TASK YÖNETİMİ ---
    private var oneGetsuTimerTask: Task<Void, Never>?
    private var gameDurationTask: Task<Void, Never>?
    
    // --- DISPLAY LINK TIMER ---
    private var displayLink: CADisplayLink?
    private var lastFrameTime: CFTimeInterval = 0
    private var isTimerRunning = false
    
    // --- TIKLAMA KAYITLARI (Onegetsu Modu İçin) ---
    private var sessionClickCount: Int = 0
    private var sessionTimestamps: [Double] = []
    
    var lastInteractionTime: Date = Date()
    private let maxIdleTime: TimeInterval = 100
    private var accumulator: Double = 0

    // --- EQUIPMENT STATS ---
    var cpsMaxLimit: Double = 5          // CPS_MASTER: max CPS cap
    var mugetsuMultiplier: Double = 2    // MUGETSU_MASTER: burst mode multiplier
    var cpsPerTrigger: Double? = nil     // ITM_104: bonus CPS every 10 taps (nil = no effect)
    var hasCPSMaster: Bool = false       // Whether CPS mechanic is enabled

    /// Configure equipment stats before game starts (call once after fetching equipped items)
    func configureEquipmentStats(cpsMaxLimit: Double, mugetsuMultiplier: Double, cpsPerTrigger: Double?, hasCPSMaster: Bool) {
        self.cpsMaxLimit = cpsMaxLimit
        self.mugetsuMultiplier = mugetsuMultiplier
        self.cpsPerTrigger = cpsPerTrigger
        self.hasCPSMaster = hasCPSMaster
    }
    
    // MARK: - DISPLAY LINK TIMER
    func startTimer() {
        guard !isTimerRunning else { return }
        isTimerRunning = true
        
        displayLink = CADisplayLink(target: self, selector: #selector(displayLinkTick))
        displayLink?.preferredFrameRateRange = CAFrameRateRange(minimum: 10, maximum: 15, preferred: 10)
        displayLink?.add(to: .main, forMode: .common)
        lastFrameTime = CACurrentMediaTime()
    }
    
    func stopTimer() {
        displayLink?.invalidate()
        displayLink = nil
        isTimerRunning = false
    }
    
    @objc private func displayLinkTick() {
        let currentTime = CACurrentMediaTime()
        let deltaTime = currentTime - lastFrameTime
        lastFrameTime = currentTime
        tick(deltaTime: deltaTime)
    }
    
    var hasFireItem: Bool {
        items.contains { $0.name.lowercased().contains("fire") }
    }

    func setItems(_ newItems: [LFAGameItem]) {
        self.items = newItems
    }
    
    func resetGame() {
        combo = 0
        manualClickCount = 0
        cps = 0
        accumulator = 0
        lastInteractionTime = Date()
        comboPhase = .idle

        // Resetlenirse her şeyi iptal et
        oneGetsuTimerTask?.cancel()
        gameDurationTask?.cancel()

        withAnimation {
            isOnegetsuActive = false
            isOverlayVisible = false
        }
    }
    
    // MARK: - SOL BUTON MANTIĞI
    func activateOneGetsuMode() {
        guard !isOverlayVisible else { return }
        
        oneGetsuTimerTask?.cancel()
        
        withAnimation {
            isOnegetsuActive = true
        }
        
        oneGetsuTimerTask = Task {
            try? await Task.sleep(nanoseconds: 1_000_000_000) // 1 Saniye
            
            if !Task.isCancelled {
                withAnimation {
                    self.isOnegetsuActive = false
                }
            }
        }
    }
    
    // MARK: - SAĞ BUTON MANTIĞI (Onegetsu Başlat)
    func startOneGetsuGame(completion: @escaping (Int, Double) -> Void) {
        guard isOnegetsuActive else { return }
        
        // 1. Sağ buton aktifliğini kapat, Overlay'i aç
        oneGetsuTimerTask?.cancel()
        withAnimation { isOnegetsuActive = false }
        
        // 2. MEVCUT COMBO OYUNUNU BİTİR/SIFIRLA
        // Kullanıcı bu moda girdiğinde arkadaki combo oyunu sıfırlanır.
        self.combo = 0
        self.cps = 0
        self.manualClickCount = 0
        self.accumulator = 0
        self.comboPhase = .idle
        
        // 3. Onegetsu Verilerini Sıfırla
        sessionClickCount = 0
        sessionTimestamps = []
        
        // 4. Overlay'i görünür yap
        self.isOverlayVisible = true
        
        // 5. 3.7 Saniye bekle (RN: OVERLAY_DURATION)
        gameDurationTask?.cancel()
        gameDurationTask = Task {
            // 3.7 saniye bekle
            try? await Task.sleep(nanoseconds: 3_700_000_000)
            
            if !Task.isCancelled {
                self.isOverlayVisible = false
                
                // Eğer hiç tıklanmadıysa istek atma
                if self.sessionClickCount > 0 {
                    let calculatedMR = self.calculateMR(timestamps: self.sessionTimestamps)
                    // Apply MUGETSU_MASTER multiplier to burst score
                    let multipliedScore = Int(Double(self.sessionClickCount) * self.mugetsuMultiplier)
                    completion(multipliedScore, calculatedMR)
                }
            }
        }
    }
    
    // MARK: - OVERLAY TIKLAMA KAYDI
    func recordOnegetsuTap() {
        sessionClickCount += 1
        sessionTimestamps.append(Date().timeIntervalSince1970 * 1000)
    }
    
    // MARK: - NORMAL TIKLAMA (ORTA BUTON)
    func click() {
        let now = Date()
        if now.timeIntervalSince(lastInteractionTime) > maxIdleTime {
            resetGame()
            return
        }
        combo += 1
        manualClickCount += 1

        // CPS calculation: enabled by CPS_MASTER or legacy fire item
        if hasCPSMaster || hasFireItem {
            let rawCPS = Double(manualClickCount / 10)
            self.cps = min(rawCPS, cpsMaxLimit) // Cap at CPS_MASTER stat
        }

        // ITM_104: every 10 taps, add bonus CPS
        if let trigger = cpsPerTrigger, manualClickCount > 0, manualClickCount % 10 == 0 {
            self.cps = min(self.cps + trigger, cpsMaxLimit)
        }

        lastInteractionTime = now
        slashTrigger += 1
        comboPhase = combo == 1 ? .firstTap : .again
    }
    
    func tick(deltaTime: TimeInterval) {
        if items.isEmpty { return }
        
        if cps > 0 {
            let amountToAdd = self.cps * deltaTime
            accumulator += amountToAdd
            if accumulator >= 1.0 {
                let integerPart = Int(floor(accumulator))
                combo += integerPart
                accumulator -= Double(integerPart)
            }
        }
    }
    
    // MARK: - MR HESAPLAMA
    private func calculateMR(timestamps: [Double]) -> Double {
        if timestamps.count < 5 { return 0 }
        
        var maxCPS: Double = 0
        let K = 4
        
        for i in K..<timestamps.count {
            let timeStart = timestamps[i - K]
            let timeEnd = timestamps[i]
            let deltaT = timeEnd - timeStart
            
            if deltaT > 0 {
                let currentCPS = Double(K) / (deltaT / 1000.0)
                if currentCPS > maxCPS {
                    maxCPS = currentCPS
                }
            }
        }
        return Double(String(format: "%.6f", maxCPS)) ?? 0.0
    }
}
