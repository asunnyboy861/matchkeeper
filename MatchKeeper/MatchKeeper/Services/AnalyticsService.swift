import Foundation

class AnalyticsService {
    static let shared = AnalyticsService()
    
    private let repository: MatchRepository
    
    init(repository: MatchRepository = CoreDataMatchRepository()) {
        self.repository = repository
    }
    
    var activeMatchCount: Int {
        repository.fetchActiveMatches().count
    }
    
    var totalMatchCount: Int {
        repository.fetchAllMatches().count
    }
    
    var replyRate: Double {
        let all = repository.fetchAllMatches()
        guard !all.isEmpty else { return 0 }
        let replied = all.filter { $0.status == MatchStatus.replied.rawValue }.count
        return Double(replied) / Double(all.count) * 100
    }
    
    var expirationRate: Double {
        let all = repository.fetchAllMatches()
        guard !all.isEmpty else { return 0 }
        let expired = all.filter { $0.status == MatchStatus.expired.rawValue }.count
        return Double(expired) / Double(all.count) * 100
    }
    
    var statusDistribution: [MatchStatus: Int] {
        var distribution: [MatchStatus: Int] = [:]
        for status in MatchStatus.allCases {
            distribution[status] = repository.fetchMatchesByStatus(status).count
        }
        return distribution
    }
    
    var platformBreakdown: [String: Int] {
        let all = repository.fetchAllMatches()
        var breakdown: [String: Int] = [:]
        for match in all {
            if let platform = match.platform {
                breakdown[platform, default: 0] += 1
            }
        }
        return breakdown
    }
}
