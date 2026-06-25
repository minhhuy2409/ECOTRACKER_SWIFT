import SwiftUI
import UIKit

struct LeaderboardRow: View {
    var entry: LeaderboardEntry
    var onHighFive: () -> Void
    
    private var rankBadge: some View {
        ZStack {
            switch entry.rank {
            case 1:
                Circle().fill(Color.ecoAccentYellow)
                    .frame(width: 26, height: 26)
                Text("🥇").font(.system(size: 13))
            case 2:
                Circle().fill(Color(hex: "E6E6E6"))
                    .frame(width: 26, height: 26)
                Text("🥈").font(.system(size: 13))
            case 3:
                Circle().fill(Color(hex: "E0A96D"))
                    .frame(width: 26, height: 26)
                Text("🥉").font(.system(size: 13))
            default:
                Text("\(entry.rank)")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.secondary)
                    .frame(width: 26)
            }
        }
    }
    
    var body: some View {
        HStack(spacing: 12) {
            rankBadge
            
            // Avatar Circle
            Image(systemName: entry.avatarName)
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(entry.isCurrentUser ? Color.ecoPrimaryGreen : Color.secondary)
                .frame(width: 36, height: 36)
                .background(Circle().fill(Color.secondary.opacity(0.12)))
            
            // User stats info
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(entry.username)
                        .font(.system(size: 14, weight: entry.isCurrentUser ? .bold : .semibold))
                        .foregroundStyle(entry.isCurrentUser ? Color.ecoPrimaryGreen : .primary)
                    
                    if entry.isCurrentUser {
                        Text("(You)")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.ecoPrimaryGreen.opacity(0.12))
                            .clipShape(Capsule())
                    }
                }
                
                HStack(spacing: 4) {
                    Image(systemName: "flame.fill")
                        .foregroundStyle(Color.ecoAccentYellow)
                        .font(.system(size: 10))
                    
                    Text("\(entry.streakCount) day streak")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(.secondary)
                }
            }
            
            Spacer()
            
            // XP Indicator
            Text("\(entry.xp) XP")
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(.primary)
            
            // Send High Five Option
            if !entry.isCurrentUser {
                Button(action: {
                    let impact = UIImpactFeedbackGenerator(style: .light)
                    impact.impactOccurred()
                    onHighFive()
                }) {
                    Image(systemName: "hand.wave.fill")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Color.ecoPrimaryGreen)
                        .frame(width: 28, height: 28)
                        .background(Circle().fill(Color.ecoPrimaryGreen.opacity(0.12)))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 12)
        .background(entry.isCurrentUser ? Color.ecoPrimaryGreen.opacity(0.06) : Color.clear)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(entry.isCurrentUser ? Color.ecoPrimaryGreen.opacity(0.15) : Color.clear, lineWidth: 1.5)
        )
    }
}

#Preview {
    VStack {
        LeaderboardRow(
            entry: LeaderboardEntry(id: "1", rank: 1, username: "Sarah Thorne", xp: 4500, streakCount: 12, avatarName: "person.crop.circle.fill", isCurrentUser: false),
            onHighFive: {}
        )
        LeaderboardRow(
            entry: LeaderboardEntry(id: "2", rank: 3, username: "Alex Green (currentUser)", xp: 3250, streakCount: 5, avatarName: "person.crop.circle.fill", isCurrentUser: true),
            onHighFive: {}
        )
    }
    .padding()
}
