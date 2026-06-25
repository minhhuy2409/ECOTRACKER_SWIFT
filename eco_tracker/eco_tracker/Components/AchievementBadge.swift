import SwiftUI

struct AchievementBadge: View {
    var title: String
    var description: String
    var iconName: String
    var isUnlocked: Bool
    
    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                // Outer ring
                Circle()
                    .fill(isUnlocked ? Color.ecoAccentYellow.opacity(0.15) : Color.secondary.opacity(0.06))
                    .frame(width: 68, height: 68)
                    .overlay(
                        Circle()
                            .stroke(
                                LinearGradient(
                                    colors: isUnlocked ? [Color.ecoAccentYellow, Color.ecoPrimaryGreen] : [Color.secondary.opacity(0.2), Color.secondary.opacity(0.1)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 2
                            )
                    )
                    .shadow(color: isUnlocked ? Color.ecoAccentYellow.opacity(0.3) : Color.clear, radius: 8, x: 0, y: 4)
                
                // Icon
                Image(systemName: iconName)
                    .font(.system(size: 26, weight: .semibold))
                    .foregroundStyle(isUnlocked ? Color.ecoAccentYellow : Color.secondary.opacity(0.4))
            }
            
            VStack(spacing: 2) {
                Text(title)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(isUnlocked ? .primary : .secondary)
                    .lineLimit(1)
                
                Text(description)
                    .font(.system(size: 10, weight: .regular))
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .multilineTextAlignment(.center)
            }
            .frame(width: 90)
        }
    }
}

#Preview {
    HStack(spacing: 20) {
        AchievementBadge(title: "Veggie Feast", description: "Log 10 plant-based meals", iconName: "fork.knife", isUnlocked: true)
        AchievementBadge(title: "Streak Master", description: "Reach a 10-day streak", iconName: "flame.fill", isUnlocked: false)
    }
    .padding()
}
