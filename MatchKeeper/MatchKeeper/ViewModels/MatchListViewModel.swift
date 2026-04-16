import Foundation
import SwiftUI

class MatchListViewModel: ObservableObject {
    @Published var activeMatches: [Match] = []
    @Published var expiredMatches: [Match] = []
    @Published var isLoading = false
    @Published var selectedFilter: MatchFilter = .active
    
    enum MatchFilter: String, CaseIterable {
        case active = "Active"
        case replied = "Replied"
        case expired = "Expired"
        case ignored = "Ignored"
        case all = "All"
    }
    
    private let repository: MatchRepository
    private let notificationService: NotificationServiceProtocol
    private let countdownService = CountdownService.shared
    
    init(
        repository: MatchRepository = CoreDataMatchRepository(),
        notificationService: NotificationServiceProtocol = NotificationService.shared
    ) {
        self.repository = repository
        self.notificationService = notificationService
    }
    
    func fetchMatches() {
        isLoading = true
        activeMatches = repository.fetchActiveMatches()
        expiredMatches = repository.fetchMatchesByStatus(.expired)
        countdownService.checkAndExpireMatches()
        activeMatches = repository.fetchActiveMatches()
        isLoading = false
    }
    
    func filteredMatches() -> [Match] {
        switch selectedFilter {
        case .active: return repository.fetchActiveMatches()
        case .replied: return repository.fetchMatchesByStatus(.replied)
        case .expired: return repository.fetchMatchesByStatus(.expired)
        case .ignored: return repository.fetchMatchesByStatus(.ignored)
        case .all: return repository.fetchAllMatches()
        }
    }
    
    func updateMatchStatus(_ match: Match, status: MatchStatus) {
        do {
            try repository.updateMatchStatus(match, status: status)
            if status == .replied || status == .ignored {
                notificationService.cancelReminders(for: match)
            }
            fetchMatches()
        } catch {
            print("Failed to update match status: \(error)")
        }
    }
    
    func deleteMatch(_ match: Match) {
        do {
            notificationService.cancelReminders(for: match)
            try repository.deleteMatch(match)
            fetchMatches()
        } catch {
            print("Failed to delete match: \(error)")
        }
    }
    
    func activeMatchCount() -> Int {
        repository.fetchActiveMatches().count
    }
    
    func urgentMatchCount() -> Int {
        repository.fetchActiveMatches().filter { $0.remainingSeconds < 3600 && $0.remainingSeconds > 0 }.count
    }
}
