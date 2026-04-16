import Foundation
import SwiftUI

struct PlatformConfiguration: Codable {
    let platform: DatingPlatform
    var customMatchWindowHours: Double?
    var isEnabled: Bool
    var reminderSettings: ReminderSettings
    
    init(platform: DatingPlatform) {
        self.platform = platform
        self.customMatchWindowHours = nil
        self.isEnabled = true
        self.reminderSettings = ReminderSettings()
    }
    
    var effectiveMatchWindowHours: Double {
        if let custom = customMatchWindowHours {
            return custom
        }
        return platform.matchWindowHours
    }
}

struct ReminderSettings: Codable {
    var enabled: Bool = true
    var firstReminderHours: Double = 2
    var secondReminderHours: Double = 6
    var thirdReminderHours: Double = 12
    var fourthReminderHours: Double = 23
    
    var reminderTimes: [Double] {
        [firstReminderHours, secondReminderHours, thirdReminderHours, fourthReminderHours]
            .filter { $0 > 0 }
            .sorted()
    }
}

class PlatformConfigurationManager: ObservableObject {
    static let shared = PlatformConfigurationManager()
    
    @Published var configurations: [DatingPlatform: PlatformConfiguration] = [:]
    
    private let userDefaultsKey = "platformConfigurations"
    
    init() {
        loadConfigurations()
    }
    
    func configuration(for platform: DatingPlatform) -> PlatformConfiguration {
        if let config = configurations[platform] {
            return config
        }
        return PlatformConfiguration(platform: platform)
    }
    
    func updateConfiguration(_ config: PlatformConfiguration) {
        configurations[config.platform] = config
        saveConfigurations()
    }
    
    func resetConfiguration(for platform: DatingPlatform) {
        configurations[platform] = PlatformConfiguration(platform: platform)
        saveConfigurations()
    }
    
    private func loadConfigurations() {
        guard let data = UserDefaults.standard.data(forKey: userDefaultsKey) else {
            initializeDefaultConfigurations()
            return
        }
        
        do {
            let decoder = JSONDecoder()
            let configs = try decoder.decode([PlatformConfiguration].self, from: data)
            configurations = Dictionary(uniqueKeysWithValues: configs.map { ($0.platform, $0) })
        } catch {
            initializeDefaultConfigurations()
        }
    }
    
    private func saveConfigurations() {
        do {
            let encoder = JSONEncoder()
            let configs = Array(configurations.values)
            let data = try encoder.encode(configs)
            UserDefaults.standard.set(data, forKey: userDefaultsKey)
        } catch {
            print("Failed to save platform configurations: \(error)")
        }
    }
    
    private func initializeDefaultConfigurations() {
        for platform in DatingPlatform.allCases {
            configurations[platform] = PlatformConfiguration(platform: platform)
        }
    }
}
