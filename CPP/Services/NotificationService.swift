import Foundation
import UserNotifications
import AVFoundation
import Combine

class NotificationService: ObservableObject {
    @Published var isAuthorized = false
    @Published var pendingNotifications: [UNNotificationRequest] = []
    
    init() {
        checkAuthorizationStatus()
    }
    
    func requestAuthorization() {
        DebugManager.shared.addDebugLog("Requesting notification authorization...", level: .info, service: "NotificationService")
        
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            DispatchQueue.main.async {
                self.isAuthorized = granted
                if granted {
                    DebugManager.shared.addDebugLog("Notification authorization granted", level: .success, service: "NotificationService")
                    self.scheduleDemoNotification()
                } else {
                    DebugManager.shared.addDebugLog("Notification authorization denied", level: .warning, service: "NotificationService")
                }
            }
            
            if let error = error {
                DebugManager.shared.addDebugLog("Error requesting notification authorization: \(error.localizedDescription)", level: .error, service: "NotificationService")
                print("Error requesting notification authorization: \(error)")
            }
        }
    }
    
    func checkAuthorizationStatus() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async {
                self.isAuthorized = settings.authorizationStatus == .authorized
            }
        }
    }
    
    func scheduleDemoNotification() {
        // Demo obvestilo po 1 minuti
        let content = UNMutableNotificationContent()
        content.title = "Dobrodošli v CPP! 🚗"
        content.body = "Pripravite se na učenje cestno prometnih predpisov. Začnite z učenjem ali testiranjem!"
        content.sound = UNNotificationSound(named: UNNotificationSoundName("CPP NOTIFICATION.wav"))
        content.badge = 1
        
        // Nastavi obvestilo za 1 minuto od sedaj
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 60, repeats: false)
        
        let request = UNNotificationRequest(
            identifier: "demo-notification",
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling demo notification: \(error)")
            } else {
                print("Demo notification scheduled successfully")
            }
        }
    }
    
    func sendDemoNotification() {
        // Pošlji takojšnje demo obvestilo
        let content = UNMutableNotificationContent()
        content.title = "Test obvestilo! 🔔"
        content.body = "To je test obvestilo za CPP aplikacijo. Obvestila delujejo pravilno!"
        content.sound = UNNotificationSound(named: UNNotificationSoundName("CPP NOTIFICATION.wav"))
        content.badge = 1
        
        // Obvestilo se pošlje takoj
        let request = UNNotificationRequest(
            identifier: "immediate-demo-\(UUID().uuidString)",
            content: content,
            trigger: nil
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error sending demo notification: \(error)")
            } else {
                print("Demo notification sent successfully")
            }
        }
    }
    
    func scheduleStudyReminder(hour: Int, minute: Int) {
        let content = UNMutableNotificationContent()
        content.title = "Čas za učenje! 📚"
        content.body = "Vzdržujte svoje znanje cestno prometnih predpisov. Rešite nekaj vprašanj!"
        content.sound = UNNotificationSound(named: UNNotificationSoundName("CPP NOTIFICATION.wav"))
        content.badge = 1
        
        var dateComponents = DateComponents()
        dateComponents.hour = hour
        dateComponents.minute = minute
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        
        let request = UNNotificationRequest(
            identifier: "study-reminder",
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling study reminder: \(error)")
            } else {
                print("Study reminder scheduled successfully")
            }
        }
    }
    
    func scheduleQuizReminder() {
        let content = UNMutableNotificationContent()
        content.title = "Testirajte svoje znanje! 🧠"
        content.body = "Rešite hitri test in preverite, kako dobro poznate cestno prometne predpise!"
        content.sound = UNNotificationSound(named: UNNotificationSoundName("CPP NOTIFICATION.wav"))
        content.badge = 1
        
        // Obvestilo vsak dan ob 18:00
        var dateComponents = DateComponents()
        dateComponents.hour = 18
        dateComponents.minute = 0
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        
        let request = UNNotificationRequest(
            identifier: "quiz-reminder",
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling quiz reminder: \(error)")
            } else {
                print("Quiz reminder scheduled successfully")
            }
        }
    }
    
    func cancelAllNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        print("All notifications cancelled")
    }
    
    func getPendingNotifications() {
        UNUserNotificationCenter.current().getPendingNotificationRequests { requests in
            DispatchQueue.main.async {
                self.pendingNotifications = requests
            }
        }
    }
}
