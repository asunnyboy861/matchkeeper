import SwiftUI
import Combine

class ErrorHandler: ObservableObject {
    @Published var currentError: Error?
    @Published var showError = false
    
    func handle(_ error: Error) {
        DispatchQueue.main.async {
            self.currentError = error
            self.showError = true
        }
    }
    
    func dismiss() {
        currentError = nil
        showError = false
    }
}

enum MatchKeeperError: Error, LocalizedError {
    case dataSaveFailed
    case dataFetchFailed
    case invalidMatch
    case subscriptionFailed
    case syncFailed
    case exportFailed
    case unknown(String)
    
    var errorDescription: String? {
        switch self {
        case .dataSaveFailed:
            return "Failed to save data. Please try again."
        case .dataFetchFailed:
            return "Failed to load data. Please restart the app."
        case .invalidMatch:
            return "Invalid match data. Please check your input."
        case .subscriptionFailed:
            return "Subscription purchase failed. Please try again."
        case .syncFailed:
            return "Failed to sync with iCloud. Please check your connection."
        case .exportFailed:
            return "Failed to export data. Please try again."
        case .unknown(let message):
            return message
        }
    }
    
    var recoverySuggestion: String? {
        switch self {
        case .dataSaveFailed:
            return "Check your device storage and try again."
        case .dataFetchFailed:
            return "Restart the app to refresh data."
        case .invalidMatch:
            return "Make sure all required fields are filled."
        case .subscriptionFailed:
            return "Check your internet connection and try again."
        case .syncFailed:
            return "Make sure you're signed in to iCloud."
        case .exportFailed:
            return "Check your device permissions and try again."
        case .unknown:
            return "Please contact support if the problem persists."
        }
    }
}
