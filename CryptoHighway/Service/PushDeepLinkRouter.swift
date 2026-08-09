//
//  PushDeepLinkRouter.swift
//  CryptoHighway
//
//  HÜKÜM SÜPÜRMESİ (2026-08-09) — uzak-push deepLink yönlendiricisi.
//
//  Bugüne dek yalnız yerel daily_return deeplink'i işleniyordu; backend
//  şablonlarının indirdiği /terminal, /pro, /store gibi hedefler cihazda
//  hiç yönlendirilmiyor, her push tap'i app köküne düşüyordu — bildirim
//  metninin vaat ettiği SONRAKİ adım tetikleyicisiz kalıyordu (hüküm 7).
//
//  Desen: AppDelegate.didReceive → handle(path) → NotificationCenter post
//  (B8 kuralı: yeni AchievementCTA case'i yok). Cold-start'ta UI henüz
//  kurulu değilse yol pendingPath'te bekler; PushDeepLinkHost (MainTabView
//  overlay'inde leaf — kök @AppStorage kuralına dokunmaz) görünür olunca
//  tüketir. Bilinmeyen yol = güvenli no-op (bilinmeyen-kod emsali).
//

import Foundation

@MainActor
final class PushDeepLinkRouter {
    static let shared = PushDeepLinkRouter()
    static let notificationName = Notification.Name("pushDeepLinkReceived")

    /// Cold-start'ta host henüz mount olmadan gelen yol burada bekler.
    private(set) var pendingPath: String?

    private init() {}

    func handle(_ path: String) {
        pendingPath = path
        NotificationCenter.default.post(name: Self.notificationName, object: nil)
    }

    /// Host tüketir — tek atış (aynı yol iki kez route edilmez).
    func consumePending() -> String? {
        defer { pendingPath = nil }
        return pendingPath
    }
}
