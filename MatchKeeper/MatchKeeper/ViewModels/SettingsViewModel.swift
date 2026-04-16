import Foundation
import SwiftUI

class SettingsViewModel: ObservableObject {
    @Published var isLevel1Enabled = true
    @Published var isLevel2Enabled = true
    @Published var isLevel3Enabled = true
    @Published var isLevel4Enabled = true
    @Published var isQuietHoursEnabled = false
    @Published var quietHoursStart = DateComponents(hour: 22, minute: 0)
    @Published var quietHoursEnd = DateComponents(hour: 8, minute: 0)
    @Published var notificationPermissionGranted = false
    
    private let notificationService: NotificationServiceProtocol
    private let defaults = Foundation.UserDefaults.standard
    
    init(notificationService: NotificationServiceProtocol = NotificationService.shared) {
        self.notificationService = notificationService
        loadSettings()
    }
    
    func checkNotificationPermission() async {
        let status = await notificationService.checkAuthorizationStatus()
        notificationPermissionGranted = (status == .authorized)
    }
    
    func requestNotificationPermission() async {
        let granted = await notificationService.requestPermission()
        notificationPermissionGranted = granted
    }
    
    func saveSettings() {
        defaults.set(isLevel1Enabled, forKey: Constants.UserDefaults.reminderLevel1Enabled)
        defaults.set(isLevel2Enabled, forKey: Constants.UserDefaults.reminderLevel2Enabled)
        defaults.set(isLevel3Enabled, forKey: Constants.UserDefaults.reminderLevel3Enabled)
        defaults.set(isLevel4Enabled, forKey: Constants.UserDefaults.reminderLevel4Enabled)
        defaults.set(isQuietHoursEnabled, forKey: Constants.UserDefaults.quietHoursEnabled)
    }
    
    private func loadSettings() {
        isLevel1Enabled = defaults.object(forKey: Constants.UserDefaults.reminderLevel1Enabled) as? Bool ?? true
        isLevel2Enabled = defaults.object(forKey: Constants.UserDefaults.reminderLevel2Enabled) as? Bool ?? true
        isLevel3Enabled = defaults.object(forKey: Constants.UserDefaults.reminderLevel3Enabled) as? Bool ?? true
        isLevel4Enabled = defaults.object(forKey: Constants.UserDefaults.reminderLevel4Enabled) as? Bool ?? true
        isQuietHoursEnabled = defaults.object(forKey: Constants.UserDefaults.quietHoursEnabled) as? Bool ?? false
    }
}
