import SwiftUI

struct UrgencyIndicator: View {
    let remainingSeconds: TimeInterval
    let size: CGFloat
    
    init(remainingSeconds: TimeInterval, size: CGFloat = 12) {
        self.remainingSeconds = remainingSeconds
        self.size = size
    }
    
    var body: some View {
        Circle()
            .fill(Color.urgencyColor(for: remainingSeconds))
            .frame(width: size, height: size)
            .modifier(UrgencyPulseModifier(remainingSeconds: remainingSeconds))
    }
}

struct UrgencyPulseModifier: ViewModifier {
    let remainingSeconds: TimeInterval
    
    func body(content: Content) -> some View {
        if remainingSeconds > 0 && remainingSeconds < 3600 {
            content
                .overlay(
                    Circle()
                        .stroke(Color.urgentRed.opacity(0.3), lineWidth: 2)
                        .scaleEffect(1.4)
                )
                .animation(
                    .easeInOut(duration: 0.8)
                    .repeatForever(autoreverses: true),
                    value: remainingSeconds
                )
        } else {
            content
        }
    }
}
