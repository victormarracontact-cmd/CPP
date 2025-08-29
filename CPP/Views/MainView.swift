import SwiftUI
import Combine

struct MainView: View {
    @EnvironmentObject var notificationService: NotificationService
    @EnvironmentObject var onboardingManager: OnboardingManager
    @EnvironmentObject var debugManager: DebugManager
    @StateObject private var trafficRuleService: TrafficRuleService
    @StateObject private var aiService: AIService
    @State private var selectedTab = 0
    @State private var showingNotificationSettings = false
    @State private var showingDebugView = false
    
    init() {
        let service = TrafficRuleService()
        self._trafficRuleService = StateObject(wrappedValue: service)
        self._aiService = StateObject(wrappedValue: AIService(trafficRuleService: service))
    }
    
    var body: some View {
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
            
            TabView(selection: $selectedTab) {
                // Domov tab
                HomeView(
                    trafficRuleService: trafficRuleService, 
                    aiService: aiService
                )
                .tabItem {
                    Image(systemName: "house.fill")
                    Text("Domov")
                }
                .tag(0)
                
                // Učenje tab
                LearningView(trafficRuleService: trafficRuleService)
                    .tabItem {
                        Image(systemName: "book.fill")
                        Text("Učenje")
                    }
                    .tag(1)
                
                // Test tab
                QuizView(trafficRuleService: trafficRuleService)
                    .tabItem {
                        Image(systemName: "questionmark.circle.fill")
                        Text("Test")
                    }
                    .tag(2)
                
                // AI pomoč tab
                AIHelpView(aiService: aiService)
                    .tabItem {
                        Image(systemName: "brain.head.profile")
                        Text("AI Pomoč")
                    }
                    .tag(3)
                
                // Napredek tab
                ProgressView(trafficRuleService: trafficRuleService)
                    .tabItem {
                        Image(systemName: "chart.line.uptrend.xyaxis")
                        Text("Napredek")
                    }
                    .tag(4)
            }
            .accentColor(.blue)
            .sheet(isPresented: $showingDebugView) {
                DebugView(
                    notificationService: notificationService,
                    aiService: aiService,
                    trafficRuleService: trafficRuleService,
                    onboardingManager: onboardingManager
                )
            }
            .onAppear {
                debugManager.logAppStateChange("MainView loaded")
                debugManager.logUserAction("Tab selected", details: "Tab \(selectedTab)")
            }
            .onChange(of: selectedTab) { newValue in
                debugManager.logUserAction("Tab changed", details: "From \(selectedTab) to \(newValue)")
            }
            .overlay(
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        if debugManager.isDebugModeEnabled {
                            DebugInfoView(debugManager: debugManager)
                        }
                    }
                }
            )
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Menu {
                        Button(action: {
                            HapticManager.shared.buttonTapMedium()
                            onboardingManager.resetOnboarding()
                        }) {
                            Label("Ponovno onboarding", systemImage: "arrow.clockwise")
                        }
                        
                        Button(action: {
                            HapticManager.shared.buttonTapMedium()
                            notificationService.requestAuthorization()
                        }) {
                            Label("Test obvestil", systemImage: "bell.badge")
                        }
                        
                        Button(action: {
                            HapticManager.shared.buttonTapMedium()
                            notificationService.sendDemoNotification()
                        }) {
                            Label("Pošlji test obvestilo", systemImage: "paperplane")
                        }
                        
                        Divider()
                        
                        Button(action: {
                            HapticManager.shared.buttonTapMedium()
                            showingDebugView = true
                        }) {
                            Label("Debug Panel", systemImage: "ladybug.fill")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .foregroundColor(.blue)
                    }
                }
            }
        }
    }
}

// HomeView with modern design elements
struct HomeView: View {
    let trafficRuleService: TrafficRuleService
    let aiService: AIService
    @EnvironmentObject var notificationService: NotificationService
    
