import SwiftUI
import Combine

struct CategoryDetailView: View {
    let category: String
    @ObservedObject var trafficRuleService: TrafficRuleService
    @State private var rules: [TrafficRule] = []
    @State private var showingQuiz = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Glavni naslov kategorije
                VStack(spacing: 16) {
                    Image(systemName: "folder.fill")
                        .font(.system(size: 60))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.blue, .blue.opacity(0.7)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    
                    Text(category)
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                        .multilineTextAlignment(.center)
                    
                    Text("\(rules.count) vprašanj za učenje")
                        .font(.body)
                        .foregroundColor(.secondary)
                }
                .padding(.top, 20)
                .padding(.horizontal, 20)
                
                // Vprašanja v kategoriji
                VStack(alignment: .leading, spacing: 20) {
                    Text("Vprašanja v kategoriji")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                        .padding(.horizontal, 20)
                    
                    LazyVStack(spacing: 16) {
                        ForEach(rules, id: \.id) { rule in
                            NavigationLink(destination: RuleDetailView(rule: rule)) {
                                RuleCard(rule: rule)
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                }
                
                // Gumb za test
                VStack(spacing: 20) {
                    Text("Testiraj svoje znanje")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                        .padding(.horizontal, 20)
                    
                    Button(action: {
                        HapticManager.shared.buttonTapMedium()
                        showingQuiz = true
                    }) {
                        HStack {
                            Image(systemName: "play.circle.fill")
                                .font(.system(size: 32))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.green, .green.opacity(0.8)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                            
                            Text("Začni test iz te kategorije")
                                .font(.headline)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                            
                            Spacer()
                        }
                        .padding(.horizontal, 24)
                        .padding(.vertical, 20)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(
                                    LinearGradient(
                                        colors: [.green, .green.opacity(0.8)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                        )
                        .shadow(color: .green.opacity(0.3), radius: 10, x: 0, y: 5)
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
        .navigationTitle(category)
        .navigationBarTitleDisplayMode(.large)
        .onAppear {
            rules = trafficRuleService.getRulesByCategory(category)
        }
        .sheet(isPresented: $showingQuiz) {
            CategoryQuizView(
                category: category,
                trafficRuleService: trafficRuleService
            )
        }
    }
}

struct RuleCard: View {
    let rule: TrafficRule
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(rule.question)
                .font(.headline)
                .fontWeight(.medium)
                .foregroundColor(.primary)
                .lineLimit(3)
                .multilineTextAlignment(.leading)
            
            HStack {
                HStack(spacing: 8) {
                    Text("Težavnost:")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    HStack(spacing: 2) {
                        ForEach(1...5, id: \.self) { index in
                            Image(systemName: index <= rule.difficulty ? "star.fill" : "star")
                                .font(.caption2)
                                .foregroundColor(index <= rule.difficulty ? .yellow : .gray)
                        }
                    }
                }
                
                Spacer()
                
                HStack(spacing: 8) {
                    Image(systemName: "questionmark.circle.fill")
                        .font(.caption)
                        .foregroundColor(.blue)
                    
                    Text("\(rule.options.count) možnosti")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(.blue.opacity(0.2), lineWidth: 1)
                )
        )
        .shadow(color: .black.opacity(0.03), radius: 5, x: 0, y: 2)
    }
}

struct CategoryQuizView: View {
    let category: String
    @ObservedObject var trafficRuleService: TrafficRuleService
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        QuizView(trafficRuleService: trafficRuleService)
            .navigationTitle("Test: \(category)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Zapri") {
                        HapticManager.shared.buttonTap()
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
}

struct RuleDetailView: View {
    let rule: TrafficRule
    @State private var selectedAnswer: Int?
    @State private var showingExplanation = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Vprašanje
                VStack(alignment: .leading, spacing: 16) {
                    Text("Vprašanje")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                    
                    Text(rule.question)
                        .font(.title3)
                        .fontWeight(.medium)
                        .foregroundColor(.primary)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(.ultraThinMaterial)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 20)
                                        .stroke(.blue.opacity(0.2), lineWidth: 1)
                                )
                        )
                }
                
                // Možnosti
                VStack(alignment: .leading, spacing: 16) {
                    Text("Možnosti")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                    
                    ForEach(Array(rule.options.enumerated()), id: \.offset) { index, option in
                        Button(action: {
                            HapticManager.shared.buttonTap()
                            selectedAnswer = index
                            showingExplanation = true
                        }) {
                            HStack {
                                Text("\(index + 1).")
                                    .font(.headline)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.blue)
                                    .frame(width: 30, alignment: .leading)
                                
                                Text(option)
                                    .font(.body)
                                    .foregroundColor(.primary)
                                    .multilineTextAlignment(.leading)
                                
                                Spacer()
                                
                                if selectedAnswer == index {
                                    Image(systemName: index == rule.correctAnswer ? "checkmark.circle.fill" : "xmark.circle.fill")
                                        .foregroundColor(index == rule.correctAnswer ? .green : .red)
                                        .font(.title2)
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.vertical, 16)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(selectedAnswer == index ? 
                                        Color(.systemGray5).opacity(0.8) : 
                                        Color(.systemGray6).opacity(0.5)
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16)
                                            .stroke(selectedAnswer == index ? .blue.opacity(0.5) : .clear, lineWidth: 2)
                                    )
                            )
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                
                // Razlaga
                if showingExplanation {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Razlaga")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                        
                        Text(rule.explanation)
                            .font(.body)
                            .foregroundColor(.primary)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 16)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(.ultraThinMaterial)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16)
                                            .stroke(.green.opacity(0.2), lineWidth: 1)
                                    )
                            )
                        
                        HStack {
                            Text("Pravilen odgovor:")
                                .font(.headline)
                                .fontWeight(.semibold)
                            
                            Text("\(rule.correctAnswer + 1). \(rule.options[rule.correctAnswer])")
                                .font(.headline)
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.green, .green.opacity(0.8)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                        }
                    }
                }
                
                // Težavnost
                VStack(alignment: .leading, spacing: 12) {
                    Text("Težavnost")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                    
                    HStack(spacing: 8) {
                        ForEach(1...5, id: \.self) { index in
                            Image(systemName: index <= rule.difficulty ? "star.fill" : "star")
                                .font(.title2)
                                .foregroundStyle(
                                    index <= rule.difficulty ? 
                                        LinearGradient(colors: [.yellow, .orange], startPoint: .topLeading, endPoint: .bottomTrailing) :
                                        LinearGradient(colors: [.gray, .gray.opacity(0.5)], startPoint: .topLeading, endPoint: .bottomTrailing)
                                )
                        }
                        
                        Text("(\(rule.difficulty)/5)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding(.horizontal, 20)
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
        .navigationTitle("Vprašanje")
        .navigationBarTitleDisplayMode(.inline)
    }
}
