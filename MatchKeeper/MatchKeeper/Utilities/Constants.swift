import Foundation

enum Constants {
    enum Notifications {
        static let matchExpiringSoon = "matchExpiringSoon"
        static let matchExpired = "matchExpired"
        
        enum Levels {
            static let level1Hours: Double = 3
            static let level2Hours: Double = 1
            static let level3Minutes: Double = 30
            static let level4Minutes: Double = 15
        }
    }
    
    enum Timing {
        static let matchWindowHours: Double = 24
        static let backgroundFetchInterval: TimeInterval = 15 * 60
        static let foregroundUpdateInterval: TimeInterval = 1
    }
    
    enum Limits {
        static let freeTierMatchLimit = 5
    }
    
    enum UserDefaults {
        static let hasRequestedNotificationPermission = "hasRequestedNotificationPermission"
        static let reminderLevel1Enabled = "reminderLevel1Enabled"
        static let reminderLevel2Enabled = "reminderLevel2Enabled"
        static let reminderLevel3Enabled = "reminderLevel3Enabled"
        static let reminderLevel4Enabled = "reminderLevel4Enabled"
        static let quietHoursEnabled = "quietHoursEnabled"
        static let quietHoursStart = "quietHoursStart"
        static let quietHoursEnd = "quietHoursEnd"
    }
}
