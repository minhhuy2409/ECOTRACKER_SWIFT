import SwiftUI
import UIKit

struct HabitTile: View {
    var habit: Habit
    var onToggle: () -> Void
    
    private var categoryColor: Color {
        switch habit.category {
        case .transport: return .ecoPrimaryGreen
        case .energy: return .ecoAccentYellow
        case .waste: return .ecoSecondaryGreen
        case .food: return .ecoSkyBlue
        }
    }
    
    var body: some View {
        HStack(spacing: 14) {
            // Category Icon
            ZStack {
                Circle()
                    .fill(categoryColor.opacity(0.15))
                    .frame(width: 44, height: 44)
                
                Image(systemName: habit.category.iconName)
                    .foregroundStyle(categoryColor)
                    .font(.system(size: 18, weight: .semibold))
            }
            
            // Detail Labels
            VStack(alignment: .leading, spacing: 4) {
                Text(habit.title)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.primary)
                    .strikethrough(habit.isCompletedToday, color: .secondary.opacity(0.5))
                
                Text("Saves \(habit.carbonSaving.formatted(.number.precision(.fractionLength(1)))) kg CO2 • +\(habit.xpReward) XP")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            // Animating toggle checkmark
            Button(action: {
                let impact = UIImpactFeedbackGenerator(style: .medium)
                impact.impactOccurred()
                onToggle()
            }) {
                ZStack {
                    Circle()
                        .stroke(habit.isCompletedToday ? Color.ecoPrimaryGreen : Color.secondary.opacity(0.3), lineWidth: 2)
                        .background(
                            Circle()
                                .fill(habit.isCompletedToday ? Color.ecoPrimaryGreen : Color.clear)
                        )
                        .frame(width: 28, height: 28)
                    
                    if habit.isCompletedToday {
                        Image(systemName: "checkmark")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(.white)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
            }
            .buttonStyle(.plain)
            .scaleEffect(habit.isCompletedToday ? 1.08 : 1.0)
            .animation(.spring(response: 0.35, dampingFraction: 0.6), value: habit.isCompletedToday)
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 16)
        .glassmorphic(cornerRadius: 20)
    }
}

#Preview {
    HabitTile(
        habit: Habit(id: "1", title: "Walk or Cycle", description: "", category: .transport, carbonSaving: 3.5, xpReward: 50, isCompletedToday: true, completedCount: 0),
        onToggle: {}
    )
    .padding()
}
