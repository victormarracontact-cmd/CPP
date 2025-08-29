
import SwiftUI
import Combine

// Haptic feedback helper
extension QuizView {
    func hapticButtonTap() {
        HapticManager.shared.buttonTap()
    }
    
    func hapticButtonTapMedium() {
        HapticManager.shared.buttonTapMedium()
    }
}

struct QuizView: View {
    @ObservedObject var trafficRuleService: TrafficRuleService
    @State private var questions: [TrafficRule] = []
    @State private var currentQuestionIndex = 0
    @State private var selectedAnswer: Int?
    @State private var showingResult = false
    @State private var showingExplanation = false
    @State private var quizCompleted = false
    @State private var score = 0
    @State private var selectedCategory: String?
    @State private var showingCategoryPicker = false
    @State private var startTime = Date()
    @State private var timeSpent: TimeInterval = 0
    @State private var searchText = ""
    @State private var isSearchFocused = false
    
    var filteredCategories: [String] {
        if searchText.isEmpty {
            return trafficRuleService.getAllCategories()
        } else {
            return trafficRuleService.getAllCategories().filter { category in
                category.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                // Adaptive background gradient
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
                .ignoresSafeArea()
                
                if questions.isEmpty {
                    // Quiz selection view
                    VStack(spacing: 32) {
                        // Header
                        VStack(spacing: 16) {
                            Text("Test znanja")
                                .font(.system(size: 32, weight: .bold, design: .rounded))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.blue, .blue.opacity(0.7)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                            
                            Text("Preveri svoje znanje cestno prometnih predpisov")
                                .font(.title3)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 20)
                        }
                        
                        // Modern search bar
                        VStack(spacing: 16) {
                            HStack {
                                HStack(spacing: 12) {
                                    Image(systemName: isSearchFocused ? "magnifyingglass" : "magnifyingglass")
                                        .font(.system(size: 18, weight: .medium))
                                        .foregroundColor(isSearchFocused ? .blue : .secondary)
                                        .scaleEffect(isSearchFocused ? 1.1 : 1.0)
                                        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: isSearchFocused)
                                    
                                    TextField("Išči kategorije...", text: $searchText)
                                        .font(.system(.body, design: .rounded))
                                        .onTapGesture {
                                            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                                isSearchFocused = true
                                            }
                                        }
                                    
                                    if !searchText.isEmpty {
                                        Button(action: {
                                            searchText = ""
                                            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                                isSearchFocused = false
                                            }
                                        }) {
                                            Image(systemName: "xmark.circle.fill")
                                                .font(.system(size: 16))
                                                .foregroundColor(.secondary)
                                        }
                                        .transition(.scale.combined(with: .opacity))
                                    }
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 12)
                                .background(
                                    RoundedRectangle(cornerRadius: 20)
                                        .fill(Color(.systemGray6))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 20)
                                                .stroke(isSearchFocused ? .blue.opacity(0.5) : .clear, lineWidth: isSearchFocused ? 2 : 0)
                                        )
                                        .shadow(color: isSearchFocused ? .blue.opacity(0.2) : .black.opacity(0.05), radius: isSearchFocused ? 8 : 4, x: 0, y: isSearchFocused ? 4 : 2)
                                )
                                .scaleEffect(isSearchFocused ? 1.02 : 1.0)
                                .animation(.spring(response: 0.4, dampingFraction: 0.8), value: isSearchFocused)
                            }
                            .padding(.horizontal, 20)
                        }
                        
                        // Quick start buttons
                        VStack(spacing: 20) {
                            Button(action: {
                                hapticButtonTapMedium()
                                startRandomQuiz()
                            }) {
                                HStack {
                                    Image(systemName: "questionmark.circle.fill")
                                        .font(.system(size: 24, weight: .medium))
                                        .foregroundStyle(
                                            LinearGradient(
                                                colors: [.blue, .purple],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                    
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("Naključni test")
                                            .font(.headline)
                                            .fontWeight(.semibold)
                                            .foregroundColor(.primary)
                                        
                                        Text("10 vprašanj iz vseh kategorij")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                    
                                    Spacer()
                                    
                                    Image(systemName: "arrow.right.circle.fill")
                                        .font(.system(size: 20))
                                        .foregroundColor(.blue)
                                }
                                .padding()
                                .background(
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(Color(.systemGray6))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 16)
                                                .stroke(.blue.opacity(0.2), lineWidth: 1)
                                        )
                                )
                                .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 4)
                            }
                            .buttonStyle(PlainButtonStyle())
                            
                            Button(action: {
                                hapticButtonTapMedium()
                                showingCategoryPicker = true
                            }) {
                                HStack {
                                    Image(systemName: "folder.fill")
                                        .font(.system(size: 24, weight: .medium))
                                        .foregroundStyle(
                                            LinearGradient(
                                                colors: [.green, .blue],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                    
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("Test po kategoriji")
                                            .font(.headline)
                                            .fontWeight(.semibold)
                                            .foregroundColor(.primary)
                                        
                                        Text("Izberi specifično kategorijo")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                    
                                    Spacer()
                                    
                                    Image(systemName: "arrow.right.circle.fill")
                                        .font(.system(size: 20))
                                        .foregroundColor(.green)
                                }
                                .padding()
                                                                        .background(
                                            RoundedRectangle(cornerRadius: 16)
                                                .fill(Color(.systemGray6))
                                                .overlay(
                                                    RoundedRectangle(cornerRadius: 16)
                                                        .stroke(.green.opacity(0.2), lineWidth: 1)
                                                )
                                        )
                                .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 4)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                        .padding(.horizontal, 20)
                        
                        // Categories grid
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Kategorije")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.primary)
                                .padding(.horizontal, 20)
                            
                            LazyVGrid(columns: [
                                GridItem(.flexible()),
                                GridItem(.flexible())
                            ], spacing: 16) {
                                ForEach(filteredCategories, id: \.self) { category in
                                    Button(action: {
                                        hapticButtonTapMedium()
                                        selectedCategory = category
                                        startCategoryQuiz(category: category)
                                    }) {
                                        VStack(alignment: .leading, spacing: 8) {
                                            Text(category)
                                                .font(.headline)
                                                .fontWeight(.semibold)
                                                .foregroundColor(.primary)
                                                .multilineTextAlignment(.leading)
                                            
                                            Text("\(trafficRuleService.getRulesByCategory(category).count) vprašanj")
                                                .font(.caption)
                                                .foregroundColor(.secondary)
                                        }
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .padding()
                                        .background(
                                            RoundedRectangle(cornerRadius: 16)
                                                .fill(Color(.systemGray6))
                                                .overlay(
                                                    RoundedRectangle(cornerRadius: 16)
                                                        .stroke(.blue.opacity(0.2), lineWidth: 1)
                                                )
                                        )
                                        .shadow(color: .black.opacity(0.05), radius: 6, x: 0, y: 3)
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                }
                            }
                            .padding(.horizontal, 20)
                        }
                        
                        Spacer()
                    }
                    .padding(.top, 20)
                } else if quizCompleted {
                    // Quiz completion view
                    QuizCompletionView(
                        score: score,
                        totalQuestions: questions.count,
                        timeSpent: timeSpent,
                        onRestart: {
                            hapticButtonTapMedium()
                            restartQuiz()
                        }
                    )
                } else {
                    // Quiz question view
                    QuizQuestionView(
                        question: questions[currentQuestionIndex],
                        selectedAnswer: $selectedAnswer,
                        showingResult: $showingResult,
                        showingExplanation: $showingExplanation,
                        onAnswerSelected: handleAnswerSelected
                    )
                }
            }
            .navigationTitle("Test")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    if !questions.isEmpty && !quizCompleted {
                        Button("Zapri") {
                            hapticButtonTap()
                            questions = []
                            currentQuestionIndex = 0
                            score = 0
                            selectedAnswer = nil
                            showingResult = false
                            showingExplanation = false
                            quizCompleted = false
                        }
                        .foregroundColor(.red)
                    } else {
                        EmptyView()
                    }
                }
            }
        }
        .sheet(isPresented: $showingCategoryPicker) {
            CategoryPickerView(
                trafficRuleService: trafficRuleService,
                onCategorySelected: { category in
                    selectedCategory = category
                    startCategoryQuiz(category: category)
                    showingCategoryPicker = false
                }
            )
        }
        .onTapGesture {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                isSearchFocused = false
            }
        }
    }
    
    func startRandomQuiz() {
        questions = trafficRuleService.getRandomQuestions(count: 10)
        currentQuestionIndex = 0
        score = 0
        selectedAnswer = nil
        showingResult = false
        showingExplanation = false
        quizCompleted = false
        startTime = Date()
    }
    
    func startCategoryQuiz(category: String) {
        let categoryQuestions = trafficRuleService.getRulesByCategory(category)
        questions = Array(categoryQuestions.shuffled().prefix(10))
        currentQuestionIndex = 0
        score = 0
        selectedAnswer = nil
        showingResult = false
        showingExplanation = false
        quizCompleted = false
        startTime = Date()
    }
    
    func handleAnswerSelected(_ answerIndex: Int) {
        selectedAnswer = answerIndex
        showingResult = true
        
        let isCorrect = answerIndex == questions[currentQuestionIndex].correctAnswer
        if isCorrect {
            score += 1
            HapticManager.shared.correctAnswer()
        } else {
            HapticManager.shared.incorrectAnswer()
        }
        
        let timeForQuestion = Date().timeIntervalSince(startTime)
        trafficRuleService.saveUserProgress(
            userId: "user",
            ruleId: questions[currentQuestionIndex].id,
            isCorrect: isCorrect,
            category: questions[currentQuestionIndex].category,
            timeSpent: timeForQuestion
        )
        
        startTime = Date()
    }
    
    func nextQuestion() {
        if currentQuestionIndex < questions.count - 1 {
            currentQuestionIndex += 1
            selectedAnswer = nil
            showingResult = false
            showingExplanation = false
            startTime = Date()
        } else {
            quizCompleted = true
            timeSpent = Date().timeIntervalSince(startTime)
            HapticManager.shared.quizCompleted()
        }
    }
    
    func restartQuiz() {
        if let category = selectedCategory {
            startCategoryQuiz(category: category)
        } else {
            startRandomQuiz()
        }
    }
}

