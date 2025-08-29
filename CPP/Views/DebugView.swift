import SwiftUI
import Combine

struct DebugView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var debugManager = DebugManager.shared
    @ObservedObject var notificationService: NotificationService
    @ObservedObject var aiService: AIService
    @ObservedObject var trafficRuleService: TrafficRuleService
    @ObservedObject var onboardingManager: OnboardingManager
    
    @State private var showDebugMenu = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Debug Header
                    VStack(spacing: 16) {
                        Image(systemName: "ladybug.fill")
                            .font(.system(size: 50))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.orange, .red],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                        
                        Text("Debug Panel")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                        
                        Text("Development and testing tools")
                            .font(.body)
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 20)
                    
                    // Quick Actions
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Quick Actions")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                        
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
                            DebugActionButton(
                                title: "Clear Logs",
                                icon: "trash.fill",
                                color: .red
                            ) {
                                clearLogs()
                            }
                            
                            DebugActionButton(
                                title: "Test Notification",
                                icon: "bell.fill",
                                color: .blue
                            ) {
                                testNotification()
                            }
                            
                            DebugActionButton(
                                title: "Reset Onboarding",
                                icon: "arrow.clockwise",
                                color: .green
                            ) {
                                resetOnboarding()
                            }
                            
                            DebugActionButton(
                                title: "Export Logs",
                                icon: "square.and.arrow.up",
                                color: .purple
                            ) {
                                exportLogs()
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    // Service Status
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Service Status")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                        
                        VStack(spacing: 12) {
                            ServiceStatusRow(
                                serviceName: "Notifications",
                                status: notificationService.isAuthorized ? "Authorized" : "Not Authorized",
                                isActive: notificationService.isAuthorized,
                                icon: "bell.fill"
                            )
                            
                            ServiceStatusRow(
                                serviceName: "AI Service",
                                status: aiService.isAvailable ? "Available" : "Unavailable",
                                isActive: aiService.isAvailable,
                                icon: "brain.head.profile"
                            )
                            
                            ServiceStatusRow(
                                serviceName: "Traffic Rules",
                                status: "\(trafficRuleService.trafficRulesCount) rules loaded",
                                isActive: trafficRuleService.trafficRulesCount > 0,
                                icon: "car.fill"
                            )
                            
                            ServiceStatusRow(
                                serviceName: "Onboarding",
                                status: onboardingManager.hasSeenOnboarding ? "Completed" : "Not Completed",
                                isActive: onboardingManager.hasSeenOnboarding,
                                icon: "checkmark.circle.fill"
                            )
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    // Debug Logs
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Text("Debug Logs")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.primary)
                            
                            Spacer()
                            
                            Toggle("", isOn: $debugManager.isLoggingEnabled)
                                .labelsHidden()
                        }
                        
                        if debugManager.isLoggingEnabled {
                            ScrollView {
                                LazyVStack(spacing: 8) {
                                    ForEach(debugManager.debugLogs.reversed(), id: \.id) { log in
                                        DebugLogRow(log: log)
                                    }
                                }
                            }
                            .frame(maxHeight: 200)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(.ultraThinMaterial)
                            )
                        } else {
                            Text("Logging disabled")
                                .foregroundColor(.secondary)
                                .italic()
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    // Performance Metrics
                    if debugManager.showPerformanceMetrics {
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Performance Metrics")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.primary)
                            
                            PerformanceMetricsView()
                        }
                        .padding(.horizontal, 20)
                    }
                    
                    // Network Debug
                    if debugManager.showNetworkDebug {
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Network Debug")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.primary)
                            
                            NetworkDebugView(aiService: aiService)
                        }
                        .padding(.horizontal, 20)
                    }
                    
                    // Storage Debug
                    if debugManager.showStorageDebug {
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Storage Debug")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.primary)
                            
                            StorageDebugView()
                        }
                        .padding(.horizontal, 20)
                    }
                    
                    // Debug Options
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Debug Options")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                        
                                                VStack(spacing: 12) {
                            DebugToggleRow(
                                title: "Performance Metrics",
                                isOn: $debugManager.showPerformanceMetrics,
                                icon: "speedometer"
                            )
                            
                            DebugToggleRow(
                                title: "Network Debug",
                                isOn: $debugManager.showNetworkDebug,
                                icon: "network"
                            )
                            
                            DebugToggleRow(
                                title: "Storage Debug",
                                isOn: $debugManager.showStorageDebug,
                                icon: "externaldrive.fill"
                                )
                        }
                    }
                    .padding(.horizontal, 20)
                }
                .padding(.bottom, 30)
            }
            .background(
                LinearGradient(
                    colors: [
                        Color(.systemBackground),
                        Color.orange.opacity(0.1),
                        Color.red.opacity(0.05),
                        Color(.systemBackground)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .navigationTitle("Debug")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Close") {
                        dismiss()
                    }
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.orange, .red],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                }
            }
        }
        .onAppear {
            setupDebugLogging()
        }
    }
    
    // MARK: - Debug Functions
    
    private func setupDebugLogging() {
        debugManager.addDebugLog("Debug view opened", level: .info, service: "DebugView")
        debugManager.addDebugLog("App version: \(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "Unknown")", level: .info, service: "DebugView")
        debugManager.addDebugLog("iOS version: \(UIDevice.current.systemVersion)", level: .info, service: "DebugView")
    }
    
    private func clearLogs() {
        debugManager.clearLogs()
    }
    
    private func testNotification() {
        debugManager.testNotification(notificationService: notificationService)
    }
    
    private func resetOnboarding() {
        debugManager.resetOnboarding(onboardingManager: onboardingManager)
    }
    
    private func exportLogs() {
        let logs = debugManager.exportLogs()
        debugManager.addDebugLog("Logs exported", level: .success, service: "DebugView")
        // You can implement sharing here
        print(logs)
    }
}

