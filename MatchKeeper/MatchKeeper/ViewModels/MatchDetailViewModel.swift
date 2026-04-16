import Foundation

class MatchDetailViewModel: ObservableObject {
    @Published var match: Match
    
    private let repository: MatchRepository
    private let notificationService: NotificationServiceProtocol
    
    init(
        match: Match,
        repository: MatchRepository = CoreDataMatchRepository(),
        notificationService: NotificationServiceProtocol = NotificationService.shared
    ) {
        self.match = match
        self.repository = repository
        self.notificationService = notificationService
    }
    
    var platformEnum: DatingPlatform? {
        guard let platform = match.platform else { return nil }
        return DatingPlatform(rawValue: platform)
    }
    
    var statusEnum: MatchStatus {
        guard let status = match.status else { return .active }
        return MatchStatus(rawValue: status) ?? .active
    }
    
    func markAsReplied() {
        do {
            try repository.updateMatchStatus(match, status: .replied)
            notificationService.cancelReminders(for: match)
            match.status = MatchStatus.replied.rawValue
        } catch {
            print("Failed to mark as replied: \(error)")
        }
    }
    
    func markAsIgnored() {
        do {
            try repository.updateMatchStatus(match, status: .ignored)
            notificationService.cancelReminders(for: match)
            match.status = MatchStatus.ignored.rawValue
        } catch {
            print("Failed to mark as ignored: \(error)")
        }
    }
    
    func deleteMatch() {
        do {
            notificationService.cancelReminders(for: match)
            try repository.deleteMatch(match)
        } catch {
            print("Failed to delete match: \(error)")
        }
    }
}
