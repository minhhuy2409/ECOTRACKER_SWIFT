import Foundation

struct Challenge: Codable, Identifiable, Equatable {
    let id: String
    var title: String
    var description: String
    var xpReward: Int
    var carbonSaving: Double // projected saving in kg CO2
    var badgeName: String // Symbol name of badge (e.g., "trophy.fill", "flame.fill")
    var progress: Double
    var target: Double
    var isCompleted: Bool
    var type: ChallengeType
    
    enum ChallengeType: String, Codable {
        case daily = "Daily Mission"
        case group = "Group Challenge"
        case achievement = "Achievement"
    }
}
