import SwiftUI

struct OnboardingStep {
    let title: String
    let description: String
    let iconName: String
    let color: Color
    let secondaryColor: Color
}

struct OnboardingView: View {
    @State private var currentStepIndex = 0
    private let steps = [
        OnboardingStep(
            title: "Track Daily Habits",
            description: "Log eco-friendly behaviors like cycling, recycling, and plant-based meals to track your daily environmental choices.",
            iconName: "leaf.fill",
            color: .ecoPrimaryGreen,
            secondaryColor: .ecoSecondaryGreen
        ),
        OnboardingStep(
            title: "Reduce Carbon Footprint",
            description: "Visualize your carbon emissions. Compare your achievements with daily target limits and reduce your footprint over time.",
            iconName: "bolt.fill",
            color: .ecoSkyBlue,
            secondaryColor: .ecoPrimaryGreen
        ),
        OnboardingStep(
            title: "Compete & Earn Badges",
            description: "Earn XP for each completed habit. Compete with friends on the leaderboard and unlock achievements for reaching milestones.",
            iconName: "trophy.fill",
            color: .ecoAccentYellow,
            secondaryColor: .ecoPrimaryGreen
        )
    ]
    
    var body: some View {
        ZStack {
            // Adaptive gradient background
            LinearGradient(
                colors: [
                    steps[currentStepIndex].color.opacity(0.12),
                    Color(uiColor: .systemGroupedBackground)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            .animation(.easeInOut(duration: 0.5), value: currentStepIndex)
            
            VStack {
                HStack {
                    Spacer()
                    Button("Skip") {
                        withAnimation(.spring()) {
                            AppState.shared.completeOnboarding()
                        }
                    }
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 20)
                }
                .padding(.top, 10)
                
                // Page Slider
                TabView(selection: $currentStepIndex) {
                    ForEach(0..<steps.count, id: \.self) { index in
                        OnboardingCard(step: steps[index])
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                
                // Indicators & Action buttons
                VStack(spacing: 24) {
                    // Custom Indicators
                    HStack(spacing: 8) {
                        ForEach(0..<steps.count, id: \.self) { index in
                            Capsule()
                                .fill(index == currentStepIndex ? steps[currentStepIndex].color : Color.secondary.opacity(0.3))
                                .frame(width: index == currentStepIndex ? 20 : 8, height: 8)
                                .animation(.spring(response: 0.4, dampingFraction: 0.7), value: currentStepIndex)
                        }
                    }
                    
                    // Proceed Button
                    Button(action: {
                        if currentStepIndex < steps.count - 1 {
                            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                                currentStepIndex += 1
                            }
                        } else {
                            withAnimation(.spring()) {
                                AppState.shared.completeOnboarding()
                            }
                        }
                    }) {
                        Text(currentStepIndex == steps.count - 1 ? "Get Started" : "Continue")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(
                                LinearGradient(
                                    colors: [steps[currentStepIndex].color, steps[currentStepIndex].secondaryColor],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 18))
                            .shadow(color: steps[currentStepIndex].color.opacity(0.3), radius: 8, x: 0, y: 4)
                            .padding(.horizontal, 24)
                    }
                    .buttonStyle(ScaleButtonStyle())
                }
                .padding(.bottom, 24)
            }
        }
    }
}

struct OnboardingCard: View {
    let step: OnboardingStep
    @State private var animateIcon = false
    
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            // Rich Vector Illustration Shapes
            ZStack {
                // Background bubbles
                Circle()
                    .fill(step.color.opacity(0.1))
                    .frame(width: 220, height: 220)
                    .scaleEffect(animateIcon ? 1.05 : 0.95)
                
                Circle()
                    .fill(step.secondaryColor.opacity(0.08))
                    .frame(width: 170, height: 170)
                    .offset(x: -30, y: -20)
                    .scaleEffect(animateIcon ? 0.95 : 1.05)
                
                // Ring
                Circle()
                    .stroke(
                        LinearGradient(colors: [step.color.opacity(0.3), .clear], startPoint: .topLeading, endPoint: .bottomTrailing),
                        lineWidth: 3
                    )
                    .frame(width: 200, height: 200)
                    .rotationEffect(Angle(degrees: animateIcon ? 360 : 0))
                
                // Centered Icon
                Image(systemName: step.iconName)
                    .font(.system(size: 80))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [step.color, step.secondaryColor],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: step.color.opacity(0.4), radius: 10, x: 0, y: 6)
                    .scaleEffect(animateIcon ? 1.08 : 0.95)
            }
            .frame(height: 240)
            .onAppear {
                withAnimation(.easeInOut(duration: 2.5).repeatForever(autoreverses: true)) {
                    animateIcon = true
                }
            }
            .onDisappear {
                animateIcon = false
            }
            
            // Text Block
            VStack(spacing: 12) {
                Text(step.title)
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.ecoText)
                    .multilineTextAlignment(.center)
                
                Text(step.description)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                    .lineSpacing(4)
            }
            
            Spacer()
        }
    }
}

#Preview {
    OnboardingView()
}
