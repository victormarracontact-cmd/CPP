import Foundation

// For iOS 15 compatibility, we'll use the struct version
struct TrafficRule: Identifiable {
    let id: String
    let question: String
    let options: [String]
    let correctAnswer: Int
    let explanation: String
    let category: String
    let difficulty: Int // 1-5
    let imageName: String?
    let isActive: Bool
    
    init(question: String, options: [String], correctAnswer: Int, explanation: String, category: String, difficulty: Int = 3, imageName: String? = nil) {
        self.id = UUID().uuidString
        self.question = question
        self.options = options
        self.correctAnswer = correctAnswer
        self.explanation = explanation
        self.category = category
        self.difficulty = difficulty
        self.imageName = imageName
        self.isActive = true
    }
}

// iOS 15 compatible base models
struct UserProgress: Identifiable {
    let id = UUID()
    let userId: String
    let ruleId: String
    let isCorrect: Bool
    let timestamp: Date
    let timeSpent: TimeInterval
    let category: String
    
    init(userId: String, ruleId: String, isCorrect: Bool, category: String, timeSpent: TimeInterval = 0) {
        self.userId = userId
        self.ruleId = ruleId
        self.isCorrect = isCorrect
        self.timestamp = Date()
        self.timeSpent = timeSpent
        self.category = category
    }
}

struct AIConversation: Identifiable {
    let id = UUID()
    let userId: String
    let question: String
    let answer: String
    let timestamp: Date
    let category: String?
    
    init(userId: String, question: String, answer: String, category: String? = nil) {
        self.userId = userId
        self.question = question
        self.answer = answer
        self.timestamp = Date()
        self.category = category
    }
}