// MARK: - Supporting Views

struct DebugActionButton: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: {
            HapticManager.shared.buttonTapMedium()
            action()
        }) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)
                
                Text(title)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(color.opacity(0.3), lineWidth: 1)
                    )
            )
        }
    }
}

struct ServiceStatusRow: View {
    let serviceName: String
    let status: String
    let isActive: Bool
    let icon: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(isActive ? .green : .red)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(serviceName)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                
                Text(status)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Image(systemName: isActive ? "checkmark.circle.fill" : "xmark.circle.fill")
                .foregroundColor(isActive ? .green : .red)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.ultraThinMaterial)
        )
    }
}

struct DebugLogRow: View {
    let log: DebugLog
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: log.level.iconName)
                .font(.caption)
                .foregroundColor(log.level.color)
                .frame(width: 16)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(log.message)
                    .font(.caption)
                    .foregroundColor(.primary)
                
                HStack {
                    Text(log.service)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    
                    Text(log.timestamp, style: .time)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(log.level.backgroundColor)
        )
    }
}

struct DebugToggleRow: View {
    let title: String
    @Binding var isOn: Bool
    let icon: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.orange)
                .frame(width: 24)
            
            Text(title)
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
            
            Spacer()
            
            Toggle("", isOn: $isOn)
                .labelsHidden()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.ultraThinMaterial)
        )
    }
}

struct PerformanceMetricsView: View {
    var body: some View {
        VStack(spacing: 12) {
            MetricRow(title: "Memory Usage", value: "\(ProcessInfo.processInfo.physicalMemory / 1024 / 1024) MB")
            MetricRow(title: "CPU Usage", value: "Unknown")
            MetricRow(title: "Battery Level", value: "\(Int(UIDevice.current.batteryLevel * 100))%")
            MetricRow(title: "Thermal State", value: thermalStateString)
        }
    }
    
    private var thermalStateString: String {
        switch ProcessInfo.processInfo.thermalState {
        case .nominal: return "Nominal"
        case .fair: return "Fair"
        case .serious: return "Serious"
        case .critical: return "Critical"
        @unknown default: return "Unknown"
        }
    }
}

struct MetricRow: View {
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Spacer()
            
            Text(value)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(.ultraThinMaterial)
        )
    }
}

struct NetworkDebugView: View {
    @ObservedObject var aiService: AIService
    
    var body: some View {
        VStack(spacing: 12) {
            MetricRow(title: "AI Service Status", value: aiService.isAvailable ? "Available" : "Unavailable")
            MetricRow(title: "Last Request", value: "Unknown")
            MetricRow(title: "Request Count", value: "0")
        }
    }
}

struct StorageDebugView: View {
    var body: some View {
        VStack(spacing: 12) {
            MetricRow(title: "Documents Directory", value: "Available")
            MetricRow(title: "Cache Size", value: "Unknown")
            MetricRow(title: "UserDefaults", value: "Available")
        }
    }
}

// MARK: - Models

struct DebugLog: Identifiable {
    let id = UUID()
    let message: String
    let level: DebugLogLevel
    let timestamp: Date
    let service: String
}

enum DebugLogLevel: CaseIterable {
    case info, success, warning, error
    
    var iconName: String {
        switch self {
        case .info: return "info.circle.fill"
        case .success: return "checkmark.circle.fill"
        case .warning: return "exclamationmark.triangle.fill"
        case .error: return "xmark.circle.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .info: return .blue
        case .success: return .green
        case .warning: return .orange
        case .error: return .red
        }
    }
    
    var backgroundColor: Color {
        switch self {
        case .info: return .blue.opacity(0.1)
        case .success: return .green.opacity(0.1)
        case .warning: return .orange.opacity(0.1)
        case .error: return .red.opacity(0.1)
        }
    }
}

#Preview {
    let trafficRuleService = TrafficRuleService()
    let aiService = AIService(trafficRuleService: trafficRuleService)
    
    return DebugView(
        notificationService: NotificationService(),
        aiService: aiService,
        trafficRuleService: trafficRuleService,
        onboardingManager: OnboardingManager()
    )
}
