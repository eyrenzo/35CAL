//
//  Planning_ManagerApp.swift
//  Planning Manager
//
//  Created by Enzo Eyere on 04/08/2025.
//

import SwiftUI
import UserNotifications

@main
struct Planning_ManagerApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

// MARK: - App Delegate
class AppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        // Configurer le delegate des notifications
        UNUserNotificationCenter.current().delegate = self
        
        // Configuration des catégories de notifications
        DispatchQueue.main.async {
            NotificationService.shared.setupNotificationCategories()
        }
        
        return true
    }
    
    // MARK: - Gestion des notifications en premier plan
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        // Afficher la notification même si l'app est en premier plan
        completionHandler([.banner, .sound, .badge])
    }
    
    // MARK: - Gestion des actions de notification
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        let actionIdentifier = response.actionIdentifier
        let notification = response.notification
        
        // Gérer les actions personnalisées
        NotificationService.shared.handleNotificationAction(actionIdentifier, for: notification)
        
        completionHandler()
    }
}
