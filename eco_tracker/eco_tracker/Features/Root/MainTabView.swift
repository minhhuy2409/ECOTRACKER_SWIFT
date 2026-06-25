import SwiftUI

struct MainTabView: View {
    @Bindable var appState = AppState.shared
    
    var body: some View {
        TabView(selection: $appState.selectedTab) {
            NavigationStack {
                HomeView()
            }
            .tabItem {
                Label("Home", systemImage: "house.fill")
            }
            .tag(0)
            
            NavigationStack {
                HabitsView()
            }
            .tabItem {
                Label("Habits", systemImage: "checkmark.circle.fill")
            }
            .tag(1)
            
            NavigationStack {
                ChallengesView()
            }
            .tabItem {
                Label("Challenges", systemImage: "trophy.fill")
            }
            .tag(2)
            
            NavigationStack {
                CommunityView()
            }
            .tabItem {
                Label("Community", systemImage: "person.2.fill")
            }
            .tag(3)
            
            NavigationStack {
                ProfileView()
            }
            .tabItem {
                Label("Profile", systemImage: "person.crop.circle.fill")
            }
            .tag(4)
        }
        .tint(.ecoPrimaryGreen)
    }
}

#Preview {
    MainTabView()
}
