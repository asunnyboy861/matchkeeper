import SwiftUI

struct ContactSupportView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = ContactSupportViewModel()
    
    private let feedbackSubjects = [
        FeedbackSubject(icon: "lightbulb.fill", title: "Feature Request", color: .yellow),
        FeedbackSubject(icon: "ladybug.fill", title: "Bug Report", color: .red),
        FeedbackSubject(icon: "questionmark.circle.fill", title: "How to Use", color: .blue),
        FeedbackSubject(icon: "tortoise.fill", title: "Performance", color: .orange),
        FeedbackSubject(icon: "paintbrush.fill", title: "UI/UX Design", color: .purple),
        FeedbackSubject(icon: "ellipsis.circle.fill", title: "Other", color: .gray)
    ]
    
    var body: some View {
        NavigationStack {
            Form {
                subjectSection
                
                contactInfoSection
                
                messageSection
                
                submitSection
            }
            .navigationTitle("Contact Support")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .alert("Success", isPresented: $viewModel.showSuccessAlert) {
                Button("OK") {
                    dismiss()
                }
            } message: {
                Text("Thank you for your feedback! We'll get back to you soon.")
            }
            .alert("Error", isPresented: $viewModel.showErrorAlert) {
                Button("OK", role: .cancel) {}
                Button("Retry") {
                    Task {
                        await viewModel.submitFeedback()
                    }
                }
            } message: {
                Text(viewModel.errorMessage)
            }
            .disabled(viewModel.isSubmitting)
            .overlay {
                if viewModel.isSubmitting {
                    ProgressView()
                        .scaleEffect(1.2)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Color.black.opacity(0.2))
                        .ignoresSafeArea()
                }
            }
        }
    }
    
    private var subjectSection: some View {
        Section {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(feedbackSubjects) { subject in
                    SubjectButton(
                        subject: subject,
                        isSelected: viewModel.selectedSubject == subject.title
                    ) {
                        withAnimation(.spring(response: 0.3)) {
                            viewModel.selectedSubject = subject.title
                        }
                    }
                }
            }
            .padding(.vertical, 8)
        } header: {
            Text("What can we help you with?")
        } footer: {
            if viewModel.selectedSubject == "Other" {
                TextField("Please specify...", text: $viewModel.customSubject)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding(.top, 8)
            }
        }
    }
    
    private var contactInfoSection: some View {
        Section {
            HStack {
                Image(systemName: "person.fill")
                    .foregroundColor(.secondary)
                    .frame(width: 24)
                TextField("Your Name", text: $viewModel.name)
                    .textContentType(.name)
            }
            
            HStack {
                Image(systemName: "envelope.fill")
                    .foregroundColor(.secondary)
                    .frame(width: 24)
                TextField("Email Address", text: $viewModel.email)
                    .textContentType(.emailAddress)
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
            }
        } header: {
            Text("Contact Information")
        } footer: {
            Text("We'll use this to follow up with you if needed.")
        }
    }
    
    private var messageSection: some View {
        Section {
            TextEditor(text: $viewModel.message)
                .frame(minHeight: 120)
                .overlay(alignment: .topLeading) {
                    if viewModel.message.isEmpty {
                        Text("Describe your issue or suggestion in detail...")
                            .foregroundColor(.secondary)
                            .padding(.top, 8)
                            .padding(.leading, 4)
                            .allowsHitTesting(false)
                    }
                }
        } header: {
            Text("Message")
        } footer: {
            HStack {
                Spacer()
                Text("\(viewModel.message.count) characters")
                    .font(.caption)
                    .foregroundColor(viewModel.message.count > 1000 ? .red : .secondary)
            }
        }
    }
    
    private var submitSection: some View {
        Section {
            Button {
                Task {
                    await viewModel.submitFeedback()
                }
            } label: {
                HStack {
                    Spacer()
                    if viewModel.isSubmitting {
                        ProgressView()
                            .tint(.white)
                    } else {
                        Text("Submit Feedback")
                            .fontWeight(.semibold)
                    }
                    Spacer()
                }
            }
            .disabled(!viewModel.isFormValid)
            .listRowBackground(viewModel.isFormValid ? Color.blue : Color.gray.opacity(0.5))
            .foregroundColor(.white)
        }
    }
}

struct FeedbackSubject: Identifiable {
    let id = UUID()
    let icon: String
    let title: String
    let color: Color
}

struct SubjectButton: View {
    let subject: FeedbackSubject
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: subject.icon)
                    .font(.system(size: 24))
                    .foregroundColor(isSelected ? .white : subject.color)
                
                Text(subject.title)
                    .font(.caption)
                    .fontWeight(isSelected ? .semibold : .medium)
                    .foregroundColor(isSelected ? .white : .primary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity, minHeight: 80)
            .padding(.vertical, 12)
            .background(isSelected ? subject.color : Color(.systemGray6))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? subject.color : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(PlainButtonStyle())
        .scaleEffect(isSelected ? 1.02 : 1.0)
        .animation(.spring(response: 0.2), value: isSelected)
    }
}

class ContactSupportViewModel: ObservableObject {
    @Published var selectedSubject: String = "Feature Request"
    @Published var customSubject: String = ""
    @Published var name: String = ""
    @Published var email: String = ""
    @Published var message: String = ""
    
    @Published var isSubmitting = false
    @Published var showSuccessAlert = false
    @Published var showErrorAlert = false
    @Published var errorMessage = ""
    
    private let workerURL = "https://feedback-board.iocompile67692.workers.dev"
    private let appName = "MatchKeeper"
    
    var isFormValid: Bool {
        !name.isEmpty &&
        !email.isEmpty &&
        email.contains("@") &&
        !message.isEmpty &&
        message.count <= 2000 &&
        (selectedSubject != "Other" || !customSubject.isEmpty)
    }
    
    var finalSubject: String {
        if selectedSubject == "Other" {
            return customSubject.isEmpty ? "Other" : customSubject
        }
        return selectedSubject
    }
    
    func submitFeedback() async {
        guard isFormValid else { return }
        
        await MainActor.run {
            isSubmitting = true
        }
        
        let feedbackData: [String: Any] = [
            "name": name,
            "email": email,
            "subject": finalSubject,
            "message": message,
            "app_name": appName
        ]
        
        guard let url = URL(string: "\(workerURL)/api/feedback") else {
            await MainActor.run {
                errorMessage = "Invalid URL configuration"
                showErrorAlert = true
                isSubmitting = false
            }
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: feedbackData)
            
            let (_, response) = try await URLSession.shared.data(for: request)
            
            await MainActor.run {
                isSubmitting = false
                
                if let httpResponse = response as? HTTPURLResponse,
                   (200...299).contains(httpResponse.statusCode) {
                    showSuccessAlert = true
                } else {
                    errorMessage = "Server error. Please try again later."
                    showErrorAlert = true
                }
            }
        } catch {
            await MainActor.run {
                isSubmitting = false
                errorMessage = "Network error: \(error.localizedDescription)"
                showErrorAlert = true
            }
        }
    }
}

struct ContactSupportView_Previews: PreviewProvider {
    static var previews: some View {
        ContactSupportView()
    }
}
