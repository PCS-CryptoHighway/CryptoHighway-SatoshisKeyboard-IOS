//
//  LFAStore.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 12.12.2025.
//

import SwiftUI
import Combine

@MainActor
class LFAStore: ObservableObject {
    @Published var combo: Int = 0
    @Published var cps: Double = 0
    @Published var items: [LFAGameItem] = []
    @Published var isOnegetsuActive: Bool = false
    
    // YENİ DEĞİŞKEN: Sadece elle yapılan tıklamaları sayar
    @Published var manualClickCount: Int = 0
    
    // Idle kontrolü
    var lastInteractionTime: Date = Date()
    private let maxIdleTime: TimeInterval = 100 // 100 saniye
    
    // Birikim havuzu
    private var accumulator: Double = 0
    
    func setItems(_ newItems: [LFAGameItem]) {
        self.items = newItems
    }
    
    func resetGame() {
        combo = 0
        manualClickCount = 0
        cps = 0
        accumulator = 0
        lastInteractionTime = Date()
        
        isOnegetsuActive = true
        Task {
            try? await Task.sleep(nanoseconds: 1 * 1_000_000_000)
            self.isOnegetsuActive = false
        }
    }
    
    // Kullanıcı butona bastığında
    func click() {
        let now = Date()
        
        // Eğer kullanıcı 100 saniyeden sonra ilk kez basıyorsa önce oyunu sıfırla
        if now.timeIntervalSince(lastInteractionTime) > maxIdleTime {
            resetGame()
            return
        }
        
        // 1. Hem genel puanı hem de elle tıklama sayısını artır
        combo += 1
        manualClickCount += 1
        
        // 2. Hızı güncelle (Sadece manuel tıklamaya göre)
        let stepCPS = manualClickCount / 10
        self.cps = Double(stepCPS)
   
        
        // IDLE SÜRESİNİ SIFIRLAYAN TEK YER BURASI OLMALI
        lastInteractionTime = now
        
        objectWillChange.send()
    }
    
    // Zamanlayıcı (Timer)
    func tick(deltaTime: TimeInterval) {
        let now = Date()
        
        if items.isEmpty { return }
        
        // Idle Kontrolü: Son tıklamadan bu yana geçen süre maxIdleTime'ı geçtiyse sıfırla
        if now.timeIntervalSince(lastInteractionTime) > maxIdleTime {
            if combo > 0 {
                print("Idle süresi doldu, oyun sıfırlanıyor...") // Debug için
                resetGame()
            }
            return
        }
        
        // Otomatik Artış Mantığı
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
}
