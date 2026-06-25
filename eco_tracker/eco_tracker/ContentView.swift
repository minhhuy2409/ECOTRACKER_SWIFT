import SwiftUI

struct ContentView: View {
    @Bindable var appState = AppState.shared
    
    var body: some View {
        Group {
            if !appState.isOnboardingCompleted {
                OnboardingView()
                    .transition(.asymmetric(insertion: .move(edge: .trailing), removal: .move(edge: .leading)))
            } else if !appState.isAuthenticated {
                LoginView()
                    .transition(.asymmetric(insertion: .move(edge: .trailing), removal: .move(edge: .leading)))
            } else {
                MainTabView()
                    .transition(.opacity)
            }
        }
        .animation(.spring(response: 0.5, dampingFraction: 0.8), value: appState.isOnboardingCompleted)
        .animation(.spring(response: 0.5, dampingFraction: 0.8), value: appState.isAuthenticated)
    }
}

#Preview {
    ContentView()
}
