//
//  RealTimeViewModel.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 9.02.2026.
//

import Combine
import Foundation

/// Real-time data için app-level ViewModel.
/// Bu ViewModel uygulama başlatıldığında dinlemeye başlar ve hiçbir zaman durdurmaz.
/// Sayfa geçişlerinde subscription sorunlarını önler.
@MainActor
final class RealTimeViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    @Published var onlineCount: Int = 0
    @Published var projectedUsd: String = "0"
    @Published var unrealizedPnl: Decimal = 0
    
    // MARK: - Private Properties
    
    private var cancellables = Set<AnyCancellable>()
    private var isListening = false
    
    // MARK: - Public Methods
    
    /// Uygulama başlatıldığında bir kere çağrılır.
    /// Socket bağlantısını kurar ve subscription'ları başlatır.
    func startListening() {
        guard !isListening else { return }
        isListening = true
        
        // 1. Socket bağlantısını kur
        RealTimeCenter.shared.connect()
        
        // 2. Presence subscription
        RealTimeCenter.shared.subscribePresence()
        
        // 3. Online count dinle
        RealTimeCenter.shared.service.onlineCount
            .receive(on: DispatchQueue.main)
            .sink { [weak self] count in
                self?.onlineCount = count
            }
            .store(in: &cancellables)
        
        // 4. Equity subscription
        RealTimeCenter.shared.subscribeEquity()
        
        RealTimeCenter.shared.service.equityUpdates
            .throttle(for: .milliseconds(300), scheduler: RunLoop.main, latest: true)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] update in
                guard let self = self else { return }
                
                let projectedValue = update.projected
                let unrealizedPnlValue = update.unrealizedPnl
                
                if self.unrealizedPnl != unrealizedPnlValue {
                    self.unrealizedPnl = unrealizedPnlValue
                }
                
                let newProjectedString = NSDecimalNumber(decimal: projectedValue).stringValue
                if self.projectedUsd != newProjectedString {
                    self.projectedUsd = newProjectedString
                }
            }
            .store(in: &cancellables)
    }
}
