//
//  IdentityClaimViewModel.swift
//  CryptoHighway
//
//  MİSAFİR S8 — tören durumu: throttled singleton (DailyChallengeViewModel
//  dersi: singleton olmayan + throttle'sız VM ledger'a giremez). Yüksek
//  frekans hiçbir kaynağı observe etmez; okuma imperatiftir.
//

import Foundation

@MainActor
final class IdentityClaimViewModel: ObservableObject {
    static let shared = IdentityClaimViewModel()

    @Published private(set) var state: IdentityClaimStateDTO?
    private var lastFetchAt: Date?
    private var fetchInFlight = false

    private init() {}

    /// 60 sn'den taze veri varsa ağa çıkmaz; force yalnız tören sinyalinde.
    func fetchIfStale(force: Bool = false) {
        if !force, let last = lastFetchAt, Date().timeIntervalSince(last) < 60 { return }
        guard !fetchInFlight else { return }
        fetchInFlight = true
        Task { @MainActor in
            defer { fetchInFlight = false }
            do {
                let fresh = try await IdentityClaimService.shared.fetchState()
                self.state = fresh
                self.lastFetchAt = Date()
            } catch {
                // Sessiz düşüş: tören sunumu retry bütçesiyle yeniden sorar;
                // kalıcı giriş (AccountInfo) bir sonraki görünümde tazelenir.
            }
        }
    }

    /// Tören sunulabilir mi — hak SUNUCUDA: enabled + henüz isimsiz + tanık.
    var isCeremonyReady: Bool {
        guard let s = state else { return false }
        return s.enabled && s.hasNamed == false && s.eligible == true
    }

    /// Kalıcı giriş (isim değiştir) görünür mü — flag kapalıyken SIFIR İZ.
    var isRenameEntryVisible: Bool {
        state?.enabled == true && state?.hasNamed == true
    }
}
