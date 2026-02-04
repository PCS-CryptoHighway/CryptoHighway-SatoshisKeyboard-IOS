//
//  NetworkMonitor.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 02.02.2026.
//

import Foundation
import Network
import Combine

/// İnternet bağlantısını takip eden singleton sınıf.
/// NWPathMonitor kullanarak ağ durumunu dinler ve değişiklik olduğunda yayınlar.
final class NetworkMonitor: ObservableObject {
    static let shared = NetworkMonitor()
    
    /// Anlık bağlantı durumu - true ise internet var
    @Published private(set) var isConnected: Bool = true
    
    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "NetworkMonitor", qos: .utility)
    
    /// Debounce için work item - hızlı değişimlerde gereksiz tetiklenmeleri önler
    private var debounceWorkItem: DispatchWorkItem?
    
    /// Debounce süresi (saniye)
    private let debounceDelay: TimeInterval = 1.0
    
    private init() {
        startMonitoring()
    }
    
    private func startMonitoring() {
        monitor.pathUpdateHandler = { [weak self] path in
            guard let self = self else { return }
            
            let newStatus = path.status == .satisfied
            
            // Önceki debounce'u iptal et
            self.debounceWorkItem?.cancel()
            
            // Yeni debounce work item oluştur
            let workItem = DispatchWorkItem { [weak self] in
                guard let self = self else { return }
                
                // Main thread'de güncelle
                DispatchQueue.main.async {
                    // Sadece durum gerçekten değiştiyse güncelle
                    if self.isConnected != newStatus {
                        self.isConnected = newStatus
                    }
                }
            }
            
            self.debounceWorkItem = workItem
            
            // Debounce delay sonra çalıştır
            self.queue.asyncAfter(deadline: .now() + self.debounceDelay, execute: workItem)
        }
        
        monitor.start(queue: queue)
    }
    
    deinit {
        debounceWorkItem?.cancel()
        monitor.cancel()
    }
}
