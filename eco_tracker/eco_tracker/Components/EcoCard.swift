import SwiftUI

struct EcoCard<Content: View>: View {
    var cornerRadius: CGFloat = 22
    var padding: CGFloat = 16
    @ViewBuilder var content: () -> Content
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            content()
        }
        .padding(padding)
        .glassmorphic(cornerRadius: cornerRadius)
    }
}

#Preview {
    EcoCard {
        VStack(alignment: .leading, spacing: 8) {
            Text("Eco Score Card")
                .font(.headline)
            Text("Great job saving 5.2kg CO2 today.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }
    .padding()
    .background(Color.ecoPrimaryGreen.opacity(0.1))
}
