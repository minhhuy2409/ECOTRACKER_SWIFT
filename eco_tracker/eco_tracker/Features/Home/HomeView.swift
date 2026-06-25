import SwiftUI
import Charts

struct HomeView: View {
    @State private var viewModel = HomeViewModel()
    @Bindable var appState = AppState.shared
    
    var body: some View {
        ZStack {
            Color.ecoCream.opacity(0.4).ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    // Header Area
                    headerSection
                    
                    // Eco Score Card
                    ecoScoreCard
                    
                    // Daily Stats Cards
                    statsSection
                    
                    // Today's Habits Checklist
                    todayHabitsSection
                    
                    // Weekly Saved Carbon Chart
                    weeklyChartSection
                    
                    Spacer().frame(height: 30)
                }
                .padding(.horizontal, 16)
            }
            .refreshable {
                await viewModel.loadDashboardData()
            }
            .task {
                await viewModel.loadDashboardData()
            }
            
            // Level Up Dialog Overlay
            if viewModel.showLevelUpAnimation {
                levelUpOverlay
            }
        }
        .navigationBarHidden(true)
    }
    
    private var headerSection: some View {
        HStack(spacing: 12) {
            if let user = appState.currentUser {
                Image(systemName: user.avatarName)
                    .font(.system(size: 26))
                    .foregroundStyle(Color.ecoPrimaryGreen)
                    .frame(width: 48, height: 48)
                    .background(Circle().fill(Color.ecoPrimaryGreen.opacity(0.12)))
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Hello, \(user.username)!")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundStyle(Color.ecoText)
                    
                    HStack(spacing: 4) {
                        Text("Eco Level \(user.ecoLevel)")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Color.ecoPrimaryGreen)
                            .clipShape(Capsule())
                        
                        Text("\(user.xp)/\(user.xpRequiredForNextLevel) XP")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(.secondary)
                    }
                }
            } else {
                ProgressView()
            }
            
            Spacer()
            
            // Streak indicator
            if let user = appState.currentUser {
                HStack(spacing: 4) {
                    Image(systemName: "flame.fill")
                        .foregroundStyle(Color.ecoAccentYellow)
                        .font(.system(size: 16))
                    
                    Text("\(user.streakCount) days")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundStyle(Color.ecoText)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(.ultraThinMaterial)
                .clipShape(Capsule())
            }
        }
        .padding(.vertical, 10)
    }
    
    private var ecoScoreCard: some View {
        EcoCard(cornerRadius: 24) {
            HStack(spacing: 20) {
                ProgressRing(progress: viewModel.ecoScore, size: 90, strokeWidth: 12)
                
                VStack(alignment: .leading, spacing: 6) {
                    Text("Eco Score")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(.secondary)
                    
                    Text("\(Int(viewModel.ecoScore * 100))%")
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundStyle(Color.ecoPrimaryGreen)
                    
                    if let user = appState.currentUser {
                        Text(viewModel.ecoScore >= 0.7 ? "Excellent daily conservation!" : "Good, keep trying to reduce footprint.")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer()
            }
            .padding(.vertical, 4)
        }
    }
    
    private var statsSection: some View {
        HStack(spacing: 12) {
            if let user = appState.currentUser {
                StatisticCard(
                    title: "Daily Carbon",
                    value: "\(user.carbonFootprintDaily.formatted(.number.precision(.fractionLength(1)))) kg",
                    subtitle: "Limit target: \(user.carbonFootprintTarget.formatted(.number.precision(.fractionLength(0)))) kg",
                    trend: user.carbonFootprintDaily <= user.carbonFootprintTarget ? "down" : "up",
                    trendText: user.carbonFootprintDaily <= user.carbonFootprintTarget ? "Under limit" : "Over limit"
                )
                
                StatisticCard(
                    title: "Saved CO2",
                    value: "\(user.carbonReductionWeekly.formatted(.number.precision(.fractionLength(1)))) kg",
                    subtitle: "Accrued this week",
                    trend: "down",
                    trendText: "Saving earth"
                )
            }
        }
    }
    
    private var todayHabitsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Today's Habits")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.ecoText)
                
                Spacer()
                
                Button(action: {
                    withAnimation {
                        appState.selectedTab = 1 // navigate to Habits tab
                    }
                }) {
                    Text("See All")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(Color.ecoPrimaryGreen)
                }
            }
            
            if viewModel.isLoading {
                HStack {
                    Spacer()
                    ProgressView()
                    Spacer()
                }
                .frame(height: 100)
            } else {
                VStack(spacing: 10) {
                    ForEach(viewModel.todayHabits) { habit in
                        HabitTile(habit: habit) {
                            Task {
                                await viewModel.toggleHabit(habit)
                            }
                        }
                    }
                }
            }
        }
    }
    
    private var weeklyChartSection: some View {
        EcoCard(cornerRadius: 24) {
            VStack(alignment: .leading, spacing: 14) {
                Text("Weekly Carbon Savings")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(Color.ecoText)
                
                Chart {
                    ForEach(viewModel.carbonHistory) { record in
                        let weekday = record.date.formatted(.dateTime.weekday(.abbreviated))
                        BarMark(
                            x: .value("Day", weekday),
                            y: .value("Saved (kg)", record.carbonSaved)
                        )
                        .foregroundStyle(Color.ecoPrimaryGreen.gradient)
                        .cornerRadius(6)
                    }
                }
                .frame(height: 160)
                
                HStack {
                    Image(systemName: "info.circle.fill")
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                    
                    Text("Reflects greenhouse gas equivalents saved today.")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
    
    private var levelUpOverlay: some View {
        ZStack {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                Text("🎉 LEVEL UP! 🎉")
                    .font(.system(size: 26, weight: .black, design: .rounded))
                    .foregroundStyle(Color.ecoAccentYellow)
                
                ZStack {
                    Circle()
                        .fill(Color.ecoPrimaryGreen.opacity(0.15))
                        .frame(width: 110, height: 110)
                    
                    Image(systemName: "sparkles")
                        .font(.system(size: 60))
                        .foregroundStyle(Color.ecoAccentYellow)
                }
                
                VStack(spacing: 8) {
                    Text("Congratulations!")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(.primary)
                    
                    if let user = appState.currentUser {
                        Text("You reached Eco Level \(user.ecoLevel)!")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(.secondary)
                    }
                }
                
                Button(action: {
                    withAnimation {
                        viewModel.showLevelUpAnimation = false
                    }
                }) {
                    Text("Keep Going")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                        .background(Color.ecoPrimaryGreen)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                        .padding(.horizontal, 24)
                }
                .buttonStyle(ScaleButtonStyle())
            }
            .padding(.vertical, 30)
            .frame(width: 300)
            .glassmorphic(cornerRadius: 26)
        }
    }
}

#Preview {
    HomeView()
}
