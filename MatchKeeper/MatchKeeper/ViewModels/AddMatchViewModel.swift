import Foundation
import SwiftUI

class AddMatchViewModel: ObservableObject {
    @Published var selectedPlatform: DatingPlatform = .bumble
    @Published var matchName = ""
    @Published var matchTime = Date()
    @Published var notes = ""
    @Published var showError = false
    @Published var errorMessage = ""
    @Published var isSaving = false
    
    private let repository: MatchRepository
    private let notificationService: NotificationServiceProtocol
    
    init(
        repository: MatchRepository = CoreDataMatchRepository(),
        notificationService: NotificationServiceProtocol = NotificationService.shared
    ) {
        self.repository = repository
        self.notificationService = notificationService
    }
    
    var isFormValid: Bool {
        !matchName.trimmingCharacters(in: .whitespaces).isEmpty
    }
    
    var isMatchTimeValid: Bool {
        matchTime <= Date() && matchTime > Date().addingTimeInterval(-24 * 3600)
    }
    
    func saveMatch() -> Bool {
        guard isFormValid else {
            errorMessage = "Please enter a match name."
            showError = true
            return false
        }
        
        guard isMatchTimeValid else {
            errorMessage = "Match time must be within the last 24 hours."
            showError = true
            return false
        }
        
        isSaving = true
        
        do {
            let match = try repository.addMatch(
                platform: selectedPlatform,
                name: matchName.trimmingCharacters(in: .whitespaces),
                matchTime: matchTime,
                notes: notes.isEmpty ? nil : notes
            )
            notificationService.scheduleReminders(for: match)
            isSaving = false
            return true
        } catch {
            errorMessage = "Failed to save match. Please try again."
            showError = true
            isSaving = false
            return false
        }
    }
    
    func resetForm() {
        selectedPlatform = .bumble
        matchName = ""
        matchTime = Date()
        notes = ""
        showError = false
        errorMessage = ""
    }
}
