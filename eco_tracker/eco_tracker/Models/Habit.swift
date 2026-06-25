import Foundation

enum HabitCategory: String, Codable, CaseIterable, Identifiable {
    case transport = "Transport"
    case energy = "Energy"
    case waste = "Waste"
    case food = "Food"
    
    var id: String { rawValue }
    
    var iconName: String {
        switch self {
        case .transport: return "figure.walk"
        case .energy: return "bolt.fill"
        case .waste: return "arrow.3.trianglepath"
        case .food: return "leaf.fill"
        }
    }
}

struct Habit: Codable, Identifiable, Equatable {
    let id: String
    var title: String
    var description: String
    var category: HabitCategory
    var carbonSaving: Double // saved CO2 in kg
    var xpReward: Int
    var isCompletedToday: Bool
    var completedCount: Int
}
