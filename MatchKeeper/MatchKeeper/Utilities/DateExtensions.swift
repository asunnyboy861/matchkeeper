import Foundation

extension Date {
    var shortFormatted: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .short
        return formatter.string(from: self)
    }
    
    var relativeFormatted: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: self, relativeTo: Date())
    }
    
    func adding(hours: Double) -> Date {
        return addingTimeInterval(hours * 3600)
    }
    
    func adding(minutes: Double) -> Date {
        return addingTimeInterval(minutes * 60)
    }
}
