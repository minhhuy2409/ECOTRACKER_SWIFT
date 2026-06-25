import SwiftUI
import Observation

@Observable
@MainActor
class ChallengeViewModel {
    var challenges: [Challenge] = []
    var isLoading: Bool = false
    var showBadgeClaimOverlay = false
    var claimedChallenge: Challenge? = nil
    
    var dailyMissions: [Challenge] {
        challenges.filter { $0.type == .daily }
    }
    
    var groupChallenges: [Challenge] {
        challenges.filter { $0.type == .group }
    }
    
    var achievements: [Challenge] {
        challenges.filter { $0.type == .achievement }
    }
    
    func loadChallenges() async {
        isLoading = true
        do {
            self.challenges = try await APIService.shared.fetchChallenges()
        } catch {
            self.challenges = MockData.challenges
        }
        isLoading = false
    }
    
    func claimChallenge(_ challenge: Challenge) async {
        guard challenge.progress >= challenge.target, !challenge.isCompleted else { return }
        
        do {
            let updated = try await APIService.shared.claimChallengeReward(challengeId: challenge.id)
            if let idx = challenges.firstIndex(where: { $0.id == challenge.id }) {
                challenges[idx] = updated
            }
            await AppState.shared.refreshUserData()
            
            // Show badge unlock popup
            self.claimedChallenge = updated
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                self.showBadgeClaimOverlay = true
            }
        } catch {
            print("Failed to claim reward: \(error.localizedDescription)")
        }
    }
}
