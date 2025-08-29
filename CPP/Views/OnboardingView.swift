import SwiftUI
import Combine

// iOS 15 compatible font helpers
extension Font {
    static func adaptiveHeadline(weight: Font.Weight = .semibold) -> Font {
        return .system(size: 17, weight: weight, design: .rounded)
    }
    
    static func adaptiveSubheadline(weight: Font.Weight = .medium) -> Font {
        return .system(size: 15, weight: weight, design: .rounded)
    }
    
    static func adaptiveTitle(weight: Font.Weight = .bold) -> Font {
        return .system(size: 28, weight: weight, design: .rounded)
    }
    
    static func adaptiveBody(weight: Font.Weight = .regular) -> Font {
        return .system(size: 17, weight: weight, design: .rounded)
    }
}

struct OnboardingView: View {
    @ObservedObject var notificationService: NotificationService
    @ObservedObject var onboardingManager: OnboardingManager
    @State private var currentPage = 0
    @State private var dragOffset: CGFloat = 0
    @State private var isAnimating = false
    
    let onboardingPages = [
        OnboardingPage(
            title: "Dobrodošli v CPP",
            subtitle: "Cestno Prometni Predpisi",
            description: "Naučite se cestno prometnih predpisov na zabaven in interaktiven način.",
            icon: "car.fill",
            color: .blue
        ),
        OnboardingPage(
            title: "Učenje po kategorijah",
            subtitle: "Organizirano učenje",
            description: "Razdelite vprašanja po kategorijah in učite se v svojem tempu.",
            icon: "book.fill",
            color: .green
        ),
        OnboardingPage(
            title: "Interaktivni testi",
            subtitle: "Preverite svoje znanje",
            description: "Rešite teste in takoj dobite povratne informacije.",
            icon: "questionmark.circle.fill",
            color: .orange
        ),
        OnboardingPage(
            title: "AI Pomoč",
            subtitle: "Inteligentni asistent",
            description: "Vprašajte naš AI asistent za dodatne razlage in pomoč.",
            icon: "brain.head.profile",
            color: .purple
        ),
        OnboardingPage(
            title: "Sledite napredku",
            subtitle: "Statistika in grafi",
            description: "Spremljajte svoj napredek z vizualnimi grafi in statistiko.",
            icon: "chart.line.uptrend.xyaxis",
            color: .red
        )
    ]
    
    var body: some View {
        GeometryReader { geometry in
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
                
                VStack(spacing: 0) {
                    // Main content
                    TabView(selection: $currentPage) {
                        ForEach(0..<onboardingPages.count, id: \.self) { index in
                            OnboardingPageView(
                                page: onboardingPages[index],
                                isActive: currentPage == index,
                                geometry: geometry
                            )
                        }
                    }
                    .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                    .animation(.interactiveSpring(response: 0.8, dampingFraction: 0.8), value: currentPage)
                    
                    // Navigation
                    VStack(spacing: 24) {
                        // Page indicators
                        HStack(spacing: 12) {
                            ForEach(0..<onboardingPages.count, id: \.self) { index in
                                Capsule()
                                    .fill(currentPage == index ? onboardingPages[currentPage].color : .gray.opacity(0.3))
                                    .frame(width: currentPage == index ? 24 : 8, height: 8)
                                    .animation(.spring(response: 0.6, dampingFraction: 0.8), value: currentPage)
                            }
                        }
                        
                        // Action buttons
                        HStack(spacing: 16) {
                            if currentPage > 0 {
                                Button("Nazaj") {
                                    HapticManager.shared.buttonTap()
                                    withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                                        currentPage -= 1
                                    }
                                }
                                .font(.adaptiveHeadline(weight: .semibold))
                                .foregroundColor(onboardingPages[currentPage].color)
                                .padding(.horizontal, 24)
                                .padding(.vertical, 16)
                                .background(
                                    RoundedRectangle(cornerRadius: 20)
                                        .fill(Color(.systemGray6))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 20)
                                                .stroke(onboardingPages[currentPage].color.opacity(0.3), lineWidth: 1)
                                        )
                                )
                            }
                            
                            Spacer()
                            
                            if currentPage < onboardingPages.count - 1 {
                                Button("Naprej") {
                                    HapticManager.shared.buttonTap()
                                    withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                                        currentPage += 1
                                    }
                                }
                                .font(.adaptiveHeadline(weight: .semibold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 32)
                                .padding(.vertical, 16)
                                .background(
                                    RoundedRectangle(cornerRadius: 20)
                                        .fill(onboardingPages[currentPage].color)
                                )
                                .shadow(color: onboardingPages[currentPage].color.opacity(0.3), radius: 15, x: 0, y: 8)
                            } else {
                                VStack(spacing: 16) {
                                    Button("Začni") {
                                        HapticManager.shared.buttonTapMedium()
                                        onboardingManager.completeOnboarding()
                                    }
                                    
                                    Button("Test onboarding") {
                                        HapticManager.shared.buttonTap()
                                        // Reset to first page for testing
                                        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                                            currentPage = 0
                                        }
                                    }
                                    .font(.adaptiveSubheadline(weight: .medium))
                                    .foregroundColor(.secondary)
                                    .padding(.horizontal, 20)
                                    .padding(.vertical, 8)
                                    .background(
                                        Capsule()
                                            .fill(Color(.systemGray6))
                                    )
                                }
                                .font(.adaptiveHeadline(weight: .semibold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 40)
                                .padding(.vertical, 16)
                                .background(
                                    RoundedRectangle(cornerRadius: 20)
                                        .fill(onboardingPages[currentPage].color)
                                )
                                .shadow(color: onboardingPages[currentPage].color.opacity(0.3), radius: 15, x: 0, y: 8)
                                .scaleEffect(isAnimating ? 1.05 : 1.0)
                                .animation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true), value: isAnimating)
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                    .padding(.bottom, 40)
                }
            }
        }
        .onAppear {
            // Request notifications
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                notificationService.requestAuthorization()
            }
            
            // Start pulsing animation for the start button
            isAnimating = true
        }
    }
}

