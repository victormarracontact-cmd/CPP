
import SwiftUI
import Combine

struct AIHelpView: View {
    @ObservedObject var aiService: AIService
    @State private var question = ""
    @State private var selectedCategory: String?
    @State private var aiResponse = ""
    @State private var isLoading = false
    @State private var showingConversationHistory = false
    @State private var conversations: [AIConversation] = []
    @State private var categories: [String] = []
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Vnos vprašanja
                VStack(spacing: 20) {
                    Text("AI Pomoč za učenje")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.blue, .blue.opacity(0.7)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .padding(.top, 20)
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Izberi kategorijo (opcijsko)")
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)
                        
                        Picker("Kategorija", selection: $selectedCategory) {
                            Text("Vse kategorije").tag(nil as String?)
                            ForEach(categories, id: \.self) { category in
                                Text(category).tag(category as String?)
                            }
                        }
                        .pickerStyle(MenuPickerStyle())
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(.ultraThinMaterial)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(.blue.opacity(0.3), lineWidth: 1)
                                )
                        )
                    }
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Vprašanje")
                            .font(.headline)
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)
                        
                        TextField("Vnesi svoje vprašanje o cestno prometnih predpisih...", text: $question)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .frame(minHeight: 80)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(.ultraThinMaterial)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16)
                                            .stroke(.blue.opacity(0.2), lineWidth: 1)
                                    )
                            )
                    }
                    
                    Button(action: {
                        HapticManager.shared.buttonTapMedium()
                        askAI()
                    }) {
                        HStack {
                            if isLoading {
                                SwiftUI.ProgressView()
                                    .scaleEffect(0.8)
                                    .foregroundColor(.white)
                            } else {
                                Image(systemName: "brain.head.profile")
                                    .font(.headline)
                            }
                            
                            Text(isLoading ? "AI razmišlja..." : "Vprašaj AI")
                                .font(.headline)
                                .fontWeight(.semibold)
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 16)
                        .frame(maxWidth: .infinity)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(question.isEmpty ? 
                                    LinearGradient(colors: [.gray, .gray.opacity(0.8)], startPoint: .topLeading, endPoint: .bottomTrailing) :
                                    LinearGradient(colors: [.blue, .blue.opacity(0.8)], startPoint: .topLeading, endPoint: .bottomTrailing)
                                )
                        )
                        .shadow(color: .blue.opacity(0.3), radius: 10, x: 0, y: 5)
                    }
                    .disabled(question.isEmpty || isLoading)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
                .background(
                    RoundedRectangle(cornerRadius: 24)
                        .fill(.ultraThinMaterial)
                        .overlay(
                            RoundedRectangle(cornerRadius: 24)
                                .stroke(.blue.opacity(0.2), lineWidth: 1)
                        )
                )
                .padding(.horizontal, 20)
                .padding(.top, 20)
                
                Divider()
                    .padding(.horizontal, 20)
                
                // AI odgovor
                if !aiResponse.isEmpty {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 20) {
                            HStack {
                                Image(systemName: "brain.head.profile")
                                    .font(.title2)
                                    .foregroundStyle(
                                        LinearGradient(
                                            colors: [.green, .green.opacity(0.8)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                
                                Text("AI Odgovor")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundColor(.primary)
                                
                                Spacer()
                            }
                            
                            Text(aiResponse)
                                .font(.body)
                                .foregroundColor(.primary)
                                .multilineTextAlignment(.leading)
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
                            
                            // Predlagana vprašanja
                            SuggestedQuestionsView(
                                aiService: aiService,
                                category: selectedCategory,
                                onQuestionSelected: { suggestedQuestion in
                                    question = suggestedQuestion
                                    askAI()
                                }
                            )
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                    }
                } else {
                    // Predlagana vprašanja
                    ScrollView {
                        VStack(alignment: .leading, spacing: 20) {
                            Text("Predlagana vprašanja")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.primary)
                                .padding(.horizontal, 20)
                            
                            SuggestedQuestionsView(
                                aiService: aiService,
                                category: selectedCategory,
                                onQuestionSelected: { suggestedQuestion in
                                    question = suggestedQuestion
                                }
                            )
                        }
                        .padding(.top, 20)
                    }
                }
                
                            Spacer()
        }
        .overlay(
            // Floating Action Button for AI Help
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    Button(action: {
                        HapticManager.shared.buttonTapMedium()
                        // Quick AI help action
                    }) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(width: 50, height: 50)
                            .background(
                                Circle()
                                    .fill(
                                        LinearGradient(
                                            colors: [.purple, .purple.opacity(0.8)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                            )
                            .shadow(color: .purple.opacity(0.3), radius: 12, x: 0, y: 6)
                    }
                    .padding(.trailing, 20)
                    .padding(.bottom, 20)
                }
            }
        )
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
            .navigationTitle("AI Pomoč")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        HapticManager.shared.buttonTap()
                        showingConversationHistory = true
                    }) {
                        Image(systemName: "clock.arrow.circlepath")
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
            .sheet(isPresented: $showingConversationHistory) {
                ConversationHistoryView(
                    aiService: aiService,
                    category: selectedCategory
                )
            }
        }
        .onAppear {
            loadCategories()
            loadConversations()
        }
    }
    
    private func askAI() {
        guard !question.isEmpty else { return }
        
        isLoading = true
        aiResponse = ""
        
        Task {
            let response = await aiService.getAIResponse(
                for: question,
                category: selectedCategory,
                userId: "user" // V pravi aplikaciji bi bil pravi user ID
            )
            
            await MainActor.run {
                aiResponse = response
                isLoading = false
                loadConversations()
            }
        }
    }
    
    private func loadCategories() {
        // V pravi aplikaciji bi bile kategorije naložene iz TrafficRuleService
        categories = [
            "Semaforji in prometne luči",
            "Hitrosti",
            "Prometni znaki",
            "Križišča",
            "Prehitevanje",
            "Svetlobe in signalizacija"
        ]
    }
    
    private func loadConversations() {
        conversations = aiService.getConversationHistory(
            userId: "user",
            category: selectedCategory
        )
    }
}

