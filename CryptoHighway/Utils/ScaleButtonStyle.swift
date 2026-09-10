//
//  ScaleButtonStyle.swift
//  CryptoHighway
//
//  Reader Design Language (RDL) — secondary press feedback.
//  =========================================================
//  RDL button ladder (2026-05-10):
//    • `LFAPressStyle`     → primary game/action button (scale 0.92 + opacity
//                            0.82, easeOut 0.08s + spring 0.22/0.7).
//                            Buy/Sell, LFA action, ProActionPanel, header CTA.
//    • `ScaleButtonStyle`  → secondary subtle press (scale 0.95, easeInOut
//                            0.10s, no opacity, no haptic). Card-like list
//                            buttons, equipment cells, modal dismiss.
//    • `OrganicButtonStyle`→ DEPRECATED (RDL'de yok), pbxproj membership için
//                            dosya tutuluyor — yeni call-site EKLEME.
//
//  Felsefe: Maximinimalist. Primary = dopamin tıkı (scale + opacity + spring),
//  secondary = sessiz onay (scale only, easeInOut). İki tier yeter.
//
//  Created by Mahmut Özkan on 5.02.2026 — RDL header eklendi 2026-05-10.
//

import SwiftUI

struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

/// Depodaki ÜÇÜNCÜ haptik yolu — ve 2026-09-09'a kadar tek KORUMASIZ olanı.
///
/// Ayarlar → "Haptic Feedback" mandalı (`@AppStorage("hapticEnabled")`) iki yolda
/// zaten okunuyordu (`HapticManager.fire` · `SFXManager.haptic`), bu global
/// fonksiyonda okunmuyordu. Oyuncu mandalı kapatıyor, telefon titremeye devam
/// ediyordu: **271 çağrı / 126 dosya**, PARA YOLU dahil (PurchaseScreen 16 ·
/// HighwayPassView 5 · PurchaseAlerts 2 · CreateStoreItem 2 · VIPStatusView 1
/// = 26). Ürünün kendi verdiği söz yalandı — merdivenin 2. basamağı
/// (İDDİA DOĞRULUĞU), üstelik en çok para ekranında.
///
/// Guard TEK TANIMDA duruyor; 271 çağrı yerinin HİÇBİRİNE dokunulmadı — LFA
/// MEKANİĞİ DONUK ve tap zone'a gesture yasağı var. LFA bölgesi sınıflandırıldı
/// (yöntem: yol/ad LFA·Onegetsu içeriyor → 12 çağrı / 9 dosya; komşu klasörler
/// Signal·Game·Forge de sayılırsa → 26 çağrı / 13 dosya). Hiçbiri tap zone
/// değil: `LFAPlayView` bu fonksiyonu HİÇ çağırmıyor (0 isabet), o yüzey
/// doğrudan generator kullanıyor ve AYRI bir kalemdir.
/// Nöbet: `tools/feel/haptik_anahtari_guard.py` (Y1 · Y2 · Y3 · Y4).
func hapticFeedback(style: UIImpactFeedbackGenerator.FeedbackStyle? = nil) {
    guard SFXManager.shared.hapticEnabled else { return }
    let generator = UIImpactFeedbackGenerator(style: style ?? .light)
    generator.impactOccurred()
}
