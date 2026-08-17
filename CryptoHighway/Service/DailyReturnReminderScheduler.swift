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
    /// Z-13 — insani teslim penceresi (yerel 10:00-21:00, tavan reset+20h).
    private static func humaneDelivery(after reset: Date) -> Date {
        let cal = Calendar.current
        let hour = cal.component(.hour, from: reset)
        if (10..<21).contains(hour) { return reset }
        let next10 = cal.nextDate(
            after: reset,
            matching: DateComponents(hour: 10, minute: 0),
            matchingPolicy: .nextTime
        ) ?? reset
        let cap = reset.addingTimeInterval(20 * 3600)
        return min(next10, cap)
    }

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
        // Z-13 — TESLİM SAATİ İNSANİLEŞTİ. UTC reset TR'de 03:00'e düşer;
        // hatırlatma oyuncuyu UYKUDA buluyordu. Pencere:
        //   teslim = min( max(reset, resetten sonraki İLK yerel 10:00-21:00),
        //                 reset + 20h )
        // Reset zaten gündüz penceresindeyse aynen kalır (söz gerçek anda
        // tutulur); geceye düşerse ilk insani saate kayar, 20 saatlik tavan
        // sözün BAYATLAMASINI engeller.
        let delivery = humaneDelivery(after: target)
        let seconds = delivery.timeIntervalSinceNow
        // Reset zaten gecmis (nadir saat kaymasi) — durust bir soz kalmadi, atla.
        guard seconds > 60 else { return }

        let center = UNUserNotificationCenter.current()
        center.getNotificationSettings { settings in
            guard settings.authorizationStatus == .authorized
                || settings.authorizationStatus == .provisional
            else {
                // .denied köprüsü — sessiz no-op yasağı (tek-atış, ortak bayrak
                // LFAStreakReminderScheduler.swift'teki NotificationDeniedBridge).
                NotificationDeniedBridge.fireOnceIfDenied(settings.authorizationStatus)
                return
            }

            // Onceki bekleyen reminder'i taze zamanlamayla degistir (tek slot).
            center.removePendingNotificationRequests(withIdentifiers: [identifier])

            let worn = IdentitySet(
                rawValue: UserDefaults.standard.string(forKey: "identityAmbienceLine") ?? ""
            )
            let hintSuffix = rewardHint.map { " \($0)." } ?? ""

            let content = UNMutableNotificationContent()
            if let worn, streakCurrent >= 2 {
                content.title = String(format: AppLocale.t("push.daily.worn.title"), worn.title)
                content.body = String(
                    format: AppLocale.t("push.daily.worn.body"),
                    "\(streakCurrent)", "\(nextCycleDay)", hintSuffix)
            } else {
                content.title = AppLocale.t("push.daily.title")
                content.body = String(format: AppLocale.t("push.daily.body"), "\(nextCycleDay)", hintSuffix)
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
