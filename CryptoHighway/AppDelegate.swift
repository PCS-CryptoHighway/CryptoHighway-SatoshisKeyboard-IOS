//
//  AppDelegate.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 27.08.2025.
//

import FirebaseAuth
import FirebaseCore
import FirebaseMessaging
import UIKit
import UserNotifications

@main
class AppDelegate: UIResponder, UIApplicationDelegate,
    UNUserNotificationCenterDelegate, MessagingDelegate
{

    /// Unity'nin runEmbedded çağrısında kullanılmak üzere saklanan launch options
    static var savedLaunchOptions: [UIApplication.LaunchOptionsKey: Any]?

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication
            .LaunchOptionsKey: Any]?
    ) -> Bool {
        UIRefreshControl.appearance().tintColor = .white
        // Override point for customization after application launch.
        FirebaseApp.configure()
        handleFirstLaunchSignOut()

        UNUserNotificationCenter.current().delegate = self
        Messaging.messaging().delegate = self

        application.registerForRemoteNotifications()

        AppDelegate.savedLaunchOptions = launchOptions

        // Unity'nin thread pool'u QoS ayarı yapmıyor — Thread Performance Checker
        // bu durumu priority inversion olarak raporluyor ve Release modda watchdog'u
        // tetikleyebiliyor. Bu flag cooperative pool strict check'ini devre dışı bırakır.
        setenv("LIBDISPATCH_COOPERATIVE_POOL_STRICT", "0", 1)

        // Unity'yi app launch sırasında önceden başlat.
        // Watchdog app launch'ta ~20s tolerans verir (buton tıklamasında ~5s).
        // Bu sayede kullanıcı oyuna tıkladığında sadece unpause yapılır (anlık).
        #if !targetEnvironment(simulator)
        DispatchQueue.main.async {
            UnityBridge.shared.warmUp()
        }
        #endif

        return true
    }

    // MARK: UISceneSession Lifecycle

    func application(
        _ application: UIApplication,
        configurationForConnecting connectingSceneSession: UISceneSession,
        options: UIScene.ConnectionOptions
    ) -> UISceneConfiguration {
        // Called when a new scene session is being created.
        // Use this method to select a configuration to create the new scene with.
        return UISceneConfiguration(
            name: "Default Configuration",
            sessionRole: connectingSceneSession.role
        )
    }

    func application(
        _ application: UIApplication,
        didDiscardSceneSessions sceneSessions: Set<UISceneSession>
    ) {
        // Called when the user discards a scene session.
        // If any sessions were discarded while the application was not running, this will be called shortly after application:didFinishLaunchingWithOptions.
        // Use this method to release any resources that were specific to the discarded scenes, as they will not return.
    }

    func application(
        _ application: UIApplication,
        didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data
    ) {
        Messaging.messaging().apnsToken = deviceToken
        print("APNs token set on FirebaseMessaging")
    }

    func application(
        _ application: UIApplication,
        didFailToRegisterForRemoteNotificationsWithError error: Error
    ) {
        print("Failed to register for remote notifications: \(error)")
    }

    func messaging(
        _ messaging: Messaging,
        didReceiveRegistrationToken fcmToken: String?
    ) {
        print("FCM Registration Token: \(fcmToken ?? "nil")")
    }

    // Uygulama AÇIKKEN bildirim gelince burası çalışır
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler:
            @escaping (UNNotificationPresentationOptions) -> Void
    ) {

        let content = notification.request.content
        let userInfo = content.userInfo

        let safeTitle = content.title.isEmpty ? "Bildirim" : content.title
        let safeBody =
            content.body.isEmpty ? "Yeni bir mesajınız var" : content.body

        // UI Güncellemesi yapılacağı için Main Thread'e alıyoruz
        DispatchQueue.main.async {
            NotificationCenter.default.post(
                name: .showInAppToast,
                object: nil,
                userInfo: [
                    "title": safeTitle,
                    "message": safeBody,
                ]
            )
        }
        completionHandler([])
    }
}

extension Notification.Name {
    static let showInAppToast = Notification.Name("showInAppToast")
}

extension AppDelegate {
    fileprivate func handleFirstLaunchSignOut() {
        let hasLaunchedKey = "hasLaunchedOnce"
        let defaults = UserDefaults.standard
        if defaults.bool(forKey: hasLaunchedKey) == false {
            defaults.set(true, forKey: hasLaunchedKey)
            defaults.synchronize()
            do {
                try Auth.auth().signOut()
            } catch {
                print("First-launch signOut failed: \(error)")
            }
        }
    }
}
