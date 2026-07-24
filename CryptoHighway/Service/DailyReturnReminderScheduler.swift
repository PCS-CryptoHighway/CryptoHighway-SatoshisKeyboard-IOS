//
//  DailyReturnReminderScheduler.swift
//  CryptoHighway
//
//  Daily Return geri-donus reminder'i — LFAStreakReminderScheduler birebir
//  template. En guclu retention pull'u (yarin-ne-var meraki + return-streak
//  kirilma kaybi) DailyReturnViewModel icinde hesaplaniyordu ama hicbir
//  bildirim oyuncuya ulasmiyordu; auto-present yalniz oyuncu ZATEN app'i
//  acinca calisir. Bu scheduler app'i ACTIRIR.
//
//  Her basarili claim'de (DailyReturnViewModel.apply) tek-atis zamanlanir:
//  tetik = GERCEK UTC reset (server nextClaimAt, kozmetik degil); body =
//  server gerceginden orulur (return-streak + nextCycleDay + track odulu +
//  kusanilan Order unvani). Tek slot — her claim oncekini degistirir.
//
//  Local notification only — no FCM, no backend cron. iOS app kapaliyken de
//  teslim eder. Izin yoksa sessiz noop. Sahte aciliyet YOK: reset gercek
//  00:00 UTC deadline, odul deterministik track'ten (loot box yok).
//

import Foundation
import UserNotifications

enum DailyReturnReminderScheduler {

    private static let identifier = "dailyreturn.reset.reminder"

    /// Fractional-seconds'lu ana + fallback parser (server formati kayarsa da
    /// reminder sessizce olmesin — parse basarisiz = hic bildirim).
    private static func parseServerDate(_ iso: String) -> Date? {
        let withFraction = ISO8601DateFormatter()
        withFraction.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let d = withFraction.date(from: iso) { return d }
        let plain = ISO8601DateFormatter()
        plain.formatOptions = [.withInternetDateTime]
        return plain.date(from: iso)
    }

    /// GERCEK UTC reset'te (nextClaimAt) tek-atis reminder kurar; oncekini
    /// degistirir (tek slot). Body server-gerceginden orulur. Izin yoksa noop.
    static func schedule(
        nextClaimAt: String,
        streakCurrent: Int,
        nextCycleDay: Int,
        rewardHint: String?
    ) {
        guard let target = parseServerDate(nextClaimAt) else { return }
        let seconds = target.timeIntervalSinceNow
        // Reset zaten gecmis (nadir saat kaymasi) — durust bir soz kalmadi, atla.
        guard seconds > 60 else { return }

        let center = UNUserNotificationCenter.current()
        center.getNotificationSettings { settings in
            guard settings.authorizationStatus == .authorized
                || settings.authorizationStatus == .provisional
            else { return }

            // Onceki bekleyen reminder'i taze zamanlamayla degistir (tek slot).
            center.removePendingNotificationRequests(withIdentifiers: [identifier])

            let worn = IdentitySet(
                rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""
            )
            let hintSuffix = rewardHint.map { " \($0)." } ?? ""

            let content = UNMutableNotificationContent()
            if let worn, streakCurrent >= 2 {
                content.title = "The Order awaits, \(worn.title)"
                content.body =
                    "Day \(streakCurrent) of your vigil — Day \(nextCycleDay) reward is ready.\(hintSuffix)"
            } else {
                content.title = "Your Daily Return is ready"
                content.body = "Day \(nextCycleDay) reward is ready.\(hintSuffix)"
            }
            content.sound = .default
            content.threadIdentifier = "dailyreturn.reset"
            // AppDelegate.didReceive bu anahtarla auto-present sahnesini acar.
            content.userInfo = ["deeplink": "daily_return"]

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
        }
    }

    /// Bekleyen reset reminder'ini iptal eder (ayar toggle OFF).
    static func cancel() {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: [identifier])
    }
}
