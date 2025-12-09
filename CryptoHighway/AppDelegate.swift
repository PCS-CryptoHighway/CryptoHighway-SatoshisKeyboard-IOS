//
//  AppDelegate.swift
//  CryptoHighway
//
//  Created by Mahmut Özkan on 27.08.2025.
//

import UIKit
import FirebaseCore
import FirebaseAuth
import FirebaseMessaging
import UserNotifications

@main
class AppDelegate: UIResponder, UIApplicationDelegate, UNUserNotificationCenterDelegate, MessagingDelegate {
    
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        UIRefreshControl.appearance().tintColor = .white
        // Override point for customization after application launch.
        FirebaseApp.configure()
        handleFirstLaunchSignOut()
        
        UNUserNotificationCenter.current().delegate = self
        Messaging.messaging().delegate = self
        
        return true
    }

    // MARK: UISceneSession Lifecycle

    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        // Called when a new scene session is being created.
        // Use this method to select a configuration to create the new scene with.
        return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }

    func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {
        // Called when the user discards a scene session.
        // If any sessions were discarded while the application was not running, this will be called shortly after application:didFinishLaunchingWithOptions.
        // Use this method to release any resources that were specific to the discarded scenes, as they will not return.
    }

    func application( _ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data){
        Messaging.messaging().apnsToken = deviceToken
        print("APNs token set on FirebaseMessaging")
    }
    
    func application( _ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error){
        print("Failed to register for remote notifications: \(error)")
    }
    
    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?){
        print("FCM Registration Token: \(fcmToken ?? "nil")")
    }

}

private extension AppDelegate {
    func handleFirstLaunchSignOut() {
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

