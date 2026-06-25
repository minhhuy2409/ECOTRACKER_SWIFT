import SwiftUI
import UIKit

struct ChallengeCard: View {
    var challenge: Challenge
    var onClaim: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                // Mission Badge
                ZStack {
                    Circle()
                        .fill(challenge.isCompleted ? Color.ecoAccentYellow.opacity(0.15) : Color.ecoPrimaryGreen.opacity(0.12))
                        .frame(width: 44, height: 44)
                    
                    Image(systemName: challenge.badgeName)
                        .foregroundStyle(challenge.isCompleted ? Color.ecoAccentYellow : Color.ecoPrimaryGreen)
                        .font(.system(size: 18, weight: .semibold))
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(challenge.title)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(.primary)
                    
                    Text(challenge.description)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
                
                Spacer()
                
                // Reward Labels
                VStack(alignment: .trailing, spacing: 2) {
                    Text("+\(challenge.xpReward) XP")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(Color.ecoPrimaryGreen)
                    
                    Text("-\(challenge.carbonSaving.formatted(.number.precision(.fractionLength(0)))) kg CO2")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(.secondary)
                }
            }
            
            // Progress tracker
            VStack(spacing: 6) {
                HStack {
                    Text("Progress")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("\(Int(challenge.progress))/\(Int(challenge.target))")
                        .font(.system(size: 11, weight: .bold))
                }
                
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color.secondary.opacity(0.15))
                            .frame(height: 8)
                        
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [Color.ecoPrimaryGreen, Color.ecoSecondaryGreen],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: geo.size.width * CGFloat(min(challenge.progress / max(challenge.target, 1.0), 1.0)), height: 8)
                    }
                }
                .frame(height: 8)
            }
            
            // Action Button
            if challenge.progress >= challenge.target && !challenge.isCompleted {
                Button(action: {
                    let impact = UIImpactFeedbackGenerator(style: .medium)
                    impact.impactOccurred()
                    onClaim()
                }) {
                    Text("Claim Reward")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(
                            LinearGradient(colors: [Color.ecoPrimaryGreen, Color.ecoSecondaryGreen], startPoint: .leading, endPoint: .trailing)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .buttonStyle(.plain)
                .transition(.opacity.combined(with: .scale))
                .padding(.top, 4)
            } else if challenge.isCompleted {
                HStack {
                    Spacer()
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(Color.ecoPrimaryGreen)
                    Text("Completed")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Color.ecoPrimaryGreen)
                    Spacer()
                }
                .padding(.vertical, 8)
                .background(Color.ecoPrimaryGreen.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .padding(.top, 4)
            }
        }
        .padding(16)
        .glassmorphic(cornerRadius: 22)
    }
}

#Preview {
    ChallengeCard(
        challenge: Challenge(id: "1", title: "Transit Master", description: "Take public transit 5 times this week.", xpReward: 150, carbonSaving: 12.4, badgeName: "bus", progress: 5, target: 5, isCompleted: false, type: .daily),
        onClaim: {}
    )
    .padding()
}
