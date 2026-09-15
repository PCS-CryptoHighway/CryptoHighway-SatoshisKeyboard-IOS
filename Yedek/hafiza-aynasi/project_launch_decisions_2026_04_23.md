---
name: Launch Decisions (2026-04-23)
description: CryptoHighway LFA launch için kullanıcının §4 Açık Sorular'a verdiği net cevaplar
type: project
originSessionId: 86a3c33f-3bf5-48bd-ab38-71aecaca7472
---
Kullanıcı 2026-04-23'te plan'ın §4 Açık Sorular bölümüne cevap verdi. Karar seti:

- **Coğrafya**: Global target (EU dahil). EU Trader Status zorunlu.
- **Real coin isimleri (BTC/ETH)**: UI'da görünür kalacak. Oyun kapalı sistem, dış finansman yok. Cryptomania/Lebit precedent.
- **IAP tipleri**: Subscriptions + Consumable + Non-Consumable üçü de aktif.
- **Analytics SDK**: YOK. FirebaseAuth + Firebase Cloud Messaging var. FirebaseAnalytics/Mixpanel/AppsFlyer/Amplitude/Crashlytics yok. **ATT gerekmiyor**, `NSUserTrackingUsageDescription` olmayacak.
- **Privacy Policy URL**: şu an yok — üretilecek ve host edilecek.
- **Demo reviewer account**: hazır değil — oluşturulacak (early adopter Basic grant + dev script ile inventory pre-seed).
- **P2P (user-to-user)**: YOK. Backend `src/features/p2p/*` + iOS `P2PService.swift` silinecek. Sadece user ↔ game marketplace (gold ↔ items) kalacak.
- **Real-money etkileşim**: SIFIR. Kalıntı bulunursa silinecek.
- **LFA cash-out**: P1X hiçbir şeye çevrilmez. Tek istisna: Barbell strategy aktifse %10 P1X ile CryptoMarket simülasyon işlemi deneyebilir (hala virtual).
- **Disclaimer**: first-launch UserDefaults flag ile gösteriliyor (DisclaimerViewModel.checkFirstLaunch). Backend'den metin geliyor. Profesyonelleştirilecek (legal-grade paragraf + inline footer'lar her "real coin price" gösterilen yerde).

Kod tarafında bloke eden tek spec: subscription tier grant tablosu (P1X/Gold/item listesi first + monthly — kullanıcı dolduracak, §10.5).

**How to apply:** bu kararlar launch'a kadar sabit. Yeni iş önerirken bu setten sapma varsa kullanıcıya önce doğrula.
