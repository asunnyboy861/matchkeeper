import Foundation
import Combine

class CountdownService: ObservableObject {
    static let shared = CountdownService()
    
    private var timer: Timer.TimerPublisher?
    private var cancellable: AnyCancellable?
    let timerPublisher = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    private let repository: MatchRepository
    
    init(repository: MatchRepository = CoreDataMatchRepository()) {
        self.repository = repository
    }
    
    func checkAndExpireMatches() {
        let activeMatches = repository.fetchActiveMatches()
        let now = Date()
        
        for match in activeMatches {
            if match.isExpired {
                do {
                    try repository.updateMatchStatus(match, status: .expired)
                    NotificationService.shared.cancelReminders(for: match)
                } catch {
                    print("Failed to expire match: \(error)")
                }
            }
        }
    }
}
