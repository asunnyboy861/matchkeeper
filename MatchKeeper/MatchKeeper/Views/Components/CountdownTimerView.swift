import SwiftUI

struct CountdownTimerView: View {
    let expiryTime: Date
    var style: CountdownStyle = .compact
    
    enum CountdownStyle {
        case compact
        case large
        
        var font: Font {
            switch self {
            case .compact: return .caption
            case .large: return .system(size: 48, weight: .bold, design: .rounded)
            }
        }
        
        var subfont: Font {
            switch self {
            case .compact: return .caption2
            case .large: return .subheadline
            }
        }
    }
    
    private var remainingSeconds: TimeInterval {
        max(0, expiryTime.timeIntervalSinceNow)
    }
    
    var body: some View {
        VStack(spacing: style == .large ? 8 : 2) {
            Text(formattedTime)
                .font(style.font)
                .monospacedDigit()
                .foregroundColor(Color.urgencyColor(for: remainingSeconds))
            
            if style == .large {
                Text("Time Remaining")
                    .font(style.subfont)
                    .foregroundColor(.secondary)
            }
        }
    }
    
    private var formattedTime: String {
        let remaining = remainingSeconds
        let hours = Int(remaining) / 3600
        let minutes = Int(remaining) % 3600 / 60
        let seconds = Int(remaining) % 60
        
        if hours > 0 {
            return String(format: "%dh %dm %ds", hours, minutes, seconds)
        } else if minutes > 0 {
            return String(format: "%dm %ds", minutes, seconds)
        } else {
            return String(format: "%ds", seconds)
        }
    }
}
