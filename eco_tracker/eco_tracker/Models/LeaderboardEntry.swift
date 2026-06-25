import Foundation

struct LeaderboardEntry: Codable, Identifiable, Equatable {
    let id: String
    var rank: Int
    var username: String
    var xp: Int
    var streakCount: Int
    var avatarName: String
    var isCurrentUser: Bool
}
