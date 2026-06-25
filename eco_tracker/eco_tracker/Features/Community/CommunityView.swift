import SwiftUI

struct CommunityView: View {
    @State private var viewModel = CommunityViewModel()
    @State private var friendSearch = ""
    
    var body: some View {
        ZStack {
            Color.ecoCream.opacity(0.4).ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Community")
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundStyle(Color.ecoText)
                        Text("Compete and coordinate with friends")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.top, 10)
                .padding(.bottom, 16)
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 24) {
                        // Community Target Card
                        groupGoalCard
                        
                        // Leaderboard Section
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Leaderboard")
                                .font(.system(size: 18, weight: .bold, design: .rounded))
                                .foregroundStyle(Color.ecoText)
                                .padding(.horizontal, 16)
                            
                            if viewModel.isLoading {
                                ProgressView()
                                    .padding()
                            } else {
                                VStack(spacing: 4) {
                                    ForEach(viewModel.leaderboard) { entry in
                                        LeaderboardRow(entry: entry) {
                                            viewModel.sendHighFive(to: entry)
                                        }
                                    }
                                }
                                .padding(.horizontal, 16)
                            }
                        }
                    }
                }
            }
            
            // High Five HUD Notification Banner
            if let user = viewModel.highFiveAlertUser {
                VStack {
                    HStack(spacing: 8) {
                        Image(systemName: "hand.wave.fill")
                            .foregroundStyle(Color.ecoAccentYellow)
                            .font(.system(size: 15))
                        
                        Text("High five sent to \(user)!")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(.white)
                    }
                    .padding(.vertical, 10)
                    .padding(.horizontal, 18)
                    .background(Color.ecoPrimaryGreen)
                    .clipShape(Capsule())
                    .shadow(color: Color.ecoPrimaryGreen.opacity(0.3), radius: 6, x: 0, y: 3)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .padding(.top, 20)
                    
                    Spacer()
                }
                .animation(.spring(response: 0.4, dampingFraction: 0.7), value: viewModel.highFiveAlertUser)
            }
        }
        .task {
            await viewModel.loadCommunityData()
        }
    }
    
    private var groupGoalCard: some View {
        EcoCard(cornerRadius: 24) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(Color.ecoSkyBlue.opacity(0.15))
                            .frame(width: 40, height: 40)
                        
                        Image(systemName: "globe.europe.africa.fill")
                            .foregroundStyle(Color.ecoSkyBlue)
                            .font(.system(size: 20))
                    }
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Global Community Project")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundStyle(Color.ecoText)
                        
                        Text("June Target: Plant 10k Trees")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(.secondary)
                    }
                }
                
                Text("We combine all members' carbon offsets to support sustainable global forestry campaigns.")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.secondary)
                    .lineSpacing(2)
                
                VStack(spacing: 6) {
                    HStack {
                        Text("Total progress")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(.secondary)
                        
                        Spacer()
                        
                        Text("7,820 / 10,000 kg Saved")
                            .font(.system(size: 11, weight: .black))
                            .foregroundStyle(Color.ecoPrimaryGreen)
                    }
                    
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(Color.secondary.opacity(0.12))
                                .frame(height: 10)
                            
                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [Color.ecoSkyBlue, Color.ecoPrimaryGreen],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(width: geo.size.width * 0.78, height: 10)
                        }
                    }
                    .frame(height: 10)
                }
            }
        }
        .padding(.horizontal, 16)
    }
}

#Preview {
    CommunityView()
}