struct OnboardingPageView: View {
    let page: OnboardingPage
    let isActive: Bool
    let geometry: GeometryProxy
    
    @State private var iconScale: CGFloat = 0.8
    @State private var textOpacity: Double = 0
    @State private var textOffset: CGFloat = 30
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            // Icon with animation
            ZStack {
                // Background circle
                Circle()
                    .fill(page.color.opacity(0.1))
                    .frame(width: 140, height: 140)
                    .scaleEffect(isActive ? 1.0 : 0.8)
                    .animation(.spring(response: 0.8, dampingFraction: 0.8).delay(0.1), value: isActive)
                
                // Icon
                Image(systemName: page.icon)
                    .font(.system(size: 60, weight: .medium, design: .rounded))
                    .foregroundColor(page.color)
                    .scaleEffect(iconScale)
                    .animation(.spring(response: 0.8, dampingFraction: 0.8).delay(0.2), value: isActive)
            }
            .onAppear {
                if isActive {
                    iconScale = 1.0
                }
            }
            .onChange(of: isActive) { newValue in
                if newValue {
                    iconScale = 1.0
                } else {
                    iconScale = 0.8
                }
            }
            
            // Text content
            VStack(spacing: 20) {
                Text(page.title)
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.center)
                    .opacity(textOpacity)
                    .offset(y: textOffset)
                    .animation(.spring(response: 0.8, dampingFraction: 0.8).delay(0.3), value: isActive)
                
                Text(page.subtitle)
                    .font(.system(size: 20, weight: .semibold, design: .rounded))
                    .foregroundColor(page.color)
                    .multilineTextAlignment(.center)
                    .opacity(textOpacity)
                    .offset(y: textOffset)
                    .animation(.spring(response: 0.8, dampingFraction: 0.8).delay(0.4), value: isActive)
                
                Text(page.description)
                    .font(.system(size: 17, weight: .regular, design: .rounded))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(nil)
                    .padding(.horizontal, 32)
                    .opacity(textOpacity)
                    .offset(y: textOffset)
                    .animation(.spring(response: 0.8, dampingFraction: 0.8).delay(0.5), value: isActive)
            }
            
            Spacer()
        }
        .padding(.horizontal, 20)
        .onAppear {
            if isActive {
                textOpacity = 1.0
                textOffset = 0
            }
        }
        .onChange(of: isActive) { newValue in
            if newValue {
                textOpacity = 1.0
                textOffset = 0
            } else {
                textOpacity = 0
                textOffset = 30
            }
        }
    }
}

struct OnboardingPage {
    let title: String
    let subtitle: String
    let description: String
    let icon: String
    let color: Color
}

#Preview {
    OnboardingView(
        notificationService: NotificationService(),
        onboardingManager: OnboardingManager()
    )
}
