//
//  SessionHeatTracker.swift
//  CryptoHighway
//
//  Session Ascension Heat — üst üste kazançları (chain complete / kârlı kapanış /
//  drop) sayar ve her SONRAKİ kutlamayı YÜKSELTİR. MOBA multi-kill merdiveni
//  psikolojisi: oyuncu kendini yükselirken HİSSEDER ("on fire"), bir sonraki
//  basamağı kovalar. Oturumun 1. zinciri ile 12.-üst-üste'si apayrı ekranlar olur.
//
//  MantraVault / CelebrationExclusion deseni: @MainActor singleton, İMPERATİF
//  okuma (SwiftUI observation YOK → LFA tap-frekansı re-render invariant'ı korunur,
//  donma riski yok). Zaman penceresi: son kazançtan `coolWindow` geçtiyse streak
//  sessizce sıfırlanır ("hareketsizlikte soğur"). LFA MEKANİĞİNE SIFIR TEMAS —
//  yalnız mevcut kutlama host'larının şiddet-ölçeğini besler.
//

import Foundation

/// Not @MainActor — CelebrationExclusion gibi plain singleton; tüm erişim zaten
/// main-thread kutlama yollarından (asyncAfter / View metodları), eşzamanlı
/// erişim yok. Böylece main-thread closure'lardan izolasyon hatası olmadan çağrılır.
final class SessionHeatTracker {
    static let shared = SessionHeatTracker()
    private init() {}

    private(set) var wins: Int = 0
    private var lastWinAt: Date?
    private let coolWindow: TimeInterval = 90   // pencere: 90s içinde gelmeyen kazanç streak'i kesmez

    /// Bir kazanç kaydeder (chain complete / kârlı kapanış / drop). Pencere
    /// dolduysa önce sıfırlar. Güncel streak'i döndürür.
    @discardableResult
    func registerWin() -> Int {
        let now = Date()
        if let last = lastWinAt, now.timeIntervalSince(last) > coolWindow {
            wins = 0
        }
        wins += 1
        lastWinAt = now
        return wins
    }

    /// Güncel heat seviyesi (zaman penceresi dahil). 0 = soğuk.
    var level: Int {
        guard let last = lastWinAt, Date().timeIntervalSince(last) <= coolWindow else { return 0 }
        return wins
    }

    /// Heat bandı etiketi ("×3  ASCENDING") — 3'ün altında nil (band görünmez).
    var bandLabel: String? {
        let n = level
        if n >= 8 { return "\(n)x  UNSTOPPABLE" }
        if n >= 5 { return "\(n)x  UNCHAINED" }
        if n >= 3 { return "\(n)x  ASCENDING" }
        return nil
    }

    /// registerWin() ETKİSİ OLMADAN, bir sonraki kazançtaki bandı ÖNİZLER (level+1;
    /// coolWindow her iki durumda doğru). Saf fabrikaların (fromPnL) sayacı ARTIRMADAN
    /// "yaklaşan" bandı okuması için → gösterilmeyen/superseded spec'ler heat'i şişirmez
    /// (gerçek sayım render'da registerWin ile bir kez). Denetim: heat over-count fix.
    var projectedBandLabel: String? {
        let n = level + 1
        if n >= 8 { return "\(n)x  UNSTOPPABLE" }
        if n >= 5 { return "\(n)x  UNCHAINED" }
        if n >= 3 { return "\(n)x  ASCENDING" }
        return nil
    }

    /// Kutlama şiddeti boost'u (0 → ~0.4) — tier-flash/glow'u yükseltir.
    var intensityBoost: CGFloat {
        min(0.4, CGFloat(max(0, level - 2)) * 0.06)
    }
}
