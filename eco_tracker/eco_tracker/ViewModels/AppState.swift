import SwiftUI
import Observation

@Observable
@MainActor
class AppState {
    static let shared = AppState()
    
    var currentUser: User? = nil
    var isOnboardingCompleted: Bool = false
    var isAuthenticated: Bool = false
    var selectedTab: Int = 0
    var isLoading: Bool = false
    var errorMessage: String? = nil
    
    private init() {
        // Load onboarding and auth status
        self.isOnboardingCompleted = UserDefaults.standard.bool(forKey: "onboarding_completed")
        self.isAuthenticated = UserDefaults.standard.bool(forKey: "is_authenticated")
        
        if isAuthenticated {
            Task {
                await fetchUserInitialData()
            }
        }
    }
    
    func completeOnboarding() {
        isOnboardingCompleted = true
        UserDefaults.standard.set(true, forKey: "onboarding_completed")
    }
    
    func login(email: String, username: String) async -> Bool {
        isLoading = true
        errorMessage = nil
        do {
            let user = try await APIService.shared.login(email: email, username: username, password: "password")
            self.currentUser = user
            self.isAuthenticated = true
            UserDefaults.standard.set(true, forKey: "is_authenticated")
            isLoading = false
            return true
        } catch {
            self.errorMessage = error.localizedDescription
            isLoading = false
            return false
        }
    }
    
    func register(username: String, email: String) async -> Bool {
        isLoading = true
        errorMessage = nil
        do {
            let user = try await APIService.shared.register(username: username, email: email, password: "password")
            self.currentUser = user
            self.isAuthenticated = true
            UserDefaults.standard.set(true, forKey: "is_authenticated")
            isLoading = false
            return true
        } catch {
            self.errorMessage = error.localizedDescription
            isLoading = false
            return false
        }
    }
    
    func logout() {
        Task {
            await APIService.shared.clearTokens()
        }
        self.currentUser = nil
        self.isAuthenticated = false
        UserDefaults.standard.set(false, forKey: "is_authenticated")
        self.selectedTab = 0
    }
    
    func fetchUserInitialData() async {
        do {
            let user = try await APIService.shared.fetchUserProfile()
            self.currentUser = user
        } catch {
            // gracefully fallback to mock if API unreachable
            self.currentUser = MockData.user
        }
    }
    
    func refreshUserData() async {
        do {
            let user = try await APIService.shared.fetchUserProfile()
            self.currentUser = user
        } catch {
            // Keep current user, ignore error
        }
    }
}
