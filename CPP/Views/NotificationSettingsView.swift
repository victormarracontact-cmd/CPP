import SwiftUI
import Combine

struct NotificationSettingsView: View {
    @ObservedObject var notificationService: NotificationService
    @Environment(\.dismiss) private var dismiss
    @State private var studyReminderTime = Date()
    @State private var enableStudyReminder = false
    @State private var enableQuizReminder = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Glavni naslov
                    VStack(spacing: 16) {
                        Image(systemName: "bell.fill")
                            .font(.system(size: 60))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.blue, .blue.opacity(0.7)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                        
                        Text("Nastavitve obvestil")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                        
                        Text("Prilagodite obvestila za optimalno učenje")
                            .font(.body)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 20)
                    .padding(.horizontal, 20)
                    
                    // Status obvestil
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Status obvestil")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                            .padding(.horizontal, 20)
                        
                        HStack {
                            Image(systemName: notificationService.isAuthorized ? "checkmark.circle.fill" : "xmark.circle.fill")
                                .font(.title2)
                                .foregroundColor(notificationService.isAuthorized ? .green : .red)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(notificationService.isAuthorized ? "Obvestila omogočena" : "Obvestila onemogočena")
                                    .font(.headline)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.primary)
                                
                                Text(notificationService.isAuthorized ? "Prejemanje obvestil je omogočeno" : "Omogočite obvestila v nastavitvah")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(.ultraThinMaterial)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(notificationService.isAuthorized ? .green.opacity(0.3) : .red.opacity(0.3), lineWidth: 1)
                                )
                        )
                        .padding(.horizontal, 20)
                        
                        if !notificationService.isAuthorized {
                            Button(action: {
                                HapticManager.shared.buttonTapMedium()
                                notificationService.requestAuthorization()
                            }) {
                                HStack {
                                    Image(systemName: "bell.badge")
                                        .font(.headline)
                                    
                                    Text("Omogoči obvestila")
                                        .font(.headline)
                                        .fontWeight(.semibold)
                                }
                                .foregroundColor(.white)
                                .padding(.horizontal, 24)
                                .padding(.vertical, 16)
                                .background(
                                    RoundedRectangle(cornerRadius: 20)
                                        .fill(
                                            LinearGradient(
                                                colors: [.blue, .blue.opacity(0.8)],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                )
                                .shadow(color: .blue.opacity(0.3), radius: 10, x: 0, y: 5)
                            }
                            .padding(.horizontal, 20)
                        }
                        
                        // Notification Demo Section
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Test obvestil")
                                .font(.headline)
                                .fontWeight(.semibold)
                                .foregroundColor(.primary)
                            
                            HStack(spacing: 12) {
                                Button(action: {
                                    HapticManager.shared.buttonTapMedium()
                                    notificationService.scheduleStudyReminder(hour: 9, minute: 0)
                                }) {
                                    HStack {
                                        Image(systemName: "bell.fill")
                                            .font(.caption)
                                        
                                        Text("Pošlji obvestilo")
                                            .font(.caption)
                                            .fontWeight(.medium)
                                    }
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(
                                        RoundedRectangle(cornerRadius: 16)
                                            .fill(.green)
                                    )
                                }
                                
                                Button(action: {
                                    HapticManager.shared.buttonTapMedium()
                                    notificationService.cancelAllNotifications()
                                }) {
                                    HStack {
                                        Image(systemName: "bell.slash.fill")
                                            .font(.caption)
                                        
                                        Text("Prekliči obvestila")
                                            .font(.caption)
                                            .fontWeight(.medium)
                                    }
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(
                                        RoundedRectangle(cornerRadius: 16)
                                            .fill(.red)
                                    )
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                    
                    // Nastavitve obvestil
                    if notificationService.isAuthorized {
                        VStack(alignment: .leading, spacing: 20) {
                            Text("Nastavitve obvestil")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.primary)
                                .padding(.horizontal, 20)
                            
                            // Spomin za učenje
                            VStack(alignment: .leading, spacing: 16) {
                                HStack {
                                    Image(systemName: "book.fill")
                                        .font(.title2)
                                        .foregroundStyle(
                                            LinearGradient(
                                                colors: [.green, .green.opacity(0.8)],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                    
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("Spomin za učenje")
                                            .font(.headline)
                                            .fontWeight(.semibold)
                                            .foregroundColor(.primary)
                                        
                                        Text("Dnevni spomin za učenje cestno prometnih predpisov")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                    
                                    Spacer()
                                    
                                    Toggle("", isOn: $enableStudyReminder)
                                        .onChange(of: enableStudyReminder) { newValue in
                                            if newValue {
                                                let components = Calendar.current.dateComponents([.hour, .minute], from: studyReminderTime)
                                                notificationService.scheduleStudyReminder(
                                                    hour: components.hour ?? 9,
                                                    minute: components.minute ?? 0
                                                )
                                            } else {
                                                notificationService.cancelAllNotifications()
                                            }
                                        }
                                }
                                
                                if enableStudyReminder {
                                    DatePicker(
                                        "Čas obvestila",
                                        selection: $studyReminderTime,
                                        displayedComponents: .hourAndMinute
                                    )
                                    .onChange(of: studyReminderTime) { newValue in
                                        let components = Calendar.current.dateComponents([.hour, .minute], from: newValue)
                                        notificationService.scheduleStudyReminder(
                                            hour: components.hour ?? 9,
                                            minute: components.minute ?? 0
                                        )
                                    }
                                    .datePickerStyle(WheelDatePickerStyle())
                                    .padding(.horizontal, 20)
                                    .padding(.vertical, 12)
                                    .background(
                                        RoundedRectangle(cornerRadius: 16)
                                            .fill(.ultraThinMaterial)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 16)
                                                    .stroke(.green.opacity(0.2), lineWidth: 1)
                                            )
                                    )
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.vertical, 16)
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(.ultraThinMaterial)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 20)
                                            .stroke(.green.opacity(0.2), lineWidth: 1)
                                    )
                            )
                            .padding(.horizontal, 20)
                            
                            // Spomin za testiranje
                            VStack(alignment: .leading, spacing: 16) {
                                HStack {
                                    Image(systemName: "questionmark.circle.fill")
                                        .font(.title2)
                                        .foregroundStyle(
                                            LinearGradient(
                                                colors: [.orange, .orange.opacity(0.8)],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                    
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("Spomin za testiranje")
                                            .font(.headline)
                                            .fontWeight(.semibold)
                                            .foregroundColor(.primary)
                                        
                                        Text("Dnevni spomin za testiranje znanja")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                    
                                    Spacer()
                                    
                                    Toggle("", isOn: $enableQuizReminder)
                                        .onChange(of: enableQuizReminder) { newValue in
                                            if newValue {
                                                notificationService.scheduleQuizReminder()
                                            } else {
                                                notificationService.cancelAllNotifications()
                                            }
                                        }
                                }
                                
                                if enableQuizReminder {
                                    HStack {
                                        Image(systemName: "clock.fill")
                                            .foregroundColor(.orange)
                                        
                                        Text("Obvestilo vsak dan ob 18:00")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                        
                                        Spacer()
                                    }
                                    .padding(.horizontal, 20)
                                    .padding(.vertical, 12)
                                    .background(
                                        RoundedRectangle(cornerRadius: 16)
                                            .fill(.ultraThinMaterial)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 16)
                                                    .stroke(.orange.opacity(0.2), lineWidth: 1)
                                            )
                                    )
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.vertical, 16)
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(.ultraThinMaterial)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 20)
                                            .stroke(.orange.opacity(0.2), lineWidth: 1)
                                    )
                            )
                            .padding(.horizontal, 20)
                        }
                    }
                    
                    // Informacije o obvestilih
                    VStack(alignment: .leading, spacing: 16) {
                        Text("O obvestilih")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                            .padding(.horizontal, 20)
                        
                        VStack(alignment: .leading, spacing: 12) {
                            InfoRow(
                                icon: "speaker.wave.2.fill",
                                title: "Custom zvok",
                                description: "Uporablja se CPP NOTIFICATION.wav datoteka"
                            )
                            
                            InfoRow(
                                icon: "clock.fill",
                                title: "Časovni zamik",
                                description: "Demo obvestilo prihaja po 1 minuti"
                            )
                            
                            InfoRow(
                                icon: "gear.fill",
                                title: "Nastavitve",
                                description: "Spremenite nastavitve v iOS Nastavitve > CPP"
                            )
                        }
                        .padding(.horizontal, 20)
                    }
                }
                .padding(.bottom, 30)
            }
                    .background(
            LinearGradient(
                colors: [
                    Color(.systemBackground),
                    Color.blue.opacity(0.15),
                    Color.blue.opacity(0.08),
                    Color(.systemBackground)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
            .navigationTitle("Obvestila")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Zapri") {
                        dismiss()
                    }
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.blue, .blue.opacity(0.8)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                }
            }
        }
        .onAppear {
            // Nastavi privzeti čas za spomin za učenje
            let calendar = Calendar.current
            var components = DateComponents()
            components.hour = 9
            components.minute = 0
            studyReminderTime = calendar.date(from: components) ?? Date()
        }
    }
}

struct InfoRow: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.blue)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(.blue.opacity(0.1), lineWidth: 1)
                )
        )
    }
}

#Preview {
    NotificationSettingsView(notificationService: NotificationService())
}
