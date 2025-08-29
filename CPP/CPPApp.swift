//
//  CPPApp.swift
//  CPP
//
//  Created by Viktor Mijatović on 8/28/25.
//

import SwiftUI
import UserNotifications

@main
struct CPPApp: App {
    @StateObject private var notificationService = NotificationService()
    @StateObject private var onboardingManager = OnboardingManager()
    @StateObject private var debugManager = DebugManager.shared

    var body: some Scene {
        WindowGroup {
            if onboardingManager.hasSeenOnboarding {
                MainView()
                    .environmentObject(notificationService)
                    .environmentObject(onboardingManager)
                    .environmentObject(debugManager)
                    .onAppear {
                        debugManager.logAppStateChange("MainView appeared")
                        debugManager.logAppStateChange("hasSeenOnboarding: \(onboardingManager.hasSeenOnboarding)")
                        // Nastavi delegate za obvestila
                        UNUserNotificationCenter.current().delegate = NotificationDelegate.shared
                    }
            } else {
                OnboardingView(
                    notificationService: notificationService,
                    onboardingManager: onboardingManager
                )
                .onAppear {
                    debugManager.logAppStateChange("OnboardingView appeared in CPPApp")
                    debugManager.logAppStateChange("hasSeenOnboarding: \(onboardingManager.hasSeenOnboarding)")
                    // Nastavi delegate za obvestila
                    UNUserNotificationCenter.current().delegate = NotificationDelegate.shared
                }
            }
        }
    }
}

// Notification delegate za obravnavo obvestil, ko je aplikacija odprta
class NotificationDelegate: NSObject, UNUserNotificationCenterDelegate {
    static let shared = NotificationDelegate()
    
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        // Prikaži obvestilo tudi ko je aplikacija odprta
        completionHandler([.banner, .sound, .badge])
    }
    
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        // Obravnavaj tap na obvestilo
        let identifier = response.notification.request.identifier
        
        switch identifier {
        case "demo-notification":
            print("User tapped on demo notification")
        case "study-reminder":
            print("User tapped on study reminder")
        case "quiz-reminder":
            print("User tapped on quiz reminder")
        default:
            break
        }
        
        completionHandler()
    }
}
