import Foundation
import SwiftUI
import Combine

class DebugManager: ObservableObject {
    static let shared = DebugManager()
    
    @Published var isDebugModeEnabled = false
    @Published var debugLogs: [DebugLog] = []
    @Published var isLoggingEnabled = true
    @Published var showPerformanceMetrics = false
    @Published var showNetworkDebug = false
    @Published var showStorageDebug = false
    
    private var cancellables = Set<AnyCancellable>()
    
    private init() {
        setupDebugMode()
    }
    
    // MARK: - Debug Mode Setup
    
    private func setupDebugMode() {
        #if DEBUG
        isDebugModeEnabled = true
        addDebugLog("Debug mode enabled", level: .info)
        #else
        isDebugModeEnabled = false
        #endif
        
        // Enable debug mode in development builds
        #if targetEnvironment(simulator)
        isDebugModeEnabled = true
        addDebugLog("Simulator detected - debug mode enabled", level: .info)
        #endif
    }
    
    // MARK: - Debug Logging
    
    func addDebugLog(_ message: String, level: DebugLogLevel, service: String = "DebugManager") {
        guard isLoggingEnabled && isDebugModeEnabled else { return }
        
        let log = DebugLog(
            message: message,
            level: level,
            timestamp: Date(),
            service: service
        )
        
        DispatchQueue.main.async {
            self.debugLogs.append(log)
            
            // Keep only last 100 logs
            if self.debugLogs.count > 100 {
                self.debugLogs.removeFirst(self.debugLogs.count - 100)
            }
        }
        
        // Also print to console for development
        #if DEBUG
        let timestamp = DateFormatter.debugFormatter.string(from: Date())
        print("[\(timestamp)] [\(level.rawValue.uppercased())] [\(service)]: \(message)")
        #endif
    }
    
    func clearLogs() {
        debugLogs.removeAll()
        addDebugLog("Logs cleared", level: .info)
    }
    
    func exportLogs() -> String {
        var exportString = "=== CPP App Debug Logs ===\n"
        exportString += "Generated: \(DateFormatter.debugFormatter.string(from: Date()))\n"
        exportString += "iOS Version: \(UIDevice.current.systemVersion)\n"
        exportString += "App Version: \(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "Unknown")\n\n"
        
        for log in debugLogs.reversed() {
            let timestamp = DateFormatter.debugFormatter.string(from: log.timestamp)
            exportString += "[\(timestamp)] [\(log.level.rawValue.uppercased())] [\(log.service)]: \(log.message)\n"
        }
        
        return exportString
    }
    
    // MARK: - Performance Monitoring
    
    func getMemoryUsage() -> String {
        let memoryUsage = ProcessInfo.processInfo.physicalMemory / 1024 / 1024
        return "\(memoryUsage) MB"
    }
    
    func getBatteryLevel() -> String {
        UIDevice.current.isBatteryMonitoringEnabled = true
        let batteryLevel = UIDevice.current.batteryLevel
        return "\(Int(batteryLevel * 100))%"
    }
    
    func getThermalState() -> String {
        switch ProcessInfo.processInfo.thermalState {
        case .nominal: return "Nominal"
        case .fair: return "Fair"
        case .serious: return "Serious"
        case .critical: return "Critical"
        @unknown default: return "Unknown"
        }
    }
    
    // MARK: - Debug Actions
    
    func testNotification(notificationService: NotificationService) {
        addDebugLog("Testing notification...", level: .info, service: "NotificationTest")
        notificationService.scheduleStudyReminder(hour: 0, minute: 1) // 1 minute from now
        addDebugLog("Test notification scheduled", level: .success, service: "NotificationTest")
    }
    
    func resetOnboarding(onboardingManager: OnboardingManager) {
        addDebugLog("Resetting onboarding...", level: .info, service: "OnboardingReset")
        onboardingManager.resetOnboarding()
        addDebugLog("Onboarding reset", level: .success, service: "OnboardingReset")
    }
    
    func simulateError() {
        addDebugLog("Simulating error for testing", level: .error, service: "ErrorSimulation")
    }
    