    @State private var searchText = ""
    @State private var isSearchFocused = false
    @State private var showingSearchResults = false
    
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
            ScrollView {
                VStack(spacing: 24) {
                    // Modern search bar
                    HStack {
                        HStack {
                            Image(systemName: "magnifyingglass")
                                .foregroundColor(.secondary)
                                .font(.system(size: 16, weight: .medium))
                            
                            TextField("Išči kategorije...", text: $searchText)
                                .textFieldStyle(PlainTextFieldStyle())
                                .onTapGesture {
                                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                        isSearchFocused = true
                                        showingSearchResults = true
                                    }
                                }
                            
                            if !searchText.isEmpty {
                                Button(action: {
                                    searchText = ""
                                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                        showingSearchResults = false
                                    }
                                }) {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundColor(.secondary)
                                        .font(.system(size: 16))
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color(.systemGray6))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(.blue.opacity(0.2), lineWidth: 1)
                                )
                        )
                        .scaleEffect(isSearchFocused ? 1.02 : 1.0)
                        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: isSearchFocused)
                    }
                    .padding(.horizontal)
                    
                    // Quick access section
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Hitri dostop")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                            .padding(.horizontal)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 16) {
                                QuickAccessCard(
                                    title: "Naključni test",
                                    subtitle: "10 vprašanj",
                                    icon: "questionmark.circle.fill",
                                    gradient: LinearGradient(
                                        colors: [.blue, .purple],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                ) {
                                    // Action for random quiz
                                }
                                
                                QuickAccessCard(
                                    title: "AI Pomoč",
                                    subtitle: "Vprašaj AI",
                                    icon: "brain.head.profile",
                                    gradient: LinearGradient(
                                        colors: [.green, .blue],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                ) {
                                    // Action for AI help
                                }
                                
                                QuickAccessCard(
                                    title: "Napredek",
                                    subtitle: "Poglej statistiko",
                                    icon: "chart.line.uptrend.xyaxis",
                                    gradient: LinearGradient(
                                        colors: [.orange, .red],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                ) {
                                    // Action for progress
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                    
                    // Categories section
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Kategorije")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                            .padding(.horizontal)
                        
                        LazyVGrid(columns: [
                            GridItem(.flexible()),
                            GridItem(.flexible())
                        ], spacing: 16) {
                            ForEach(filteredCategories, id: \.self) { category in
                                CategoryCard(category: category)
                            }
                        }
                        .padding(.horizontal)
                    }
                    
                    Spacer(minLength: 100)
                }
            }
            .navigationTitle("CPP")
            .navigationBarTitleDisplayMode(.large)
        }
        .onTapGesture {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                isSearchFocused = false
                showingSearchResults = false
            }
        }
    }
}

// Modern card components
struct QuickAccessCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let gradient: LinearGradient
    let action: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        Button(action: {
            HapticManager.shared.buttonTapMedium()
            action()
        }) {
            VStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 32, weight: .medium))
                    .foregroundStyle(gradient)
                
                VStack(spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                    
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .frame(width: 140, height: 140)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.systemGray6))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(gradient.opacity(0.3), lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 5)
        )
        .scaleEffect(isPressed ? 0.98 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: isPressed)
        .onTapGesture {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                isPressed = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                    isPressed = false
                }
            }
        }
    }
}

struct CategoryCard: View {
    let category: String
    @State private var isPressed = false
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(category)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
                
                Text("Preglej vprašanja")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundColor(.secondary)
                .font(.system(size: 14, weight: .medium))
                .rotationEffect(.degrees(isPressed ? 90 : 0))
                .animation(.spring(response: 0.3, dampingFraction: 0.8), value: isPressed)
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
        .scaleEffect(isPressed ? 0.98 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: isPressed)
        .onTapGesture {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                isPressed = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                    isPressed = false
                }
            }
        }
    }
}

#if DEBUG
struct MainView_Previews: PreviewProvider {
    static var previews: some View {
        let trafficRuleService = TrafficRuleService()
        let aiService = AIService(trafficRuleService: trafficRuleService)
        let notificationService = NotificationService()
        let onboardingManager = OnboardingManager()
        
        return MainView()
            .environmentObject(notificationService)
            .environmentObject(onboardingManager)
    }
}
#endif
