import SwiftUI

extension Color {
    static let safeGreen = Color.green
    static let warningOrange = Color.orange
    static let urgentRed = Color.red
    static let expiredGray = Color.gray
    
    static func urgencyColor(for remainingSeconds: TimeInterval) -> Color {
        if remainingSeconds > 12 * 60 * 60 {
            return .safeGreen
        } else if remainingSeconds > 60 * 60 {
            return .warningOrange
        } else if remainingSeconds > 0 {
            return .urgentRed
        } else {
            return .expiredGray
        }
    }
    
    static func statusColor(for status: MatchStatus) -> Color {
        switch status {
        case .active: return .safeGreen
        case .replied: return .blue
        case .expired: return .expiredGray
        case .ignored: return .secondary
        }
    }
}