struct QuizQuestionView: View {
    let question: TrafficRule
    @Binding var selectedAnswer: Int?
    @Binding var showingResult: Bool
    @Binding var showingExplanation: Bool
    let onAnswerSelected: (Int) -> Void
    @State private var isPressed = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Question
                VStack(alignment: .leading, spacing: 16) {
                    Text("Vprašanje \(question.id)")
                        .font(.headline)
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color(.systemGray6))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(.blue.opacity(0.2), lineWidth: 1)
                                )
                        )
                    
                    Text(question.question)
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                        .multilineTextAlignment(.leading)
                        .padding(.horizontal, 20)
                }
                
                // Answer options
                VStack(spacing: 16) {
                    ForEach(Array(question.options.enumerated()), id: \.offset) { index, option in
                        Button(action: {
                            if selectedAnswer == nil {
                                onAnswerSelected(index)
                            }
                        }) {
                            HStack {
                                Text(option)
                                    .font(.body)
                                    .fontWeight(.medium)
                                    .foregroundColor(.primary)
                                    .multilineTextAlignment(.leading)
                                
                                Spacer()
                                
                                if let selectedAnswer = selectedAnswer {
                                    if index == question.correctAnswer {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundColor(.green)
                                            .font(.system(size: 20))
                                    } else if index == selectedAnswer && index != question.correctAnswer {
                                        Image(systemName: "xmark.circle.fill")
                                            .foregroundColor(.red)
                                            .font(.system(size: 20))
                                    }
                                }
                            }
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(backgroundColor(for: index))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16)
                                            .stroke(borderColor(for: index), lineWidth: 2)
                                    )
                            )
                            .shadow(color: .black.opacity(0.05), radius: 6, x: 0, y: 3)
                        }
                        .buttonStyle(PlainButtonStyle())
                        .disabled(selectedAnswer != nil)
                    }
                }
                .padding(.horizontal, 20)
                
                // Next question button
                if showingResult {
                    Button(action: {
                        // This will be handled by the parent view
                    }) {
                        HStack {
                            Text("Naslednje vprašanje")
                                .font(.headline)
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                            
                            Image(systemName: "arrow.right")
                                .font(.system(size: 16, weight: .semibold))
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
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
                    .padding(.vertical, 24)
                }
                
                // Explanation
                if showingExplanation {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Razlaga")
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)
                        
                        Text(question.explanation)
                            .font(.body)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.leading)
                    }
                    .padding()
                                                    .background(
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(Color(.systemGray6))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 16)
                                                .stroke(.blue.opacity(0.2), lineWidth: 1)
                                        )
                                )
                    .padding(.horizontal, 20)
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
    }
    
    private func backgroundColor(for index: Int) -> Color {
        guard let selectedAnswer = selectedAnswer else {
            return Color(.systemGray6)
        }
        
        if index == question.correctAnswer {
            return .green.opacity(0.1)
        } else if index == selectedAnswer && index != question.correctAnswer {
            return .red.opacity(0.1)
        }
        return Color(.systemGray6)
    }
    
    private func borderColor(for index: Int) -> Color {
        guard let selectedAnswer = selectedAnswer else {
            return .clear
        }
        
        if index == question.correctAnswer {
            return .green
        } else if index == selectedAnswer && index != question.correctAnswer {
            return .red
        }
        return .clear
    }
}

