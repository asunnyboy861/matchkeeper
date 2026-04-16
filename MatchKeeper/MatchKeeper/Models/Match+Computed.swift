import Foundation
import CoreData

extension Match {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<Match> {
        return NSFetchRequest<Match>(entityName: "Match")
    }
    
    @NSManaged public var createdAt: Date?
    @NSManaged public var expiryTime: Date?
    @NSManaged public var id: UUID?
    @NSManaged public var matchName: String?
    @NSManaged public var matchTime: Date?
    @NSManaged public var notes: String?
    @NSManaged public var platform: String?
    @NSManaged public var reminderEnabled: Bool
    @NSManaged public var status: String?
    @NSManaged public var updatedAt: Date?
}

extension Match {
    var remainingSeconds: TimeInterval {
        guard let expiry = expiryTime else { return 0 }
        return expiry.timeIntervalSince(Date())
    }
    
    var isExpired: Bool {
        return remainingSeconds <= 0
    }
    
    var urgencyLevel: Double {
        let totalSeconds: TimeInterval = 24 * 60 * 60
        let remaining = max(0, remainingSeconds)
        return 1 - (remaining / totalSeconds)
    }
    
    var formattedRemainingTime: String {
        let remaining = max(0, remainingSeconds)
        let hours = Int(remaining) / 3600
        let minutes = Int(remaining) % 3600 / 60
        let seconds = Int(remaining) % 60
        
        if hours > 0 {
            return String(format: "%dh %dm left", hours, minutes)
        } else if minutes > 0 {
            return String(format: "%dm %ds left", minutes, seconds)
        } else {
            return String(format: "%ds left!", seconds)
        }
    }
    
    var formattedMatchTime: String {
        guard let time = matchTime else { return "" }
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        return formatter.string(from: time)
    }
}
