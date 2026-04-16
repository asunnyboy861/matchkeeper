import SwiftUI

struct StatisticsView: View {
    @StateObject private var viewModel = StatisticsViewModel()
    @StateObject private var subscriptionManager = SubscriptionManager.shared
    
    var body: some View {
        Group {
            if subscriptionManager.hasFeature(.statistics(enabled: true)) {
                mainContent
            } else {
                upgradePrompt
            }
        }
        .navigationTitle("Statistics")
    }
    
    private var mainContent: some View {
        ScrollView {
            VStack(spacing: 20) {
                if viewModel.isLoading {
                    ProgressView("Loading statistics...")
                        .padding()
                } else {
                    overallStatsCard
                    
                    weeklyTrendCard
                    
                    platformDistributionCard
                    
                    bestTimeCard
                }
            }
            .padding()
        }
        .refreshable {
            viewModel.loadStatistics()
        }
    }
    
    private var upgradePrompt: some View {
        VStack(spacing: 24) {
            Spacer()
            
            Image(systemName: "chart.bar.fill")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            VStack(spacing: 12) {
                Text("Statistics Dashboard")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("Unlock detailed insights about your dating activity")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }
            
            NavigationLink(destination: SubscriptionView()) {
                Text("Upgrade to Premium")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(12)
            }
            .padding(.horizontal, 40)
            
            Spacer()
        }
    }
    
    private var overallStatsCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Overview")
                .font(.headline)
            
            if let stats = viewModel.overallStats {
                HStack(spacing: 16) {
                    StatItem(
                        title: "Total",
                        value: "\(stats.totalMatches)",
                        icon: "person.2.fill",
                        color: .blue
                    )
                    
                    StatItem(
                        title: "Active",
                        value: "\(stats.activeMatches)",
                        icon: "clock.fill",
                        color: .green
                    )
                    
                    StatItem(
                        title: "Expired",
                        value: "\(stats.expiredMatches)",
                        icon: "xmark.circle.fill",
                        color: .red
                    )
                    
                    StatItem(
                        title: "Responded",
                        value: "\(stats.respondedMatches)",
                        icon: "checkmark.circle.fill",
                        color: .blue
                    )
                }
                
                Divider()
                
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Response Rate")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Text(String(format: "%.1f%%", stats.responseRate))
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.blue)
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("Expiration Rate")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Text(String(format: "%.1f%%", stats.expirationRate))
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.red)
                    }
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.secondarySystemBackground))
        )
    }
    
    private var weeklyTrendCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Weekly Trend")
                .font(.headline)
            
            if viewModel.weeklyData.isEmpty {
                Text("No data available")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            } else {
                GeometryReader { geometry in
                    ZStack {
                        Path { path in
                            for i in 0...4 {
                                let y = geometry.size.height * CGFloat(i) / 4
                                path.move(to: CGPoint(x: 0, y: y))
                                path.addLine(to: CGPoint(x: geometry.size.width, y: y))
                            }
                        }
                        .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                        
                        let maxCount = viewModel.weeklyData.map { $0.matchesCount }.max() ?? 1
                        
                        ForEach(viewModel.weeklyData.indices, id: \.self) { index in
                            let item = viewModel.weeklyData[index]
                            let barWidth = geometry.size.width / CGFloat(viewModel.weeklyData.count) - 8
                            let barHeight = geometry.size.height * CGFloat(item.matchesCount) / CGFloat(maxCount)
                            let x = CGFloat(index) * (geometry.size.width / CGFloat(viewModel.weeklyData.count))
                            let y = geometry.size.height - barHeight
                            
                            VStack(spacing: 4) {
                                Text("\(item.matchesCount)")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                                
                                Rectangle()
                                    .fill(Color.blue)
                                    .frame(width: barWidth, height: max(barHeight, 2))
                                    .cornerRadius(4)
                                
                                Text(item.dayOfWeek)
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                            .frame(width: barWidth)
                            .position(x: x + barWidth / 2 + 4, y: geometry.size.height / 2)
                        }
                    }
                }
                .frame(height: 180)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.secondarySystemBackground))
        )
    }
    
    private var platformDistributionCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Platform Distribution")
                .font(.headline)
            
            if viewModel.platformStats.isEmpty {
                Text("No data available")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            } else {
                ForEach(viewModel.platformStats.filter { $0.totalMatches > 0 }) { stats in
                    HStack {
                        Image(systemName: stats.platform.icon)
                            .foregroundColor(stats.platform.accentColor)
                            .frame(width: 24)
                        
                        Text(stats.platform.displayName)
                            .font(.subheadline)
                        
                        Spacer()
                        
                        VStack(alignment: .trailing, spacing: 2) {
                            Text("\(stats.totalMatches) matches")
                                .font(.subheadline)
                                .fontWeight(.medium)
                            
                            Text(String(format: "%.0f%% response", stats.responseRate))
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.secondarySystemBackground))
        )
    }
    
    private var bestTimeCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Best Time to Match")
                .font(.headline)
            
            if let stats = viewModel.overallStats {
                HStack(spacing: 20) {
                    if let bestDay = stats.bestDayName {
                        VStack(spacing: 8) {
                            Image(systemName: "calendar")
                                .font(.title2)
                                .foregroundColor(.blue)
                            
                            Text("Best Day")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            
                            Text(bestDay)
                                .font(.headline)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.blue.opacity(0.1))
                        )
                    }
                    
                    if let bestHour = stats.bestHourFormatted {
                        VStack(spacing: 8) {
                            Image(systemName: "clock")
                                .font(.title2)
                                .foregroundColor(.green)
                            
                            Text("Best Time")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            
                            Text(bestHour)
                                .font(.headline)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.green.opacity(0.1))
                        )
                    }
                }
            }
            
            if let bestPlatform = viewModel.overallStats?.bestPlatform {
                HStack {
                    Image(systemName: bestPlatform.icon)
                        .foregroundColor(bestPlatform.accentColor)
                    
                    Text("Most used: \(bestPlatform.displayName)")
                        .font(.subheadline)
                    
                    Spacer()
                }
                .padding(.top, 8)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.secondarySystemBackground))
        )
    }
}

struct StatItem: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(color)
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

struct StatisticsView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            StatisticsView()
        }
    }
}
