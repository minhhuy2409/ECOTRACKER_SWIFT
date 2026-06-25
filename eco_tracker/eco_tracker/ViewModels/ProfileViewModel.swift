import SwiftUI
import Observation

@Observable
@MainActor
class ProfileViewModel {
    var isLoading: Bool = false
    var isEditingProfile: Bool = false
    var editedUsername: String = ""
    var selectedAvatarName: String = "person.crop.circle.fill"
    
    let avatarOptions = [
        "person.crop.circle.fill",
        "leaf.fill",
        "tree.fill",
        "globe.americas.fill",
        "bolt.heart.fill",
        "drop.fill"
    ]
    
    init() {
        if let user = AppState.shared.currentUser {
            self.editedUsername = user.username
            self.selectedAvatarName = user.avatarName
        }
    }
    
    func saveProfile() async {
        isLoading = true
        // Mock update latency
        try? await Task.sleep(nanoseconds: 500_000_000)
        
        if var user = AppState.shared.currentUser {
            user.username = editedUsername
            user.avatarName = selectedAvatarName
            AppState.shared.currentUser = user
            MockData.user = user
        }
        
        isEditingProfile = false
        isLoading = false
    }
    
    func logout() {
        AppState.shared.logout()
    }
}
