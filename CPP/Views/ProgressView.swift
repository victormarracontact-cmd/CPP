import SwiftUI
import Charts

struct ProgressView: View {
    @ObservedObject var trafficRuleService: TrafficRuleService
    @State private var selectedCategory: String?
    @State private var categories: [String] = []
    @State private var overallStats: (total: Int, correct: Int, percentage: Double) = (0, 0, 0)
    @State private var categoryStats: [(category: String, stats: (total: Int, correct: Int, percentage: Double))] = []
    @State private var recentProgress: [UserProgress] = []
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Splošna statistika
                    VStack(alignment: .leading, spacing: 20) {
                        Text("Splošna statistika")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                            .padding(.horizontal)
                        
                        HStack(spacing: 16) {
                            StatCard(
                                title: "Skupaj vprašanj",
                                value: "\(overallStats.total)",
                                icon: "questionmark.circle.fill",
                                gradient: LinearGradient(colors: [.blue, .blue.opacity(0.8)], startPoint: .topLeading, endPoint: .bottomTrailing)
                            )
                            
                            StatCard(
                                title: "Pravilnih",
                                value: "\(overallStats.correct)",
                                icon: "checkmark.circle.fill",
                                gradient: LinearGradient(colors: [.green, .green.opacity(0.8)], startPoint: .topLeading, endPoint: .bottomTrailing)
                            )
                            
                            StatCard(
                                title: "Uspešnost",
                                value: "\(Int(overallStats.percentage))%",
                                icon: "percent",
                                gradient: LinearGradient(colors: [.orange, .orange.opacity(0.8)], startPoint: .topLeading, endPoint: .bottomTrailing)
                            )
                        }
                        .padding(.horizontal)
                    }
                    
                    // Graf napredka
                    VStack(alignment: .leading, spacing: 20) {
                        Text("Napredek po kategorijah")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                            .padding(.horizontal)
                        
                        if #available(iOS 16.0, *) {
                            Chart {
                                ForEach(categoryStats, id: \.category) { item in
                                    BarMark(
                                        x: .value("Kategorija", item.category),
                                        y: .value("Uspešnost", item.stats.percentage)
                                    )
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [.blue, .blue.opacity(0.6)],
                                            startPoint: .bottom,
                                            endPoint: .top
                                        )
                                    )
                                }
                            }
                            .frame(height: 200)
                            .padding(.horizontal)
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(Color(.systemGray6))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 20)
                                            .stroke(.blue.opacity(0.2), lineWidth: 1)
                                    )
                            )
                            .padding(.horizontal)
                        } else {
                            // Fallback za starejše iOS verzije
                            VStack(spacing: 16) {
                                ForEach(categoryStats, id: \.category) { item in
                                    HStack {
                                        Text(item.category)
                                            .font(.caption)
                                            .frame(width: 100, alignment: .leading)
                                        
                                        SwiftUI.ProgressView(value: item.stats.percentage, total: 100)
                                            .progressViewStyle(LinearProgressViewStyle(tint: .blue))
                                        
                                        Text("\(Int(item.stats.percentage))%")
                                            .font(.caption)
                                            .frame(width: 40, alignment: .trailing)
                                    }
                                }
                            }
                            .padding(.horizontal)
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(Color(.systemGray6))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 20)
                                            .stroke(.blue.opacity(0.2), lineWidth: 1)
                                    )
                            )
                            .padding(.horizontal)
                        }
                    }
                    
                    // Statistika po kategorijah
                    VStack(alignment: .leading, spacing: 20) {
                        Text("Podrobna statistika")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                            .padding(.horizontal)
                        
                        LazyVStack(spacing: 16) {
                            ForEach(categoryStats, id: \.category) { item in
                                CategoryProgressCard(
                                    category: item.category,
                                    stats: item.stats
                                )
                            }
                        }
                        .padding(.horizontal)
                    }
                    
                    // Nedavni napredek
                    VStack(alignment: .leading, spacing: 20) {
                        Text("Nedavni napredek")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                            .padding(.horizontal)
                        
                        if recentProgress.isEmpty {
                            VStack(spacing: 16) {
                                Image(systemName: "chart.line.uptrend.xyaxis")
                                    .font(.system(size: 50))
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [.blue.opacity(0.6), .blue.opacity(0.3)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                
                                Text("Ni podatkov o napredku")
                                    .font(.headline)
                                    .foregroundColor(.primary)
                                
                                Text("Ko boste rešili prvi test, se bo tukaj prikazal vaš napredek.")
                                    .font(.body)
                                    .foregroundColor(.secondary)
                                    .multilineTextAlignment(.center)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 30)
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(Color(.systemGray6))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 20)
                                            .stroke(.blue.opacity(0.2), lineWidth: 1)
                                    )
                            )
                            .padding(.horizontal)
                        } else {
                            LazyVStack(spacing: 12) {
                                ForEach(recentProgress.prefix(10), id: \.id) { progress in
                                    RecentProgressRow(progress: progress)
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                    
                    // Filtri
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Filtri")
                            .font(.title2)
                            .fontWeight(.bold)
                            .padding(.horizontal)
                        
                        HStack {
                            Button(action: {
                                HapticManager.shared.selection()
                                selectedCategory = nil
                                loadData()
                            }) {
                                Text("Vse kategorije")
                                    .font(.caption)
                                    .fontWeight(.semibold)
                                    .foregroundColor(selectedCategory == nil ? .white : .blue)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(
                                        RoundedRectangle(cornerRadius: 20)
                                            .fill(selectedCategory == nil ? 
                                                LinearGradient(colors: [.blue, .blue.opacity(0.8)], startPoint: .topLeading, endPoint: .bottomTrailing) :
                                                LinearGradient(colors: [.blue.opacity(0.1), .blue.opacity(0.05)], startPoint: .topLeading, endPoint: .bottomTrailing)
                                            )
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 20)
                                            .stroke(.blue.opacity(0.3), lineWidth: 1)
                                    )
                            }
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 12) {
                                    ForEach(categories, id: \.self) { category in
                                        Button(action: {
                                            HapticManager.shared.selection()
                                            selectedCategory = category
                                            loadData()
                                        }) {
                                            Text(category)
                                                .font(.caption)
                                                .fontWeight(.semibold)
                                                .foregroundColor(selectedCategory == category ? .white : .blue)
                                                .padding(.horizontal, 16)
                                                .padding(.vertical, 8)
                                                .background(
                                                    RoundedRectangle(cornerRadius: 20)
                                                        .fill(selectedCategory == category ? 
                                                            LinearGradient(colors: [.blue, .blue.opacity(0.8)], startPoint: .topLeading, endPoint: .bottomTrailing) :
                                                            LinearGradient(colors: [.blue.opacity(0.1), .blue.opacity(0.05)], startPoint: .topLeading, endPoint: .bottomTrailing)
                                                        )
                                                )
                                                .overlay(
                                                    RoundedRectangle(cornerRadius: 20)
                                                        .stroke(.blue.opacity(0.3), lineWidth: 1)
                                                )
                                        }
                                    }
                                }
                                .padding(.horizontal)
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.vertical, 24)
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
            .navigationTitle("Napredek")
            .navigationBarTitleDisplayMode(.large)
            .onAppear {
                loadData()
            }
        }
    }
    
    private func loadData() {
        categories = trafficRuleService.getAllCategories()
        overallStats = trafficRuleService.getProgressStats(userId: "user", category: selectedCategory)
        
        categoryStats = categories.map { category in
            let stats = trafficRuleService.getProgressStats(userId: "user", category: category)
            return (category: category, stats: stats)
        }.sorted { $0.stats.percentage > $1.stats.percentage }
        
        recentProgress = trafficRuleService.getUserProgress(userId: "user", category: selectedCategory)
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let gradient: LinearGradient
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 28, weight: .medium))
                .foregroundStyle(gradient)
                .frame(width: 50, height: 50)
                .background(
                    Circle()
                        .fill(Color(.systemGray6))
                        .overlay(
                            Circle()
                                .stroke(gradient, lineWidth: 2)
                        )
                )
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.primary)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.systemGray6))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(gradient.opacity(0.3), lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 5)
        )
    }
}

