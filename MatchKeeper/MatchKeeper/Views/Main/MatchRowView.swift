import SwiftUI

struct MatchRowView: View {
    let match: Match
    let onReply: () -> Void
    let onIgnore: () -> Void
    
    @State private var isPressed = false
    
    private var platformEnum: DatingPlatform? {
        guard let platform = match.platform else { return nil }
        return DatingPlatform(rawValue: platform)
    }
    
    var body: some View {
        HStack(spacing: 12) {
            UrgencyIndicator(remainingSeconds: match.remainingSeconds, size: 14)
            
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(match.matchName ?? "Unknown")
                        .font(.headline)
                        .lineLimit(1)
                    
                    Spacer()
                    
                    if match.status == MatchStatus.active.rawValue {
                        CountdownTimerView(expiryTime: match.expiryTime ?? Date(), style: .compact)
                    } else {
                        StatusBadge(status: MatchStatus(rawValue: match.status ?? "") ?? .expired)
                    }
                }
                
                HStack(spacing: 6) {
                    if let platform = platformEnum {
                        Image(systemName: platform.icon)
                            .font(.caption2)
                            .foregroundColor(platform.accentColor)
                    }
                    Text(match.platform ?? "")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text("·")
                        .foregroundColor(.secondary)
                    
                    Text(match.formattedMatchTime)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                if let notes = match.notes, !notes.isEmpty {
                    Text(notes)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
            }
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 4)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.secondarySystemBackground))
                .opacity(isPressed ? 0.5 : 1)
        )
        .scaleEffect(isPressed ? 0.98 : 1.0)
        .animation(.easeInOut(duration: 0.15), value: isPressed)
        .swipeActions(edge: .leading) {
            Button {
                HapticFeedback.success.trigger()
                onReply()
            } label: {
                Label("Replied", systemImage: "checkmark.circle.fill")
            }
            .tint(.blue)
        }
        .swipeActions(edge: .trailing) {
            Button {
                HapticFeedback.medium.trigger()
                onIgnore()
            } label: {
                Label("Ignore", systemImage: "eye.slash.fill")
            }
            .tint(.secondary)
        }
    }
}
