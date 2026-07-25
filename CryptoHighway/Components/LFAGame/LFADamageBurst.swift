//
//  LFADamageBurst.swift
//  CryptoHighway
//
//  KANONİK FEEDBACK DİLİ — LFA combo +N artık $+5 realize pop'unun BİREBİR
//  aynısı (merkez RealizePopView). Eski floating combat text (yana saçılan
//  yukarı uçan +N) kaldırıldı: her tap deltası merkez `.realizePop`'a gider.
//
//  Yüksek-frekans koruması: LEADING-THROTTLE + COALESCE. İlk tap'te anında pop,
//  `window` boyunca deltalar toplanır → tek trailing pop. Rapid tap merkez flash
//  strobe YAPMAZ; combo büyüdükçe intensity ladder küçük tap'i subtle tutar.
//  Tap zone gesture'ına / spawn tetikleyicilerine SIFIR dokunuş — yalnız çıktı
//  kanalı değişti (floating view → merkez pop).
//

import SwiftUI

@MainActor
enum DamageBurstEmitter {
    /// Sürekli tap sırasında en fazla bu sıklıkta merkez pop (leading + trailing).
    static let window: TimeInterval = 0.28

    private static var pendingDelta: Int = 0
    private static var lastFire: Date = .distantPast
    private static var trailingToken: Int = 0

    /// Denetim fix (HIGH, build 206) — tier PROKLAMASYON bannerı postlandığında
    /// tap-pop'lar bu ana kadar SUSTURULUR (tek-slot RealizePopHost'ta banner'ı
    /// ezmesinler; trailing coalesce DAHİL — pending de düşürülür). Banner'ı
    /// postlayan yüzey set eder; her iki emitter çağıranı (LFAPlayView +
    /// InstantComboView) otomatik kapsanır.
    static var suppressUntil: Date = .distantPast

    /// Denetim fix (HIGH, build 207) — spawn artık NO-OP: LFAPlayView ve
    /// InstantComboView İKİSİ de aynı rawCombo geçişinden spawn çağırınca pop
    /// 2× şişik sayı gösteriyordu (dürüstlük ihlali) + InstantComboView unseeded
    /// ilk delta TÜM persisted combo'yu tek pop'ta basıyordu ("+12.3K"). Delta
    /// üretimi tek kaynağa taşındı: TierAnnouncerWatcher (global leaf) rawCombo
    /// geçişinden GERÇEK delta'yı hesaplar ve emit(amount:) çağırır. İmza,
    /// dondurulmuş call-site'lar (InstantComboView — dosyaya dokunulmaz) derlensin
    /// diye korunur; gövde zararsız.
    static func spawn(amount: Int) {
        _ = amount  // no-op — tek kaynak: TierAnnouncerWatcher → emit(amount:)
    }

    /// TEK yetkili giriş — global watcher'ın hesapladığı gerçek delta.
    /// Deltalar toplanır, throttle'lı merkez $+5 pop'u olarak yayınlanır.
    static func emit(amount: Int) {
        guard amount > 0 else { return }
        pendingDelta += amount
        let since = Date().timeIntervalSince(lastFire)
        if since >= window {
            fire()                                  // leading — anında responsive
        } else {
            trailingToken += 1
            let token = trailingToken
            DispatchQueue.main.asyncAfter(deadline: .now() + (window - since)) {
                guard token == trailingToken else { return }   // yeni delta devraldı
                if pendingDelta > 0 { fire() }
            }
        }
    }

    private static func fire() {
        // Banner suppress penceresi — birikmiş delta da düşer (pencere sonunda
        // dev bir gecikmiş pop banner'ın üstüne binmesin; sayı zaten combo'da).
        guard Date() >= suppressUntil else { pendingDelta = 0; return }
        let total = pendingDelta
        pendingDelta = 0
        lastFire = Date()
        guard total > 0 else { return }
        NotificationCenter.default.post(
            name: .realizePop,
            object: RealizePayload(
                heroText: "+\(formatBurst(total))",
                amount: total,
                tone: .gain,
                sound: .silent   // tap zone zaten kendi sesini çalıyor
            )
        )
    }

    /// Burst sayı formatı — pixel-art kısaltma (B/M/K). "$" yok (sim/no-real-money).
    static func formatBurst(_ value: Int) -> String {
        if value >= 1_000_000_000 { return String(format: "%.1fB", Double(value) / 1e9) }
        if value >= 1_000_000     { return String(format: "%.1fM", Double(value) / 1e6) }
        if value >= 1_000         { return String(format: "%.1fK", Double(value) / 1e3) }
        return "\(value)"
    }
}
