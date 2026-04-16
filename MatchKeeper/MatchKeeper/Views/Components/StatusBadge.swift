import SwiftUI

struct StatusBadge: View {
    let status: MatchStatus
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: status.systemImage)
                .font(.caption2)
            Text(status.displayName)
                .font(.caption2)
                .fontWeight(.medium)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Color.statusColor(for: status).opacity(0.15))
        .foregroundColor(Color.statusColor(for: status))
        .clipShape(Capsule())
    }
}
