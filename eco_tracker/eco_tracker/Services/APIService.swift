import Foundation

enum NetworkError: Error, LocalizedError {
    case invalidURL
    case noData
    case decodingError
    case unauthorized
    case serverError(Int)
    case requestFailed(Error)
    
    var errorDescription: String? {
        switch self {
        case .invalidURL: return "The URL provided was invalid."
        case .noData: return "No data returned from the server."
        case .decodingError: return "Failed to process the server response."
        case .unauthorized: return "Unauthorized. Please log in again."
        case .serverError(let code): return "Server returned error code: \(code)."
        case .requestFailed(let err): return err.localizedDescription
        }
    }
}

private struct TokenResponse: Codable {
    let access: String
    let refresh: String
}

actor APIService {
    static let shared = APIService()
    
    // Setting to true enables local mock operations
    var useMockMode: Bool = true
    
    private let baseURLString = "http://127.0.0.1:8000/api"
    private var accessToken: String? = nil
    private var refreshToken: String? = nil
    
    private init() {
        self.accessToken = UserDefaults.standard.string(forKey: "jwt_access_token")
        self.refreshToken = UserDefaults.standard.string(forKey: "jwt_refresh_token")
    }
    
    func setTokens(access: String, refresh: String) {
        self.accessToken = access
        self.refreshToken = refresh
        UserDefaults.standard.set(access, forKey: "jwt_access_token")
        UserDefaults.standard.set(refresh, forKey: "jwt_refresh_token")
    }
    
    func clearTokens() {
        self.accessToken = nil
        self.refreshToken = nil
        UserDefaults.standard.removeObject(forKey: "jwt_access_token")
        UserDefaults.standard.removeObject(forKey: "jwt_refresh_token")
    }
    
    private func getHeaders() -> [String: String] {
        var headers = ["Content-Type": "application/json"]
        if let token = accessToken {
            headers["Authorization"] = "Bearer \(token)"
        }
        return headers
    }
    
    // MARK: - Authentication
    
    func login(email: String, username: String, password: String) async throws -> User {
        if useMockMode {
            try await Task.sleep(nanoseconds: 800_000_000)
            setTokens(access: "mock_access_token", refresh: "mock_refresh_token")
            var u = MockData.user
            u.email = email
            u.username = username.isEmpty ? "Alex Green" : username
            MockData.user = u
            return u
        }
        
        guard let url = URL(string: "\(baseURLString)/token/") else { throw NetworkError.invalidURL }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.allHTTPHeaderFields = getHeaders()
        
        // Django simple-jwt usually takes username/password
        let body = ["username": username, "password": password]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse else { throw NetworkError.noData }
        
        if httpResponse.statusCode == 200 {
            let tokens = try JSONDecoder().decode(TokenResponse.self, from: data)
            setTokens(access: tokens.access, refresh: tokens.refresh)
            return try await fetchUserProfile()
        } else if httpResponse.statusCode == 401 {
            throw NetworkError.unauthorized
        } else {
            throw NetworkError.serverError(httpResponse.statusCode)
        }
    }
    
    func register(username: String, email: String, password: String) async throws -> User {
        if useMockMode {
            try await Task.sleep(nanoseconds: 1_000_000_000)
            setTokens(access: "mock_access_token", refresh: "mock_refresh_token")
            let u = User(
                id: UUID().uuidString,
                username: username,
                email: email,
                ecoLevel: 1,
                xp: 0,
                xpRequiredForNextLevel: 1000,
                streakCount: 0,
                carbonFootprintDaily: 24.5,
                carbonFootprintTarget: 20.0,
                carbonReductionWeekly: 0.0,
                avatarName: "person.crop.circle.fill"
            )
            MockData.user = u
            return u
        }
        
        guard let url = URL(string: "\(baseURLString)/register/") else { throw NetworkError.invalidURL }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.allHTTPHeaderFields = getHeaders()
        let body = ["username": username, "email": email, "password": password]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse else { throw NetworkError.noData }
        
        if httpResponse.statusCode == 201 || httpResponse.statusCode == 200 {
            let tokens = try JSONDecoder().decode(TokenResponse.self, from: data)
            setTokens(access: tokens.access, refresh: tokens.refresh)
            return try await fetchUserProfile()
        } else {
            throw NetworkError.serverError(httpResponse.statusCode)
        }
    }
    
    // MARK: - User Profile
    
    func fetchUserProfile() async throws -> User {
        if useMockMode {
            return MockData.user
        }
        
        guard let url = URL(string: "\(baseURLString)/profile/") else { throw NetworkError.invalidURL }
        var request = URLRequest(url: url)
        request.allHTTPHeaderFields = getHeaders()
        
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse else { throw NetworkError.noData }
        
        if httpResponse.statusCode == 200 {
            return try JSONDecoder().decode(User.self, from: data)
        } else if httpResponse.statusCode == 401 {
            throw NetworkError.unauthorized
        } else {
            throw NetworkError.serverError(httpResponse.statusCode)
        }
    }
    
    // MARK: - Habits Tracking
    
    func fetchHabits() async throws -> [Habit] {
        if useMockMode {
            return MockData.habits
        }
        
        guard let url = URL(string: "\(baseURLString)/habits/") else { throw NetworkError.invalidURL }
        var request = URLRequest(url: url)
        request.allHTTPHeaderFields = getHeaders()
        
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse else { throw NetworkError.noData }
        
        if httpResponse.statusCode == 200 {
            return try JSONDecoder().decode([Habit].self, from: data)
        } else {
            throw NetworkError.serverError(httpResponse.statusCode)
        }
    }
    
    func toggleHabitCompletion(habitId: String) async throws -> Habit {
        if useMockMode {
            guard let idx = MockData.habits.firstIndex(where: { $0.id == habitId }) else {
                throw NetworkError.decodingError
            }
            MockData.habits[idx].isCompletedToday.toggle()
            if MockData.habits[idx].isCompletedToday {
                MockData.habits[idx].completedCount += 1
                MockData.user.xp += MockData.habits[idx].xpReward
                MockData.user.carbonReductionWeekly += MockData.habits[idx].carbonSaving
                MockData.user.carbonFootprintDaily = max(0, MockData.user.carbonFootprintDaily - MockData.habits[idx].carbonSaving)
                
                // level up check
                if MockData.user.xp >= MockData.user.xpRequiredForNextLevel {
                    MockData.user.xp -= MockData.user.xpRequiredForNextLevel
                    MockData.user.ecoLevel += 1
                    MockData.user.xpRequiredForNextLevel = Int(Double(MockData.user.xpRequiredForNextLevel) * 1.5)
                }
            } else {
                MockData.habits[idx].completedCount = max(0, MockData.habits[idx].completedCount - 1)
                MockData.user.xp = max(0, MockData.user.xp - MockData.habits[idx].xpReward)
                MockData.user.carbonReductionWeekly = max(0, MockData.user.carbonReductionWeekly - MockData.habits[idx].carbonSaving)
                MockData.user.carbonFootprintDaily += MockData.habits[idx].carbonSaving
            }
            return MockData.habits[idx]
        }
        
        guard let url = URL(string: "\(baseURLString)/habits/\(habitId)/toggle/") else { throw NetworkError.invalidURL }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.allHTTPHeaderFields = getHeaders()
        
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse else { throw NetworkError.noData }
        
        if httpResponse.statusCode == 200 {
            return try JSONDecoder().decode(Habit.self, from: data)
        } else {
            throw NetworkError.serverError(httpResponse.statusCode)
        }
    }
    
    // MARK: - Challenges
    
    func fetchChallenges() async throws -> [Challenge] {
        if useMockMode {
            return MockData.challenges
        }
        
        guard let url = URL(string: "\(baseURLString)/challenges/") else { throw NetworkError.invalidURL }
        var request = URLRequest(url: url)
        request.allHTTPHeaderFields = getHeaders()
        
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse else { throw NetworkError.noData }
        
        if httpResponse.statusCode == 200 {
            return try JSONDecoder().decode([Challenge].self, from: data)
        } else {
            throw NetworkError.serverError(httpResponse.statusCode)
        }
    }
    
    func claimChallengeReward(challengeId: String) async throws -> Challenge {
        if useMockMode {
            guard let idx = MockData.challenges.firstIndex(where: { $0.id == challengeId }) else {
                throw NetworkError.decodingError
            }
            MockData.challenges[idx].isCompleted = true
            MockData.challenges[idx].progress = MockData.challenges[idx].target
            MockData.user.xp += MockData.challenges[idx].xpReward
            
            // level up check
            if MockData.user.xp >= MockData.user.xpRequiredForNextLevel {
                MockData.user.xp -= MockData.user.xpRequiredForNextLevel
                MockData.user.ecoLevel += 1
                MockData.user.xpRequiredForNextLevel = Int(Double(MockData.user.xpRequiredForNextLevel) * 1.5)
            }
            return MockData.challenges[idx]
        }
        
        guard let url = URL(string: "\(baseURLString)/challenges/\(challengeId)/claim/") else { throw NetworkError.invalidURL }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.allHTTPHeaderFields = getHeaders()
        
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse else { throw NetworkError.noData }
        
        if httpResponse.statusCode == 200 {
            return try JSONDecoder().decode(Challenge.self, from: data)
        } else {
            throw NetworkError.serverError(httpResponse.statusCode)
        }
    }
    
    // MARK: - Leaderboard
    
    func fetchLeaderboard() async throws -> [LeaderboardEntry] {
        if useMockMode {
            return MockData.leaderboard
        }
        
        guard let url = URL(string: "\(baseURLString)/leaderboard/") else { throw NetworkError.invalidURL }
        var request = URLRequest(url: url)
        request.allHTTPHeaderFields = getHeaders()
        
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse else { throw NetworkError.noData }
        
        if httpResponse.statusCode == 200 {
            return try JSONDecoder().decode([LeaderboardEntry].self, from: data)
        } else {
            throw NetworkError.serverError(httpResponse.statusCode)
        }
    }
}
