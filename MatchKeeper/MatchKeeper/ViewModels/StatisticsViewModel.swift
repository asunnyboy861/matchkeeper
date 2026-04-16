import Foundation
import Combine
import CoreData

class StatisticsViewModel: ObservableObject {
    @Published var weeklyData: [DailyStatistics] = []
    @Published var platformStats: [PlatformStatistics] = []
    @Published var overallStats: OverallStatistics?
    @Published var timeAnalysis: [TimeAnalysis] = []
    @Published var isLoading = false
    
    private let repository: MatchRepository
    private var cancellables = Set<AnyCancellable>()
    
    init(repository: MatchRepository = CoreDataMatchRepository()) {
        self.repository = repository
        loadStatistics()
    }
    
    func loadStatistics() {
        isLoading = true
        
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            
            let allMatches = self.repository.fetchAllMatches()
            
            DispatchQueue.main.async {
                self.calculateWeeklyData(from: allMatches)
                self.calculatePlatformStats(from: allMatches)
                self.calculateOverallStats(from: allMatches)
                self.calculateTimeAnalysis(from: allMatches)
                self.isLoading = false
            }
        }
    }
    
    private func calculateWeeklyData(from matches: [Match]) {
        let calendar = Calendar.current
        let today = Date()
        let weekAgo = calendar.date(byAdding: .day, value: -7, to: today)!
        
        var dailyStats: [Date: DailyStatistics] = [:]
        
        for i in 0..<7 {
            if let date = calendar.date(byAdding: .day, value: -i, to: today) {
                let dayStart = calendar.startOfDay(for: date)
                dailyStats[dayStart] = DailyStatistics(
                    date: dayStart,
                    matchesCount: 0,
                    expiredCount: 0,
                    respondedCount: 0
                )
            }
        }
        
        for match in matches {
            guard let matchTime = match.matchTime else { continue }
            let dayStart = calendar.startOfDay(for: matchTime)
            
            if dayStart >= calendar.startOfDay(for: weekAgo) {
                if var stats = dailyStats[dayStart] {
                    stats = DailyStatistics(
                        date: stats.date,
                        matchesCount: stats.matchesCount + 1,
                        expiredCount: stats.expiredCount + (match.status == MatchStatus.expired.rawValue ? 1 : 0),
                        respondedCount: stats.respondedCount + (match.status == MatchStatus.responded.rawValue ? 1 : 0)
                    )
                    dailyStats[dayStart] = stats
                }
            }
        }
        
        weeklyData = dailyStats.values.sorted { $0.date > $1.date }
    }
    
    private func calculatePlatformStats(from matches: [Match]) {
        var platformData: [DatingPlatform: (total: Int, active: Int, expired: Int, responded: Int)] = [:]
        
        for platform in DatingPlatform.allCases {
            platformData[platform] = (total: 0, active: 0, expired: 0, responded: 0)
        }
        
        for match in matches {
            guard let platformString = match.platform,
                  let platform = DatingPlatform(rawValue: platformString) else { continue }
            
            var data = platformData[platform] ?? (total: 0, active: 0, expired: 0, responded: 0)
            data.total += 1
            
            if match.status == MatchStatus.active.rawValue {
                data.active += 1
            } else if match.status == MatchStatus.expired.rawValue {
                data.expired += 1
            } else if match.status == MatchStatus.responded.rawValue {
                data.responded += 1
            }
            
            platformData[platform] = data
        }
        
        platformStats = platformData.map { platform, data in
            PlatformStatistics(
                platform: platform,
                totalMatches: data.total,
                activeMatches: data.active,
                expiredMatches: data.expired,
                respondedMatches: data.responded
            )
        }.sorted { $0.totalMatches > $1.totalMatches }
    }
    
    private func calculateOverallStats(from matches: [Match]) {
        let totalMatches = matches.count
        let activeMatches = matches.filter { $0.status == MatchStatus.active.rawValue }.count
        let expiredMatches = matches.filter { $0.status == MatchStatus.expired.rawValue }.count
        let respondedMatches = matches.filter { $0.status == MatchStatus.responded.rawValue }.count
        
        var bestPlatform: DatingPlatform?
        var maxPlatformCount = 0
        for stats in platformStats {
            if stats.totalMatches > maxPlatformCount {
                maxPlatformCount = stats.totalMatches
                bestPlatform = stats.platform
            }
        }
        
        let calendar = Calendar.current
        var dayOfWeekCounts: [Int: Int] = [:]
        var hourCounts: [Int: Int] = [:]
        
        for match in matches {
            guard let matchTime = match.matchTime else { continue }
            let dayOfWeek = calendar.component(.weekday, from: matchTime) - 1
            let hour = calendar.component(.hour, from: matchTime)
            
            dayOfWeekCounts[dayOfWeek] = (dayOfWeekCounts[dayOfWeek] ?? 0) + 1
            hourCounts[hour] = (hourCounts[hour] ?? 0) + 1
        }
        
        let bestDayOfWeek = dayOfWeekCounts.max(by: { $0.value < $1.value })?.key
        let bestHour = hourCounts.max(by: { $0.value < $1.value })?.key
        
        overallStats = OverallStatistics(
            totalMatches: totalMatches,
            activeMatches: activeMatches,
            expiredMatches: expiredMatches,
            respondedMatches: respondedMatches,
            averageResponseTime: nil,
            bestPlatform: bestPlatform,
            bestDayOfWeek: bestDayOfWeek,
            bestHour: bestHour
        )
    }
    
    private func calculateTimeAnalysis(from matches: [Match]) {
        let calendar = Calendar.current
        var hourCounts: [Int: Int] = [:]
        
        for hour in 0..<24 {
            hourCounts[hour] = 0
        }
        
        for match in matches {
            guard let matchTime = match.matchTime else { continue }
            let hour = calendar.component(.hour, from: matchTime)
            hourCounts[hour] = (hourCounts[hour] ?? 0) + 1
        }
        
        timeAnalysis = hourCounts.map { hour, count in
            TimeAnalysis(hour: hour, matchCount: count)
        }.sorted { $0.hour < $1.hour }
    }
}
