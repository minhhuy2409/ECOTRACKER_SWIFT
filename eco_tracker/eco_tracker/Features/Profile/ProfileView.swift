import SwiftUI
import Charts

struct ProfileView: View {
    @State private var viewModel = ProfileViewModel()
    @Bindable var appState = AppState.shared
    @State private var historyLogs = MockData.carbonHistory
    
    var body: some View {
        ZStack {
            Color.ecoCream.opacity(0.4).ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    // Header
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Profile")
                                .font(.system(size: 28, weight: .bold, design: .rounded))
                                .foregroundStyle(Color.ecoText)
                            Text("Your personal stats and settings")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        
                        Button(action: {
                            withAnimation {
                                viewModel.isEditingProfile.toggle()
                            }
                        }) {
                            Image(systemName: "pencil.circle.fill")
                                .font(.system(size: 26))
                                .foregroundStyle(Color.ecoPrimaryGreen)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 10)
                    
                    // User Details card
                    userHeaderCard
                    
                    // Editing Controls
                    if viewModel.isEditingProfile {
                        editDetailsCard
                    }
                    
                    // Carbon Trend Chart
                    carbonTrendCard
                    
                    // Settings Actions
                    VStack(spacing: 12) {
                        Button(action: {
                            viewModel.logout()
                        }) {
                            HStack {
                                Image(systemName: "rectangle.portrait.and.arrow.forward")
                                Text("Log Out")
                                Spacer()
                            }
                            .font(.system(size: 15, weight: .bold))
                            .foregroundStyle(.red)
                            .padding()
                            .glassmorphic(cornerRadius: 16)
                        }
                        .buttonStyle(ScaleButtonStyle())
                    }
                    .padding(.horizontal, 16)
                    
                    Spacer().frame(height: 30)
                }
            }
        }
    }
    
    private var userHeaderCard: some View {
        EcoCard(cornerRadius: 24) {
            if let user = appState.currentUser {
                HStack(spacing: 16) {
                    ZStack {
                        Circle()
                            .fill(Color.ecoPrimaryGreen.opacity(0.12))
                            .frame(width: 68, height: 68)
                        
                        Image(systemName: user.avatarName)
                            .font(.system(size: 34))
                            .foregroundStyle(Color.ecoPrimaryGreen)
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(user.username)
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundStyle(Color.ecoText)
                        
                        Text(user.email)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(.secondary)
                        
                        HStack(spacing: 6) {
                            Text("Level \(user.ecoLevel)")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(Color.ecoPrimaryGreen)
                                .clipShape(Capsule())
                            
                            Text("\(user.xp)/\(user.xpRequiredForNextLevel) XP")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(.secondary)
                        }
                        .padding(.top, 2)
                    }
                    Spacer()
                }
            }
        }
        .padding(.horizontal, 16)
    }
    
    private var editDetailsCard: some View {
        EcoCard(cornerRadius: 22) {
            VStack(alignment: .leading, spacing: 14) {
                Text("Edit Profile Details")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(Color.ecoText)
                
                TextField("Username", text: $viewModel.editedUsername)
                    .padding(10)
                    .background(Color.secondary.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                
                Text("Select Avatar Icon")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(.secondary)
                
                HStack(spacing: 12) {
                    ForEach(viewModel.avatarOptions, id: \.self) { av in
                        Button(action: {
                            viewModel.selectedAvatarName = av
                        }) {
                            ZStack {
                                Circle()
                                    .fill(viewModel.selectedAvatarName == av ? Color.ecoPrimaryGreen.opacity(0.15) : Color.secondary.opacity(0.08))
                                    .frame(width: 40, height: 40)
                                    .overlay(
                                        Circle()
                                            .stroke(viewModel.selectedAvatarName == av ? Color.ecoPrimaryGreen : Color.clear, lineWidth: 2)
                                    )
                                
                                Image(systemName: av)
                                    .font(.system(size: 18))
                                    .foregroundStyle(viewModel.selectedAvatarName == av ? Color.ecoPrimaryGreen : .secondary)
                            }
                        }
                    }
                }
                
                Button(action: {
                    Task {
                        await viewModel.saveProfile()
                    }
                }) {
                    if viewModel.isLoading {
                        ProgressView()
                    } else {
                        Text("Save Details")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(Color.ecoPrimaryGreen)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                }
                .buttonStyle(ScaleButtonStyle())
                .padding(.top, 4)
            }
        }
        .transition(.slide.combined(with: .opacity))
        .padding(.horizontal, 16)
    }
    
    private var carbonTrendCard: some View {
        EcoCard(cornerRadius: 24) {
            VStack(alignment: .leading, spacing: 14) {
                Text("Carbon Reductions Trend")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(Color.ecoText)
                
                Chart {
                    ForEach(historyLogs) { record in
                        let weekday = record.date.formatted(.dateTime.weekday(.abbreviated))
                        LineMark(
                            x: .value("Date", weekday),
                            y: .value("Saved (kg)", record.carbonSaved)
                        )
                        .foregroundStyle(Color.ecoPrimaryGreen.gradient)
                        .symbol(Circle().strokeBorder(lineWidth: 2))
                        
                        AreaMark(
                            x: .value("Date", weekday),
                            y: .value("Saved (kg)", record.carbonSaved)
                        )
                        .foregroundStyle(Color.ecoPrimaryGreen.opacity(0.12).gradient)
                    }
                }
                .frame(height: 180)
                
                HStack {
                    Image(systemName: "checkmark.shield.fill")
                        .foregroundStyle(Color.ecoPrimaryGreen)
                    Text("Saving an average of 4.5kg CO2 daily.")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.horizontal, 16)
    }
}

#Preview {
    ProfileView()
}
