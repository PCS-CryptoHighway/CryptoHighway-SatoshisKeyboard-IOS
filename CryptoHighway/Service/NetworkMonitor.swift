//
//  NetworkMonitor.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 02.02.2026.
//

import Foundation
import Network
import Combine
import UIKit

/// İnternet bağlantısını takip eden singleton sınıf.
/// NWPathMonitor kullanarak ağ durumunu dinler ve değişiklik olduğunda yayınlar.
final class NetworkMonitor: ObservableObject {
    static let shared = NetworkMonitor()
    
    /// Anlık bağlantı durumu - true ise internet var
    /// #461: false → true geçişi `.skBaglantiDondu` duyurur (yol bildirimi ya da `yoklamaUlasti`); sunucudan
    /// tazelenen ekranlar bunu `SKBaglantiDonusu.oneGelisVeyaDonus` ile dinler.
    @Published private(set) var isConnected: Bool = true {
        didSet {
            // Yalnız uygulama öndeyken: arkadaki dönüşte ekranlar zaten öne gelişte (`didBecomeActive`) tazelenir;
            // arkada tazelemek "görüldü" damgası basardı (SKDersOynatici, KARAR 42 d).
            if isConnected && !oldValue && UIApplication.shared.applicationState == .active {
                NotificationCenter.default.post(name: .skBaglantiDondu, object: nil)
            }
        }
    }

    /// #461: HER yol bildirimi (durum aynı kalsa da — arayüz değişti, Wi-Fi geldi) ana kuyrukta duyurulur.
    /// Çevrimdışı perdesi bunu "hemen yokla" anı sayar; yol bildirimi takılsa bile perde yoklamayla kapanır.
    let yolGuncellendi = PassthroughSubject<Void, Never>()
    
    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "NetworkMonitor", qos: .utility)
    
    /// Debounce için work item - hızlı değişimlerde gereksiz tetiklenmeleri önler
    private var debounceWorkItem: DispatchWorkItem?
    
    /// Debounce süresi (saniye)
    private let debounceDelay: TimeInterval = 1.0
    
    private init() {
        startMonitoring()
        #if DEBUG
        provaKopusuKur()
        #endif
    }
    
    private func startMonitoring() {
        monitor.pathUpdateHandler = { [weak self] path in
            guard let self = self else { return }
            #if DEBUG
            // #461 prova: yol bildirimi "takılı" — 19 dk olayının birebiri (kopuştan sonra satisfied hiç gelmez).
            if SKX461KopusProvasi.yolTakili { return }
            #endif
            DispatchQueue.main.async { self.yolGuncellendi.send() }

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
    
    /// #461: sunucu yoklaması bağlantıyı KANITLADI (herhangi bir HTTP cevabı). Yol bildirimi takılı kalmış olabilir;
    /// bayrak burada döner ki `RealTimeService` (bu bayrağa kapılı) soketi yeniden açsın ve ekranlar tazelensin.
    /// Gerçek bir sonraki kopuşta yol bildirimi bayrağı yine false yapar. Ana kuyrukta çağrılır.
    func yoklamaUlasti() {
        if !isConnected { isConnected = true }
    }

    #if DEBUG
    /// #461 prova (`-sk_x461_kopus <sn>`, isteğe `-sk_x461_kopus_an <sn>`): açılıştan `an` sn sonra yol bildirimi
    /// takılır ve bayrak false olur (perde açılır); `sn` boyunca sunucu yoklaması erişilemeyen adrese gider.
    /// Sonra yoklama GERÇEK sunucuya sorar; yol bildirimi takılı kalır. Release'te yok.
    func provaKopusuKur() {
        guard let an = SKX461KopusProvasi.baslangic else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + an) { [weak self] in
            SKX461KopusProvasi.kopusAn = Date()
            SKX461KopusProvasi.yolTakili = true
            self?.debounceWorkItem?.cancel()
            self?.isConnected = false
            print("=== X461 prova kopuş \(Date()) ===")
        }
    }
    #endif

    deinit {
        debounceWorkItem?.cancel()
        monitor.cancel()
    }
}

#if DEBUG
/// #461 ölçüm anahtarı (yalnız DEBUG, yalnız başlatma argümanı; kalıcı yazım yok).
enum SKX461KopusProvasi {
    private static var argumanlar: [String] { ProcessInfo.processInfo.arguments }
    private static func sayi(_ ad: String) -> TimeInterval? {
        guard let i = argumanlar.firstIndex(of: ad), i + 1 < argumanlar.count else { return nil }
        return TimeInterval(argumanlar[i + 1])
    }
    /// Kopuşun süresi (sn): bu süre boyunca yoklama erişilemeyen adrese gider.
    static var sure: TimeInterval? { sayi("-sk_x461_kopus") }
    /// Kopuşun açılıştan sonraki anı (sn); argüman yoksa prova yok.
    static var baslangic: TimeInterval? { sure == nil ? nil : (sayi("-sk_x461_kopus_an") ?? 12) }
    static var yolTakili = false
    static var kopusAn: Date?
    /// Yoklama şu an "kopuk" mu (prova penceresinin içinde).
    static var kopuk: Bool {
        guard let an = kopusAn, let sure else { return false }
        return Date().timeIntervalSince(an) < sure
    }
}
#endif
