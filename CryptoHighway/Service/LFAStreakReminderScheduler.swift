//
//  LFAStreakReminderScheduler.swift
//  CryptoHighway
//
//  Plan §29.4 — local notification reminder so the user comes back the
//  next day and keeps the streak alive. Scheduled after every successful
//  Omegatsu result that advances the streak; rescheduled (replaces the
//  prior pending one) so the timer always counts from the latest chain.
//
//  Local notification only — no FCM, no backend cron. iOS handles delivery
//  even if the app is killed. Silently noops when notification permission
//  is not granted (the user already opted out elsewhere).
//

import Foundation
import UserNotifications
import SwiftUI  // 13.2 hex göçü: `Color.<token>Hex` sabitleri için

/// Server-truth override for the streak reminder's copy. Built ONLY when the
/// Orders standings report a REAL, near settlement deadline AND a genuinely
/// close per-capita race (see OrdersViewModel.convergenceReminderOverride).
/// A nil override leaves the canonical streak reminder untouched (zero
/// regression) — the Order-variant never fabricates urgency.
struct ConvergenceReminderOverride {
    let title: String
    let body: String
}

/// .denied köprüsü (2026-08-15) — HATIRLATMA KURULAMAYINCA SESSİZ KALMA.
/// İki scheduler da (streak + daily return) izin yokken sessiz return
/// ediyordu: oyuncu zinciri kurdu, hatırlatma hiç kurulmadı, kimse
/// söylemedi. Şimdi .denied durumunda ÖMÜRDE BİR kez, tam streak-riski
/// anında dürüst köprü toast'ı atılır (yol tarifi net; ayarı açan bir
/// daha görmez, açmayan spam yemez — tek-atış bayrağı). .notDetermined
/// köprü ATMAZ: o durumda izin akışı zaten sorulacak.
enum NotificationDeniedBridge {
    private static let shownKey = "notif.denied.bridge.shown"

    static func fireOnceIfDenied(_ status: UNAuthorizationStatus) {
        guard status == .denied,
              !UserDefaults.standard.bool(forKey: shownKey) else { return }
        UserDefaults.standard.set(true, forKey: shownKey)
        DispatchQueue.main.async {
            NotificationCenter.default.post(name: .showInAppToast, object: nil, userInfo: [
                "title": AppLocale.t("notif.denied.title"),
                "message": AppLocale.t("notif.denied.body"),
                "icon": "bell.slash",
                "color": Color.statusRehberHex,
            ])
        }
    }
}

enum LFAStreakReminderScheduler {

    private static let identifier = "lfa.streak.reminder"
    /// ADIM-6 [26] — D3 ikinci slotu: 22h hatırlatmasını kaçıran oyuncuya
    /// 72h'te TEK bir dönüş çağrısı daha (vaat yok, yer tutma dili).
    /// Oyuncu dönüp yeniden schedule edilince ikisi de tazelenir; cancel
    /// ikisini de söker — çift bildirim imkânsız.
    private static let identifierD3 = "lfa.streak.reminder.d3"

    /// Schedule a one-time reminder N seconds from now. Cancels the previous
    /// pending reminder so the timer always tracks the latest chain.
    /// Default: 22 hours — gives the user a 2-hour grace before the day flips.
    static func schedule(
        afterSeconds seconds: TimeInterval = 22 * 60 * 60,
        orderOverride: ConvergenceReminderOverride? = nil
    ) {
        let center = UNUserNotificationCenter.current()
        center.getNotificationSettings { settings in
            guard settings.authorizationStatus == .authorized
                || settings.authorizationStatus == .provisional
            else {
                // .denied köprüsü — sessiz no-op yasağı (tek-atış, ömürde bir).
                NotificationDeniedBridge.fireOnceIfDenied(settings.authorizationStatus)
                return
            }

            // Replace any prior pending reminder with the fresh schedule.
            center.removePendingNotificationRequests(withIdentifiers: [identifier, identifierD3])

            let content = UNMutableNotificationContent()
            // Order-variant copy fires ONLY when the caller passes a server-truth
            // Convergence override (real near settlement + real close race).
            // Otherwise the canonical streak reminder stands, unchanged — and it
            // reuses this single reminder slot, so there is never a double alert.
            content.title = orderOverride?.title ?? AppLocale.t("push.streakRisk.title")
            content.body = orderOverride?.body ?? AppLocale.t("push.streakRisk.body")
            content.sound = .default
            content.threadIdentifier = "lfa.streak"
            // C-18 — bildirime dokunan oyuncu LFA'ya İNER (bildirimin
            // adlandırdığı varış); önceden userInfo boştu, tap ana ekrana
            // düşürüyordu (söz-varış kopukluğu).
            content.userInfo = ["deeplink": "lfa_play"]

            let trigger = UNTimeIntervalNotificationTrigger(
                timeInterval: max(seconds, 60),
                repeats: false
            )
            let request = UNNotificationRequest(
                identifier: identifier,
                content: content,
                trigger: trigger
            )
            center.add(request) { _ in }

            // ADIM-6 [26] — D3 slotu (yalnız kanonik streak hatırlatmasında;
            // Convergence override kendi tek-atışını korur, D3 eklemez).
            if orderOverride == nil {
                let d3 = UNMutableNotificationContent()
                d3.title = AppLocale.t("push.d3.title")
                d3.body = AppLocale.t("push.d3.body")
                d3.sound = .default
                d3.threadIdentifier = "lfa.streak"
                let d3Trigger = UNTimeIntervalNotificationTrigger(
                    timeInterval: 72 * 60 * 60,
                    repeats: false
                )
                center.add(UNNotificationRequest(
                    identifier: identifierD3,
                    content: d3,
                    trigger: d3Trigger
                )) { _ in }
            }
        }
    }

    /// Cancel any pending streak reminder (used on logout).
    static func cancel() {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: [identifier, identifierD3])
    }
}