struct QuizCompletionView: View {
    let score: Int
    let totalQuestions: Int
    let timeSpent: TimeInterval
    let onRestart: () -> Void
    
    var percentage: Double {
        Double(score) / Double(totalQuestions) * 100
    }
    
    var body: some View {
        VStack(spacing: 32) {
            // Score display
            VStack(spacing: 16) {
                Text("Test končan!")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.blue, .blue.opacity(0.7)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                
                Text("Rezultat: \(score)/\(totalQuestions)")
                    .font(.title)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                
                Text("\(Int(percentage))%")
                    .font(.system(size: 48, weight: .bold))
                    .foregroundColor(percentage >= 70 ? .green : percentage >= 50 ? .orange : .red)
                
                Text("Čas: \(Int(timeSpent))s")
                    .font(.title3)
                    .foregroundColor(.secondary)
            }
            
            // Restart button
            Button(action: onRestart) {
                HStack {
                    Image(systemName: "arrow.clockwise")
                        .font(.system(size: 18, weight: .semibold))
                    
                    Text("Ponovi test")
                        .font(.headline)
                        .fontWeight(.semibold)
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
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
            
            Spacer()
        }
        .padding(.top, 40)
    }
}

struct CategoryPickerView: View {
    @ObservedObject var trafficRuleService: TrafficRuleService
    let onCategorySelected: (String) -> Void
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            List {
                ForEach(trafficRuleService.getAllCategories(), id: \.self) { category in
                    Button(action: {
                        HapticManager.shared.categorySelected()
                        onCategorySelected(category)
                    }) {
                        HStack {
                            Text(category)
                                .font(.headline)
                                .foregroundColor(.primary)
                            
                            Spacer()
                            
                            Text("\(trafficRuleService.getRulesByCategory(category).count) vprašanj")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .padding(.vertical, 8)
                    }
                }
            }
            .listStyle(PlainListStyle())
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
            .navigationTitle("Izberi kategorijo")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Prekliči") {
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
}

#if DEBUG
struct QuizView_Previews: PreviewProvider {
    static var previews: some View {
        let trafficRuleService = TrafficRuleService()
        return QuizView(trafficRuleService: trafficRuleService)
    }
}
#endif