struct CategoryProgressCard: View {
    let category: String
    let stats: (total: Int, correct: Int, percentage: Double)
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 6) {
                    Text(category)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                    
                    Text("\(stats.correct) od \(stats.total) pravilnih")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("\(Int(stats.percentage))%")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundStyle(
                            stats.percentage >= 70 ? 
                                LinearGradient(colors: [.green, .green.opacity(0.8)], startPoint: .topLeading, endPoint: .bottomTrailing) :
                                stats.percentage >= 50 ? 
                                    LinearGradient(colors: [.orange, .orange.opacity(0.8)], startPoint: .topLeading, endPoint: .bottomTrailing) :
                                    LinearGradient(colors: [.red, .red.opacity(0.8)], startPoint: .topLeading, endPoint: .bottomTrailing)
                        )
                    
                    Text("Uspešnost")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            SwiftUI.ProgressView(value: stats.percentage, total: 100)
                .progressViewStyle(LinearProgressViewStyle(tint: stats.percentage >= 70 ? .green : stats.percentage >= 50 ? .orange : .red))
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.systemGray6))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(.blue.opacity(0.2), lineWidth: 1)
                )
        )
        .shadow(color: .black.opacity(0.03), radius: 5, x: 0, y: 2)
    }
}

struct RecentProgressRow: View {
    let progress: UserProgress
    
    var body: some View {
        HStack {
            Image(systemName: progress.isCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
                .foregroundColor(progress.isCorrect ? .green : .red)
                .font(.title3)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(progress.isCorrect ? "Pravilno" : "Napačno")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(progress.isCorrect ? .green : .red)
                
                Text(progress.category)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text(progress.timestamp, style: .time)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text("\(Int(progress.timeSpent))s")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemGray6))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(.blue.opacity(0.1), lineWidth: 1)
                )
        )
        .shadow(color: .black.opacity(0.02), radius: 3, x: 0, y: 1)
    }
}

#Preview {
    let trafficRuleService = TrafficRuleService()
    
    return ProgressView(trafficRuleService: trafficRuleService)
}