    func simulateWarning() {
        addDebugLog("Simulating warning for testing", level: .warning, service: "WarningSimulation")
    }
    
    // MARK: - Network Debug
    
    func logNetworkRequest(_ endpoint: String, method: String, statusCode: Int? = nil) {
        let message = "\(method) \(endpoint)\(statusCode != nil ? " - Status: \(statusCode!)" : "")"
        let level: DebugLogLevel = statusCode != nil && statusCode! >= 400 ? .error : .info
        addDebugLog(message, level: level, service: "Network")
    }
    
    func logNetworkError(_ endpoint: String, error: Error) {
        addDebugLog("Network error for \(endpoint): \(error.localizedDescription)", level: .error, service: "Network")
    }
    
    // MARK: - Storage Debug
    
    func logStorageOperation(_ operation: String, details: String) {
        addDebugLog("\(operation): \(details)", level: .info, service: "Storage")
    }
    
    func logStorageError(_ operation: String, error: Error) {
        addDebugLog("Storage error during \(operation): \(error.localizedDescription)", level: .error, service: "Storage")
    }
    
    // MARK: - App State Debug
    
    func logAppStateChange(_ state: String) {
        addDebugLog("App state changed to: \(state)", level: .info, service: "AppState")
    }
    
    func logUserAction(_ action: String, details: String? = nil) {
        let message = details != nil ? "\(action): \(details!)" : action
        addDebugLog(message, level: .info, service: "UserAction")
    }
    
    // MARK: - Debug Mode Toggle
    
    func toggleDebugMode() {
        isDebugModeEnabled.toggle()
        addDebugLog("Debug mode \(isDebugModeEnabled ? "enabled" : "disabled")", level: .info)
    }
    
    // MARK: - Debug Info
    
    func getDebugInfo() -> [String: String] {
        return [
            "Debug Mode": isDebugModeEnabled ? "Enabled" : "Disabled",
            "Logging": isLoggingEnabled ? "Enabled" : "Disabled",
            "iOS Version": UIDevice.current.systemVersion,
            "App Version": Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "Unknown",
            "Build": Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "Unknown",
            "Device": UIDevice.current.model,
            "Memory Usage": getMemoryUsage(),
            "Battery Level": getBatteryLevel(),
            "Thermal State": getThermalState(),
            "Log Count": "\(debugLogs.count)"
        ]
    }
}

// MARK: - Extensions

extension DateFormatter {
    static let debugFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm:ss.SSS"
        return formatter
    }()
}

extension DebugLogLevel {
    var rawValue: String {
        switch self {
        case .info: return "INFO"
        case .success: return "SUCCESS"
        case .warning: return "WARNING"
        case .error: return "ERROR"
        }
    }
}

// MARK: - Debug View Modifier

struct DebugViewModifier: ViewModifier {
    @ObservedObject var debugManager: DebugManager
    let services: DebugServices
    
    func body(content: Content) -> some View {
        content
            .overlay(
                Group {
                    if debugManager.isDebugModeEnabled {
                        VStack {
                            Spacer()
                            HStack {
                                Spacer()
                                Button(action: {
                                    debugManager.addDebugLog("Debug button tapped", level: .info, service: "DebugButton")
                                }) {
                                    Image(systemName: "ladybug.fill")
                                        .font(.title2)
                                        .foregroundColor(.white)
                                        .frame(width: 44, height: 44)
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
                                        .shadow(color: .black.opacity(0.3), radius: 8, x: 0, y: 4)
                                }
                                .padding(.trailing, 20)
                                .padding(.bottom, 100)
                            }
                        }
                    }
                }
            )
    }
}

struct DebugServices {
    let notificationService: NotificationService
    let aiService: AIService
    let trafficRuleService: TrafficRuleService
    let onboardingManager: OnboardingManager
}

extension View {
    func debugOverlay(debugManager: DebugManager, services: DebugServices) -> some View {
        self.modifier(DebugViewModifier(debugManager: debugManager, services: services))
    }
}
