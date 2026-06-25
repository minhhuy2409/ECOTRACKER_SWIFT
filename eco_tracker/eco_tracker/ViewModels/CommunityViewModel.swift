import SwiftUI
import Observation

@Observable
@MainActor
class CommunityViewModel {
    var leaderboard: [LeaderboardEntry] = []
    var groupChallengeProgress: Double = 0.78 // e.g. 780/1000 kg CO2 saved
    var isLoading: Bool = false
    var highFiveAlertUser: String? = nil
    
    func loadCommunityData() async {
        isLoading = true
        do {
            self.leaderboard = try await APIService.shared.fetchLeaderboard()
        } catch {
            self.leaderboard = MockData.leaderboard
        }
        isLoading = false
    }
    
    func sendHighFive(to entry: LeaderboardEntry) {
        highFiveAlertUser = entry.username
        // Mock sending high-five interaction
        Task {
            try? await Task.sleep(nanoseconds: 1_500_000_000)
            highFiveAlertUser = nil
        }
    }
}
