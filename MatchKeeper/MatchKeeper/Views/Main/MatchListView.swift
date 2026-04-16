import SwiftUI

struct MatchListView: View {
    @StateObject private var viewModel = MatchListViewModel()
    @State private var showingAddMatch = false
    @State private var selectedMatch: Match?
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                filterPicker
                
                if viewModel.isLoading {
                    MatchListSkeleton()
                } else if viewModel.filteredMatches().isEmpty {
                    emptyState
                } else {
                    matchList
                }
            }
            .navigationTitle("MatchKeeper")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    NavigationLink(destination: StatisticsView()) {
                        Image(systemName: "chart.bar.fill")
                            .font(.title3)
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        HapticFeedback.light.trigger()
                        showingAddMatch = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                    }
                }
            }
            .sheet(isPresented: $showingAddMatch) {
                AddMatchView()
            }
            .sheet(item: $selectedMatch) { match in
                MatchDetailView(match: match)
            }
            .onAppear {
                viewModel.fetchMatches()
            }
            .onReceive(CountdownService.shared.timerPublisher) { _ in
                viewModel.fetchMatches()
            }
            .refreshable {
                viewModel.fetchMatches()
            }
        }
    }
    
    private var filterPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(MatchListViewModel.MatchFilter.allCases, id: \.self) { filter in
                    FilterChip(
                        title: filter.rawValue,
                        count: countForFilter(filter),
                        isSelected: viewModel.selectedFilter == filter
                    ) {
                        HapticFeedback.selection.trigger()
                        viewModel.selectedFilter = filter
                    }
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
        }
        .background(Color(.systemBackground))
    }
    
    private var matchList: some View {
        List {
            ForEach(viewModel.filteredMatches(), id: \.id) { match in
                MatchRowView(
                    match: match,
                    onReply: { viewModel.updateMatchStatus(match, status: .replied) },
                    onIgnore: { viewModel.updateMatchStatus(match, status: .ignored) }
                )
                .contentShape(Rectangle())
                .onTapGesture {
                    HapticFeedback.light.trigger()
                    selectedMatch = match
                }
                .listRowSeparator(.hidden)
                .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                .listRowBackground(Color.clear)
            }
            .onDelete { indexSet in
                HapticFeedback.warning.trigger()
                let matches = viewModel.filteredMatches()
                for index in indexSet {
                    viewModel.deleteMatch(matches[index])
                }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
    }
    
    private var emptyState: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(Color.accentColor.opacity(0.1))
                    .frame(width: 120, height: 120)
                
                Image(systemName: "heart.text.square.fill")
                    .font(.system(size: 50))
                    .foregroundColor(.accentColor)
            }
            
            VStack(spacing: 8) {
                Text("No Matches Yet")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("Add your first match to start\ntracking countdown timers")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            Button {
                HapticFeedback.medium.trigger()
                showingAddMatch = true
            } label: {
                Label("Add Your First Match", systemImage: "plus.circle.fill")
                    .font(.headline)
                    .padding(.horizontal, 8)
            }
            .buttonStyle(.borderedProminent)
            .padding(.top, 8)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private func countForFilter(_ filter: MatchListViewModel.MatchFilter) -> Int {
        switch filter {
        case .active: return viewModel.activeMatches.count
        case .replied: return viewModel.activeMatchCount()
        case .expired: return viewModel.expiredMatches.count
        case .ignored: return 0
        case .all: return 0
        }
    }
}

struct FilterChip: View {
    let title: String
    let count: Int
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(isSelected ? .semibold : .regular)
                
                if count > 0 {
                    Text("\(count)")
                        .font(.caption2)
                        .fontWeight(.bold)
                        .foregroundColor(isSelected ? .white : .secondary)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(
                            Capsule()
                                .fill(isSelected ? Color.accentColor.opacity(0.3) : Color.secondary.opacity(0.15))
                        )
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(
                Capsule()
                    .fill(isSelected ? Color.accentColor.opacity(0.15) : Color.clear)
            )
            .overlay(
                Capsule()
                    .stroke(isSelected ? Color.accentColor.opacity(0.3) : Color.secondary.opacity(0.2), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}
