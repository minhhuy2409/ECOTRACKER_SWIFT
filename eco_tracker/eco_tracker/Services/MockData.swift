import Foundation

struct MockData {
    static var user = User(
        id: "current_user_id",
        username: "Alex Green",
        email: "alex@ecotracker.com",
        ecoLevel: 4,
        xp: 1250,
        xpRequiredForNextLevel: 2000,
        streakCount: 5,
        carbonFootprintDaily: 14.2,
        carbonFootprintTarget: 20.0,
        carbonReductionWeekly: 34.5,
        avatarName: "person.crop.circle.fill"
    )
    
    static var habits = [
        Habit(id: "h1", title: "Walk or Bike", description: "Ditch the car and walk or cycle to your destination", category: .transport, carbonSaving: 3.2, xpReward: 50, isCompletedToday: false, completedCount: 12),
        Habit(id: "h2", title: "Public Transit", description: "Take the bus or train instead of driving solo", category: .transport, carbonSaving: 4.5, xpReward: 40, isCompletedToday: true, completedCount: 8),
        Habit(id: "h3", title: "Reusable Cup", description: "Use a thermos or reusable mug for coffee/tea", category: .waste, carbonSaving: 0.5, xpReward: 15, isCompletedToday: true, completedCount: 22),
        Habit(id: "h4", title: "Vegetarian Meals", description: "Eat fully plant-based breakfasts, lunches, or dinners", category: .food, carbonSaving: 2.1, xpReward: 35, isCompletedToday: false, completedCount: 9),
        Habit(id: "h5", title: "Turn Off Standby", description: "Unplug devices or turn off power strips when not in use", category: .energy, carbonSaving: 0.8, xpReward: 20, isCompletedToday: false, completedCount: 15),
        Habit(id: "h6", title: "Cold Laundry Wash", description: "Wash clothes at 30°C or colder to save water heating energy", category: .energy, carbonSaving: 1.1, xpReward: 25, isCompletedToday: true, completedCount: 6)
    ]
    
    static var challenges = [
        Challenge(id: "c1", title: "Transit Week", description: "Take public transit or ride a bike for 5 separate trips", xpReward: 200, carbonSaving: 22.5, badgeName: "bus.fill", progress: 3, target: 5, isCompleted: false, type: .daily),
        Challenge(id: "c2", title: "Plastic Free Trio", description: "Avoid single-use plastics for 3 consecutive days", xpReward: 150, carbonSaving: 1.5, badgeName: "bag.fill", progress: 2, target: 3, isCompleted: false, type: .daily),
        Challenge(id: "c3", title: "Veggie Feast", description: "Log 10 plant-based meals", xpReward: 300, carbonSaving: 21.0, badgeName: "fork.knife", progress: 10, target: 10, isCompleted: true, type: .achievement),
        Challenge(id: "c4", title: "Neighbourhood Solar", description: "Community group target to save energy collective", xpReward: 500, carbonSaving: 250.0, badgeName: "sun.max.fill", progress: 780, target: 1000, isCompleted: false, type: .group),
        Challenge(id: "c5", title: "Eco Pioneer", description: "Log your first 5 habits completed successfully", xpReward: 100, carbonSaving: 5.0, badgeName: "leaf.arrow.triangle.circlepath", progress: 5, target: 5, isCompleted: true, type: .achievement),
        Challenge(id: "c6", title: "Streak Master", description: "Reach a 10-day habit completion streak", xpReward: 400, carbonSaving: 15.0, badgeName: "flame.fill", progress: 5, target: 10, isCompleted: false, type: .achievement)
    ]
    
    static var leaderboard = [
        LeaderboardEntry(id: "u1", rank: 1, username: "Sarah Thorne", xp: 4520, streakCount: 14, avatarName: "person.crop.circle.badge.checkmark", isCurrentUser: false),
        LeaderboardEntry(id: "u2", rank: 2, username: "Marcus Vance", xp: 3890, streakCount: 9, avatarName: "person.crop.circle.badge.plus", isCurrentUser: false),
        LeaderboardEntry(id: "current_user_id", rank: 3, username: "Alex Green", xp: 3250, streakCount: 5, avatarName: "person.crop.circle.fill", isCurrentUser: true),
        LeaderboardEntry(id: "u4", rank: 4, username: "Chloe Jenkins", xp: 2980, streakCount: 8, avatarName: "person.crop.circle.badge.questionmark", isCurrentUser: false),
        LeaderboardEntry(id: "u5", rank: 5, username: "Daniel Kim", xp: 2150, streakCount: 3, avatarName: "person.crop.circle.badge.exclamationmark", isCurrentUser: false)
    ]
    
    static var carbonHistory: [CarbonRecord] {
        let calendar = Calendar.current
        let today = Date()
        return (0..<7).reversed().map { dayOffset in
            let date = calendar.date(byAdding: .day, value: -dayOffset, to: today) ?? today
            // Generate some logical values
            let saved = Double.random(in: 1.0...8.0)
            let emitted = Double.random(in: 10.0...22.0)
            return CarbonRecord(id: UUID().uuidString, date: date, carbonSaved: saved, carbonEmitted: emitted)
        }
    }
}
