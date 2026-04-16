import SwiftUI

struct MatchDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel: MatchDetailViewModel
    
    init(match: Match) {
        _viewModel = StateObject(wrappedValue: MatchDetailViewModel(match: match))
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    countdownSection
                    detailsSection
                    actionsSection
                }
                .padding()
            }
            .navigationTitle("Match Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        HapticFeedback.light.trigger()
                        dismiss()
                    }
                }
            }
        }
    }
    
    private var countdownSection: some View {
        VStack(spacing: 16) {
            if let expiryTime = viewModel.match.expiryTime {
                CircularProgressView(
                    progress: viewModel.match.urgencyLevel,
                    remainingSeconds: viewModel.match.remainingSeconds,
                    lineWidth: 10,
                    size: 160
                )
                
                Text(viewModel.match.remainingSeconds > 0 ? "Time to send your first message!" : "This match has expired")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 32)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(Color(.secondarySystemBackground))
        )
    }
    
    private var detailsSection: some View {
        VStack(spacing: 16) {
            DetailRow(icon: "person.fill", title: "Name", value: viewModel.match.matchName ?? "Unknown")
            DetailRow(icon: viewModel.platformEnum?.icon ?? "app.fill", title: "Platform", value: viewModel.match.platform ?? "")
            DetailRow(icon: "clock.fill", title: "Matched At", value: viewModel.match.formattedMatchTime)
            
            if let expiry = viewModel.match.expiryTime {
                DetailRow(icon: "hourglass.bottomhalf.fill", title: "Expires At", value: expiry.shortFormatted)
            }
            
            if let notes = viewModel.match.notes, !notes.isEmpty {
                DetailRow(icon: "note.text", title: "Notes", value: notes)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color(.secondarySystemBackground))
        )
    }
    
    private var actionsSection: some View {
        VStack(spacing: 12) {
            if viewModel.match.status == MatchStatus.active.rawValue {
                Button {
                    HapticFeedback.success.trigger()
                    viewModel.markAsReplied()
                    dismiss()
                } label: {
                    Label("Mark as Replied", systemImage: "checkmark.circle.fill")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 4)
                }
                .buttonStyle(.borderedProminent)
                .tint(.blue)
                
                Button {
                    HapticFeedback.medium.trigger()
                    viewModel.markAsIgnored()
                    dismiss()
                } label: {
                    Label("Ignore Match", systemImage: "eye.slash.fill")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 4)
                }
                .buttonStyle(.bordered)
                .tint(.secondary)
            }
            
            Button(role: .destructive) {
                HapticFeedback.warning.trigger()
                viewModel.deleteMatch()
                dismiss()
            } label: {
                Label("Delete Match", systemImage: "trash.fill")
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 4)
            }
            .buttonStyle(.bordered)
        }
    }
}

struct DetailRow: View {
    let icon: String
    let title: String
    let value: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.subheadline)
                .foregroundColor(.accentColor)
                .frame(width: 24)
            
            Text(title)
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Spacer()
            
            Text(value)
                .font(.subheadline)
                .fontWeight(.medium)
                .multilineTextAlignment(.trailing)
        }
    }
}
