import SwiftUI

struct AddMatchView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = AddMatchViewModel()
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    PlatformPickerView(selectedPlatform: $viewModel.selectedPlatform)
                        .listRowInsets(EdgeInsets(top: 16, leading: 0, bottom: 16, trailing: 0))
                }
                
                Section {
                    TextField("Name", text: $viewModel.matchName)
                        .textContentType(.name)
                    
                    DatePicker(
                        "Match Time",
                        selection: $viewModel.matchTime,
                        in: Date().addingTimeInterval(-24 * 3600)...Date(),
                        displayedComponents: [.date, .hourAndMinute]
                    )
                } header: {
                    Text("Match Details")
                }
                
                Section {
                    TextField("Notes (optional)", text: $viewModel.notes, axis: .vertical)
                        .lineLimit(2...4)
                } header: {
                    Text("Notes")
                }
                
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        Label("Expires in 24 hours", systemImage: "clock.fill")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        if let expiry = viewModel.matchTime.adding(hours: viewModel.selectedPlatform.matchWindowHours) as Date? {
                            Text("Expiry: \(expiry.shortFormatted)")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                } header: {
                    Text("Countdown")
                }
            }
            .navigationTitle("Add Match")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        if viewModel.saveMatch() {
                            dismiss()
                        }
                    }
                    .fontWeight(.semibold)
                    .disabled(!viewModel.isFormValid)
                }
            }
            .alert("Error", isPresented: $viewModel.showError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(viewModel.errorMessage)
            }
        }
    }
}
