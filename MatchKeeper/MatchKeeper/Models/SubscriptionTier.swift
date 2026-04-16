import Foundation

enum SubscriptionTier: String, CaseIterable, Codable {
    case free = "free"
    case basic = "com.matchkeeper.basic.monthly"
    case premium = "com.matchkeeper.premium.monthly"
    case pro = "com.matchkeeper.pro.yearly"
    
    var displayName: String {
        switch self {
        case .free: return "Free"
        case .basic: return "Basic"
        case .premium: return "Premium"
        case .pro: return "Pro"
        }
    }
    
    var price: String {
        switch self {
        case .free: return "Free"
        case .basic: return "$1.99/month"
        case .premium: return "$4.99/month"
        case .pro: return "$29.99/year"
        }
    }
    
    var freeTrialDays: Int? {
        switch self {
        case .free: return nil
        case .basic: return 7
        case .premium: return 14
        case .pro: return 30
        }
    }
    
    var hasFreeTrial: Bool {
        freeTrialDays != nil
    }
    
    var features: [SubscriptionFeature] {
        switch self {
        case .free:
            return [
                .activeMatches(limit: 5),
                .reminderLevels(count: 2),
                .statistics(enabled: false),
                .widget(enabled: false),
                .iCloud(enabled: false)
            ]
        case .basic:
            return [
                .activeMatches(limit: nil),
                .reminderLevels(count: 4),
                .statistics(enabled: false),
                .widget(enabled: false),
                .iCloud(enabled: false)
            ]
        case .premium:
            return [
                .activeMatches(limit: nil),
                .reminderLevels(count: 4),
                .statistics(enabled: true),
                .widget(enabled: true),
                .iCloud(enabled: true)
            ]
        case .pro:
            return [
                .activeMatches(limit: nil),
                .reminderLevels(count: 4),
                .statistics(enabled: true),
                .widget(enabled: true),
                .iCloud(enabled: true),
                .prioritySupport
            ]
        }
    }
    
    var isPaid: Bool {
        return self != .free
    }
}

enum SubscriptionFeature {
    case activeMatches(limit: Int?)
    case reminderLevels(count: Int)
    case statistics(enabled: Bool)
    case widget(enabled: Bool)
    case iCloud(enabled: Bool)
    case prioritySupport
    
    var displayName: String {
        switch self {
        case .activeMatches(let limit):
            return limit == nil ? "Unlimited matches" : "Up to \(limit!) matches"
        case .reminderLevels(let count):
            return "\(count)-level reminders"
        case .statistics(let enabled):
            return enabled ? "Statistics dashboard" : "No statistics"
        case .widget(let enabled):
            return enabled ? "Widget support" : "No widget"
        case .iCloud(let enabled):
            return enabled ? "iCloud sync" : "No iCloud sync"
        case .prioritySupport:
            return "Priority support"
        }
    }
    
    var icon: String {
        switch self {
        case .activeMatches: return "person.2.fill"
        case .reminderLevels: return "bell.fill"
        case .statistics: return "chart.bar.fill"
        case .widget: return "rectangle.on.rectangle"
        case .iCloud: return "icloud.fill"
        case .prioritySupport: return "star.fill"
        }
    }
}