struct SuggestedQuestionsView: View {
    @ObservedObject var aiService: AIService
    let category: String?
    let onQuestionSelected: (String) -> Void
    @State private var suggestedQuestions: [String] = []
    
    var body: some View {
        LazyVStack(spacing: 12) {
            ForEach(suggestedQuestions, id: \.self) { question in
                Button(action: {
                    HapticManager.shared.buttonTap()
                    onQuestionSelected(question)
                }) {
                    HStack {
                        Image(systemName: "lightbulb.fill")
                            .font(.caption)
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.yellow, .orange],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                        
                        Text(question)
                            .font(.body)
                            .foregroundColor(.primary)
                            .multilineTextAlignment(.leading)
                        
                        Spacer()
                        
                        Image(systemName: "arrow.up.left")
                            .font(.caption)
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.blue, .blue.opacity(0.8)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(.ultraThinMaterial)
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(.blue.opacity(0.2), lineWidth: 1)
                            )
                    )
                    .shadow(color: .black.opacity(0.03), radius: 5, x: 0, y: 2)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .padding(.horizontal, 20)
        .onAppear {
            suggestedQuestions = aiService.getSuggestedQuestions(for: category)
        }
    }
}

struct ConversationHistoryView: View {
    @ObservedObject var aiService: AIService
    let category: String?
    @Environment(\.dismiss) private var dismiss
    @State private var conversations: [AIConversation] = []
    
    var body: some View {
        NavigationView {
            List {
                if conversations.isEmpty {
                    VStack(spacing: 20) {
                        Image(systemName: "message.circle")
                            .font(.system(size: 70))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.blue.opacity(0.6), .blue.opacity(0.3)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                        
                        Text("Ni zgodovine pogovorov")
                            .font(.title2)
                            .fontWeight(.semibold)
                        
                        Text("Ko boste vprašali AI, se bodo tukaj prikazali vaši prejšnji pogovori.")
                            .font(.body)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 40)
                    .listRowBackground(Color.clear)
                } else {
                    ForEach(conversations, id: \.id) { conversation in
                        VStack(alignment: .leading, spacing: 16) {
                            HStack {
                                Text("Vprašanje:")
                                    .font(.headline)
                                    .fontWeight(.semibold)
                                
                                Spacer()
                                
                                Text(conversation.timestamp, style: .time)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            
                            Text(conversation.question)
                                .font(.body)
                                .foregroundColor(.primary)
                            
                            Divider()
                            
                            HStack {
                                Text("AI odgovor:")
                                    .font(.headline)
                                    .fontWeight(.semibold)
                                
                                Spacer()
                                
                                if let category = conversation.category {
                                    Text(category)
                                        .font(.caption)
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(
                                            RoundedRectangle(cornerRadius: 12)
                                                .fill(
                                                    LinearGradient(
                                                        colors: [.blue, .blue.opacity(0.8)],
                                                        startPoint: .topLeading,
                                                        endPoint: .bottomTrailing
                                                    )
                                                )
                                        )
                                }
                            }
                            
                            Text(conversation.answer)
                                .font(.body)
                                .foregroundColor(.primary)
                                .lineLimit(3)
                        }
                        .padding(.vertical, 12)
                        .padding(.horizontal, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(.ultraThinMaterial)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(.blue.opacity(0.1), lineWidth: 1)
                                )
                        )
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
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
            .navigationTitle("Zgodovina pogovorov")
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
            conversations = aiService.getConversationHistory(
                userId: "user",
                category: category
            )
        }
    }
}

#if DEBUG
struct AIHelpView_Previews: PreviewProvider {
    static var previews: some View {
        let trafficRuleService = TrafficRuleService()
        let aiService = AIService(trafficRuleService: trafficRuleService)
        return AIHelpView(aiService: aiService)
    }
}
#endif
