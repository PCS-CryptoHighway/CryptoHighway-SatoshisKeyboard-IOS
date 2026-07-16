//
//  HapticManager.swift
//  CryptoHighway
//
//  Organic, biyolojik his veren haptic feedback merkezi.
//  Mevcut global hapticFeedback() (light) ve SFXManager.HapticEvent korunur;
//  bu enum varyantlar alışveriş başarı/hata/scroll tık-tık gibi tasarım
//  kararlarına izin verir. Çatışmayı önlemek için nested `Event` adıyla.
//

import UIKit

enum HapticManager {
    enum Event {
        case tap            // Default light tap (button press)
        case soft           // Çok hafif organik tık (scroll item geçişi)
        case rigid          // Sert, ani (UI seçim, kategori değişimi)
        case heavy          // Tok ve ağır (alışveriş başarılı, BUY/SELL submit)
        case success        // .success notification + heavy impact (purchase complete)
        case error          // Çift vuruş rigid (validation failure, transaction fail)
        case warning        // .warning notification (insufficient funds, edge state)
        case selectionChanged // UISelectionFeedback (numpad digit, picker)
    }

    private static let lightGenerator = UIImpactFeedbackGenerator(style: .light)
    private static let softGenerator = UIImpactFeedbackGenerator(style: .soft)
    private static let rigidGenerator = UIImpactFeedbackGenerator(style: .rigid)
    private static let heavyGenerator = UIImpactFeedbackGenerator(style: .heavy)
    private static let notificationGenerator = UINotificationFeedbackGenerator()
    private static let selectionGenerator = UISelectionFeedbackGenerator()

    /// Pre-warm tüm generator'ları — ilk fire'da latency düşer.
    /// Genelde view onAppear'da çağrılır (örn. NewTerminalView).
    static func prepare() {
        lightGenerator.prepare()
        softGenerator.prepare()
        rigidGenerator.prepare()
        heavyGenerator.prepare()
        notificationGenerator.prepare()
        selectionGenerator.prepare()
    }

    static func fire(_ event: Event) {
        // Settings → Haptic toggle'ına saygı (SFXManager.haptic ile aynı guard;
        // bu yol toggle'ı bypass ediyordu — kullanıcı kapatsa da titriyordu).
        guard SFXManager.shared.hapticEnabled else { return }
        switch event {
        case .tap:
            lightGenerator.impactOccurred()
        case .soft:
            softGenerator.impactOccurred(intensity: 0.5)
        case .rigid:
            rigidGenerator.impactOccurred()
        case .heavy:
            heavyGenerator.impactOccurred()
        case .success:
            heavyGenerator.impactOccurred()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
                notificationGenerator.notificationOccurred(.success)
            }
        case .error:
            rigidGenerator.impactOccurred()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
                rigidGenerator.impactOccurred()
            }
        case .warning:
            notificationGenerator.notificationOccurred(.warning)
        case .selectionChanged:
            selectionGenerator.selectionChanged()
        }
    }
}
