import SwiftUI

struct CircularProgressView: View {
    let progress: Double
    let remainingSeconds: TimeInterval
    var lineWidth: CGFloat = 8
    var size: CGFloat = 120
    
    private var urgencyColor: Color {
        Color.urgencyColor(for: remainingSeconds)
    }
    
    var body: some View {
        ZStack {
            Circle()
                .stroke(
                    urgencyColor.opacity(0.2),
                    lineWidth: lineWidth
                )
            
            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    urgencyColor,
                    style: StrokeStyle(
                        lineWidth: lineWidth,
                        lineCap: .round
                    )
                )
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 0.3), value: progress)
            
            VStack(spacing: 4) {
                Text(formattedTime)
                    .font(.system(size: size * 0.18, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundColor(urgencyColor)
                
                Text(timeLabel)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .frame(width: size, height: size)
    }
    
    private var formattedTime: String {
        let remaining = max(0, remainingSeconds)
        let hours = Int(remaining) / 3600
        let minutes = Int(remaining) % 3600 / 60
        let seconds = Int(remaining) % 60
        
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%d:%02d", minutes, seconds)
        }
    }
    
    private var timeLabel: String {
        if remainingSeconds <= 0 {
            return "EXPIRED"
        } else if remainingSeconds < 3600 {
            return "URGENT!"
        } else {
            return "remaining"
        }
    }
}

struct CircularProgressView_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 40) {
            CircularProgressView(progress: 0.9, remainingSeconds: 2 * 3600 + 30 * 60)
            CircularProgressView(progress: 0.5, remainingSeconds: 12 * 3600)
            CircularProgressView(progress: 0.1, remainingSeconds: 30 * 60)
            CircularProgressView(progress: 1.0, remainingSeconds: 0)
        }
        .padding()
    }
}
