import Foundation

struct DailyStatistics: Identifiable {
    let id = UUID()
    let date: Date
    let matchesCount: Int
    let expiredCount: Int
    let respondedCount: Int
    
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return formatter.string(from: date)
    }
    
    var dayOfWeek: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return formatter.string(from: date)
    }
}

struct PlatformStatistics: Identifiable {
    let id = UUID()
    let platform: DatingPlatform
    let totalMatches: Int
    let activeMatches: Int
    let expiredMatches: Int
    let respondedMatches: Int
    
    var responseRate: Double {
        guard totalMatches > 0 else { return 0 }
        return Double(respondedMatches) / Double(totalMatches) * 100
    }
    
    var expirationRate: Double {
        guard totalMatches > 0 else { return 0 }
        return Double(expiredMatches) / Double(totalMatches) * 100
    }
}

struct WeeklyOverview {
    let weekStartDate: Date
    let totalMatches: Int
    let averagePerDay: Double
    let bestDay: Date?
    let bestDayCount: Int
    let platformBreakdown: [PlatformStatistics]
    
    var weekRangeText: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        let endDate = Calendar.current.date(byAdding: .day, value: 6, to: weekStartDate)!
        return "\(formatter.string(from: weekStartDate)) - \(formatter.string(from: endDate))"
    }
}

struct TimeAnalysis {
    let hour: Int
    let matchCount: Int
    
    var timeRange: String {
        let startHour = hour
        let endHour = (hour + 1) % 24
        return "\(startHour):00 - \(endHour):00"
    }
    
    var formattedHour: String {
        let hour12 = hour % 12
        let ampm = hour < 12 ? "AM" : "PM"
        return "\(hour12 == 0 ? 12 : hour12) \(ampm)"
    }
}

struct OverallStatistics {
    let totalMatches: Int
    let activeMatches: Int
    let expiredMatches: Int
    let respondedMatches: Int
    let averageResponseTime: TimeInterval?
    let bestPlatform: DatingPlatform?
    let bestDayOfWeek: Int?
    let bestHour: Int?
    
    var responseRate: Double {
        guard totalMatches > 0 else { return 0 }
        return Double(respondedMatches) / Double(totalMatches) * 100
    }
    
    var expirationRate: Double {
        guard totalMatches > 0 else { return 0 }
        return Double(expiredMatches) / Double(totalMatches) * 100
    }
    
    var bestDayName: String? {
        guard let dayOfWeek = bestDayOfWeek else { return nil }
        let formatter = DateFormatter()
        return formatter.weekdaySymbols[dayOfWeek]
    }
    
    var bestHourFormatted: String? {
        guard let hour = bestHour else { return nil }
        let hour12 = hour % 12
        let ampm = hour < 12 ? "AM" : "PM"
        return "\(hour12 == 0 ? 12 : hour12) \(ampm)"
    }
}
