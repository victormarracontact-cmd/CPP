import Foundation
import Combine

class OnboardingManager: ObservableObject {
    @Published var hasSeenOnboarding: Bool
    
    init() {
        self.hasSeenOnboarding = UserDefaults.standard.bool(forKey: "hasSeenOnboarding")
        print("DEBUG: OnboardingManager initialized with: \(hasSeenOnboarding)")
        print("DEBUG: UserDefaults value: \(UserDefaults.standard.bool(forKey: "hasSeenOnboarding"))")
    }
    
    func completeOnboarding() {
        print("DEBUG: OnboardingManager.completeOnboarding() called")
        hasSeenOnboarding = true
        UserDefaults.standard.set(true, forKey: "hasSeenOnboarding")
        print("DEBUG: OnboardingManager - hasSeenOnboarding set to: \(hasSeenOnboarding)")
        print("DEBUG: OnboardingManager - UserDefaults set to: \(UserDefaults.standard.bool(forKey: "hasSeenOnboarding"))")
    }
    
    func resetOnboarding() {
        print("DEBUG: OnboardingManager.resetOnboarding() called")
        hasSeenOnboarding = false
        UserDefaults.standard.set(false, forKey: "hasSeenOnboarding")
        print("DEBUG: OnboardingManager - hasSeenOnboarding reset to: \(hasSeenOnboarding)")
    }
}
