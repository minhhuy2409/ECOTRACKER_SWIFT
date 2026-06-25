import SwiftUI

struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

struct GlassButton: View {
    var title: String
    var iconName: String? = nil
    var action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let icon = iconName {
                    Image(systemName: icon)
                        .font(.system(size: 15, weight: .bold))
                }
                
                Text(title)
                    .font(.system(size: 15, weight: .bold))
            }
            .foregroundStyle(Color.ecoPrimaryGreen)
            .padding(.vertical, 14)
            .padding(.horizontal, 28)
            .glassmorphic(cornerRadius: 16)
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

#Preview {
    ZStack {
        Color.ecoPrimaryGreen.opacity(0.15).ignoresSafeArea()
        GlassButton(title: "Add New Habit", iconName: "plus.circle.fill") {}
    }
}
