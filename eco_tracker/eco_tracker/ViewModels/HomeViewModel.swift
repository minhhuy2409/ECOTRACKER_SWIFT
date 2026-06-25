import SwiftUI
import Observation

@Observable
@MainActor
class HomeViewModel {
    var todayHabits: [Habit] = []
    var carbonHistory: [CarbonRecord] = []
    var isLoading: Bool = false
    var showLevelUpAnimation: Bool = false
    
    var ecoScore: Double {
        guard let user = AppState.shared.currentUser else { return 0 }
        let limit = user.carbonFootprintTarget
        let daily = user.carbonFootprintDaily
        if daily <= 0 { return 1.0 }
        let ratio = (limit - daily) / limit
        return max(0.0, min(1.0, ratio))
    }
    
    init() {
        self.carbonHistory = MockData.carbonHistory
    }
    
    func loadDashboardData() async {
        isLoading = true
        do {
            let allHabits = try await APIService.shared.fetchHabits()
            // Just take 3-4 habits as today's suggestions
            self.todayHabits = Array(allHabits.prefix(3))
            await AppState.shared.refreshUserData()
        } catch {
            // fallback
            self.todayHabits = Array(MockData.habits.prefix(3))
        }
        isLoading = false
    }
    
    func toggleHabit(_ habit: Habit) async {
        let oldLevel = AppState.shared.currentUser?.ecoLevel ?? 0
        do {
            let updated = try await APIService.shared.toggleHabitCompletion(habitId: habit.id)
            if let idx = todayHabits.firstIndex(where: { $0.id == habit.id }) {
                todayHabits[idx] = updated
            }
            await AppState.shared.refreshUserData()
            
            // Check level up
            let newLevel = AppState.shared.currentUser?.ecoLevel ?? 0
            if newLevel > oldLevel {
                withAnimation {
                    showLevelUpAnimation = true
                }
            }
        } catch {
            print("Failed to toggle habit: \(error.localizedDescription)")
        }
    }
}
