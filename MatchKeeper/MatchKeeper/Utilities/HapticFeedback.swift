import SwiftUI
import UIKit

enum HapticFeedback {
    case light
    case medium
    case heavy
    case success
    case warning
    case error
    case selection
    
    func trigger() {
        switch self {
        case .light:
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        case .medium:
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        case .heavy:
            UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
        case .success:
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        case .warning:
            UINotificationFeedbackGenerator().notificationOccurred(.warning)
        case .error:
            UINotificationFeedbackGenerator().notificationOccurred(.error)
        case .selection:
            UISelectionFeedbackGenerator().selectionChanged()
        }
    }
}

extension View {
    func haptic(_ feedback: HapticFeedback) -> some View {
        self.onAppear {
            feedback.trigger()
        }
    }
    
    func hapticOnTap(_ feedback: HapticFeedback, action: @escaping () -> Void) -> some View {
        self.onTapGesture {
            feedback.trigger()
            action()
        }
    }
}
