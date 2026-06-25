import SwiftUI

struct ChallengesView: View {
    @State private var viewModel = ChallengeViewModel()
    
    var body: some View {
        ZStack {
            Color.ecoCream.opacity(0.4).ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    // Header
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Challenges")
                                .font(.system(size: 28, weight: .bold, design: .rounded))
                                .foregroundStyle(Color.ecoText)
                            Text("Complete milestones and unlock rewards")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                    }
                    .padding(.horizontal, 16)
                    
                    // Daily Missions Section
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Daily Missions")
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundStyle(Color.ecoText)
                            .padding(.horizontal, 16)
                        
                        if viewModel.isLoading {
                            ProgressView().frame(maxWidth: .infinity).padding()
                        } else {
                            VStack(spacing: 12) {
                                ForEach(viewModel.dailyMissions) { chal in
                                    ChallengeCard(challenge: chal) {
                                        Task {
                                            await viewModel.claimChallenge(chal)
                                        }
                                    }
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                    }
                    
                    // Group Challenges
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Group Projects")
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundStyle(Color.ecoText)
                            .padding(.horizontal, 16)
                        
                        VStack(spacing: 12) {
                            ForEach(viewModel.groupChallenges) { chal in
                                ChallengeCard(challenge: chal) {
                                    Task {
                                        await viewModel.claimChallenge(chal)
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                    
                    // Badges Grid
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Unlocked Badges")
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundStyle(Color.ecoText)
                            .padding(.horizontal, 16)
                        
                        let cols = [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())]
                        
                        LazyVGrid(columns: cols, spacing: 20) {
                            ForEach(viewModel.achievements) { chal in
                                AchievementBadge(
                                    title: chal.title,
                                    description: chal.description,
                                    iconName: chal.badgeName,
                                    isUnlocked: chal.isCompleted
                                )
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                    
                    Spacer().frame(height: 30)
                }
                .padding(.top, 10)
            }
            .task {
                await viewModel.loadChallenges()
            }
            
            // Claim Success Overlay Dialogue
            if viewModel.showBadgeClaimOverlay, let chal = viewModel.claimedChallenge {
                successClaimOverlay(for: chal)
            }
        }
    }
    
    private func successClaimOverlay(for chal: Challenge) -> some View {
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
                Text("🏆 REWARD CLAIMED!")
                    .font(.system(size: 20, weight: .black, design: .rounded))
                    .foregroundStyle(Color.ecoAccentYellow)
                
                ZStack {
                    Circle()
                        .fill(Color.ecoAccentYellow.opacity(0.15))
                        .frame(width: 100, height: 100)
                    
                    Image(systemName: chal.badgeName)
                        .font(.system(size: 46))
                        .foregroundStyle(Color.ecoAccentYellow)
                }
                .scaleEffect(1.1)
                
                VStack(spacing: 6) {
                    Text(chal.title)
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(.primary)
                    
                    Text("You've unlocked this badge and gained +\(chal.xpReward) XP!")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 16)
                }
                
                Button(action: {
                    withAnimation(.spring()) {
                        viewModel.showBadgeClaimOverlay = false
                        viewModel.claimedChallenge = nil
                    }
                }) {
                    Text("Awesome")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(Color.ecoPrimaryGreen)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .padding(.horizontal, 24)
                }
                .buttonStyle(ScaleButtonStyle())
            }
            .padding(.vertical, 24)
            .frame(width: 280)
            .glassmorphic(cornerRadius: 24)
        }
    }
}

#Preview {
    ChallengesView()
}
