import SwiftUI
import Observation

@Observable
@MainActor
class HabitViewModel {
    var habits: [Habit] = []
    var selectedCategory: HabitCategory? = nil
    var searchQuery: String = ""
    var isLoading: Bool = false
    
    var filteredHabits: [Habit] {
        habits.filter { habit in
            let matchesCategory = selectedCategory == nil || habit.category == selectedCategory
            let matchesSearch = searchQuery.isEmpty || habit.title.localizedCaseInsensitiveContains(searchQuery)
            return matchesCategory && matchesSearch
        }
    }
    
    var completionProgress: Double {
        guard !habits.isEmpty else { return 0.0 }
        let completed = habits.filter { $0.isCompletedToday }.count
        return Double(completed) / Double(habits.count)
    }
    
    var totalCo2SavedToday: Double {
        habits.filter { $0.isCompletedToday }
            .reduce(0.0) { $0 + $1.carbonSaving }
    }
    
    func loadHabits() async {
        isLoading = true
        do {
            self.habits = try await APIService.shared.fetchHabits()
        } catch {
            self.habits = MockData.habits
        }
        isLoading = false
    }
    
    func toggleHabit(_ habit: Habit) async {
        do {
            let updated = try await APIService.shared.toggleHabitCompletion(habitId: habit.id)
            if let idx = habits.firstIndex(where: { $0.id == habit.id }) {
                habits[idx] = updated
            }
            await AppState.shared.refreshUserData()
        } catch {
            print("Failed to toggle habit completion: \(error.localizedDescription)")
        }
    }
}
