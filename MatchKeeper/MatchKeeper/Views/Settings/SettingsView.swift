import SwiftUI

struct SettingsView: View {
    @StateObject private var viewModel = SettingsViewModel()
    @StateObject private var subscriptionManager = SubscriptionManager.shared
    @Environment(\.dismiss) private var dismiss
    
    private let supportURL = URL(string: "https://asunnyboy861.github.io/matchkeeper-support/")!
    private let privacyURL = URL(string: "https://asunnyboy861.github.io/matchkeeper-pravicy/")!
    private let termsURL = URL(string: "https://asunnyboy861.github.io/matchkeeper-terms/")!
    private let supportEmail = URL(string: "mailto:iocompile67692@gmail.com")!
    
    var body: some View {
        NavigationStack {
            Form {
                subscriptionSection
                
                notificationSection
                
                reminderSection
                
                quietHoursSection
                
                aboutSection
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .task {
                await viewModel.checkNotificationPermission()
            }
        }
    }
    
    private var subscriptionSection: some View {
        Section {
            NavigationLink(destination: SubscriptionView()) {
                HStack {
                    Image(systemName: "crown.fill")
                        .foregroundColor(.yellow)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Upgrade to Premium")
                            .font(.headline)
                        
                        Text(subscriptionManager.currentTier == .free ? "Unlock all features" : subscriptionManager.currentTier.displayName)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
        } header: {
            Text("Subscription")
        }
    }
    
    private var notificationSection: some View {
        Section {
            HStack {
                Label("Notifications", systemImage: "bell.fill")
                Spacer()
                if viewModel.notificationPermissionGranted {
                    Text("Enabled")
                        .foregroundColor(.green)
                        .font(.subheadline)
                } else {
                    Button("Enable") {
                        Task {
                            await viewModel.requestNotificationPermission()
                        }
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                }
            }
        } header: {
            Text("Permissions")
        }
    }
    
    private var reminderSection: some View {
        Section {
            Toggle("3 Hours Before", isOn: $viewModel.isLevel1Enabled)
            Toggle("1 Hour Before", isOn: $viewModel.isLevel2Enabled)
            Toggle("30 Minutes Before", isOn: $viewModel.isLevel3Enabled)
            Toggle("15 Minutes Before", isOn: $viewModel.isLevel4Enabled)
        } header: {
            Text("Reminder Schedule")
        } footer: {
            Text("Choose when you want to be reminded before a match expires.")
        }
        .onChange(of: viewModel.isLevel1Enabled) { _ in viewModel.saveSettings() }
        .onChange(of: viewModel.isLevel2Enabled) { _ in viewModel.saveSettings() }
        .onChange(of: viewModel.isLevel3Enabled) { _ in viewModel.saveSettings() }
        .onChange(of: viewModel.isLevel4Enabled) { _ in viewModel.saveSettings() }
    }
    
    private var quietHoursSection: some View {
        Section {
            Toggle("Quiet Hours", isOn: $viewModel.isQuietHoursEnabled)
        } header: {
            Text("Quiet Hours")
        } footer: {
            Text("Pause notifications during specified hours.")
        }
        .onChange(of: viewModel.isQuietHoursEnabled) { _ in viewModel.saveSettings() }
    }
    
    private var aboutSection: some View {
        Section {
            HStack {
                Text("Version")
                Spacer()
                Text("1.0.0")
                    .foregroundColor(.secondary)
            }
            
            Button {
                openURL(supportURL)
            } label: {
                HStack {
                    Text("Rate MatchKeeper")
                        .foregroundColor(.primary)
                    Spacer()
                    Image(systemName: "star.fill")
                        .foregroundColor(.yellow)
                }
            }
            
            Button {
                openURL(privacyURL)
            } label: {
                HStack {
                    Text("Privacy Policy")
                        .foregroundColor(.primary)
                    Spacer()
                    Image(systemName: "hand.raised.fill")
                        .foregroundColor(.blue)
                }
            }
            
            Button {
                openURL(termsURL)
            } label: {
                HStack {
                    Text("Terms of Service")
                        .foregroundColor(.primary)
                    Spacer()
                    Image(systemName: "doc.text.fill")
                        .foregroundColor(.purple)
                }
            }
            
            Button {
                openURL(supportURL)
            } label: {
                HStack {
                    Text("Help Center")
                        .foregroundColor(.primary)
                    Spacer()
                    Image(systemName: "questionmark.circle.fill")
                        .foregroundColor(.blue)
                }
            }
            
            NavigationLink(destination: ContactSupportView()) {
                HStack {
                    Text("Contact Support")
                        .foregroundColor(.primary)
                    Spacer()
                    Image(systemName: "envelope.fill")
                        .foregroundColor(.orange)
                }
            }
        } header: {
            Text("About")
        }
    }
    
    private func openURL(_ url: URL) {
        UIApplication.shared.open(url)
    }
}
