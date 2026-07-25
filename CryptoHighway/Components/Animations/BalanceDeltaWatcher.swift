//
//  BalanceDeltaWatcher.swift
//  CryptoHighway
//
//  Invisible leaf — observes UserViewModel wallet balance changes and
//  fires the KANONİK feedback pop ("+X P1X" / "+X GOLD") when the balance
//  INCREASES by a non-trivial amount (passive harvest claim, marketplace
//  sell, subscription bonus grant, gameplay reward). Decreases (forge cost)
//  intentionally silent so the user doesn't see a "−1T" jarring popup.
//
//  BİRLEŞİK FEEDBACK DİLİ ($+5 realize pop): üstten inen toast yerine artık
//  merkez `RealizePopView` (aynı flash + spring pop + rise/fade + worn accent).
//  P1X yolu LFA refresh'lerinde saniyede-çok geçebildiği için LEADING-THROTTLE +
//  COALESCE var: ilk kazanımda anında pop, sonra `coalesceWindow` boyunca birikir,
//  pencere sonunda tek trailing pop → merkez flash strobe YAPMAZ.
//

import SwiftUI

struct BalanceDeltaWatcher: View {
    @EnvironmentObject var userVM: UserViewModel

    @State private var lastSeenP1x: Decimal? = nil
    @State private var lastSeenGold: Int? = nil

    // Coalesce state — burst'leri tek pop'a indirger (strobe önleme).
    @State private var pendingP1x: Decimal = 0
    @State private var lastP1xFire: Date = .distantPast
    @State private var p1xTrailingToken: Int = 0

    @State private var pendingGold: Int = 0
    @State private var lastGoldFire: Date = .distantPast
    @State private var goldTrailingToken: Int = 0

    /// Minimum delta before firing. Micro-tick spam'i engeller.
    private let p1xMinDelta: Decimal = 1
    private let goldMinDelta: Int = 1
    /// Sürekli kazanım sırasında en fazla bu sıklıkta pop (leading + trailing).
    private let coalesceWindow: TimeInterval = 1.0

    var body: some View {
        Color.clear
            .frame(width: 0, height: 0)
            .allowsHitTesting(false)
            .onChange(of: userVM.wallet?.p1xBalance ?? "") { _, newValue in
                handleP1xChange(newValue)
            }
            .onChange(of: userVM.userItems.first(where: { $0.itemCode == "GOLD" })?.availableQuantity ?? 0) { _, newValue in
                handleGoldChange(newValue)
            }
    }

    // MARK: - P1X

    /// HOMECOMING VAULT POP (deneme, build 208) — kullanıcının sevdiği kayıp an:
    /// build ≤206'da Activity'e dönüşte unseeded ilk-pop TOPLAMI basıyordu
    /// (+shake) ve loading geçişiyle "combine" oluyordu; 207'de bug diye kalktı.
    /// Kasıtlı/dürüst geri getiriş — VARYANT A: cüzdan TOPLAMI, oturumda BİR kez,
    /// ilk gözlemde. Gerçek forAmount ladder (1M+ → .massive → world-shake doğal).
    /// Süreç-ömürlü flag: remount'ta tekrar yok. 0.9s gecikme: Varyant B (combo)
    /// önce oynar, tek-slot host'ta üst üste binmez.
    private static var homecomingVaultShown = false

    private func handleP1xChange(_ raw: String) {
        guard let next = Decimal(string: raw) else { return }
        defer { lastSeenP1x = next }
        guard let last = lastSeenP1x else {
            // first observation — sessiz-seed korunur; deneme: oturum-tekil vault pop.
            if !Self.homecomingVaultShown, next >= 1 {
                Self.homecomingVaultShown = true
                let pretty = formatToShortNumber(NSDecimalNumber(decimal: next).stringValue)
                let amount = NSDecimalNumber(decimal: next).intValue
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) {
                    guard CelebrationExclusion.quietForAutoPresent,
                          !CelebrationExclusion.purchaseAscensionActive,
                          !CelebrationExclusion.achievementActive else { return }
                    NotificationCenter.default.post(
                        name: .realizePop,
                        object: RealizePayload(
                            heroText: "$\(pretty)",
                            subtitle: "YOUR VAULT",
                            amount: amount,
                            tone: .gain,
                            sound: .confirm
                        )
                    )
                }
            }
            return
        }
        let delta = next - last
        guard delta >= p1xMinDelta else { return }
        pendingP1x += delta
        scheduleP1xFire()
    }

    private func scheduleP1xFire() {
        let since = Date().timeIntervalSince(lastP1xFire)
        if since >= coalesceWindow {
            fireP1x()                       // leading — anında responsive pop
        } else {
            // trailing — pencere sonunda birikmiş toplam için tek pop
            p1xTrailingToken += 1
            let token = p1xTrailingToken
            DispatchQueue.main.asyncAfter(deadline: .now() + (coalesceWindow - since)) {
                guard token == p1xTrailingToken else { return }  // yeni delta devraldı
                if pendingP1x >= p1xMinDelta { fireP1x() }
            }
        }
    }

    private func fireP1x() {
        let total = pendingP1x
        pendingP1x = 0
        lastP1xFire = Date()
        guard total >= p1xMinDelta else { return }
        let pretty = formatToShortNumber(NSDecimalNumber(decimal: total).stringValue)
        let amount = NSDecimalNumber(decimal: total).intValue
        // Async hop — .onChange içinden senkron post AttributeGraph cycle üretir.
        DispatchQueue.main.async {
            NotificationCenter.default.post(
                name: .realizePop,
                object: RealizePayload(
                    heroText: "+\(pretty) P1X",
                    subtitle: "EARNED",
                    amount: amount,
                    tone: .gain,
                    sound: .confirm
                )
            )
        }
    }

    // MARK: - GOLD

    private func handleGoldChange(_ next: Int) {
        defer { lastSeenGold = next }
        guard let last = lastSeenGold else { return }
        let delta = next - last
        guard delta >= goldMinDelta else { return }
        pendingGold += delta
        scheduleGoldFire()
    }

    private func scheduleGoldFire() {
        let since = Date().timeIntervalSince(lastGoldFire)
        if since >= coalesceWindow {
            fireGold()
        } else {
            goldTrailingToken += 1
            let token = goldTrailingToken
            DispatchQueue.main.asyncAfter(deadline: .now() + (coalesceWindow - since)) {
                guard token == goldTrailingToken else { return }
                if pendingGold >= goldMinDelta { fireGold() }
            }
        }
    }

    private func fireGold() {
        let total = pendingGold
        pendingGold = 0
        lastGoldFire = Date()
        guard total >= goldMinDelta else { return }
        let pretty = formatToShortNumber("\(total)")
        DispatchQueue.main.async {
            NotificationCenter.default.post(
                name: .realizePop,
                object: RealizePayload(
                    heroText: "+\(pretty) GOLD",
                    subtitle: "EARNED",
                    amount: total,
                    tone: .gain,
                    sound: .reward
                )
            )
        }
    }
}
