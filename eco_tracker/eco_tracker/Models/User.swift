import Foundation

struct User: Codable, Identifiable, Equatable {
    let id: String
    var username: String
    var email: String
    var ecoLevel: Int
    var xp: Int
    var xpRequiredForNextLevel: Int
    var streakCount: Int
    var carbonFootprintDaily: Double // Current footprint in kg CO2
    var carbonFootprintTarget: Double // Target limit in kg CO2
    var carbonReductionWeekly: Double // Saved CO2 this week in kg
    var avatarName: String
}
