import SwiftUI

struct ProgressRing: View {
    var progress: Double
    var size: CGFloat = 120
    var strokeWidth: CGFloat = 14
    var primaryColor: Color = .ecoPrimaryGreen
    var secondaryColor: Color = .ecoSecondaryGreen
    
    var body: some View {
        ZStack {
            // Track Background
            Circle()
                .stroke(primaryColor.opacity(0.12), lineWidth: strokeWidth)
            
            // Animating foreground arc
            Circle()
                .trim(from: 0.0, to: CGFloat(min(progress, 1.0)))
                .stroke(
                    LinearGradient(
                        colors: [primaryColor, secondaryColor],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    style: StrokeStyle(lineWidth: strokeWidth, lineCap: .round)
                )
                .rotationEffect(Angle(degrees: -90))
                .animation(.spring(response: 0.9, dampingFraction: 0.8, blendDuration: 0), value: progress)
        }
        .frame(width: size, height: size)
    }
}

#Preview {
    ProgressRing(progress: 0.74)
        .padding()
}
