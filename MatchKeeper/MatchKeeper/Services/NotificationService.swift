import Foundation
import UserNotifications

protocol NotificationServiceProtocol {
    func requestPermission() async -> Bool
    func scheduleReminders(for match: Match)
    func cancelReminders(for match: Match)
    func checkAuthorizationStatus() async -> UNAuthorizationStatus
}

class NotificationService: NotificationServiceProtocol {
    static let shared = NotificationService()
    
    private let center = UNUserNotificationCenter.current()
    
    func requestPermission() async -> Bool {
        do {
            let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            return granted
        } catch {
            return false
        }
    }
    
    func checkAuthorizationStatus() async -> UNAuthorizationStatus {
        let settings = await center.notificationSettings()
        return settings.authorizationStatus
    }
    
    func scheduleReminders(for match: Match) {
        guard match.reminderEnabled,
              let matchID = match.id?.uuidString,
              let expiryTime = match.expiryTime else { return }
        
        let reminderTimes = calculateReminderTimes(for: expiryTime)
        
        for (index, reminderTime) in reminderTimes.enumerated() {
            guard reminderTime > Date() else { continue }
            
            let timeInterval = reminderTime.timeIntervalSinceNow
            guard timeInterval > 0 else { continue }
            
            let content = UNMutableNotificationContent()
            content.title = notificationTitle(for: index)
            content.subtitle = "\(match.matchName ?? "Someone") on \(match.platform ?? "")"
            content.body = notificationBody(for: index, expiryTime: expiryTime)
            content.sound = .default
            content.badge = 1
            content.userInfo = ["matchID": matchID]
            content.categoryIdentifier = "MATCH_REMINDER"
            
            let trigger = UNTimeIntervalNotificationTrigger(
                timeInterval: timeInterval,
                repeats: false
            )
            
            let request = UNNotificationRequest(
                identifier: "\(matchID)-reminder-\(index)",
                content: content,
                trigger: trigger
            )
            
            center.add(request) { error in
                if let error = error {
                    print("Failed to schedule notification: \(error)")
                }
            }
        }
    }
    
    func cancelReminders(for match: Match) {
        guard let matchID = match.id?.uuidString else { return }
        
        let identifiers = (0...3).map { "\(matchID)-reminder-\($0)" }
        center.removePendingNotificationRequests(withIdentifiers: identifiers)
    }
    
    private func calculateReminderTimes(for expiryTime: Date) -> [Date] {
        return [
            expiryTime.adding(hours: -Constants.Notifications.Levels.level1Hours),
            expiryTime.adding(hours: -Constants.Notifications.Levels.level2Hours),
            expiryTime.adding(minutes: -Constants.Notifications.Levels.level3Minutes),
            expiryTime.adding(minutes: -Constants.Notifications.Levels.level4Minutes)
        ]
    }
    
    private func notificationTitle(for level: Int) -> String {
        switch level {
        case 0: return "⏰ Match Expiring Soon"
        case 1: return "⏰ Only 1 Hour Left!"
        case 2: return "🚨 Urgent! 30 Minutes Remaining"
        case 3: return "🔥 Last Chance! Respond Now"
        default: return "⏰ Match Reminder"
        }
    }
    
    private func notificationBody(for level: Int, expiryTime: Date) -> String {
        let remaining = max(0, expiryTime.timeIntervalSinceNow)
        let hours = Int(remaining) / 3600
        let minutes = Int(remaining) % 3600 / 60
        
        switch level {
        case 0: return "Your match expires in \(hours)h \(minutes)m. Don't miss out!"
        case 1: return "Only \(minutes) minutes left to send your first message!"
        case 2: return "Hurry! Your match expires in just 30 minutes."
        case 3: return "Final reminder! Your match is about to expire!"
        default: return "Your match is expiring soon."
        }
    }
}
