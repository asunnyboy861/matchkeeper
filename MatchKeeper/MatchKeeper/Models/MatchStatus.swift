import Foundation

enum MatchStatus: String, CaseIterable {
    case active = "active"
    case replied = "replied"
    case expired = "expired"
    case ignored = "ignored"
    
    var displayName: String {
        switch self {
        case .active: return "Active"
        case .replied: return "Replied"
        case .expired: return "Expired"
        case .ignored: return "Ignored"
        }
    }
    
    var systemImage: String {
        switch self {
        case .active: return "clock.fill"
        case .replied: return "checkmark.circle.fill"
        case .expired: return "xmark.circle.fill"
        case .ignored: return "eye.slash.fill"
        }
    }
}
