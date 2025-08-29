import SwiftUI

struct DebugInfoView: View {
    @ObservedObject var debugManager: DebugManager
    @State private var isExpanded = false
    
    var body: some View {
        VStack(spacing: 8) {
            if isExpanded {
                VStack(alignment: .leading, spacing: 6) {
                    DebugInfoRow(title: "Debug", value: debugManager.isDebugModeEnabled ? "ON" : "OFF")
                    DebugInfoRow(title: "Logs", value: "\(debugManager.debugLogs.count)")
                    DebugInfoRow(title: "Memory", value: debugManager.getMemoryUsage())
                    DebugInfoRow(title: "Battery", value: debugManager.getBatteryLevel())
                }
                .padding(8)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(.ultraThinMaterial)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(.orange.opacity(0.3), lineWidth: 1)
                        )
                )
                .transition(.scale.combined(with: .opacity))
            }
            
            Button(action: {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    isExpanded.toggle()
                }
            }) {
                Image(systemName: "ladybug.fill")
                    .font(.caption)
                    .foregroundColor(.white)
                    .frame(width: 24, height: 24)
                    .background(
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [.orange, .red],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    )
            }
        }
        .padding(.trailing, 8)
        .padding(.bottom, 8)
    }
}

struct DebugInfoRow: View {
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Text(title)
                .font(.caption2)
                .foregroundColor(.secondary)
            
            Spacer()
            
            Text(value)
                .font(.caption2)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
        }
        .frame(width: 80)
    }
}

#Preview {
    DebugInfoView(debugManager: DebugManager.shared)
}
