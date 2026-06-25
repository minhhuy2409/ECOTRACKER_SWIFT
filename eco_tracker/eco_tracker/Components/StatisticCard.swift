import SwiftUI

struct StatisticCard: View {
    var title: String
    var value: String
    var subtitle: String
    var trend: String // "down", "up", "none"
    var trendText: String
    var themeColor: Color = .ecoPrimaryGreen
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title.uppercased())
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(.secondary)
                .tracking(1.2)
            
            Text(value)
                .font(.system(size: 24, weight: .bold, design: .rounded))
                .foregroundStyle(.primary)
            
            HStack(spacing: 4) {
                if trend == "down" {
                    Image(systemName: "arrow.down.forward.circle.fill")
                        .foregroundStyle(Color.ecoPrimaryGreen)
                } else if trend == "up" {
                    Image(systemName: "arrow.up.forward.circle.fill")
                        .foregroundStyle(.red.opacity(0.8))
                }
                
                Text(trendText)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(trend == "down" ? Color.ecoPrimaryGreen : (trend == "up" ? .red.opacity(0.8) : .secondary))
                
                Spacer()
            }
            
            Text(subtitle)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.secondary)
                .padding(.top, 2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .glassmorphic(cornerRadius: 20)
    }
}

#Preview {
    HStack {
        StatisticCard(
            title: "Daily Carbon",
            value: "14.2 kg",
            subtitle: "Daily limit is 20.0 kg",
            trend: "down",
            trendText: "12% reduction"
        )
        StatisticCard(
            title: "Saved CO2",
            value: "34.5 kg",
            subtitle: "Cumulative this week",
            trend: "none",
            trendText: "On target"
        )
    }
    .padding()
}
